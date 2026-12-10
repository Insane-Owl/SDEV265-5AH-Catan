class_name Road
extends Construct

@export var textures_by_color: Dictionary[Player.PlayerColor, Texture2D] = {}
@export var build_sound: AudioStream

func _on_owner_set() -> void:
    if owner_node:
        %RoadSprite.texture = textures_by_color[owner_node.color]
        %RoadSprite.rotation_degrees = 180.0 if (global_rotation_degrees > 90 or global_rotation_degrees < -90) else 0.0 # makes shadows not face up
        %BuildParticles.trigger()
        AudioManager.play_sfx(build_sound, -12.0)
