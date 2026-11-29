class_name Board
extends Node2D

@export var chit_bag: Array[Chit] = []
@export var tile_bag: Array[HexTileData] = []
@export var hex_tile_scene: PackedScene

@onready var board_template: TileMapLayer = %BoardTemplate
@onready var board_tiles: Node2D = %BoardTiles

var tiles: Array[HexTile] = []
var intersections = []
var edges = []

func _ready() -> void:
    generate()

func generate() -> void:
    _clear_tiles()
    _spread_tiles()
    _spread_chits()

func _clear_tiles():
    for child: Node in board_tiles.get_children():
        tiles.erase(child)
        child.queue_free()

func _spread_tiles():
    var shuffled_tile_bag := tile_bag.duplicate()
    shuffled_tile_bag.shuffle()

    # loop through tiles of the template
    var used_cells: Array[Vector2i] = board_template.get_used_cells()

    for cell_coord: Vector2i in used_cells:
        if not tile_bag.size() > 0:
            printerr("More tiles in the template than there are in the tile bag.")
            return
        
        var tile_data: HexTileData = shuffled_tile_bag.pop_front()
        var tile: HexTile = hex_tile_scene.instantiate()
        tile.data = tile_data
        tiles.append(tile)
        tile.position = board_template.map_to_local(cell_coord)
        board_tiles.add_child(tile)

func _spread_chits():
    var shuffled_chits_bag := chit_bag.duplicate()
    shuffled_chits_bag.shuffle()

    var evenly_spread: bool = false

    while not evenly_spread:
        # spread tiles
        for tile in tiles:
            if tile.data is DesertHexTileData:
                tile.chit = null
            else:
                tile.chit = shuffled_chits_bag.pop_front()
        
        evenly_spread = true # changeme
        # check that tiles are spread fairly
        # TODO
