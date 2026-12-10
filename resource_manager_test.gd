extends Node

func _ready() -> void:
	var board = get_parent()
	await get_tree().process_frame
	print(board.tiles.size())
	var resource_manager = ResourceManager.new()
	var player = Player.new()
	player.player_id = 1
	player.color = Player.PlayerColor.BLUE
	var player2 = Player.new()
	player2.player_id = 2
	player2.color = Player.PlayerColor.RED
	var matching_tiles: Array[HexTile] = resource_manager.matching_tile(board, 8)
	if not matching_tiles.is_empty():
		var selected_tile : HexTile = matching_tiles[0]
		var buildings_placed = 0
		for intersection in board.intersections:
			if selected_tile in intersection.adjacent_tiles:
				if intersection.building == null: 
					var city_data: BuildingLevelData = load("res://pieces/constructs/building/building_levels/city.tres")
					if buildings_placed == 0:
						board.create_building(intersection, player, city_data)
					elif buildings_placed == 1:
						board.create_building(intersection, player2, city_data)
					buildings_placed += 1
					if buildings_placed == 2:
						break
		#board.robber.current_tile = selected_tile
		#board.robber.move(selected_tile.position)
		resource_manager.distribute_resources(board, 8)
		#print(player.get_inventory())
		#print(player2.get_inventory())
		
		for resource in player.get_inventory():
			print(resource.name, ": ", player.resources[resource])
	 
