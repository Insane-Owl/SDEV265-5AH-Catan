class_name GameOverScreen
extends Control

@export var scoreboard_item_scene: PackedScene
@export var players: Array[Player]:
    set(value):
        players = value

        # sort based on victory points
        players.sort_custom(func(a: Player, b: Player) -> bool:
            return a.victory_points > b.victory_points
        )

        for i in players.size():
            var scoreboard_item: GameOverScoreboardItem = scoreboard_item_scene.instantiate()
            scoreboard_item.setup(players[i], i + 1, i == 0)
            %GameOverScoreboard.add_child(scoreboard_item)

func show_screen(game_players: Array[Player]) -> void:
    print("game over")
    players = game_players
    show()