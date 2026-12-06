class_name ResourceManager
extends Node

func matching_tile(tiles: Array[HexTile], total: int) -> Array[HexTile]:
	var matching_tiles: Array[HexTile] = []
	for tile in tiles:
		if tile.chit != null:
			if tile.has_robber == false:
				if total == tile.chit.number:
					matching_tiles.append(tile)
	return matching_tiles
	
func distribute_resources(board: Board, total: int) -> void:
	var matching_tiles : Array[HexTile] = matching_tile(board.tiles, total)
	for tile in matching_tiles:
		if tile.data is ResourceHexTileData:
			if tile.data.resource != null:
				var resource_name : String = tile.data.resource.name
				for intersection in board.intersections:
					if tile in intersection.adjacent_tiles:
						if intersection.building != null:
							var player = intersection.building.owner_node
							if intersection.building.data != null:
								var resource_amount : int = intersection.building.data.building_level
								if player is Player:
									player.add_resources(resource_name, resource_amount)
						
					
					
			
			
