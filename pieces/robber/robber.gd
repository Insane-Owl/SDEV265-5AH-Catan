class_name Robber
extends Node2D

@onready var player: AnimationPlayer = $AnimationPlayer

var robber_tween: Tween

func move(pos: Vector2) -> void:
    if robber_tween:
        robber_tween.kill()

    robber_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
    robber_tween.tween_property(self, "position", pos, 0.5)
    player.stop()
    player.play("move")