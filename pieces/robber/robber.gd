class_name Robber
extends Node2D

@onready var anim_player: AnimationPlayer = $AnimationPlayer

var current_tile: HexTile
var robber_tween: Tween

func move(pos: Vector2) -> void:
    if robber_tween:
        robber_tween.kill()

    robber_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
    robber_tween.tween_property(self, "position", pos, 0.5)
    anim_player.stop()
    anim_player.play("move")