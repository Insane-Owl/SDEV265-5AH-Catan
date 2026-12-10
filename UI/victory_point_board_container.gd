extends VBoxContainer

@export var tally_scene: PackedScene

var player_tallys: Dictionary[Player, VictoryPointTally] = {}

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

