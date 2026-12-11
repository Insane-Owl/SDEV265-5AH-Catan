class_name RoadPlacement
extends Node2D

signal finished(placed_edge: HexEdge)

@export var textures_by_color: Dictionary[Player.PlayerColor, Texture2D] = {}
@export var player: Player
@export var board: Board

var building_manager := BuildingManager.new()
var initial_setup: bool = false
var required_intersection: HexIntersection = null
var grabbed: bool = true

var hovered_edge: HexEdge = null:
    set(value):
        if hovered_edge == value:
            return # is already set
        if is_instance_valid(hovered_edge):
            hovered_edge.set_hovered(false) # remove old
        hovered_edge = value
        if is_instance_valid(hovered_edge):
            hovered_edge.set_hovered(true) # set new
            var rot := hovered_edge.global_rotation_degrees
            %RoadSprite.rotation_degrees = rot + 180.0 if (rot > 90.0 or rot < -90.0) else rot
        else:
            %RoadSprite.rotation_degrees = 0.0

func _ready() -> void:
    add_child(building_manager)
    global_position = get_global_mouse_position()
    if player and textures_by_color.has(player.color):
        %RoadSprite.texture = textures_by_color[player.color]
    $AnimationPlayer.play("pickup")
    AudioManager.play_sfx(preload("res://assets/audio/sound_effects/chip_clicks/chips-stack-1.ogg"), -10.0)

func _process(_delta: float) -> void:
    if grabbed:
        global_position = get_global_mouse_position()
        hovered_edge = _get_hovered_edge()

func _input(event: InputEvent) -> void:
    if grabbed and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
        _put_down()

func _get_hovered_edge() -> HexEdge:
    for area in %DropHitbox.get_overlapping_areas():
        if not area.is_in_group("edge"):
            continue
        var edge: HexEdge = area
        if edge and edge.is_valid_road_target(self):
            return edge
    return null

func _put_down() -> void:
    var target_edge := _get_hovered_edge()
    var placed_on: HexEdge = null
    if target_edge:
        if building_manager.build_road(board, target_edge, player, initial_setup):
            placed_on = target_edge
    grabbed = false
    hovered_edge = null
    finished.emit(placed_on)
    $AnimationPlayer.play("drop")
