extends Control

@export var game_scene: PackedScene

func _on_play_button_pressed() -> void:
	AudioManager.play_button_click()
	AudioManager.enter_gameplay()
	get_tree().change_scene_to_packed(game_scene)

func _on_settings_button_pressed() -> void:
	AudioManager.play_button_click()
	pass # Replace with function body.

func _on_quit_button_pressed() -> void:
	get_tree().quit()
	
func _on_button_mouse_entered() -> void:
	AudioManager.play_button_hover()	
	
