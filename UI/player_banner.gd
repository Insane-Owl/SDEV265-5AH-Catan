@tool
extends Control

@export var player: Player:
    set(value):
        player = value
        %PlayerColor.texture = color_map[player.color]
        %PlayerNumber.texture = number_map[player.player_id]
@export var color_map: Dictionary[Player.PlayerColor, Texture2D]
@export var number_map: Dictionary[int, Texture2D]