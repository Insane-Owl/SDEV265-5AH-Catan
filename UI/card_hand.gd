extends Control

signal card_clicked(resource: GameResource)

@export var game_manager: GameManager
@export var resource_card_scene: PackedScene
const CARD_SLIDE_SFX = preload("res://assets/audio/sound_effects/cards/card-slide-7.ogg")
@export_group("Hovered Hand")
@export var h_max_rot: float = 10.0
@export var h_arc_height: float = 30.0
@export var h_card_step: float = 135.0
@export var h_max_width: float = 780.0
@export var h_y_offset: float = 65.0

@export_group("Unhovered Hand")
@export var u_max_rot: float = 4.0
@export var u_arc_height: float = 10.0
@export var u_card_step: float = 55.0
@export var u_max_width: float = 360.0
@export var u_y_offset: float = 300.0
@export var hidden_y_offset: float = 410.0

@export_group("Card Hover")
@export var card_hover_lift: float = 65.0
@export var card_hover_scale: float = 1.08
@export var neighbor_push: float = 25.0
@export var anim_speed: float = 14.0

var hovered: bool = false
var override_player: Player = null
var _hovered_idx: int = -1
var _previous_hovered_idx: int = -1
var _shown_player: Player = null
var _shown_resources: Dictionary = {}

# disclaimer, *most* of the math here was AI generated,
# because I don't want or know how to deal with parabolic arcs lol

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    $HBoxContainer.mouse_filter = Control.MOUSE_FILTER_IGNORE
    # stack at the center so offset_transform can smoothly animate each card with floats instead of int separation
    $HBoxContainer.add_theme_constant_override("separation", -250)

func _process(delta: float) -> void:
    if game_manager.players.is_empty():
        return

    var player := override_player if override_player else game_manager.get_current_player()
    if player != _shown_player or player.resources != _shown_resources:
        _shown_player = player
        _shown_resources = player.resources.duplicate()
        _build_hand(player)

    _update_spread(delta)

func _input(event: InputEvent) -> void:
    if override_player and _hovered_idx != -1:
        if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
            var card := $HBoxContainer.get_child(_hovered_idx) as ResourceCard
            if card and card.resource:
                card_clicked.emit(card.resource)

func _build_hand(player: Player) -> void:
    var desired: Array[GameResource] = []
    for res: GameResource in player.resources:
        for i in player.resources[res]:
            desired.append(res)

    var existing := $HBoxContainer.get_children()
    while existing.size() > desired.size():
        existing.pop_back().free()

    while existing.size() < desired.size():
        var card: ResourceCard = resource_card_scene.instantiate()
        card.mouse_filter = Control.MOUSE_FILTER_IGNORE
        card.pivot_offset = Vector2(125.0, 187.5)
        card.offset_transform_enabled = true
        card.offset_transform_position = Vector2(0.0, u_y_offset + 120.0)
        $HBoxContainer.add_child(card)
        existing.append(card)

    for i in desired.size():
        (existing[i] as ResourceCard).resource = desired[i]

func _update_spread(delta: float) -> void:
    var cards := $HBoxContainer.get_children()
    var count := cards.size()
    if count == 0:
        hovered = false
        _hovered_idx = -1
        return

    var clamped_mouse := get_global_mouse_position().clamp(Vector2.ZERO, get_viewport_rect().size) # so that mouse leaving the window doesn't make the cards go away
    var local_mouse := clamped_mouse - global_position

    var u_step: float = min(u_card_step, u_max_width / max(count - 1, 1))
    var h_step: float = min(h_card_step, h_max_width / max(count - 1, 1))
    var dragging_piece := _is_dragging_piece()
	var was_hovered := hovered
    var h_half_span := ((count - 1) * h_step) / 2.0 + 155.0

    # hide hand while dragging a road, building, or robber; lock open during discard selection
    if dragging_piece:
        hovered = false
    elif override_player:
        hovered = true
    elif not hovered:
        var half_span := ((count - 1) * u_step) / 2.0 + 125.0
        hovered = abs(local_mouse.x - size.x / 2.0) <= half_span and local_mouse.y >= u_y_offset - 20.0
    else:
        hovered = abs(local_mouse.x - size.x / 2.0) <= h_half_span and local_mouse.y >= -30.0
	if was_howered != hovered:
		AudioManager.play_sfx(CARD_SLIDE_SFX, -15.0)
    # check cards from rightmost to leftmost (visual top-to-bottom order) using base X so lifting doesn't flicker
    _hovered_idx = -1
    var mouse_over_cards: bool = hovered and (not override_player or (abs(local_mouse.x - size.x / 2.0) <= h_half_span and local_mouse.y >= 35.0))
    if mouse_over_cards:
        for i in range(count - 1, -1, -1):
            var card_center_x := size.x / 2.0 + (i - (count - 1) / 2.0) * h_step
            if abs(local_mouse.x - card_center_x) <= 125.0:
                _hovered_idx = i
                break
	if _hovered_idx != _previous_hovered_idx and _hovered_idx != -1 and was_hovered:
		AudioManager.play_sfx(CARD_SLIDE_SFX, -20.0)
	_previous_hovered_idx = _hovered_idx
    var max_rot := h_max_rot if hovered else u_max_rot
    var arc_height := h_arc_height if hovered else u_arc_height
    var step := h_step if hovered else u_step
    var max_w := h_max_width if hovered else u_max_width
    var base_y := hidden_y_offset if dragging_piece else (h_y_offset if hovered else u_y_offset)
    var t: float = clamp(anim_speed * delta, 0.0, 1.0)

    for i in count:
        var card := cards[i] as Control
        var x_pos := (i - (count - 1) / 2.0) * step

        # parabolic arc + fan rotation adapted from UI/deck_container.gd
        var centered: float = clamp(x_pos / (max_w / 2.0), -1.0, 1.0) if count > 1 else 0.0
        var arc := 1.0 - (centered * centered)
        var y_pos := base_y - arc * arc_height
        var rot := deg_to_rad(centered * max_rot)
        var target_scale := Vector2.ONE

        if i == _hovered_idx:
            y_pos -= card_hover_lift
            rot = 0.0
            target_scale = Vector2.ONE * card_hover_scale
            card.z_index = 10
        else:
            if _hovered_idx != -1:
                x_pos += sign(i - _hovered_idx) * neighbor_push
            card.z_index = 0

        card.offset_transform_position = card.offset_transform_position.lerp(Vector2(x_pos, y_pos), t)
        card.offset_transform_rotation = lerp_angle(card.offset_transform_rotation, rot, t)
        card.offset_transform_scale = card.offset_transform_scale.lerp(target_scale, t)

func _is_dragging_piece() -> bool:
    if game_manager.board and game_manager.board.robber and game_manager.board.robber.grabbed:
        return true
    for sibling in get_parent().get_children(): # this is jank, but we're on a time crunch
        if (sibling is BuildingPlacement or sibling is RoadPlacement) and sibling.grabbed:
            return true
    return false