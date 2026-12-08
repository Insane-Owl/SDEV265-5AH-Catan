@tool
class_name DeckContainer
extends Control

@export_category("Speed")
@export var hover_speed: float = 15.0
@export var unhover_speed: float = 10.0
@export_category("Spread Values")
@export_group("Hovered")
@export var h_max_rot: float
@export var h_max_height: float
@export var h_gap: float
@export_group("Unhovered")
@export var u_max_rot: float
@export var u_max_height: float
@export var u_gap: float

@onready var card_spreader: HBoxContainer = %CardSpreader

@export var hovered: bool = false

func _process(_delta: float) -> void:
    # if hovered:
    #     _current_max_rot = lerp(_current_max_rot, 9.0, hover_speed * delta)
    #     _current_max_height = lerp(_current_max_height, size.y / 8.0, hover_speed * delta)
    #     _current_gap = lerp(_current_gap, int(size.y * -0.05), hover_speed * delta)
    # else:
    #     _current_max_rot = lerp(_current_max_rot, 4.0, unhover_speed * delta)
    #     _current_max_height = lerp(_current_max_height, size.y / 25.0, unhover_speed * delta)
    #     _current_gap = lerp(_current_gap, int(size.y * -0.5), unhover_speed * delta)

    # spread_cards(_current_max_rot, _current_max_height, _current_gap)
    
    # if hovered:
    #     spread_cards(h_max_rot, h_max_height, h_gap)
    # else:
    #     spread_cards(u_max_rot, u_max_height, u_gap)
    
    if hovered:
        spread_cards(9.0, 25.0, -20)
        card_spreader.position.y = 0
    else:
        spread_cards(4.0, 5.0, -140)
        card_spreader.position.y = 300


func spread_cards(max_rot: float, max_height: float, gap: float):
    card_spreader.add_theme_constant_override("separation", int(gap))

    var cards: Array[Node] = card_spreader.get_children()
    var count: int = cards.size()
    for i in count:
        cards[i].offset_transform_enabled = true

        var normalized_i = float(i) / float(count - 1) if count > 1 else 0.5

        cards[i].offset_transform_rotation = deg_to_rad(lerp(-max_rot, max_rot, normalized_i))
        var centered = (normalized_i * 2.0) - 1.0
        var arc = 1.0 - (centered * centered)
        cards[i].offset_transform_position.y = -arc * max_height

func _on_mouse_entered() -> void:
    hovered = true

func _on_mouse_exited() -> void:
    hovered = false
