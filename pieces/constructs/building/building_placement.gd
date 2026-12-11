class_name BuildingPlacement
extends Node2D

signal finished(placed_intersection: HexIntersection)

@export var data: BuildingLevelData
@export var player: Player
@export var board: Board

var building_manager := BuildingManager.new()
var initial_setup: bool = false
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

func _ready() -> void:
    add_child(building_manager) 
    global_position = get_global_mouse_position() # follow mouse
    if data and player:
        %BuildingSprite.texture = data.textures_by_color[player.color]
    $AnimationPlayer.play("pickup")
    AudioManager.play_sfx(preload("res://assets/audio/sound_effects/chip_clicks/chips-stack-1.ogg"), -10.0)

func _process(_delta: float) -> void:
    if grabbed:
        global_position = get_global_mouse_position()
        hovered_intersection = _get_hovered_intersection() 

func _input(event: InputEvent) -> void:
    if grabbed and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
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
    var target_intersection := _get_hovered_intersection()
    var placed_on: HexIntersection = null
    if target_intersection:
        if data.building_level == 1:
            if building_manager.build_settlement(target_intersection, player, data, board, initial_setup):
                placed_on = target_intersection
        elif data.building_level == 2:
            if building_manager.upgrade_to_city(board, target_intersection, player, data):
                placed_on = target_intersection
    grabbed = false
    hovered_intersection = null
    finished.emit(placed_on)
    $AnimationPlayer.play("drop")
