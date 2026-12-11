class_name HexTile
extends Node2D

var prompt_tween: Tween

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

func set_hovered(is_hovered: bool) -> void:
    if prompt_tween and prompt_tween.is_valid():
        prompt_tween.kill()
    prompt_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

    if is_hovered:
        prompt_tween.tween_property(%PromptLine, "width", 22, 0.2)
    else:
        prompt_tween.tween_property(%PromptLine, "width", 0.0, 0.2)

func is_valid_robber_target(robber: Robber) -> bool:
    return self != robber.current_tile