class_name DiceVisuals
extends Node2D

@export var starting_separation: float = 150.0
@export var min_ending_separation: float = 125.0
@export var cast_time: float = 1.0

@onready var settle_area: CollisionShape2D = %SettleAreaShape
@onready var spawn_path: Path2D = %SpawnPath
@onready var yellow_die: Node2D = %YellowDie
@onready var red_die: Node2D = %RedDie

var tween: Tween

func show_roll(nums: Array[int]) -> void:
    var spawn_points = _get_start_points()
    var settle_points = _get_end_points()
    var dice = [yellow_die, red_die]

    if tween:
        tween.kill()

    tween = create_tween().set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)

    for i in dice.size():
        dice[i].set_num(nums[i])
        dice[i].global_position = spawn_points[i]
        dice[i].show()
        tween.parallel().tween_property(dice[i], "position", settle_points[i], cast_time).set_delay((i % 2) * 0.1)


func _get_start_points() -> Array[Vector2]:
    var curve: Curve2D = spawn_path.curve
    var total_length: float = curve.get_baked_length()

    var offset_1: float = randf_range(0.0, total_length - starting_separation)
    var offset_2: float = offset_1 + starting_separation

    var point_1: Vector2 = spawn_path.to_global(curve.sample_baked(offset_1))
    var point_2: Vector2 = spawn_path.to_global(curve.sample_baked(offset_2))

    return [point_1, point_2]

func _get_end_points() -> Array[Vector2]:
    var rect: Rect2 = settle_area.shape.get_rect()
    var points: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]

    while points[0].distance_to(points[1]) < min_ending_separation:
        for i in points.size():
            points[i] = Vector2(
                randf_range(rect.position.x, rect.end.x),
                randf_range(rect.position.y, rect.end.y)
            )

    return points
