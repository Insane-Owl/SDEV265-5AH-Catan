class_name DiscardBox
extends NinePatchRect

signal discard_confirmed

@export var resource_card_scene: PackedScene = preload("res://UI/resource_card.tscn")
@export var card_hand: Control
@export var player_indicator: Control
@export var discard_overlay: Control
@export var background_overlay: Control

var _active_player: Player = null
var _required_count: int = 0
var _selected_resources: Array[GameResource] = []

func _ready() -> void:
    if card_hand:
        card_hand.card_clicked.connect(_on_hand_card_clicked)

func run_discard_phase(players: Array[Player], turn_player: Player) -> void:
    var any_discarded := false
    # loop through every player that has more than 7 cards
    for player in players:
        var total := _get_total_cards(player)
        if total <= 7:
            continue

        if not any_discarded:
            any_discarded = true
            await _animate_open()
        
        @warning_ignore("integer_division") # stop yelling at me pretty please
        var needed: int = total / 2 # integer division rounds down for odd numbers automatically
        if player_indicator:
            player_indicator._on_game_player_changed(player) # override the player indicator to show who's discarding
        if card_hand:
            card_hand.override_player = player # same for card hand

        await _prompt_player(player, needed)

    if any_discarded:
        if card_hand:
            card_hand.override_player = null
        if player_indicator and turn_player:
            player_indicator._on_game_player_changed(turn_player)
        await _animate_close()

func _animate_open() -> void:
    if not discard_overlay:
        return
    background_overlay.modulate.a = 0.0
    modulate.a = 0.0
    discard_overlay.show()
    await get_tree().process_frame
    pivot_offset = size / 2.0
    scale = Vector2.ONE * 0.5

    var tween := create_tween().set_ease(Tween.EASE_OUT).set_parallel(true)
    tween.tween_property(background_overlay, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_CUBIC)
    tween.tween_property(self, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK)
    tween.tween_property(self, "modulate:a", 1.0, 0.2).set_trans(Tween.TRANS_CUBIC)

func _animate_close() -> void:
    if not discard_overlay:
        return
    pivot_offset = size / 2.0

    var tween := create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC).set_parallel(true)
    tween.tween_property(background_overlay, "modulate:a", 0.0, 0.2)
    tween.tween_property(self, "scale", Vector2.ONE * 0.5, 0.2)
    tween.tween_property(self, "modulate:a", 0.0, 0.2)
    await tween.finished
    discard_overlay.hide()

func _prompt_player(player: Player, needed: int) -> void:
    _active_player = player
    _required_count = needed
    _selected_resources.clear()
    _clear_card_nodes()
    _refresh_ui()
    await discard_confirmed
    _active_player = null
    _selected_resources.clear()
    _clear_card_nodes()

func _on_hand_card_clicked(resource: GameResource) -> void:
    if not _active_player or _selected_resources.size() >= _required_count:
        return
    if _active_player.resources.get(resource, 0) <= 0:
        return

    _active_player.resources[resource] -= 1
    _selected_resources.append(resource)
    AudioManager.play_sfx(preload("res://assets/audio/sound_effects/chip_clicks/chips-stack-1.ogg"), -10.0)

    var card: ResourceCard = resource_card_scene.instantiate()
    card.resource = resource
    card.custom_minimum_size = Vector2(170, 255) # resize card
    card.custom_maximum_size = Vector2(170, 255)
    card.gui_input.connect(_on_selected_card_input.bind(card))
    %HBoxContainer.add_child(card)
    _refresh_ui()

func _on_selected_card_input(event: InputEvent, card: ResourceCard) -> void:
    if not _active_player:
        return
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        var idx := _selected_resources.find(card.resource)
        if idx != -1:
            _selected_resources.remove_at(idx)
            _active_player.resources[card.resource] += 1
            AudioManager.play_sfx(preload("res://assets/audio/sound_effects/chip_clicks/chips-stack-1.ogg"), -10.0)
            %HBoxContainer.remove_child(card)
            card.queue_free()
            _refresh_ui()

func _on_discard_button_pressed() -> void:
    if _selected_resources.size() == _required_count:
        AudioManager.play_sfx(preload("res://assets/audio/sound_effects/buttons/button_click.mp3"))
        discard_confirmed.emit()

func _refresh_ui() -> void:
    var picked := _selected_resources.size()
    %TextureButton.disabled = (picked != _required_count) # disable if not enough cards are discarded yet

    var count := %HBoxContainer.get_child_count()
    # I shrink the distance between cards the more there are, so it doesn't overflow out of the box. Kinda copied from card hand
    var separation := 12
    if count > 1 and %HBoxContainer.size.x > 0.0:
        var max_separation := int((%HBoxContainer.size.x - 170.0) / (count - 1)) - 170
        separation = min(12, max_separation)
    %HBoxContainer.add_theme_constant_override("separation", separation)

func _clear_card_nodes() -> void:
    for child in %HBoxContainer.get_children():
        %HBoxContainer.remove_child(child)
        child.queue_free()

func _get_total_cards(player: Player) -> int:
    var total := 0
    for amount: int in player.resources.values():
        total += amount
    return total
