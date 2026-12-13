class_name GameManager
extends Node
var current_player : int = 1:
    set(value):
        current_player = value
        player_changed.emit(get_current_player())
var game_status : String = "Start"
var players : Array[Player] = []
var dice_roll_pending: bool = false:
    set(value):
        dice_roll_pending = value
        dice_roll_pending_changed.emit(dice_roll_pending)
var robber_pending : bool = false
@export var board : Board
@export var player_container : Node
@export var dice_visuals : DiceVisuals
@export var resource_manager: ResourceManager
@export var discard_box: DiscardBox
@export var setup_box: SetupBox

@export var victory_sfx: AudioStream
signal dice_roll_pending_changed(pending: bool)
signal roll_phase_complete
signal turn_ended
signal player_created(player: Player)
signal player_changed(player: Player)
signal victory_points_changed(player: Player)
signal game_over(players: Array[Player])

func _ready() -> void:
    start_game()
    
func roll_dice() -> void: 
    if game_status != "playing":
        print("The Game is over")
        return
    if not dice_roll_pending:
        print("You cannot roll again")
        return
    dice_roll_pending = false
    var dice = Dice.new()
    var total = dice.generate_number()
    dice_visuals.show_roll([dice.first_dice, dice.second_dice])
    await get_tree().create_timer(2.4).timeout # allow player's brains to process what number was rolled before gathering resources
    if total == 7:
        if discard_box:
            await discard_box.run_discard_phase(players, get_current_player())
        robber_pending = true
        await move_robber()
        print("Robber activated")
    else:
        print(total)
        await resource_manager.distribute_resources(board, total)
    roll_phase_complete.emit()
        
func next_turn()-> void: 
    if game_status != "playing":
        print("The Game is over")
        return
    if dice_roll_pending == true:
        print("You must roll the dice")
        return
    if robber_pending == true:
        print("You must move the robber")
        return
    if check_winner():
        return
    current_player = wrapi(current_player + 1, 1, 5) # wrap current player back to one once it passes 4. max is exclusive, hence 5 and not 4
    dice_roll_pending = true
    print("Current player:", current_player)
    turn_ended.emit()
    AudioManager.play_sfx(preload("res://assets/audio/sound_effects/notifications/turn_change.mp3"), -12.0)
    
func check_winner() -> bool:
    if get_current_player().victory_points >= 10:
        print("The player has won")
        if victory_sfx and game_status != "Finished":
            AudioManager.play_sfx(victory_sfx, -5.0)
        game_status = "Finished"
        game_over.emit(players)
        return true
    else:
        return false

func start_game():
    # create players
    for i in range (4):
        var player = Player.new()
        player.victory_points_changed.connect(victory_points_changed.emit.bind(player)) # pass on the player's signal, binding the player to it
        player.victory_points_changed.connect(check_winner) # check winner when the player's victory points change
        player.player_id = i + 1
        player.color = Player.PlayerColor.values()[i]
        player_container.add_child(player)
        players.append(player)
        player_created.emit(player)
    current_player = 1
    game_status = "playing"
    dice_roll_pending = false
    if setup_box:
        await setup_box.run_setup_phase(self)
    current_player = 1
    dice_roll_pending = true
    print("Start Playing")
        
func get_current_player() -> Player:
    return players[current_player - 1]
    
func move_robber() -> void: 
    if robber_pending == true:
        board.robber.must_move = true
        await board.robber.tile_changed
        robber_pending = false
    
