extends VBoxContainer

@export var anim_speed: float = 0.5

var tween: Tween

# make buttons come on-screen
func _on_game_roll_phase_complete() -> void:
    for btn in get_children():
        btn.disabled = false
    _animate_position(Vector2(0, 0))

# make buttons go away
func _on_game_turn_ended() -> void:
    await get_tree().process_frame # so that the button click sound plays
    for btn in get_children():
        btn.disabled = true
    _animate_position(Vector2(430, 0))
    
func _animate_position(pos: Vector2) -> void:
    if tween and tween.is_valid():
        tween.kill()
    tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART).set_parallel(true)

    var active_buttons: Array[BaseButton] = []
    for btn: BaseButton in get_children():
        if btn.visible:
            active_buttons.append(btn)

    for i in active_buttons.size():
        var node = active_buttons[i]
        tween.tween_property(node, "offset_transform_position", pos, anim_speed).set_delay(i * 0.1)