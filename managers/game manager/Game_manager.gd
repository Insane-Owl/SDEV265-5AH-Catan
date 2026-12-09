extends Node
var current_player : int = 1
var game_status : String = "Start"
var has_rolled : bool = false
var players : Array[Player] = []
var resource_manager = ResourceManager.new()
var robber_pending : bool = false
@export var board : Board

func _ready() -> void:
	start_game()
	
func roll_dice() -> void: 
	if game_status != "playing":
		print("The Game is over")
		return
	if has_rolled:
		print("You cannot rool again")
		return
	var dice = Dice.new()
	var total = dice.generate_number()
	%DiceVisuals.show_roll([dice.first_dice, dice.second_dice] as Array[int])
	has_rolled = true
	if total == 7:
		robber_pending = true
		print("Robber activated")
	else:
		print(total)
		resource_manager.distribute_resources(board, total)
		
func next_turn()-> void: 
	if game_status != "playing":
		print("The Game is over")
		return
	if robber_pending == true:
		print("You must move the robber")
		return
	if check_winner():
		return
	current_player += 1
	if current_player > 4:
		current_player = 1
	has_rolled = false
	print("Current player:", current_player)
	
func check_winner() -> bool:
	if get_current_player().victory_points >= 10:
		print("The player has won")
		game_status = "Finished"
		return true
	else:
		return false

func start_game():
	for i in range (4):
		var player = Player.new()
		player.player_id = i + 1
		player.color = Player.PlayerColor.values()[i]
		add_child(player)
		players.append(player)
	current_player = 1
	has_rolled = false
	game_status = "playing"
	print("Start Playing")

		
func get_current_player() -> Player:
	return players[current_player - 1]
	
func move_robber(tile: HexTile) -> void: 
	if robber_pending == true:
		if tile != board.robber.current_tile:
			board.place_robber(tile)
			robber_pending = false
			
	
	
