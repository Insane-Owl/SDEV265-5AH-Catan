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

@export var character_separation: int = 0:
    set(value):
        character_separation = value
        _refresh()

@onready var _char_container: HBoxContainer = %CharContainer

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
        var ch := text[i]
        var texture: Texture2D = characters.get(ch, null)
        lbl.texture = texture

        if texture != null and texture.get_height() > 0:
            var aspect_ratio: float = texture.get_size().x / texture.get_size().y
            lbl.custom_minimum_size = Vector2(text_size * aspect_ratio, text_size)
     
    # update character separation
    _char_container.add_theme_constant_override("separation", character_separation)