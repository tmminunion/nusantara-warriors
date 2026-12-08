class_name CupTipPlayer
extends CharacterBody3D
## Karakter utama Petualangan The Cup Tip (2.5D Platformer ala Super Mario):
## - Menggunakan model 3D asli The Cup Tip (res://assets/models/buddy.glb) tanpa modifikasi geometri.
## - Gerak responsif & ramah: 5 HP, coyote time panjang, jump buffer, double jump, dash, stomp, sundul '?'.

signal hp_changed(hp: int, max_hp: int)
signal shield_changed(active: bool)
signal player_died
signal spark_fired(origin: Vector3, dir_x: float)

const BuddyModel: PackedScene = preload("res://assets/models/buddy.glb")

# Warna default tim pemain The Cup Tip (identik TeamColors.PALETTES[0] di crate-buddies)
const TEAM_MAIN_COLOR: Color = Color(0.09, 0.20, 0.50, 1.0)
const TEAM_PLATE_COLOR: Color = Color(0.04, 0.10, 0.28, 1.0)
const TEAM_GLOW_COLOR: Color = Color(0.24, 0.65, 1.0, 1.0)

@export var max_hp: int = 5
@export var move_speed: float = 7.6
@export var accel: float = 44.0
@export var air_accel: float = 32.0
@export var jump_velocity: float = 13.6
@export var double_jump_velocity: float = 12.2
@export var gravity: float = 29.0
@export var dash_speed: float = 15.0
@export var dash_duration: float = 0.18
@export var stomp_bounce_velocity: float = 11.2

var current_hp: int = 5
var has_shield: bool = false
var facing_dir: float = 1.0
var controls_locked: bool = false
var respawn_position: Vector3 = Vector3(0.0, 2.0, 0.0)

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _can_double_jump: bool = true
var _dash_timer: float = 0.0
var _dash_cooldown: float = 0.0
var _spark_cooldown: float = 0.0
var _invuln_timer: float = 0.0
var _anim_phase: float = 0.0

var _mobile_controls: AdventureControls
var _visual_root: Node3D
var _body_pivot: Node3D
var _buddy_inst: Node3D = null
var _arm_l: Node3D = null
var _arm_r: Node3D = null
var _leg_l: Node3D = null
var _leg_r: Node3D = null
var _head_node: Node3D = null
var _shield_ring: MeshInstance3D


func _ready() -> void:
	add_to_group("player")
	collision_layer = 2
	collision_mask = 1
	current_hp = max_hp
	_build_collision()
	_build_cuptip_model()
	hp_changed.emit(current_hp, max_hp)
	shield_changed.emit(has_shield)


func bind_controls(ctrl: AdventureControls) -> void:
	_mobile_controls = ctrl
	if _mobile_controls == null:
		return
	if not _mobile_controls.jump_pressed.is_connected(_on_jump_input):
		_mobile_controls.jump_pressed.connect(_on_jump_input)
	if not _mobile_controls.jump_released.is_connected(_on_jump_released):
		_mobile_controls.jump_released.connect(_on_jump_released)
	if not _mobile_controls.dash_pressed.is_connected(_on_dash_input):
		_mobile_controls.dash_pressed.connect(_on_dash_input)
	if not _mobile_controls.spark_pressed.is_connected(_on_spark_input):
		_mobile_controls.spark_pressed.connect(_on_spark_input)


func reset_at(pos: Vector3, full_heal: bool = true) -> void:
	respawn_position = pos
	global_position = pos
	velocity = Vector3.ZERO
	controls_locked = false
	_dash_timer = 0.0
	_invuln_timer = 0.8
	_can_double_jump = true
	if full_heal:
		current_hp = max_hp
		has_shield = false
		if _shield_ring:
			_shield_ring.visible = false
		hp_changed.emit(current_hp, max_hp)
		shield_changed.emit(has_shield)


func set_checkpoint(pos: Vector3) -> void:
	respawn_position = pos


