class_name HexTile
extends Node2D

@export var data: HexTileData:
    set(value):
        data = value
        $TileSprite.texture = data.art
## is null if no chit is placed
@export var chit: Chit = null:
    set(value):
        chit = value

        if chit:
            $ChitSprite.texture = chit.art
        else:
            $ChitSprite.hide()
@export var gather_click_sound: AudioStream

func _play_gather_click_sfx() -> void:
    AudioManager.play_sfx(gather_click_sound)

func play_gather_anim() -> void:
    %AnimationPlayer.stop()
    %AnimationPlayer.play("gather")