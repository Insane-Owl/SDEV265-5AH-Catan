extends TextureButton

@export var anim_in_speed: float = 0.5
@export var anim_out_speed: float = 0.7

var tween: Tween

func _on_game_dice_roll_pending_changed(pending: bool) -> void:
    if tween and tween.is_valid():
        tween.kill()

    tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART).set_parallel(true)

    if pending:
        tween.tween_property(self, "offset_transform_position:y", 0, anim_in_speed)
        tween.tween_property(self, "offset_transform_scale", Vector2.ONE, anim_in_speed)
        tween.tween_property(self, "modulate:a", 1.0, anim_in_speed)
        disabled = false
    else:
        tween.tween_property(self, "offset_transform_position:y", 150, anim_out_speed)
        tween.tween_property(self, "offset_transform_scale", Vector2.ONE * 0.5, anim_out_speed)
        tween.tween_property(self, "modulate:a", 0.0, anim_out_speed)
        disabled = true