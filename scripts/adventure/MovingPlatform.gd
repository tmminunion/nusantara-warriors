class_name MovingPlatform
extends AnimatableBody3D
## Platform bergerak mulus (horizontal / vertikal) khas level Super Mario.

@export var move_offset: Vector3 = Vector3(4.0, 0.0, 0.0)
@export var speed: float = 0.95
@export var platform_size: Vector3 = Vector3(4.2, 0.58, 2.4)

var _start_pos: Vector3
var _time: float = 0.0


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	sync_to_physics = true
	_start_pos = position
	_build_visual()


func _physics_process(delta: float) -> void:
	_time += delta * speed
	var t: float = (sin(_time) + 1.0) * 0.5
	position = _start_pos.lerp(_start_pos + move_offset, t)


func _build_visual() -> void:
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = platform_size
	col.shape = box
	add_child(col)

	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = platform_size
	mi.mesh = bm
	mi.material_override = SkyKingdomTextures.get_moving_bridge()
	add_child(mi)
