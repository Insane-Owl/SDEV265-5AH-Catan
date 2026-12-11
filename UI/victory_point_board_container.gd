extends VBoxContainer

@export var tally_scene: PackedScene

var player_tallys: Dictionary[Player, VictoryPointTally] = {}
var tween: Tween

func _on_game_player_created(player: Player) -> void:
    if player in player_tallys:
        return # already exists

    var tally: VictoryPointTally = tally_scene.instantiate()
    tally.player = player
    add_child(tally)
    player_tallys[player] = tally

func _on_game_victory_points_changed(player: Player) -> void:
    if not player in player_tallys:
        return # doesn't exist

    player_tallys[player].refresh()
    _reorder()

func _reorder() -> void:
    var tallies: Array[VictoryPointTally] = []
    for child in get_children():
        if child is VictoryPointTally:
            tallies.append(child)
    if tallies.is_empty():
        return

    # get old position for animating
    var old_positions: Dictionary[VictoryPointTally, Vector2] = {}
    for tally in tallies:
        old_positions[tally] = tally.global_position

    # sort and re-order based on victory points
    tallies.sort_custom(func(a: VictoryPointTally, b: VictoryPointTally) -> bool:
        return a.player.victory_points > b.player.victory_points
    )

    for i in tallies.size():
        move_child(tallies[i], i)

    await get_tree().process_frame # process new layout positions

    # animate
    if tween and tween.is_valid():
        tween.kill()
    tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD).set_parallel(true)

    for tally in tallies:
        var old_pos: Vector2 = old_positions.get(tally, tally.global_position)
        tally.offset_transform_position = old_pos - tally.global_position
        tween.tween_property(tally, "offset_transform_position", Vector2.ZERO, 0.25)

    
        