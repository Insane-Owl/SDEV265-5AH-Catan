class_name Construct
extends Node2D

var owner_node = null:
    set(value):
        owner_node = value
        _on_owner_set()

func _on_owner_set() -> void:
    # inherit functionality in child classes
    pass