func heal_one() -> void:
	current_hp = mini(max_hp, current_hp + 1)
	hp_changed.emit(current_hp, max_hp)


func grant_shield() -> void:
	has_shield = true
	if _shield_ring:
		_shield_ring.visible = true
	shield_changed.emit(true)


func bounce_from_stomp() -> void:
	velocity.y = stomp_bounce_velocity
	_can_double_jump = true
	_squash(Vector3(1.18, 0.82, 1.18))


func take_damage(knock_dir_x: float = -1.0) -> void:
	if _invuln_timer > 0.0 or controls_locked:
		return
	if has_shield:
		has_shield = false
		if _shield_ring:
			_shield_ring.visible = false
		shield_changed.emit(false)
		_invuln_timer = 1.4
		velocity.y = 6.5
		velocity.x = knock_dir_x * 5.2
		return

	current_hp = maxi(0, current_hp - 1)
	hp_changed.emit(current_hp, max_hp)
	_invuln_timer = 1.8
	velocity.y = 7.4
	velocity.x = knock_dir_x * 6.0
	_squash(Vector3(1.22, 0.78, 1.22))

	if current_hp <= 0:
		controls_locked = true
		player_died.emit()


func _physics_process(delta: float) -> void:
	if _dash_cooldown > 0.0:
		_dash_cooldown = maxf(0.0, _dash_cooldown - delta)
	if _spark_cooldown > 0.0:
		_spark_cooldown = maxf(0.0, _spark_cooldown - delta)
	if _invuln_timer > 0.0:
		_invuln_timer = maxf(0.0, _invuln_timer - delta)
		if _visual_root:
			_visual_root.visible = (int(_invuln_timer * 18.0) % 2 == 0)
	elif _visual_root:
		_visual_root.visible = true

	if _shield_ring and _shield_ring.visible:
		_shield_ring.rotation.y += delta * 2.8

	# Keyboard shortcuts untuk uji cepat di Editor
	if not controls_locked:
		if Input.is_action_just_pressed("jump"):
			_on_jump_input()
		if Input.is_action_just_released("jump"):
			_on_jump_released()
		if Input.is_action_just_pressed("dash") or Input.is_action_just_pressed("heavy_attack"):
			_on_dash_input()
		if Input.is_action_just_pressed("light_attack") or Input.is_action_just_pressed("special_attack"):
			_on_spark_input()

	var move_x: float = 0.0
	if not controls_locked:
		var kb_x: float = Input.get_axis("move_left", "move_right")
		var touch_x: float = _mobile_controls.get_move_x() if _mobile_controls else 0.0
		move_x = touch_x if absf(touch_x) > 0.12 else kb_x

	if absf(move_x) > 0.12:
		facing_dir = 1.0 if move_x > 0.0 else -1.0

	if is_on_floor():
		_coyote_timer = 0.16
		_can_double_jump = true
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	if _jump_buffer_timer > 0.0:
		_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)
		if _coyote_timer > 0.0:
			_execute_jump(jump_velocity)
		elif _can_double_jump:
			_can_double_jump = false
			_execute_jump(double_jump_velocity)
			CombatVFX.spawn_hit_spark(get_parent(), global_position + Vector3(0.0, 0.2, 0.0), Color(0.55, 0.90, 1.0), false)

	if _dash_timer > 0.0:
		_dash_timer -= delta
		velocity.x = facing_dir * dash_speed
		velocity.y = 0.0
	else:
		velocity.y -= gravity * delta
		var rate: float = accel if is_on_floor() else air_accel
		velocity.x = move_toward(velocity.x, move_x * move_speed, rate * delta)

	velocity.z = 0.0
	move_and_slide()
	global_position.z = 0.0

	# Deteksi sundulan kepala ke MysteryBlock ('?') dari bawah (ala Mario!)
	if is_on_ceiling():
		for i in range(get_slide_collision_count()):
			var col: KinematicCollision3D = get_slide_collision(i)
			if col.get_normal().y < -0.5:
				var collider: Object = col.get_collider()
				if collider and collider.has_method("bonk_from_below"):
					collider.call("bonk_from_below", self)

	# Jatuh ke awan bawah -> respawn aman di checkpoint terakhir
	if global_position.y < -8.0 and not controls_locked:
		take_damage(-facing_dir)
		if current_hp > 0:
			global_position = respawn_position + Vector3(0.0, 1.6, 0.0)
			velocity = Vector3.ZERO

	_animate_cuptip(delta)


