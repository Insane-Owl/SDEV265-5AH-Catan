class_name Board
extends Node2D

@export var chit_bag: Array[Chit] = []
@export var tile_bag: Array[HexTileData] = []
@export var grid_snap_threshold: float = 2.0
@export_category("Scenes")
@export var hex_tile_scene: PackedScene
@export var intersection_scene: PackedScene
@export var edge_scene: PackedScene
@export var robber_scene: PackedScene
@export var building_scene: PackedScene
@export var road_scene: PackedScene

@onready var board_template: TileMapLayer = %BoardTemplate
@onready var board_tiles: Node2D = %BoardTiles
@onready var board_edges: Node2D = %BoardEdges
@onready var board_intersections: Node2D = %BoardIntersections
@onready var robber_container: Node2D = %RobberContainer

var tiles: Array[HexTile] = []
var intersections: Array[HexIntersection] = []
var edges: Array[HexEdge] = []

func _ready() -> void:
    board_template.hide()
    generate()

func generate() -> void:
    _clear_board()
    _spread_tiles()
    _build_board_graph()
    _spread_chits()

    for tile in tiles:
        if tile.data is DesertHexTileData:
            place_robber(tile)
            break

func _clear_board() -> void:
    var piece_arrays = [tiles, intersections, edges]

    for array in piece_arrays:
        array.clear()
    
    var containers = [board_tiles, board_edges, board_intersections, robber_container]
    for container: Node in containers:
        for child: Node in container.get_children():
            child.free()

func _spread_tiles() -> void:
    var shuffled_tile_bag := tile_bag.duplicate()
    shuffled_tile_bag.shuffle()

    # loop through tiles of the template
    var used_cells: Array[Vector2i] = board_template.get_used_cells()

    for cell_coord: Vector2i in used_cells:
        if shuffled_tile_bag.is_empty():
            printerr("More tiles in the template than there are in the tile bag.")
            return
        
        var tile_data: HexTileData = shuffled_tile_bag.pop_front()
        var tile: HexTile = hex_tile_scene.instantiate()
        tile.data = tile_data
        tiles.append(tile)
        tile.position = board_template.map_to_local(cell_coord)
        board_tiles.add_child(tile)

func _spread_chits() -> void:
    var evenly_spread: bool = false
    const unfair_chits: Array[int] = [6, 8]

    while not evenly_spread:
        var shuffled_chits_bag := chit_bag.duplicate()
        shuffled_chits_bag.shuffle()

        # spread tiles
        for tile in tiles:
            if tile.data is DesertHexTileData:
                tile.chit = null
            else:
                tile.chit = shuffled_chits_bag.pop_front()
        
        # check if chits are spread evenly (no red chits next to each other)
        evenly_spread = true
        for tile in tiles:
            if not evenly_spread:
                break

            if tile.chit and tile.chit.number in unfair_chits:
                for adjacent_tile in get_adjacent_tiles(tile):
                    if adjacent_tile.chit and adjacent_tile.chit.number in unfair_chits:
                        evenly_spread = false
                        break

func _build_board_graph() -> void:
    var tile_size: Vector2 = Vector2(board_template.tile_set.tile_size)
    var rad_x: float = tile_size.x / 2.0
    var rad_y: float = tile_size.y / 2.0

    for tile: HexTile in tiles:
        var center: Vector2 = tile.position
        var corners := _get_hex_corners(center, rad_x, rad_y)
        var tile_intersections: Array[HexIntersection] = []

        # create or re-use the corner intersections for the tile
        for corner_pos: Vector2 in corners:
            var inter := _get_or_create_intersection(corner_pos)
            if tile not in inter.adjacent_tiles:
                inter.adjacent_tiles.append(tile)
            tile_intersections.append(inter)
        
        # create or reuse the edges connecting corner intersections
        for i in 6:
            var a: HexIntersection = tile_intersections[i]
            var b: HexIntersection = tile_intersections[(i + 1) % 6] # wrap to beginning
            var midpoint: Vector2 = (a.position + b.position) / 2.0
            var edge := _get_or_create_edge(midpoint, a, b)

            if edge not in a.adjacent_edges:
                a.adjacent_edges.append(edge)
            if edge not in b.adjacent_edges:
                b.adjacent_edges.append(edge)

