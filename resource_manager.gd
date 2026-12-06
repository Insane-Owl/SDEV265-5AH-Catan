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
