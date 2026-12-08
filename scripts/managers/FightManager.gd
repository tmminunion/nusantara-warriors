class_name FightManager
extends Node
## Koordinator utama pertarungan: menghubungkan FighterPlayer, FighterOpponent + AI,
## HitboxManager (damage/guard/VFX/hitstop/camera shake), RoundManager, ComboManager, & HUD.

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
var ai_controller: AIFighterController
var camera_controller: CameraController
var mobile_controls: MobileControls
var fighting_hud: FightingHUD
var round_manager: RoundManager
var combo_manager: ComboManager
var hitbox_manager: HitboxManager
var audio_manager: AudioManager
var _match_over: bool = false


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
	_setup_ai()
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
		if not fighter_p1.fighter_ko.is_connected(_on_fighter_ko):
			fighter_p1.fighter_ko.connect(_on_fighter_ko)
	if fighter_p2:
		fighter_p2.player_slot = 2
		fighter_p2.is_player_controlled = false
		fighter_p2.set_arena_bounds(left_bound, right_bound)
		fighter_p2.global_position = Vector3(p2_x, 0.0, 0.0)
		if not fighter_p2.fighter_ko.is_connected(_on_fighter_ko):
			fighter_p2.fighter_ko.connect(_on_fighter_ko)

	if fighter_p1 and fighter_p2:
		fighter_p1.opponent = fighter_p2
		fighter_p2.opponent = fighter_p1
		fighter_p1.update_facing_immediate()
		fighter_p2.update_facing_immediate()


func _setup_ai() -> void:
	if fighter_p2 == null:
		return
	ai_controller = AIFighterController.new()
	ai_controller.name = "AIFighterController"
	ai_controller.difficulty = AIFighterController.Difficulty.NORMAL
	add_child(ai_controller)
	ai_controller.bind(fighter_p2)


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
		if not fighting_hud.rematch_requested.is_connected(_on_rematch_requested):
			fighting_hud.rematch_requested.connect(_on_rematch_requested)
		if not fighting_hud.difficulty_cycled.is_connected(_on_difficulty_cycled):
			fighting_hud.difficulty_cycled.connect(_on_difficulty_cycled)
		fighting_hud.show_callout("FIGHT!", Color(1.0, 0.86, 0.30), 1.0)


func _setup_managers() -> void:
	if hitbox_manager and fighter_p1 and fighter_p2:
		hitbox_manager.register_fighter(fighter_p1)
		hitbox_manager.register_fighter(fighter_p2)
		if not hitbox_manager.hit_confirmed.is_connected(_on_hit_confirmed):
			hitbox_manager.hit_confirmed.connect(_on_hit_confirmed)
	if round_manager and fighting_hud:
		if not round_manager.timer_updated.is_connected(fighting_hud.update_timer):
			round_manager.timer_updated.connect(fighting_hud.update_timer)
		if not round_manager.round_ended.is_connected(_on_time_over):
			round_manager.round_ended.connect(_on_time_over)
	if combo_manager and fighting_hud:
		if not combo_manager.combo_updated.is_connected(_on_combo_updated):
			combo_manager.combo_updated.connect(_on_combo_updated)
		if not combo_manager.combo_reset.is_connected(_on_combo_reset):
			combo_manager.combo_reset.connect(_on_combo_reset)
	if round_manager:
		round_manager.start_prototype_round()


