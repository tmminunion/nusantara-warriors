class_name CupTipPlayer
extends CharacterBody3D
## Karakter utama Petualangan The Cup Tip (2.5D Platformer ala Super Mario):
## - Visual 3D maskot Copper Cap Tip (tembaga berkilau + visor biru neon + sepatu jet).
## - Gerak responsif: variable jump, coyote time, jump buffer, double jump, dash, stomp musuh, sundul blok '?'.

signal hp_changed(hp: int, max_hp: int)
signal shield_changed(active: bool)
signal player_died
signal spark_fired(origin: Vector3, dir_x: float)

@export var max_hp: int = 3
@export var move_speed: float = 7.4
@export var accel: float = 42.0
@export var air_accel: float = 28.0
@export var jump_velocity: float = 12.8
@export var double_jump_velocity: float = 11.4
@export var gravity: float = 31.0
@export var dash_speed: float = 15.5
@export var dash_duration: float = 0.18
@export var stomp_bounce_velocity: float = 10.6

var current_hp: int = 3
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
var _arm_l: Node3D
var _arm_r: Node3D
var _leg_l: Node3D
var _leg_r: Node3D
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
	_invuln_timer = 0.6
	_can_double_jump = true
	if full_heal:
		current_hp = max_hp
		has_shield = false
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
	_squash(Vector3(1.22, 0.78, 1.22))


func take_damage(knock_dir_x: float = -1.0) -> void:
	if _invuln_timer > 0.0 or controls_locked:
		return
	if has_shield:
		has_shield = false
		if _shield_ring:
			_shield_ring.visible = false
		shield_changed.emit(false)
		_invuln_timer = 1.2
		velocity.y = 6.5
		velocity.x = knock_dir_x * 6.0
		return

	current_hp = maxi(0, current_hp - 1)
	hp_changed.emit(current_hp, max_hp)
	_invuln_timer = 1.5
	velocity.y = 7.8
	velocity.x = knock_dir_x * 7.2
	_squash(Vector3(1.28, 0.72, 1.28))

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
		_coyote_timer = 0.12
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
			CombatVFX.spawn_hit_spark(get_parent(), global_position + Vector3(0.0, 0.2, 0.0), Color(1.0, 0.72, 0.25), false)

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

	# Jatuh ke jurang / lava -> kena damage & respawn di checkpoint terakhir
	if global_position.y < -8.0 and not controls_locked:
		take_damage(-facing_dir)
		if current_hp > 0:
			global_position = respawn_position + Vector3(0.0, 1.5, 0.0)
			velocity = Vector3.ZERO

	_animate_cuptip(delta)


func _on_jump_input() -> void:
	if controls_locked:
		return
	_jump_buffer_timer = 0.14


func _on_jump_released() -> void:
	if velocity.y > 4.5:
		velocity.y *= 0.56


func _on_dash_input() -> void:
	if controls_locked or _dash_cooldown > 0.0:
		return
	_dash_timer = dash_duration
	_dash_cooldown = 0.65
	_squash(Vector3(1.26, 0.80, 0.90))
	CombatVFX.spawn_slash(get_parent(), global_position + Vector3(0.0, 0.75, 0.0), int(facing_dir), Color(1.0, 0.72, 0.24), 0.75)


func _on_spark_input() -> void:
	if controls_locked or _spark_cooldown > 0.0:
		return
	_spark_cooldown = 0.36
	var origin: Vector3 = global_position + Vector3(facing_dir * 0.65, 0.82, 0.0)
	spark_fired.emit(origin, facing_dir)
	_squash(Vector3(1.15, 0.90, 1.10))


func _execute_jump(v_y: float) -> void:
	velocity.y = v_y
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
	_squash(Vector3(0.82, 1.24, 0.82))


func _squash(target_scale: Vector3) -> void:
	if _body_pivot == null:
		return
	_body_pivot.scale = target_scale


