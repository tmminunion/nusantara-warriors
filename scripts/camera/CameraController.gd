class_name CameraController
extends Node3D
## Kamera fighting 2.5D sinematik: melacak titik tengah kedua fighter secara halus
## dan melakukan dynamic zoom sesuai jarak horizontal & ketinggian lompatan.

@export var min_distance_z: float = 6.4
@export var max_distance_z: float = 11.2
@export var zoom_padding: float = 2.6
@export var base_height_y: float = 2.05
@export var look_at_height_offset: float = 1.25
@export var follow_smooth_speed: float = 7.5
@export var zoom_smooth_speed: float = 5.5
@export var shake_decay: float = 4.5

var fighter_a: Node3D
var fighter_b: Node3D
var arena_left_bound: float = -9.0
var arena_right_bound: float = 9.0

var _trauma: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

@onready var camera: Camera3D = $Camera3D


func _ready() -> void:
	_rng.randomize()
	if camera:
		camera.fov = 44.0
		camera.current = true


func set_targets(a: Node3D, b: Node3D) -> void:
	fighter_a = a
	fighter_b = b
	_snap_to_targets()


func set_arena_bounds(left_x: float, right_x: float) -> void:
	arena_left_bound = left_x
	arena_right_bound = right_x


func add_trauma(amount: float) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)


func _physics_process(delta: float) -> void:
	if fighter_a == null or fighter_b == null or camera == null:
		return

	var pos_a: Vector3 = fighter_a.global_position
	var pos_b: Vector3 = fighter_b.global_position

	var mid_x: float = (pos_a.x + pos_b.x) * 0.5
	var max_y: float = maxf(pos_a.y, pos_b.y)
	var dist_x: float = absf(pos_a.x - pos_b.x)

	# Batasi pergeseran kamera agar tidak keluar dari latar arena
	var clamped_x: float = clampf(mid_x, arena_left_bound * 0.68, arena_right_bound * 0.68)
	var target_z: float = clampf(dist_x * 0.85 + zoom_padding + max_y * 0.45, min_distance_z, max_distance_z)
	var target_y: float = base_height_y + max_y * 0.35

	var desired_pos := Vector3(clamped_x, target_y, target_z)
	global_position.x = lerpf(global_position.x, desired_pos.x, 1.0 - exp(-follow_smooth_speed * delta))
	global_position.y = lerpf(global_position.y, desired_pos.y, 1.0 - exp(-follow_smooth_speed * delta))
	global_position.z = lerpf(global_position.z, desired_pos.z, 1.0 - exp(-zoom_smooth_speed * delta))

	# Camera shake saat terkena hit (digunakan penuh di Milestone 2+)
	var shake_offset := Vector3.ZERO
	if _trauma > 0.001:
		var shake: float = _trauma * _trauma * 0.28
		shake_offset = Vector3(
			_rng.randf_range(-shake, shake),
			_rng.randf_range(-shake, shake),
			0.0
		)
		_trauma = maxf(0.0, _trauma - shake_decay * delta)

	camera.position = shake_offset
	var look_target := Vector3(global_position.x, look_at_height_offset + max_y * 0.28, 0.0)
	camera.look_at(look_target, Vector3.UP)


func _snap_to_targets() -> void:
	if fighter_a == null or fighter_b == null:
		return
	var mid_x: float = (fighter_a.global_position.x + fighter_b.global_position.x) * 0.5
	var dist_x: float = absf(fighter_a.global_position.x - fighter_b.global_position.x)
	global_position = Vector3(mid_x, base_height_y, clampf(dist_x * 0.85 + zoom_padding, min_distance_z, max_distance_z))
	if camera:
		camera.look_at(Vector3(mid_x, look_at_height_offset, 0.0), Vector3.UP)
