@tool
class_name TextureLabel
extends Control

@export var text: String = "":
    set(value):
        text = value
        _refresh()

@export var characters: Dictionary[String, Texture2D] = {}:
    set(value):
        characters = value
        _refresh()

@export var text_size: float = 10.0:
    set(value):
        text_size = maxf(value, 0.0)
        _refresh()

@onready var _char_container: Node = %CharContainer

func _ready() -> void:
    _char_container = get_node_or_null("%CharContainer")
    _refresh()

func _refresh() -> void:
    if not is_node_ready() or _char_container == null:
        return

    var target_len := text.length()

    # remove nodes if there are too many
    while _char_container.get_child_count() > target_len:
        var extra := _char_container.get_child(_char_container.get_child_count() - 1)
        _char_container.remove_child(extra)
        extra.queue_free()

    # add nodes if there aren't enough
    while _char_container.get_child_count() < target_len:
        var lbl := TextureRect.new()
        lbl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        lbl.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        _char_container.add_child(lbl)

    # update textures and sizes
    for i in target_len:
        var lbl := _char_container.get_child(i) as TextureRect
        if lbl == null:
            continue
        lbl.custom_minimum_size = Vector2(text_size, text_size)
        var ch := text[i]
        lbl.texture = characters.get(ch, null)