func _get_hex_corners(center: Vector2, rad_x: float, rad_y: float) -> Array[Vector2]:
    var quarter_y := rad_y / 2.0
    var points: Array[Vector2] = [
        center + Vector2(0.0, -rad_y),          # top
        center + Vector2(rad_x, -quarter_y),    # top-right
        center + Vector2(rad_x, quarter_y),     # bottom-right
        center + Vector2(0.0, rad_y),           # bottom
        center + Vector2(-rad_x, quarter_y),    # bottom-left
        center + Vector2(-rad_x, -quarter_y)    # top-left
    ]

    return points

func _get_or_create_intersection(pos: Vector2) -> HexIntersection:
    # first check if the intersection already exists, and return that if it does
    for existing: HexIntersection in intersections:
        if existing.position.distance_to(pos) <= grid_snap_threshold: # small distance threshold to account for minor variations
            return existing
    
    # otherwise, create a new intersection
    var inter: HexIntersection = intersection_scene.instantiate()
    inter.position = pos
    board_intersections.add_child(inter)
    intersections.append(inter)
    return inter

func _get_or_create_edge(midpoint: Vector2, a: HexIntersection, b: HexIntersection) -> HexEdge:
    # first check if the edge already exists, and return that if it does
    for existing: HexEdge in edges:
        if existing.position.distance_to(midpoint) <= grid_snap_threshold:
            return existing
    
    # otherwise, create a new edge
    var edge: HexEdge = edge_scene.instantiate()
    edge.position = midpoint
    edge.endpoint_a = a
    edge.endpoint_b = b
    edge.rotation = (b.position - a.position).angle() # rotate to match the angle
    board_edges.add_child(edge)
    edges.append(edge)
    return edge

func place_robber(tile: HexTile) -> void:
    # if robber doesn't exist, create it
    if robber_container.get_child_count() == 0:
        var robber: Robber = robber_scene.instantiate()
        robber.position = tile.position
        robber_container.add_child(robber)
    # else move it
    else:
        var robber: Robber = robber_container.get_child(0)
        robber.move(tile.position)
    
    # update tile data
    var current_robber_tile := get_robber_tile()
    if current_robber_tile:
        current_robber_tile.has_robber = false
    tile.has_robber = true
    
func get_robber_tile() -> HexTile:
    for tile in tiles:
        if tile.has_robber:
            return tile
    return null

func get_adjacent_tiles(tile: HexTile) -> Array[HexTile]:
    var adjacent: Array[HexTile] = []

    # intersections are the glue that hold everything together lol
    for inter: HexIntersection in intersections: 
        if tile not in inter.adjacent_tiles:
            continue
        
        for other_tile: HexTile in inter.adjacent_tiles:
            if other_tile != tile and other_tile not in adjacent:
                adjacent.append(other_tile)
    
    return adjacent

func create_road(edge: HexEdge, node_owner: Player) -> void:
    if edge.road:
        printerr("tried to assign road to a filled edge")
        return

    var road: Road = road_scene.instantiate()
    road.owner_node = node_owner
    edge.road = road

func create_building(intersection: HexIntersection, owner_node: Player, building_data: BuildingLevelData) -> void:
    if intersection.building:
        printerr("tried to assign building to a filled intersection")
        return
    
    var building: Building = building_scene.instantiate()
    building.owner_node = owner_node
    building.data = building_data
    intersection.building = building

func upgrade_building(intersection: HexIntersection, node_owner: Player, building_data: BuildingLevelData) -> void:
    if not intersection.building:
        printerr("tried to upgrade a non-existent building")
        return
    
    if not intersection.building.owner_node == node_owner:
        printerr("tried to upgrade a building owner by a different owner")
        return
    
    if not intersection.building.data.building_level == (building_data.building_level - 1):
        printerr("tried to non-incrementally upgrade a building")
        return
    
    intersection.building.data = building_data

func get_matching_tiles(chit_number) -> Array[HexTile]:
    var matching_tiles: Array[HexTile] = []

    for tile in tiles:
        if (tile.chit.number == chit_number) and not (tile.has_robber):
            matching_tiles.append(tile)
    
    return matching_tiles