class_name FightManager
extends Node
## Koordinator utama pertarungan: menghubungkan FighterPlayer, FighterOpponent,
## CameraController, Arena, MobileControls, HUD, dan manager lainnya.

signal match_initialized(p1: FighterController, p2: FighterController)

@export var arena_data: ArenaData
@export var fighter_player_path: NodePath
@export var fighter_opponent_path: NodePath
@export var camera_controller_path: NodePath
@export var mobile_controls_path: NodePath
@export var fighting_hud_path: NodePath
@export var round_manager_path: NodePath
@export var combo_manager_path: NodePath
@export var hitbox_manager_path: NodePath
@export var audio_manager_path: NodePath

var fighter_p1: FighterController
var fighter_p2: FighterController
var camera_controller: CameraController
var mobile_controls: MobileControls
var fighting_hud: FightingHUD
var round_manager: RoundManager
var combo_manager: ComboManager
var hitbox_manager: HitboxManager
var audio_manager: AudioManager


func _ready() -> void:
	fighter_p1 = get_node_or_null(fighter_player_path) as FighterController
	fighter_p2 = get_node_or_null(fighter_opponent_path) as FighterController
	camera_controller = get_node_or_null(camera_controller_path) as CameraController
	mobile_controls = get_node_or_null(mobile_controls_path) as MobileControls
	fighting_hud = get_node_or_null(fighting_hud_path) as FightingHUD
	round_manager = get_node_or_null(round_manager_path) as RoundManager
	combo_manager = get_node_or_null(combo_manager_path) as ComboManager
	hitbox_manager = get_node_or_null(hitbox_manager_path) as HitboxManager
	audio_manager = get_node_or_null(audio_manager_path) as AudioManager

	_setup_fighters()
	_setup_camera()
	_setup_controls()
	_setup_hud()
	_setup_managers()

	if fighter_p1 and fighter_p2:
		match_initialized.emit(fighter_p1, fighter_p2)


func _setup_fighters() -> void:
	var left_bound: float = arena_data.left_bound if arena_data else -9.0
	var right_bound: float = arena_data.right_bound if arena_data else 9.0
	var p1_x: float = arena_data.p1_spawn_x if arena_data else -2.8
	var p2_x: float = arena_data.p2_spawn_x if arena_data else 2.8

	if fighter_p1:
		fighter_p1.player_slot = 1
		fighter_p1.is_player_controlled = true
		fighter_p1.set_arena_bounds(left_bound, right_bound)
		fighter_p1.global_position = Vector3(p1_x, 0.0, 0.0)
	if fighter_p2:
		fighter_p2.player_slot = 2
		fighter_p2.is_player_controlled = false
		fighter_p2.set_arena_bounds(left_bound, right_bound)
		fighter_p2.global_position = Vector3(p2_x, 0.0, 0.0)

	if fighter_p1 and fighter_p2:
		fighter_p1.opponent = fighter_p2
		fighter_p2.opponent = fighter_p1
		fighter_p1.update_facing_immediate()
		fighter_p2.update_facing_immediate()


func _setup_camera() -> void:
	if camera_controller and fighter_p1 and fighter_p2:
		var left_bound: float = arena_data.left_bound if arena_data else -9.0
		var right_bound: float = arena_data.right_bound if arena_data else 9.0
		camera_controller.set_targets(fighter_p1, fighter_p2)
		camera_controller.set_arena_bounds(left_bound, right_bound)


func _setup_controls() -> void:
	if mobile_controls and fighter_p1:
		fighter_p1.bind_mobile_controls(mobile_controls)


func _setup_hud() -> void:
	if fighting_hud and fighter_p1 and fighter_p2:
		fighting_hud.bind_fighters(fighter_p1, fighter_p2)
		if arena_data:
			fighting_hud.set_arena_label(arena_data.display_name)


func _setup_managers() -> void:
	if hitbox_manager and fighter_p1 and fighter_p2:
		hitbox_manager.register_fighter(fighter_p1)
		hitbox_manager.register_fighter(fighter_p2)
	if round_manager and fighting_hud:
		if not round_manager.timer_updated.is_connected(fighting_hud.update_timer):
			round_manager.timer_updated.connect(fighting_hud.update_timer)
	if combo_manager and fighting_hud:
		if not combo_manager.combo_updated.is_connected(_on_combo_updated):
			combo_manager.combo_updated.connect(_on_combo_updated)
		if not combo_manager.combo_reset.is_connected(_on_combo_reset):
			combo_manager.combo_reset.connect(_on_combo_reset)
	if round_manager:
		round_manager.start_prototype_round()


func _on_combo_updated(attacker_slot: int, hit_count: int) -> void:
	if attacker_slot == 1 and fighting_hud:
		fighting_hud.update_combo(hit_count)


func _on_combo_reset(attacker_slot: int) -> void:
	if attacker_slot == 1 and fighting_hud:
		fighting_hud.update_combo(0)
