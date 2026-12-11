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
@export var button_sound: AudioStream
@export var hover_sound: AudioStream

func show_screen(game_players: Array[Player]) -> void:
    players = game_players
    AudioManager.state = AudioManager.AudioState.MENU
    show()

func _on_play_button_pressed() -> void:
    AudioManager.state = AudioManager.AudioState.GAME
    get_tree().reload_current_scene()

func _on_main_menu_pressed() -> void:
    # I use file here instead of packed, because using a packed scene gave me a circular dependency error, 
    # and I really don't have time to fix it right now.
    get_tree().change_scene_to_file("uid://dh3wpr0of6ifj")

func _on_button_mouse_entered() -> void:
    AudioManager.play_sfx(hover_sound, -15.0)
    
func _play_button_sfx() -> void:
    AudioManager.play_sfx(button_sound)
