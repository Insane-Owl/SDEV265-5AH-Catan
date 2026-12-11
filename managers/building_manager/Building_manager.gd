class_name BuildingManager
extends Node

func can_place_settlement(intersection: HexIntersection, player: Player, initial_setup : bool = false) -> bool:
	if intersection.building != null:
		return false
		
	for edge in intersection.adjacent_edges:
		if edge.endpoint_a == intersection: 
			if edge.endpoint_b.building != null:
				return false
		elif edge.endpoint_b == intersection:
			if edge.endpoint_a.building != null:
				return false
	if initial_setup == true:
		return true
	for edge in intersection.adjacent_edges:
		if edge.road != null:
			if edge.road.owner_node == player:
				return true
	return false
			
func can_place_road(edge: HexEdge, player: Player) -> bool: 
	if edge.road != null:
		return false 
	var endpoints : Array[HexIntersection] = [edge.endpoint_a, edge.endpoint_b]
	for endpoint in endpoints:
		if endpoint.building != null:
			if endpoint.building.owner_node == player:
				return true
			else:
				continue 
		for adjacent_edge in endpoint.adjacent_edges:
			if adjacent_edge.road != null:
				if adjacent_edge.road.owner_node == player:
					return true
	return false
	
func build_road(board: Board, edge: HexEdge, player: Player, initial_setup : bool = false) -> bool:
	if can_place_road(edge, player) == false:
		return false 
	if initial_setup == false:
		if player.can_afford_building("road") == false:
			return false
		
	board.create_road(edge, player)
	if edge.road == null:
		return false
	if initial_setup == false:	
		player.spend_resources("road")
	player.add_road(edge.road)
	return true
	
func build_settlement(intersection: HexIntersection, player: Player, building_data : BuildingLevelData, board: Board, initial_setup: bool = false) -> bool:
	if can_place_settlement(intersection, player, initial_setup) == false:
		return false
		
	if initial_setup == false:
		if player.can_afford_building("settlement") == false:
			return false
			
	board.create_building(intersection, player, building_data)
	if intersection.building == null:
		return false
	
	if initial_setup == false:
		player.spend_resources("settlement")
		
	player.add_building(intersection.building)
	return true
	
func can_upgrade_to_city(intersection: HexIntersection, player: Player) -> bool:
	if intersection.building == null:
		return false
	if intersection.building.owner_node != player:
		return false
	if not intersection.building in player.buildings:
		return false
	if intersection.building.data == null or intersection.building.data.building_level != 1:
		return false
	return true

func upgrade_to_city(board: Board, intersection: HexIntersection, player: Player, building_data: BuildingLevelData) -> bool :
	if can_upgrade_to_city(intersection, player) == false:
		return false
	if player.can_afford_building("city") == false:
		return false
		
	board.upgrade_building(intersection, player, building_data)
	if intersection.building.data.building_level != 2:
		return false
		
	player.spend_resources("city")
	
	return true 
