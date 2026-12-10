class_name BuildingLevelData
extends Resource

@export var building_level: int = 1
@export var victory_points: int = 1
@export var textures_by_color: Dictionary[Player.PlayerColor, Texture2D] = {}
@export var build_sound: AudioStream
