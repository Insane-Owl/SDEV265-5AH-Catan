class_name HexTile
extends Node2D

@export var has_robber: bool = false
@export var data: HexTileData:
    set(value):
        data = value
        $TileSprite.texture = data.art
## is null if no chit is placed
@export var chit: Chit = null:
    set(value):
        chit = value

        if chit:
            $ChitSprite.texture = chit.art
        else:
            $ChitSprite.hide()

        