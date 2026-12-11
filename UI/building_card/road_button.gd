extends TextureButton

@export var road_placement_scene: PackedScene = preload("res://pieces/constructs/road/road_placement.tscn")

func _on_button_down() -> void:
    var game_manager := get_tree().current_scene as GameManager
    if not game_manager:
        return

    var placement: RoadPlacement = road_placement_scene.instantiate()
    placement.player = game_manager.get_current_player()
    placement.board = game_manager.board
    game_manager.get_node("UI").add_child(placement) # add to UI CanvasLayer so it renders in front of the card
