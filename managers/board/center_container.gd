extends Node2D

func _ready() -> void:
    _center_on_screen()
    get_viewport().size_changed.connect(_center_on_screen)

func _center_on_screen() -> void:
    position = get_viewport_rect().size / 2.0