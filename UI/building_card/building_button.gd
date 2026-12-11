extends TextureButton

@export var building_placement_scene: PackedScene = preload("res://pieces/constructs/building/building_placement.tscn")
@export var data: BuildingLevelData

func _on_button_down() -> void:
    var game_manager := get_tree().current_scene as GameManager # this is jank as heck but it works for now
    if not game_manager:
        return

    var placement: BuildingPlacement = building_placement_scene.instantiate()
    placement.data = data
    placement.player = game_manager.get_current_player()
    placement.board = game_manager.board
    game_manager.get_node("UI").add_child(placement) # add to UI CanvasLayer so it renders in front of the card