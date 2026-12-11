class_name ResourceCard
extends TextureRect

@export var resource: GameResource:
    set(value):
        resource = value
        if resource:
            texture = resource.card_texture