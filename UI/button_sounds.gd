extends Node

@export var click_buttons: Array[BaseButton]
@export var hover_buttons: Array[BaseButton]
@export var click_sound: AudioStream
@export var hover_sound: AudioStream

func _ready() -> void:
    for btn in click_buttons:
        btn.pressed.connect(play_click.bind(btn))
    
    for btn in hover_buttons:
        btn.mouse_entered.connect(play_hover.bind(btn))

func play_click(btn: BaseButton) -> void:
    if not btn.disabled:
        AudioManager.play_sfx(click_sound)

func play_hover(btn: BaseButton) -> void:
    if not btn.disabled:
        AudioManager.play_sfx(hover_sound, -15.0)