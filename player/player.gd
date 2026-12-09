class_name Player
extends Node

@export var color: PlayerColor

enum PlayerColor { BLUE, RED, GREEN, WHITE }

var player_id: int
var victory_points : int = 0
var settlements : Array = []
var cities : Array = []
var roads : Array = []
var resources : Dictionary = {
	"lumber": 0,
	 "grain": 0,
	 "wool": 0, 
	"ore": 0, 
	"brick": 0
	}
	
const BUILDING_COSTS: Dictionary = {
	"road": {
		"lumber": 1,
		"brick": 1
	},
	"settlement": {
		"lumber": 1,
		"brick": 1,
		"wool": 1,
		"grain": 1
		},
		
	"city": {
		"grain": 2,
		"ore": 3}
}


func add_resources(resource_type : String, amount: int) -> void: 
	if resources.has(resource_type):
		if amount > 0:
			resources[resource_type] += amount
			AudioManager.play_sfx(preload("res://assets/audio/sound_effects/chip_clicks/chips-stack-5.ogg"), -15.0)

func can_afford_building(building_type: String) -> bool:
	if not BUILDING_COSTS.has(building_type):
		return false
		
	var cost: Dictionary = BUILDING_COSTS[building_type]

	for resource_type in cost:
		if resources[resource_type] < cost[resource_type]:
			return false
	return true 
			
func get_inventory() -> Dictionary:
	return resources.duplicate()
	
func spend_resources(building_type: String) -> bool:
	if not can_afford_building(building_type):
		return false
	var cost: Dictionary = BUILDING_COSTS[building_type]
	
	for resource_type in cost:
		resources[resource_type] -= cost[resource_type]
	return true
	
func add_settlement(settlement) -> void:
		if settlement not in settlements:
			settlements.append(settlement) 
			victory_points = calculate_victory_points()
			
func calculate_victory_points() -> int:
		victory_points = settlements.size() + (cities.size() *2)
		return victory_points
		
func add_road(road) -> void:
		if road not in roads:
			roads.append(road)
func upgrade_to_city(settlement, city) -> bool:
		if settlement not in settlements:
			return false
		settlements.erase(settlement)
		cities.append(city)
		victory_points = calculate_victory_points()
		return true
