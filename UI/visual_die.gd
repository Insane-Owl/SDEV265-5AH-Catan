class_name VisualDie
extends Node2D

@export var textures: Dictionary[int, Texture2D]

func set_num(num: int):
    %Sprite.texture = textures[num]