func _on_jump_input() -> void:
	if controls_locked:
		return
	_jump_buffer_timer = 0.18


func _on_jump_released() -> void:
	if velocity.y > 5.0:
		velocity.y *= 0.62


func _on_dash_input() -> void:
	if controls_locked or _dash_cooldown > 0.0:
		return
	_dash_timer = dash_duration
	_dash_cooldown = 0.55
	_squash(Vector3(1.20, 0.84, 0.92))
	CombatVFX.spawn_slash(get_parent(), global_position + Vector3(0.0, 0.85, 0.0), int(facing_dir), Color(0.45, 0.88, 1.0), 0.78)


func _on_spark_input() -> void:
	if controls_locked or _spark_cooldown > 0.0:
		return
	_spark_cooldown = 0.30
	var origin: Vector3 = global_position + Vector3(facing_dir * 0.72, 0.92, 0.0)
	spark_fired.emit(origin, facing_dir)
	_squash(Vector3(1.12, 0.92, 1.08))


func _execute_jump(v_y: float) -> void:
	velocity.y = v_y
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
	_squash(Vector3(0.86, 1.18, 0.86))


func _squash(target_scale: Vector3) -> void:
	if _body_pivot == null:
		return
	_body_pivot.scale = target_scale


func _animate_cuptip(delta: float) -> void:
	if _visual_root == null or _body_pivot == null:
		return

	# Model buddy.glb menghadap -Z:
	# -PI * 0.5 memutar -Z ke +X (kanan), +PI * 0.5 memutar -Z ke -X (kiri)
	var target_yaw: float = -PI * 0.5 if facing_dir >= 0.0 else PI * 0.5
	_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, target_yaw, 14.0 * delta)
	_body_pivot.scale = _body_pivot.scale.lerp(Vector3.ONE, 12.0 * delta)

	var speed_ratio: float = clampf(absf(velocity.x) / move_speed, 0.0, 1.35)
	if is_on_floor() and speed_ratio > 0.12:
		_anim_phase += delta * (10.5 + speed_ratio * 4.5)
		var leg_swing: float = sin(_anim_phase) * 0.65
		var arm_swing: float = sin(_anim_phase) * 0.55
		if _leg_l:
			_leg_l.rotation.x = leg_swing
		if _leg_r:
			_leg_r.rotation.x = -leg_swing
		if _arm_l:
			_arm_l.rotation.x = lerpf(_arm_l.rotation.x, -arm_swing, 12.0 * delta)
		if _arm_r:
			_arm_r.rotation.x = lerpf(_arm_r.rotation.x, arm_swing, 12.0 * delta)
		_body_pivot.position.y = absf(sin(_anim_phase)) * 0.12
	elif not is_on_floor():
		if _leg_l:
			_leg_l.rotation.x = lerpf(_leg_l.rotation.x, 0.48, 10.0 * delta)
		if _leg_r:
			_leg_r.rotation.x = lerpf(_leg_r.rotation.x, -0.36, 10.0 * delta)
		if _arm_l:
			_arm_l.rotation.x = lerpf(_arm_l.rotation.x, 1.95, 10.0 * delta)
		if _arm_r:
			_arm_r.rotation.x = lerpf(_arm_r.rotation.x, 1.95, 10.0 * delta)
	else:
		_anim_phase += delta * 2.8
		if _leg_l:
			_leg_l.rotation.x = lerpf(_leg_l.rotation.x, 0.0, 12.0 * delta)
		if _leg_r:
			_leg_r.rotation.x = lerpf(_leg_r.rotation.x, 0.0, 12.0 * delta)
		if _arm_l:
			_arm_l.rotation.x = lerpf(_arm_l.rotation.x, 0.08 * sin(_anim_phase), 10.0 * delta)
		if _arm_r:
			_arm_r.rotation.x = lerpf(_arm_r.rotation.x, -0.08 * sin(_anim_phase), 10.0 * delta)
		_body_pivot.position.y = lerpf(_body_pivot.position.y, sin(_anim_phase) * 0.025, 10.0 * delta)


