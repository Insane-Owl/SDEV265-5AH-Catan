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