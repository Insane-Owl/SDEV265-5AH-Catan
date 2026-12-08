extends Node

@export var pool_size: int = 18

enum AudioState { MENU, GAME }

var _pool: Array[AudioStreamPlayer] = []
var state: AudioState = AudioState.MENU:
	set(value):
		state = value
		_refresh_state()

var music_tween: Tween

func _ready() -> void:
	for i in range(pool_size):
		var player = AudioStreamPlayer.new()
		player.bus = &"SFX"
		add_child(player)
		_pool.append(player)
		
	fade_in_audio()	
		
func play_sfx(stream: AudioStream, volume_db: float = 0.0) -> void:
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
	
	if music_tween and music_tween.is_valid():
		music_tween.kill()
	music_tween = create_tween()

	music_tween.tween_property(music, "volume_db", music_volume, 3.0)

	var ambient_tween = create_tween()
	ambient_tween.tween_property(waves, "volume_db", waves_volume, 3.0)

func _refresh_state() -> void:
	if music_tween and music_tween.is_valid():
		music_tween.kill()
	music_tween = create_tween()

	match state:
		AudioState.MENU:
			music_tween.tween_property($BackgroundMusic, "volume_db", 3.0, 2.0)
		AudioState.GAME:
			music_tween.tween_property($BackgroundMusic, "volume_db", -18.0, 2.0)

func play_button_hover() -> void:
	play_sfx(preload("res://assets/audio/sound_effects/button_hover.ogg"), -15.0)

func play_tile_place() -> void:
	play_sfx(preload("res://assets/audio/sound_effects/tile_place.ogg"), -12.0)

func play_chit_place() -> void:
	play_sfx(preload("res://assets/audio/sound_effects/chit_place.ogg"), -15.0)
			
