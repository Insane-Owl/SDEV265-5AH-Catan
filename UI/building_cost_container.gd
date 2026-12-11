extends Node2D

var shown: bool = false:
    set(value):
        shown = value
        _refresh()
var hovered: bool = false:
    set(value):
        if value != hovered:
            hovered = value
            _refresh()

var tween: Tween

@onready var start_shape: CollisionShape2D = $HoverStartZone/CollisionShape2D
@onready var end_shape: CollisionShape2D = $HoverEndZone/CollisionShape2D

func _ready() -> void:
    _refresh()

func _process(_delta: float) -> void:
    if not shown:
        hovered = false
        return

    if not hovered and _is_mouse_in_shape(start_shape):
        hovered = true
    elif hovered and not _is_mouse_in_shape(end_shape):
        hovered = false

func _is_mouse_in_shape(shape_node: CollisionShape2D) -> bool:
    var rect_shape := shape_node.shape as RectangleShape2D
    var mouse_pos := shape_node.get_global_mouse_position().clamp(Vector2.ZERO, get_viewport_rect().size)
    var local_pos := shape_node.to_local(mouse_pos)
    return Rect2(-rect_shape.size / 2.0, rect_shape.size).has_point(local_pos)

func _refresh() -> void:
    if tween and tween.is_valid():
        tween.kill()
    tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART).set_parallel(true)

    if not shown:
        $BuildingCostCard.set_interactive(false)
        tween.tween_property($BuildingCostCard, "offset_transform_position", Vector2(-470, 190), 0.3)
        tween.tween_property($BuildingCostCard, "offset_transform_rotation", deg_to_rad(-25), 0.3)
        tween.tween_property($BuildingCostCard, "offset_transform_scale", Vector2.ONE, 0.3)
        return
    
    if hovered:
        $BuildingCostCard.set_interactive(true)
        tween.tween_property($BuildingCostCard, "offset_transform_position", Vector2(0, 0), 0.3)
        tween.tween_property($BuildingCostCard, "offset_transform_rotation", 0, 0.3)
        tween.tween_property($BuildingCostCard, "offset_transform_scale", Vector2.ONE, 0.3)
    else:
        $BuildingCostCard.set_interactive(false)
        tween.tween_property($BuildingCostCard, "offset_transform_position", Vector2(-275, 140), 0.3)
        tween.tween_property($BuildingCostCard, "offset_transform_rotation", deg_to_rad(-6), 0.3)
        tween.tween_property($BuildingCostCard, "offset_transform_scale", Vector2.ONE * 0.8, 0.3)


func _on_game_roll_phase_complete() -> void:
    shown = true

func _on_game_turn_ended() -> void:
    shown = false
