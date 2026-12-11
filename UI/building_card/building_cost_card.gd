extends TextureRect
@export var building_hover_sfx = preload("res://assets/audio/sound_effects/buttons/button_hover.ogg")
func _ready() -> void:
	%RoadButton.mouse_entered.connect(_play_building_hover.bind(%RoadButton))
	%SettlementButton.mouse_entered.connect(_play_building_hover.bind(%SettlementButton))
	%CityButton.mouse_entered.connect(_play_building_hover.bind(%CityButton))
	
func _play_building_hover(node: BaseButton) -> void:
	if not node.disabled:
		AudioManager.play_sfx(building_hover_sfx, -6.0)

func _process(_delta: float) -> void:	
	var game_manager := get_tree().current_scene as GameManager
	if not game_manager or game_manager.players.is_empty():
		return

	var player := game_manager.get_current_player()
	%RoadButton.disabled = not player.can_afford_building("road")
	%SettlementButton.disabled = not player.can_afford_building("settlement")
	%CityButton.disabled = not player.can_afford_building("city")

func set_interactive(interactive: bool) -> void:
	if not interactive:
		# stop button from getting stuck down after dragging by manually toggling disabled and releaseing focus
		for btn: BaseButton in [%RoadButton, %SettlementButton, %CityButton]:
			var was_disabled := btn.disabled
			btn.disabled = true
			btn.disabled = was_disabled
			btn.release_focus()

	var filter := Control.MOUSE_FILTER_STOP if interactive else Control.MOUSE_FILTER_IGNORE
	mouse_filter = filter
	for child in find_children("*", "Control", true, false):
		(child as Control).mouse_filter = filter
