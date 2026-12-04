class_name Road
extends Construct

@export var textures_by_color: Dictionary[Player.PlayerColor, Texture2D] = {}


func _on_owner_set() -> void:
    if owner_node:
        %RoadSprite.texture = textures_by_color[owner_node.color]
        %BuildParticles.trigger()