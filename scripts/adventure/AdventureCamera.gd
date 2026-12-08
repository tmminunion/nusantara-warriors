class_name AdventureCamera
extends Node3D
## Kamera 2.5D side-scrolling ala Super Mario dengan look-ahead halus & camera shake.

@export var distance_z: float = 12.2
@export var height_offset: float = 2.6
@export var look_ahead_x: float = 2.2
@export var follow_speed: float = 6.8

var target: CupTipPlayer
var _trauma: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

@onready var camera: Camera3D = $Camera3D


func _ready() -> void:
	_rng.randomize()
	if camera:
		camera.fov = 46.0
		camera.current = true


func set_target(p: CupTipPlayer) -> void:
	target = p
	if target:
		global_position = Vector3(target.global_position.x + look_ahead_x, maxf(2.2, target.global_position.y + height_offset), distance_z)


func add_trauma(amount: float) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)


func _physics_process(delta: float) -> void:
	if target == null or camera == null:
		return

	var desired_x: float = maxf(-1.5, target.global_position.x + target.facing_dir * look_ahead_x)
	var desired_y: float = clampf(target.global_position.y + height_offset, 2.0, 9.5)

	global_position.x = lerpf(global_position.x, desired_x, 1.0 - exp(-follow_speed * delta))
	global_position.y = lerpf(global_position.y, desired_y, 1.0 - exp(-(follow_speed * 0.75) * delta))
	global_position.z = distance_z

	var shake_off := Vector3.ZERO
	if _trauma > 0.001:
		var s: float = _trauma * _trauma * 0.30
		shake_off = Vector3(_rng.randf_range(-s, s), _rng.randf_range(-s, s), 0.0)
		_trauma = maxf(0.0, _trauma - 4.2 * delta)

	camera.position = shake_off
	camera.look_at(Vector3(global_position.x, global_position.y - 0.65, 0.0), Vector3.UP)