func _build_collision() -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.42
	cap.height = 1.56
	col.shape = cap
	col.position = Vector3(0.0, 0.78, 0.0)
	add_child(col)


func _build_cuptip_model() -> void:
	_visual_root = Node3D.new()
	_visual_root.name = "CupTipVisual"
	_visual_root.rotation.y = -PI * 0.5
	add_child(_visual_root)

	_body_pivot = Node3D.new()
	_body_pivot.name = "BodyPivot"
	_visual_root.add_child(_body_pivot)

	# Instantiate 100% asli buddy.glb dari The Cup Tip tanpa mengubah bentuk/mesh
	if BuddyModel != null:
		var inst := BuddyModel.instantiate() as Node3D
		if inst != null:
			_apply_cuptip_team_materials(inst, TEAM_MAIN_COLOR, TEAM_PLATE_COLOR, TEAM_GLOW_COLOR)
			_body_pivot.add_child(inst)
			_buddy_inst = inst
			_leg_l = inst.find_child("LegL", true, false) as Node3D
			_leg_r = inst.find_child("LegR", true, false) as Node3D
			_arm_l = inst.find_child("ArmL", true, false) as Node3D
			_arm_r = inst.find_child("ArmR", true, false) as Node3D
			_head_node = inst.find_child("Head", true, false) as Node3D

	# Cincin Shield Energi (muncul hanya saat dapat power-up Shield)
	_shield_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.66
	torus.outer_radius = 0.76
	_shield_ring.mesh = torus
	_shield_ring.position = Vector3(0.0, 0.85, 0.0)
	var sh_mat := StandardMaterial3D.new()
	sh_mat.albedo_color = Color(0.32, 0.92, 1.0, 0.78)
	sh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sh_mat.emission_enabled = true
	sh_mat.emission = Color(0.32, 0.92, 1.0, 1.0)
	sh_mat.emission_energy_multiplier = 1.6
	_shield_ring.material_override = sh_mat
	_shield_ring.visible = false
	_body_pivot.add_child(_shield_ring)


func _apply_cuptip_team_materials(root: Node, team_col: Color, plate_col: Color, glow_col: Color) -> void:
	if root is MeshInstance3D:
		var mi := root as MeshInstance3D
		if mi.mesh != null:
			for s in range(mi.mesh.get_surface_count()):
				var m := mi.mesh.surface_get_material(s)
				if m == null:
					continue
				var mname: String = m.resource_name
				if mname.contains("TeamColor"):
					var dup := (m.duplicate() as StandardMaterial3D) if (m is StandardMaterial3D) else StandardMaterial3D.new()
					dup.albedo_color = team_col
					mi.set_surface_override_material(s, dup)
				elif mname.contains("Plate"):
					var dup2 := (m.duplicate() as StandardMaterial3D) if (m is StandardMaterial3D) else StandardMaterial3D.new()
					dup2.albedo_color = plate_col
					mi.set_surface_override_material(s, dup2)
				elif mname.contains("Glow"):
					var dup3 := (m.duplicate() as StandardMaterial3D) if (m is StandardMaterial3D) else StandardMaterial3D.new()
					dup3.albedo_color = glow_col
					dup3.emission_enabled = true
					dup3.emission = glow_col
					dup3.emission_energy_multiplier = 1.6
					mi.set_surface_override_material(s, dup3)
	for child in root.get_children():
		_apply_cuptip_team_materials(child, team_col, plate_col, glow_col)
