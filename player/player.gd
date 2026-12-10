class_name Player
extends Node

@export var color: PlayerColor

enum PlayerColor { BLUE, RED, GREEN, WHITE }

var LUMBER = preload("res://resources/lumber.tres")
var BRICK = preload("res://resources/brick.tres")
var GRAIN = preload("res://resources/grain.tres")
var ORE = preload("res://resources/ore.tres")
var WOOL = preload("res://resources/wool.tres")

var player_id: int
var victory_points : int = 0:
    set(value):
        victory_points = value
        victory_points_changed.emit()
var buildings : Array[Building] = []
var roads : Array = []
var resources : Dictionary = {
    LUMBER: 0,
    GRAIN: 0,
    WOOL: 0, 
    ORE: 0, 
    BRICK: 0
}
    
var BUILDING_COSTS: Dictionary = {
    "road": {
        LUMBER: 1,
        BRICK: 1
    },
    "settlement": {
        LUMBER: 1,
        BRICK: 1,
        WOOL: 1,
        GRAIN: 1
        },
        
    "city": {
        GRAIN: 2,
        ORE: 3}
}

signal victory_points_changed

func add_resources(resource_type : GameResource, amount: int) -> void: 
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
            
func calculate_victory_points() -> void:
    var vp_total: int = 0
    for building in buildings:
        vp_total += building.data.victory_points
    victory_points = vp_total
        
func add_road(road) -> void:
        if road not in roads:
            roads.append(road)

func add_building(building) -> void:
    if building not in buildings:
        buildings.append(building)
        building.level_changed.connect(calculate_victory_points)
        calculate_victory_points()