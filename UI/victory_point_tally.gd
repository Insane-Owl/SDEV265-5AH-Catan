class_name VictoryPointTally
extends HBoxContainer

@export var player: Player:
    set(value):
        player = value
        refresh()
@export var color_map: Dictionary[Player.PlayerColor, Texture2D]
@export var number_map: Dictionary[int, Texture2D]

func refresh() -> void:
    %PlayerColor.texture = color_map[player.color]
    %PlayerNumber.texture = number_map[player.player_id]
    %PlayerVP.text = str(player.victory_points)
    
