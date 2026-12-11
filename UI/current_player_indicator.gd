extends Control

@export var anim_speed: float = 0.5

var _active_banner: Control
var _inactive_banner: Control

var tween: Tween

func _ready() -> void:
    _active_banner = $PlayerBanner1
    _inactive_banner = $PlayerBanner2

func _on_game_player_changed(player: Player) -> void:
    if not _active_banner or not _inactive_banner:
        return
    if _active_banner.player == player:
        return

    _active_banner.z_index = 0
    _inactive_banner.z_index = 1

    if tween and tween.is_valid():
        tween.kill()
    tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART).set_parallel(true)    

    tween.tween_property(_active_banner, "offset_transform_position:y", -200, anim_speed).set_ease(Tween.EASE_IN)
    tween.tween_property(_active_banner, "offset_transform_scale", Vector2.ONE * 0.5, anim_speed)
    tween.tween_property(_active_banner, "modulate:a", 0.0, anim_speed)

    _inactive_banner.player = player

    tween.tween_property(_inactive_banner, "offset_transform_position:y", 0.0, anim_speed)
    tween.tween_property(_inactive_banner, "offset_transform_scale", Vector2.ONE, anim_speed)
    tween.tween_property(_inactive_banner, "modulate:a", 1.0, anim_speed)

    var old_active_banner = _active_banner
    _active_banner = _inactive_banner
    _inactive_banner = old_active_banner


    
