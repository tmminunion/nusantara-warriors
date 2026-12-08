class_name FighterController
extends CharacterBody3D
## Controller utama fighter 2.5D (bergerak pada sumbu X & Y, Z terkunci di 0).
## Memisahkan input, state machine, animasi, hitbox/hurtbox, dan data Resource.

signal hp_changed(current_hp: float, max_hp: float)
signal energy_changed(current_energy: float, max_energy: float)
signal state_updated(state_name: String)

@export var fighter_data: FighterData
@export var player_slot: int = 1
@export var is_player_controlled: bool = true
@export var gravity: float = 28.0
@export var pushbox_min_distance: float = 0.85

var opponent: FighterController
var facing_dir: int = 1 ## 1 = menghadap kanan (+X), -1 = menghadap kiri (-X)
var current_hp: float = 1000.0
var current_energy: float = 100.0
var arena_left_bound: float = -9.0
var arena_right_bound: float = 9.0

# Input state terpadu (gabungan MobileControls + Keyboard)
var move_input_x: float = 0.0
var is_crouch_held: bool = false
var is_guard_held: bool = false
var input_buffer: InputBuffer = InputBuffer.new()

# Double-tap dash detector untuk keyboard & joystick
var _last_tap_dir: int = 0
var _last_tap_time: float = -10.0
var _prev_move_dir: int = 0
var _elapsed_time: float = 0.0
var _mobile_controls: MobileControls

@onready var body_collision: CollisionShape3D = $CollisionShape3D
@onready var character_model: Node3D = $CharacterModel
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var hitbox: Hitbox = $Hitbox
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var state_machine: FighterStateMachine = $StateMachine


func _ready() -> void:
	if fighter_data == null:
		fighter_data = FighterData.new()

	current_hp = fighter_data.max_hp
	current_energy = fighter_data.max_energy * 0.5

	# Layer 2 = FighterBody, Mask Layer 1 = ArenaWorld
	collision_layer = 0
	collision_mask = 0
	set_collision_layer_value(2, true)
	set_collision_mask_value(1, true)

	# Bangun model low-poly Modern PSX Remake & AnimationTree prosedural
	FighterVisualBuilder.build_fighter_visual(character_model, fighter_data)
	FighterAnimationSetup.setup_animations(character_model, animation_player, animation_tree)

	if hitbox:
		hitbox.setup(self)
	if hurtbox:
		hurtbox.setup(self)

	if state_machine:
		state_machine.state_changed.connect(_on_state_changed)
		state_machine.initialize(self)

	hp_changed.emit(current_hp, fighter_data.max_hp)
	energy_changed.emit(current_energy, fighter_data.max_energy)


func bind_mobile_controls(controls: MobileControls) -> void:
	_mobile_controls = controls
	if _mobile_controls == null:
		return
	if not _mobile_controls.action_pressed.is_connected(_on_mobile_action_pressed):
		_mobile_controls.action_pressed.connect(_on_mobile_action_pressed)
	if not _mobile_controls.action_released.is_connected(_on_mobile_action_released):
		_mobile_controls.action_released.connect(_on_mobile_action_released)
	if not _mobile_controls.dash_requested.is_connected(_on_mobile_dash_requested):
		_mobile_controls.dash_requested.connect(_on_mobile_dash_requested)


func set_arena_bounds(left_x: float, right_x: float) -> void:
	arena_left_bound = left_x
	arena_right_bound = right_x


func _physics_process(delta: float) -> void:
	_elapsed_time += delta
	input_buffer.tick(delta)

	if is_player_controlled:
		_poll_player_inputs()
	else:
		# Milestone 1: Dummy Opponent diam & tetap menghadap pemain
		move_input_x = 0.0
		is_crouch_held = false
		is_guard_held = false

	if state_machine:
		state_machine.physics_update(delta)

	# Kunci pergerakan ke bidang 2.5D (Z = 0)
	velocity.z = 0.0
	move_and_slide()
	global_position.z = 0.0

	_resolve_pushbox(delta)
	_clamp_to_arena()

	# Auto-face lawan saat di darat (kecuali sedang dash/dodge)
	if is_on_floor() and state_machine and state_machine.current_state_name not in ["Dash", "Dodge"]:
		update_facing_immediate()


func _process(delta: float) -> void:
	if state_machine:
		state_machine.update(delta)


