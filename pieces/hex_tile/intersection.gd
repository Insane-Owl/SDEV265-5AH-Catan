class_name HexIntersection
extends Area2D

@export var building: Building = null:
    set(value):
        building = value

        if building:
            %BuildingContainer.add_child(building)
            print("added building to intersection " + name)
        else:
            for child in %BuildingContainer.get_children():
                child.queue_free()

var adjacent_tiles: Array[HexTile] = []
var adjacent_edges: Array[HexEdge] = []
var prompt_tween: Tween

func set_hovered(is_hovered: bool) -> void:
    if prompt_tween and prompt_tween.is_valid():
        prompt_tween.kill()
    prompt_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

    if is_hovered:
        prompt_tween.tween_property(%PlacementIndicator, "scale", Vector2.ONE, 0.2)
    else:
        prompt_tween.tween_property(%PlacementIndicator, "scale", Vector2.ZERO, 0.2)

func is_valid_building_target(building_placement: BuildingPlacement) -> bool:
    if building_placement.data.building_level == 1:
        var can_afford := building_placement.initial_setup or building_placement.player.can_afford_building("settlement")
        return can_afford and building_placement.building_manager.can_place_settlement(self, building_placement.player, building_placement.initial_setup)
    elif building_placement.data.building_level == 2:
        return building_placement.player.can_afford_building("city") and building_placement.building_manager.can_upgrade_to_city(self, building_placement.player)
    return false