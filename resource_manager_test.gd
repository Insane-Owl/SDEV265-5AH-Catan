extends Node

func _ready() -> void:
	print("K")
	var board = get_parent()
	await get_tree().process_frame
	print(board.tiles.size())
	var resource_manager = ResourceManager.new()
	var player = Player.new()
	player.player_id = 1
	player.color = Player.PlayerColor.BLUE
	var matching_tiles: Array[HexTile] = resource_manager.matching_tile(board.tiles, 8)
	if not matching_tiles.is_empty():
		var selected_tile : HexTile = matching_tiles[0]
		for intersection in board.intersections:
			if selected_tile in intersection.adjacent_tiles:
				if intersection.building == null: 
					var settlement_data: BuildingLevelData = load("res://pieces/constructs/building/building_levels/settlement.tres")
					board.create_building(intersection, player, settlement_data)
					break
	resource_manager.distribute_resources(board, 8)
	print(player.get_inventory())
