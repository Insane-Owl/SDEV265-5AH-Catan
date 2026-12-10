extends Control

@export var game_scene: PackedScene
@export var button_sound: AudioStream

func _on_play_button_pressed() -> void:
	_play_button_sfx()
	AudioManager.state = AudioManager.AudioState.GAME
	get_tree().change_scene_to_packed(game_scene)

func _on_settings_button_pressed() -> void:
	_play_button_sfx()
	pass # Replace with function body.

func _on_quit_button_pressed() -> void:
	get_tree().quit()
	
func _on_button_mouse_entered() -> void:
	AudioManager.play_sfx(preload("res://assets/audio/sound_effects/button_hover.ogg"), -15.0)
	
func _play_button_sfx() -> void:
	AudioManager.play_sfx(button_sound)
