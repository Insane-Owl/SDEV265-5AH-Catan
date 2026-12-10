class_name Building
extends Construct

@export var data: BuildingLevelData:
    set(value):
        data = value
        _refresh_visuals()
        level_changed.emit()

func _on_owner_set() -> void:
    _refresh_visuals()

func _refresh_visuals() -> void:
    if data and owner_node:
        %BuildingSprite.texture = data.textures_by_color[owner_node.color]
        %BuildParticles.trigger()
        
        AudioManager.play_sfx(data.build_sound, -12.0)

func play_gather_anim() -> void:
    %AnimationPlayer.stop()
    %AnimationPlayer.play("gather")

signal level_changed