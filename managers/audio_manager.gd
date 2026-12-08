extends Node

@export var pool_size: int = 32

var _pool: Array[AudioStreamPlayer] = []

func _ready() -> void:
	for i in range(pool_size):
		var player = AudioStreamPlayer.new()
		add_child(player)
		_pool.append(player)
		
	fade_in_audio()	
		
func play_sound(stream: AudioStream, volume_db: float = 0.0) -> void:
	if stream == null:
		return
		
	for player in _pool:
		if not player.playing:
			player.stream = stream
			player.volume_db = volume_db
			player.play()
			return
			
func fade_in_audio() -> void:
	var music = $BackgroundMusic
	var waves = $OceanAmbience
	
	var music_volume = music.volume_db
	var waves_volume = waves.volume_db
	
	music.volume_db = -80.0
	waves.volume_db = -80.0
	
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(music, "volume_db", music_volume, 3.0)
	tween.tween_property(waves, "volume_db", waves_volume, 3.0)
	
func enter_gameplay() -> void:
		var music = $BackgroundMusic
		var tween = create_tween()
		tween.tween_property(music, "volume_db", -18.0, 2.0)
		
func play_dice_roll() -> void:
	play_sound(preload("res://assets/audio/sound_effects/dice_roll.mp3"), -5.0)
	
func play_button_click() -> void:
	play_sound(preload("res://assets/audio/sound_effects/button_click.mp3"), -8.0)
	
	
	
	
	
	
	
func play_button_hover() -> void:
		play_sound(preload("res://assets/audio/sound_effects/button_hover.ogg"), -15.0)
		
func play_tile_place() -> void:
	play_sound(preload("res://assets/audio/sound_effects/tile_place.ogg"), -12.0)
	
func play_chit_place() -> void:
	play_sound(preload("res://assets/audio/sound_effects/chit_place.ogg"), -15.0)
				
		
			
	
	
	
	
					
		
