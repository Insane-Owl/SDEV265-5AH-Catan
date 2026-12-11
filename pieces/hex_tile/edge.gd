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