func _poll_player_inputs() -> void:
	# 1. Input horizontal & vertikal dari Keyboard
	var kb_x: float = Input.get_axis("move_left", "move_right")
	var kb_crouch: bool = Input.is_action_pressed("crouch")
	var kb_guard: bool = Input.is_action_pressed("guard")

	# 2. Gabungkan dengan MobileControls (touchscreen Android)
	var touch_x: float = 0.0
	var touch_crouch: bool = false
	var touch_guard: bool = false
	if _mobile_controls:
		touch_x = _mobile_controls.get_move_x()
		touch_crouch = _mobile_controls.is_crouch_active()
		touch_guard = _mobile_controls.is_guard_held()

	move_input_x = touch_x if absf(touch_x) > 0.1 else kb_x
	is_crouch_held = touch_crouch or kb_crouch
	is_guard_held = touch_guard or kb_guard

	# 3. Buffer tombol keyboard
	if Input.is_action_just_pressed("jump"):
		input_buffer.push_action("jump")
	if Input.is_action_just_pressed("dash"):
		var dir_hint: int = signi(int(round(move_input_x)))
		if dir_hint == 0:
			dir_hint = facing_dir
		input_buffer.push_action("dash", dir_hint)
	if Input.is_action_just_pressed("dodge"):
		input_buffer.push_action("dodge", -facing_dir)
	if Input.is_action_just_pressed("light_attack"):
		input_buffer.push_action("light_attack")
	if Input.is_action_just_pressed("heavy_attack"):
		input_buffer.push_action("heavy_attack")
	if Input.is_action_just_pressed("special_attack"):
		input_buffer.push_action("special_attack")

	# 4. Double-tap kiri/kanan di keyboard untuk Dash
	var curr_dir: int = 0
	if kb_x > 0.5:
		curr_dir = 1
	elif kb_x < -0.5:
		curr_dir = -1
	if curr_dir != 0 and _prev_move_dir == 0:
		if curr_dir == _last_tap_dir and (_elapsed_time - _last_tap_time) <= 0.25:
			input_buffer.push_action("dash", curr_dir)
			_last_tap_dir = 0
		else:
			_last_tap_dir = curr_dir
			_last_tap_time = _elapsed_time
	_prev_move_dir = curr_dir


func _on_mobile_action_pressed(action_name: String) -> void:
	if not is_player_controlled:
		return
	var dir_hint: int = signi(int(round(move_input_x)))
	if dir_hint == 0:
		dir_hint = facing_dir
	input_buffer.push_action(action_name, dir_hint)


func _on_mobile_action_released(action_name: String) -> void:
	if not is_player_controlled:
		return
	var was_tap: bool = input_buffer.release_action(action_name)
	# Tap cepat tombol Guard memicu Dodge (evasive roll/step)
	if action_name == "guard" and was_tap:
		input_buffer.push_action("dodge", -facing_dir)


func _on_mobile_dash_requested(dir: int) -> void:
	if not is_player_controlled:
		return
	input_buffer.push_action("dash", dir)


func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * fighter_data.gravity_scale * delta


func update_facing_immediate() -> void:
	if opponent == null:
		return
	var dx: float = opponent.global_position.x - global_position.x
	if absf(dx) > 0.08:
		facing_dir = 1 if dx >= 0.0 else -1
	if character_model:
		# Model default menghadap +X (rotasi Y = 0 -> +X atau PI/2 tergantung orientasi rig)
		character_model.rotation.y = 0.0 if facing_dir == 1 else PI


func is_moving_forward() -> bool:
	return (move_input_x * float(facing_dir)) > 0.15


func set_crouch_collision(crouching: bool) -> void:
	if body_collision and body_collision.shape is CapsuleShape3D:
		var cap := body_collision.shape as CapsuleShape3D
		if crouching:
			cap.height = 1.15
			body_collision.position.y = 0.62
		else:
			cap.height = 1.75
			body_collision.position.y = 0.92
	if hurtbox:
		hurtbox.set_crouching(crouching)


func play_anim(state_node_name: String) -> void:
	if animation_tree and animation_tree.active:
		var playback := animation_tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
		if playback:
			playback.travel(state_node_name)
	elif animation_player and animation_player.has_animation(state_node_name):
		animation_player.play(state_node_name)


func _resolve_pushbox(delta: float) -> void:
	if opponent == null:
		return
	# Hanya dorong jika ketinggian keduanya berdekatan (bukan saat melompat melewati kepala)
	if absf(global_position.y - opponent.global_position.y) > 1.35:
		return
	var dx: float = global_position.x - opponent.global_position.x
	var abs_dx: float = absf(dx)
	if abs_dx < pushbox_min_distance:
		var push_dir: float = 1.0 if dx >= 0.0 else -1.0
		if abs_dx < 0.001:
			push_dir = -1.0 if player_slot == 1 else 1.0
		var overlap: float = (pushbox_min_distance - abs_dx) * 0.5
		global_position.x += push_dir * minf(overlap, 8.0 * delta)


func _clamp_to_arena() -> void:
	global_position.x = clampf(global_position.x, arena_left_bound, arena_right_bound)


func _on_state_changed(_prev: String, next_state: String) -> void:
	state_updated.emit(next_state)