func _animate_cuptip(delta: float) -> void:
	if _visual_root == null or _body_pivot == null:
		return
	var target_yaw: float = 0.0 if facing_dir >= 0.0 else PI
	_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, target_yaw, 14.0 * delta)
	_body_pivot.scale = _body_pivot.scale.lerp(Vector3.ONE, 12.0 * delta)

	var speed_ratio: float = clampf(absf(velocity.x) / move_speed, 0.0, 1.3)
	if is_on_floor() and speed_ratio > 0.12:
		_anim_phase += delta * (10.5 + speed_ratio * 5.0)
		var sw: float = sin(_anim_phase) * 0.78
		_leg_l.rotation.z = sw
		_leg_r.rotation.z = -sw
		_arm_l.rotation.z = -sw * 0.75
		_arm_r.rotation.z = sw * 0.75
		_body_pivot.position.y = absf(cos(_anim_phase)) * 0.08
	elif not is_on_floor():
		_leg_l.rotation.z = lerpf(_leg_l.rotation.z, 0.52, 10.0 * delta)
		_leg_r.rotation.z = lerpf(_leg_r.rotation.z, -0.42, 10.0 * delta)
		_arm_l.rotation.z = lerpf(_arm_l.rotation.z, 1.15, 10.0 * delta)
		_arm_r.rotation.z = lerpf(_arm_r.rotation.z, 1.15, 10.0 * delta)
	else:
		_anim_phase += delta * 2.8
		_leg_l.rotation.z = lerpf(_leg_l.rotation.z, 0.0, 12.0 * delta)
		_leg_r.rotation.z = lerpf(_leg_r.rotation.z, 0.0, 12.0 * delta)
		_arm_l.rotation.z = lerpf(_arm_l.rotation.z, 0.12 * sin(_anim_phase), 10.0 * delta)
		_arm_r.rotation.z = lerpf(_arm_r.rotation.z, -0.12 * sin(_anim_phase), 10.0 * delta)
		_body_pivot.position.y = sin(_anim_phase) * 0.03


func _build_collision() -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 1.32
	col.shape = cap
	col.position = Vector3(0.0, 0.68, 0.0)
	add_child(col)


func _build_cuptip_model() -> void:
	_visual_root = Node3D.new()
	_visual_root.name = "CupTipVisual"
	add_child(_visual_root)

	_body_pivot = Node3D.new()
	_body_pivot.name = "BodyPivot"
	_visual_root.add_child(_body_pivot)

	var mat_copper := _make_mat(Color(0.86, 0.48, 0.22, 1.0), 0.26, 0.82)
	var mat_gold := _make_mat(Color(1.0, 0.78, 0.28, 1.0), 0.25, 0.85)
	var mat_suit := _make_mat(Color(0.14, 0.50, 0.94, 1.0), 0.55, 0.18)
	var mat_dark := _make_mat(Color(0.12, 0.15, 0.22, 1.0), 0.72, 0.25)
	var mat_visor := _make_mat(Color(0.08, 0.12, 0.20, 1.0), 0.15, 0.40)
	var mat_eye := _make_mat(Color(0.32, 0.96, 1.0, 1.0), 0.1, 0.0, Color(0.24, 0.94, 1.0, 1.0))

	# Badan Cup Tip (siluet bulat-heroik seperti maskot elektroda las tembaga)
	_add_cyl(_body_pivot, 0.28, 0.24, 0.46, Vector3(0.0, 0.62, 0.0), mat_suit)
	# Sabuk & lencana emas di dada
	_add_torus(_body_pivot, 0.24, 0.28, Vector3(0.0, 0.46, 0.0), mat_gold)
	_add_sphere(_body_pivot, 0.08, Vector3(0.24, 0.66, 0.0), mat_gold, Vector3(0.5, 1.0, 1.0))

	# Kepala Elektroda Tembaga Ikonik (Copper Cap Tip Dome!)
	_add_cyl(_body_pivot, 0.25, 0.30, 0.30, Vector3(0.0, 0.98, 0.0), mat_copper)
	_add_sphere(_body_pivot, 0.255, Vector3(0.0, 1.12, 0.0), mat_copper, Vector3(1.0, 0.72, 1.0))
	# Puncak ujung las tembaga berkilau
	_add_cyl(_body_pivot, 0.07, 0.14, 0.12, Vector3(0.0, 1.30, 0.0), mat_gold)

	# Visor & Sepasang Mata Neon Ekspresif menghadap +X
	_add_box(_body_pivot, Vector3(0.14, 0.15, 0.34), Vector3(0.23, 1.00, 0.0), mat_visor)
	for sz in [-1.0, 1.0]:
		_add_sphere(_body_pivot, 0.044, Vector3(0.295, 1.00, sz * 0.088), mat_eye, Vector3(0.55, 1.1, 0.9))

	# Ransel Jet-Spark di punggung
	_add_box(_body_pivot, Vector3(0.16, 0.30, 0.26), Vector3(-0.27, 0.66, 0.0), mat_dark)
	for sz in [-1.0, 1.0]:
		_add_cyl(_body_pivot, 0.045, 0.06, 0.14, Vector3(-0.30, 0.48, sz * 0.08), mat_copper)

	# Lengan Kiri & Kanan
	_arm_l = _make_limb("ArmL", Vector3(0.0, 0.78, -0.32), mat_copper, mat_gold)
	_arm_r = _make_limb("ArmR", Vector3(0.0, 0.78, 0.32), mat_copper, mat_gold)
	_body_pivot.add_child(_arm_l)
	_body_pivot.add_child(_arm_r)

	# Kaki Kiri & Kanan + Sepatu Boot Industrial
	_leg_l = _make_leg("LegL", Vector3(0.0, 0.38, -0.13), mat_dark, mat_copper)
	_leg_r = _make_leg("LegR", Vector3(0.0, 0.38, 0.13), mat_dark, mat_copper)
	_body_pivot.add_child(_leg_l)
	_body_pivot.add_child(_leg_r)

	# Cincin Shield Energi (muncul saat dapat power-up Shield)
	_shield_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.55
	torus.outer_radius = 0.64
	_shield_ring.mesh = torus
	_shield_ring.position = Vector3(0.0, 0.72, 0.0)
	_shield_ring.material_override = _make_mat(Color(0.24, 0.90, 1.0, 0.72), 0.1, 0.0, Color(0.24, 0.90, 1.0, 1.0))
	_shield_ring.visible = false
	_body_pivot.add_child(_shield_ring)


