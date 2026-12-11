extends Control

@export var game_scene: PackedScene
@export var button_sound: AudioStream
@export var hover_sound: AudioStream

func _on_play_button_pressed() -> void:
	_play_button_sfx()
	AudioManager.state = AudioManager.AudioState.GAME
	get_tree().change_scene_to_packed(game_scene)

func _on_settings_button_pressed() -> void:
	_play_button_sfx()

func _on_quit_button_pressed() -> void:
	get_tree().quit()
	
func _on_button_mouse_entered() -> void:
	AudioManager.play_sfx(hover_sound, -15.0)
	
func _play_button_sfx() -> void:
	AudioManager.play_sfx(button_sound)