func _on_hit_confirmed(attacker: FighterController, defender: FighterController, attack_data: AttackData) -> void:
	if _match_over or attacker == null or defender == null or attack_data == null:
		return

	var result: Dictionary = defender.receive_hit(attacker, attack_data)
	var hit_pos: Vector3 = (attacker.global_position + defender.global_position) * 0.5 + Vector3(0.0, 1.1, 0.25)
	var is_heavy: bool = attack_data.category in [AttackData.AttackCategory.HEAVY, AttackData.AttackCategory.SPECIAL, AttackData.AttackCategory.ULTIMATE]

	# Tandai hit terhubung pada AttackState agar bisa cancel ke Special
	if attacker.state_machine and attacker.state_machine.current_state is AttackState:
		(attacker.state_machine.current_state as AttackState).mark_hit_connected()

	if bool(result.get("blocked", false)):
		var is_perfect: bool = bool(result.get("perfect_guard", false))
		CombatVFX.spawn_guard_ring(get_parent(), hit_pos, is_perfect)
		attacker.trigger_hitstop(0.05 if is_perfect else 0.03)
		if camera_controller:
			camera_controller.add_trauma(0.24 if is_perfect else 0.12)
		if is_perfect and fighting_hud:
			fighting_hud.show_callout("PERFECT GUARD!", Color(1.0, 0.88, 0.30), 0.75)
			attacker.velocity.x = float(-attacker.facing_dir) * 5.2
	else:
		attacker.gain_energy(attack_data.energy_gain)
		attacker.trigger_hitstop(0.065 if is_heavy else 0.042)
		var spark_col: Color = attacker.fighter_data.accent_color if is_heavy else attacker.fighter_data.primary_color
		CombatVFX.spawn_hit_spark(get_parent(), hit_pos, spark_col, is_heavy)
		if camera_controller:
			camera_controller.add_trauma(0.45 if is_heavy else 0.22)
		if combo_manager:
			combo_manager.register_hit(attacker.player_slot)


func _on_fighter_ko(loser: FighterController) -> void:
	if _match_over:
		return
	_match_over = true
	if round_manager:
		round_manager.is_round_active = false
	var winner: FighterController = fighter_p2 if loser == fighter_p1 else fighter_p1
	if winner:
		winner.set_victory_pose()
	if camera_controller:
		camera_controller.add_trauma(0.75)
	if fighting_hud and winner:
		var title: String = "K.O.! %s MENANG!" % winner.fighter_data.display_name
		var col: Color = Color(0.22, 0.92, 0.76) if winner == fighter_p1 else Color(1.0, 0.42, 0.32)
		fighting_hud.show_match_result(title, col)


func _on_time_over(_winner_slot: int) -> void:
	if _match_over or fighter_p1 == null or fighter_p2 == null:
		return
	_match_over = true
	if fighter_p1.current_hp >= fighter_p2.current_hp:
		fighter_p1.set_victory_pose()
		fighter_p2.match_locked = true
		if fighting_hud:
			fighting_hud.show_match_result("TIME OVER — %s MENANG!" % fighter_p1.fighter_data.display_name, Color(0.22, 0.92, 0.76))
	else:
		fighter_p2.set_victory_pose()
		fighter_p1.match_locked = true
		if fighting_hud:
			fighting_hud.show_match_result("TIME OVER — %s MENANG!" % fighter_p2.fighter_data.display_name, Color(1.0, 0.42, 0.32))


func _on_rematch_requested() -> void:
	_match_over = false
	var p1_x: float = arena_data.p1_spawn_x if arena_data else -2.8
	var p2_x: float = arena_data.p2_spawn_x if arena_data else 2.8
	if fighter_p1:
		fighter_p1.reset_for_rematch(p1_x)
	if fighter_p2:
		fighter_p2.reset_for_rematch(p2_x)
	if ai_controller:
		ai_controller.reset()
	if round_manager:
		round_manager.start_prototype_round()
	if fighting_hud:
		fighting_hud.hide_match_result()
		fighting_hud.update_combo(0)
		fighting_hud.show_callout("FIGHT!", Color(1.0, 0.86, 0.30), 1.0)


func _on_difficulty_cycled() -> void:
	if ai_controller == null:
		return
	match ai_controller.difficulty:
		AIFighterController.Difficulty.EASY:
			ai_controller.difficulty = AIFighterController.Difficulty.NORMAL
		AIFighterController.Difficulty.NORMAL:
			ai_controller.difficulty = AIFighterController.Difficulty.HARD
		_:
			ai_controller.difficulty = AIFighterController.Difficulty.EASY
	if fighting_hud:
		var names: Array[String] = ["EASY", "NORMAL", "HARD"]
		fighting_hud.set_ai_difficulty_label(names[int(ai_controller.difficulty)])


func _on_combo_updated(attacker_slot: int, hit_count: int) -> void:
	if attacker_slot == 1 and fighting_hud:
		fighting_hud.update_combo(hit_count)


func _on_combo_reset(attacker_slot: int) -> void:
	if attacker_slot == 1 and fighting_hud:
		fighting_hud.update_combo(0)