func _make_limb(n: String, pos: Vector3, mat_a: Material, mat_b: Material) -> Node3D:
	var p := Node3D.new()
	p.name = n
	p.position = pos
	_add_sphere(p, 0.085, Vector3.ZERO, mat_b)
	_add_cyl(p, 0.062, 0.052, 0.28, Vector3(0.0, -0.16, 0.0), mat_a)
	_add_sphere(p, 0.074, Vector3(0.0, -0.31, 0.0), mat_b)
	return p


func _make_leg(n: String, pos: Vector3, mat_a: Material, mat_b: Material) -> Node3D:
	var p := Node3D.new()
	p.name = n
	p.position = pos
	_add_cyl(p, 0.075, 0.062, 0.26, Vector3(0.0, -0.14, 0.0), mat_a)
	_add_box(p, Vector3(0.24, 0.12, 0.14), Vector3(0.05, -0.30, 0.0), mat_b)
	return p


func _add_box(parent: Node, sz: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = sz
	mi.mesh = m
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _add_cyl(parent: Node, tr: float, br: float, h: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := CylinderMesh.new()
	m.top_radius = tr
	m.bottom_radius = br
	m.height = h
	m.radial_segments = 12
	mi.mesh = m
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _add_sphere(parent: Node, rad: float, pos: Vector3, mat: Material, sc: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radius = rad
	m.height = rad * 2.0
	m.radial_segments = 12
	m.rings = 6
	mi.mesh = m
	mi.position = pos
	mi.scale = sc
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _add_torus(parent: Node, ir: float, orad: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := TorusMesh.new()
	m.inner_radius = ir
	m.outer_radius = orad
	mi.mesh = m
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _make_mat(col: Color, rough: float, metal: float, emis: Color = Color.BLACK) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = rough
	mat.metallic = metal
	mat.rim_enabled = true
	mat.rim = 0.25
	if emis != Color.BLACK:
		mat.emission_enabled = true
		mat.emission = emis
		mat.emission_energy_multiplier = 1.8
	return mat
