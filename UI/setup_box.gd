class_name SetupBox
extends NinePatchRect

signal _settlement_placed(intersection: HexIntersection)
signal _road_placed(edge: HexEdge)

@export var building_placement_scene: PackedScene = preload("res://pieces/constructs/building/building_placement.tscn")
@export var road_placement_scene: PackedScene = preload("res://pieces/constructs/road/road_placement.tscn")
@export var settlement_data: BuildingLevelData = preload("res://pieces/constructs/building/building_levels/settlement.tres")
@export var road_textures_by_color: Dictionary[Player.PlayerColor, Texture2D] = {}
@export var ui_layer: CanvasLayer

var _active_player: Player = null
var _board: Board = null
var _required_intersection: HexIntersection = null
var _can_drag_settlement: bool = false
var _can_drag_road: bool = false

func _ready() -> void:
    %SettlementSlot.gui_input.connect(_on_settlement_slot_input)
    %RoadSlot.gui_input.connect(_on_road_slot_input)

func run_setup_phase(game_manager: GameManager) -> void:
    _board = game_manager.board

    # figure out the order (snake draft)
    var player_count := game_manager.players.size()
    var draft_order: Array[int] = []
    for i in player_count:
        draft_order.append(i)
    for i in range(player_count - 1, -1, -1):
        draft_order.append(i)

    if draft_order.is_empty():
        return

    _prepare_slots_for_player(game_manager.players[draft_order[0]])
    await _animate_open()

    for turn_idx in draft_order.size():
        var player_idx := draft_order[turn_idx]
        var is_second_round := turn_idx >= player_count
        var player := game_manager.players[player_idx]
        game_manager.current_player = player_idx + 1

        var placed_inter := await _run_player_draft_turn(player, turn_idx > 0)

        # gain 1 resource for each resource tile next to settlement on the second turn
        if is_second_round and placed_inter:
            for tile in placed_inter.adjacent_tiles:
                if tile.data is ResourceHexTileData and tile.data.resource != null:
                    tile.play_gather_anim()
                    placed_inter.building.play_gather_anim()
                    player.add_resources(tile.data.resource, 1)

    await _animate_close()

# does what it says lol
func _prepare_slots_for_player(player: Player) -> void:
    %SettlementSlot.texture = settlement_data.textures_by_color[player.color]
    %RoadSlot.texture = road_textures_by_color[player.color]
    %SettlementSlot.modulate.a = 1.0
    %RoadSlot.modulate.a = 0.35

func _run_player_draft_turn(player: Player, animate_slots: bool) -> HexIntersection:
    _active_player = player
    _required_intersection = null
    _prepare_slots_for_player(player)

    if animate_slots:
        %SlotsContainer.modulate.a = 0.0
        create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC).tween_property(%SlotsContainer, "modulate:a", 1.0, 0.2)

    _can_drag_settlement = true
    _can_drag_road = false
    var placed_inter: HexIntersection = await _settlement_placed

    _required_intersection = placed_inter
    create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC).tween_property(%RoadSlot, "modulate:a", 1.0, 0.15)
    _can_drag_road = true
    await _road_placed

    _active_player = null
    _required_intersection = null
    return placed_inter

func _on_settlement_slot_input(event: InputEvent) -> void:
    if not _can_drag_settlement:
        return
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        _can_drag_settlement = false
        %SettlementSlot.modulate.a = 0.0

        var placement: BuildingPlacement = building_placement_scene.instantiate()
        placement.data = settlement_data
        placement.player = _active_player
        placement.board = _board
        placement.initial_setup = true
        ui_layer.add_child(placement)

        var placed_on: HexIntersection = await placement.finished
        if placed_on:
            _settlement_placed.emit(placed_on)
        else:
            # put back into the box if dropped on an invalid spot
            %SettlementSlot.modulate.a = 1.0
            _can_drag_settlement = true

func _on_road_slot_input(event: InputEvent) -> void:
    if not _can_drag_road:
        return
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        _can_drag_road = false
        %RoadSlot.modulate.a = 0.0

        var placement: RoadPlacement = road_placement_scene.instantiate()
        placement.player = _active_player
        placement.board = _board
        placement.initial_setup = true
        placement.required_intersection = _required_intersection
        ui_layer.add_child(placement)

        var placed_on: HexEdge = await placement.finished
        if placed_on:
            _road_placed.emit(placed_on)
        else:
            %RoadSlot.modulate.a = 1.0
            _can_drag_road = true

func _animate_open() -> void:
    modulate.a = 0.0
    show()
    await get_tree().process_frame
    pivot_offset = size / 2.0
    scale = Vector2.ONE * 0.5

    # I don't bother with a global tween here because there's no shot both open and close run at the same time (unless you move like usain bolt)
    var tween := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC).set_parallel(true)
    tween.tween_property(self, "scale", Vector2.ONE, 0.25)
    tween.tween_property(self, "modulate:a", 1.0, 0.2)
    await tween.finished

func _animate_close() -> void:
    pivot_offset = size / 2.0
    var tween := create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC).set_parallel(true)
    tween.tween_property(self, "scale", Vector2.ONE * 0.5, 0.2)
    tween.tween_property(self, "modulate:a", 0.0, 0.2)
    await tween.finished
    hide()
