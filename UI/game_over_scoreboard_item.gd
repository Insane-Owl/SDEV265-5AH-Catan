class_name GameOverScoreboardItem
extends HBoxContainer

@export var color_map: Dictionary[Player.PlayerColor, Texture2D]
@export var number_map: Dictionary[int, Texture2D]

func setup(player: Player, placement: int, winner: bool) -> void:
    %PlayerPlacement.text = str(placement)
    %PlayerColor.texture = color_map[player.color]
    %PlayerNumber.texture = number_map[player.player_id]
    %PlayerVP.text = str(player.victory_points)
    %Crown.visible = winner