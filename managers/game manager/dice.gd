class_name Dice
extends RefCounted
var first_dice : int = 0
var second_dice : int = 0
var total : int= 0

# Called when the node enters the scene tree for the first time.
func generate_number() -> int:
	first_dice = randi_range(1,6)
	second_dice = randi_range(1,6)
	total = first_dice + second_dice
	return total



	
