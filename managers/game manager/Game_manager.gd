extends Node
var current_player : int = 1
var game_status : String = "Start"
var has_rolled : bool = false
var player_points : int = 10

func _ready() -> void:
    start_game()

func roll_dice() -> void: 
    var dice = Dice.new()
    var total = dice.generate_number()
    %DiceVisuals.show_roll([dice.first_dice, dice.second_dice] as Array[int])
    if total == 7:
        print("Robber activated")
    else:
        print(total)
    if has_rolled:
        print("You cannot rool again")
        return

func next_turn()-> void: 
    current_player += 1
    if current_player > 4:
        current_player = 1
    has_rolled = false
    print("Current player:", current_player)

func check_winner(player_points:int) -> bool:
    if player_points >= 10:
        print("The player has won")
        return true
    else:
        return false

func start_game():
    current_player = 1
    has_rolled = false
    game_status = "playing"
    print("Start Playing")
