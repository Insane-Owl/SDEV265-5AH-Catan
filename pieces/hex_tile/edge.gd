class_name HexEdge
extends Area2D

@export var road: Road = null:
    set(value):
        road = value

        if road:
            %RoadContainer.add_child(road)
        else:
            for child in %RoadContainer.get_children():
                child.queue_free()

var endpoint_a: HexIntersection
var endpoint_b: HexIntersection
var prompt_tween: Tween

func set_hovered(is_hovered: bool) -> void:
    if prompt_tween and prompt_tween.is_valid():
        prompt_tween.kill()
    prompt_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

    if is_hovered:
        prompt_tween.tween_property($PlacementIndicator, "width", 18.0, 0.2)
    else:
        prompt_tween.tween_property($PlacementIndicator, "width", 0.0, 0.2)

func is_valid_road_target(road_placement: RoadPlacement) -> bool:
    if road_placement.required_intersection and self not in road_placement.required_intersection.adjacent_edges:
        return false
    var can_afford := road_placement.initial_setup or road_placement.player.can_afford_building("road")
    return can_afford and road_placement.building_manager.can_place_road(self, road_placement.player)

