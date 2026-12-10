class_name Robber
extends Node2D

@export var pick_up_sfx: AudioStream
@export var place_sfx: AudioStream

@onready var anim_player: AnimationPlayer = $AnimationPlayer

signal tile_changed(new_tile: HexTile)

var current_tile: HexTile:
    set(value):
        current_tile = value
        tile_changed.emit(current_tile)
var must_move: bool = false:
    set(value):
        must_move = value
        _refresh_visuals()
var grabbed: bool = false:
    set(value):
        grabbed = value if must_move else false
        _refresh_visuals()

        if not grabbed:
            move(current_tile.position, 0.1)
var robber_tween: Tween
var prompt_tween: Tween
var hovered_tile: HexTile = null:
    set(value):
        if hovered_tile == value:
            return # is already set
        if is_instance_valid(hovered_tile):
            hovered_tile.set_hovered(false) # remove old
        hovered_tile = value
        if is_instance_valid(hovered_tile):
            hovered_tile.set_hovered(true) # set new

func _ready() -> void:
    %PromptLine.points = %PromptPath.curve.get_baked_points()

func _process(_delta: float) -> void:
    if grabbed:
        global_position = get_global_mouse_position()
        hovered_tile = _get_hovered_tile()
    else:
        hovered_tile = null

func move(pos: Vector2, time: float = 0.3) -> void:
    if robber_tween:
        robber_tween.kill()
    if pick_up_sfx:
        AudioManager.play_sfx(pick_up_sfx)
     
    # anim_player.play("pick_up")
    robber_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
    robber_tween.tween_property(self, "position", pos, time)
    # robber_tween.tween_callback(anim_player.play.bind("put_down"))
    
func _play_pick_up_sfx() -> void:
    AudioManager.play_sfx(pick_up_sfx)

func _play_place_sfx() -> void:
    AudioManager.play_sfx(place_sfx)

func _refresh_visuals() -> void:
    if prompt_tween and prompt_tween.is_valid():
            prompt_tween.kill()
    prompt_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC).set_parallel(true)

    if must_move:
        prompt_tween.tween_property(%PromptLine, "width", 15.0, 0.2)
    else:
        prompt_tween.tween_property(%PromptLine, "width", 0.0, 0.2)

    if grabbed:
        prompt_tween.tween_property(%PromptContainer, "scale", Vector2.ONE * 0.5, 0.2)
        prompt_tween.tween_property(%PromptContainer, "modulate:a", 0.0, 0.2)
    else:
        prompt_tween.tween_property(%PromptContainer, "scale", Vector2.ONE, 0.2)
        prompt_tween.tween_property(%PromptContainer, "modulate:a", 1.0, 0.2)

func _on_drag_hitbox_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        if must_move:
            _pick_up()

func _input(event: InputEvent) -> void:
    if grabbed and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
        _put_down()

func _pick_up() -> void:
    anim_player.play("pick_up")
    grabbed = true

func _put_down() -> void:
    anim_player.play("put_down")
    var target_tile := _get_hovered_tile()
    if target_tile:
        current_tile = target_tile
        must_move = false
    hovered_tile = null
    grabbed = false

func _get_hovered_tile() -> HexTile:
    for area in %DropHitbox.get_overlapping_areas():
        if not area.is_in_group("tile"):
            continue
        var tile: HexTile = area.get_parent()
        if tile and tile.is_valid_robber_target(self):
            return tile
    return null
