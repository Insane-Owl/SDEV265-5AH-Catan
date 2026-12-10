class_name Building
extends Construct

@export var data: BuildingLevelData:
	set(value):
		data = value
		_refresh_visuals()

func _on_owner_set() -> void:
	_refresh_visuals()

func _refresh_visuals() -> void:
	if data and owner_node:
		%BuildingSprite.texture = data.textures_by_color[owner_node.color]
		%BuildParticles.trigger()
		
		if data.building_level == 1:
			AudioManager.play_sfx(preload("res://assets/audio/sound_effects/chip_clicks/chips-stack-2.ogg"), -12.0)
		elif data.building_level ==2:
			AudioManager.play_sfx(preload("res://assets/audio/sound_effects/impact/impactMining_002.ogg"), -12.0)
				
