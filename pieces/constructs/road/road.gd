class_name Road
extends Construct

@export var textures_by_color: Dictionary[Player.PlayerColor, Texture2D] = {}


func _on_owner_set() -> void:
	if owner_node:
		%RoadSprite.texture = textures_by_color[owner_node.color]
		%RoadSprite.rotation_degrees = 0.0 if (global_rotation_degrees > 90 or global_rotation_degrees < -90) else 180.0
		%BuildParticles.trigger()
		AudioManager.play_sfx(preload("res://assets/audio/sound_effects/chip_clicks/chips-stack-6.ogg"), -12.0)
func _process(delta: float) -> void:
	if get_parent():
		print(global_rotation_degrees)
