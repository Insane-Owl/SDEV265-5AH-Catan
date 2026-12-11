class_name BuildingPlacement
extends Node2D

@export var data: BuildingLevelData
@export var player: Player

var grabbed: bool = true

var hovered_intersection: HexIntersection = null:
    set(value):
        if hovered_intersection == value:
            return # is already set
        if is_instance_valid(hovered_intersection):
            hovered_intersection.set_hovered(false) # remove old
        hovered_intersection = value
        if is_instance_valid(hovered_intersection):
            hovered_intersection.set_hovered(true) # set new

func _process(_delta: float) -> void:
    if grabbed:
        global_position = get_global_mouse_position()
        hovered_intersection = _get_hovered_intersection() 

func _input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
        _put_down()

func _get_hovered_intersection() -> HexIntersection:
    for area in %DropHitbox.get_overlapping_areas():
        if not area.is_in_group("intersection"):
            continue
        var intersection: HexIntersection = area
        if intersection and intersection.is_valid_building_target(self):
            return intersection
    return null

func _put_down() -> void:
    grabbed = false
    hovered_intersection = null
    queue_free()
