extends Node
var player = Player.new()
var player2 = Player.new()

func _ready() -> void:
	player.add_resources(player.LUMBER, 2)
	player.add_resources(player.BRICK, 1)
	
	#print(player.can_afford_building("road"))
	#print(player.can_afford_building("Settlement"))
	print(player.spend_resources("road"))
	print(player.spend_resources("settlement"))
	
	
	
