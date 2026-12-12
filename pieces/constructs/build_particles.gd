extends Node2D

func trigger() -> void:
	%CPUParticles2D.restart()
	AudioManager.play_sfx(preload("res://assets/audio/sound_effects/impact/build_puff.mp3"), -5.0)
