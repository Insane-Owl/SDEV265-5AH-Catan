class_name DiceVisuals
extends Node2D

@export var starting_separation: float = 150.0
@export var min_ending_separation: float = 125.0
@export var cast_time: float = 1.0
@export var reset_time: float = 0.2
@export var num_speed: float = 0.1
@export var roll_sound: AudioStream
@export var click_sound: AudioStream
@export var robber_sound: AudioStream

@onready var settle_area: CollisionShape2D = %SettleAreaShape
@onready var spawn_path: Path2D = %SpawnPath
@onready var yellow_die: VisualDie = %YellowDie
@onready var red_die: VisualDie = %RedDie
@onready var num_label_container: Node2D = %NumLabelContainer
@onready var num_label: TextureLabel = %TextureLabel

var tween: Tween


func show_roll(nums: Array[int]) -> void:
    var spawn_points := _get_start_points()
    var settle_points := _get_end_points()
    var dice: Array[VisualDie] = [yellow_die, red_die]

    _stop_tween()
    _snap_to_roll_start(dice, spawn_points, nums)

    tween = create_tween()

    # roll sfx
    AudioManager.play_sfx(roll_sound)

    # cast dice
    for i in dice.size():
        var p := tween.parallel() if i > 0 else tween
        p.tween_property(dice[i], "position", settle_points[i], cast_time)\
            .set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)\
            .set_delay((i % 2) * 0.1)

    # animate dice and number pop from left to right
    var ordered_indices := range(nums.size())
    ordered_indices.sort_custom(func(a: int, b: int) -> bool: return settle_points[a].x < settle_points[b].x)

    var total: int = 0
    for i in ordered_indices:
        total += nums[i]
        _add_pop(dice[i], total, randf_range(1.1, 1.2), randf_range(1.3, 1.6))


func reset() -> void:
    _stop_tween()
    tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT).set_parallel(true)

    for die in [yellow_die, red_die]:
        tween.tween_property(die, "scale", Vector2.ONE * 0.5, reset_time)
        tween.tween_property(die, "modulate:a", 0.0, reset_time)
    tween.tween_property(num_label_container, "scale", Vector2.ONE * 0.5, reset_time)
    tween.tween_property(num_label_container, "modulate:a", 0.0, reset_time)
    await tween.finished


func _add_pop(die: VisualDie, total: int, die_pop: float, label_pop: float) -> void:
    var die_rot := randf_range(-10.0, 10.0)
    var label_rot := randf_range(-10.0, 10.0)

    tween.chain().tween_callback(func() -> void:
        num_label.text = str(total)
        num_label_container.show()
        die.scale = Vector2.ONE * 0.8
        num_label_container.scale = Vector2.ONE * 0.8
        
        # play sfx
        if total == 7:
            AudioManager.play_sfx(robber_sound, 15)
        AudioManager.play_sfx(click_sound)
    )

    # pop out
    tween.chain().tween_property(die, "scale", Vector2.ONE * die_pop, num_speed).set_trans(Tween.TRANS_CIRC).set_ease(Tween.EASE_OUT)
    tween.parallel().tween_property(die, "rotation_degrees", die_rot, num_speed)
    tween.parallel().tween_property(num_label_container, "modulate:a", 1.0, num_speed)
    tween.parallel().tween_property(num_label_container, "scale", Vector2.ONE * label_pop, num_speed).set_trans(Tween.TRANS_CIRC).set_ease(Tween.EASE_OUT)
    tween.parallel().tween_property(num_label_container, "rotation_degrees", label_rot, num_speed)

    # ease back
    tween.chain().tween_property(die, "scale", Vector2.ONE, num_speed).set_trans(Tween.TRANS_CIRC).set_ease(Tween.EASE_OUT)
    tween.parallel().tween_property(die, "rotation_degrees", 0.0, num_speed)
    tween.parallel().tween_property(num_label_container, "scale", Vector2.ONE, num_speed)
    tween.parallel().tween_property(num_label_container, "rotation_degrees", 0.0, num_speed)


func _snap_to_roll_start(dice: Array[VisualDie], spawn_points: Array[Vector2], nums: Array[int]) -> void:
    num_label_container.scale = Vector2.ZERO
    num_label_container.rotation_degrees = 0.0
    num_label_container.hide()

    for i in dice.size():
        dice[i].set_num(nums[i])
        dice[i].global_position = spawn_points[i]
        dice[i].scale = Vector2.ONE
        dice[i].rotation_degrees = 0.0
        dice[i].modulate.a = 1.0
        dice[i].show()


func _stop_tween() -> void:
    if tween and tween.is_valid():
        tween.kill()
    tween = null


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