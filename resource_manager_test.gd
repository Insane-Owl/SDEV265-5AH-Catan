extends Node

func _ready() -> void:
	var board = get_parent()
	await get_tree().process_frame
	print(board.tile.size())
	
