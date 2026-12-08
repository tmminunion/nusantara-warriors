class_name AttackData
extends Resource
## Definisi frame data dan properti hitbox untuk setiap serangan.
## Semua nilai frame berbasis 60 FPS (physics_ticks_per_second = 60).

enum AttackCategory {
	LIGHT,
	HEAVY,
	SPECIAL,
	ULTIMATE,
	AIR,
	DASH,
	COUNTER
}

@export var attack_id: String = "light_1"
@export var display_name: String = "Tebasan Bayu I"
@export var category: AttackCategory = AttackCategory.LIGHT
@export var animation_name: String = "idle"

@export_group("Frame Data (60 FPS)")
@export var startup_frames: int = 6
@export var active_frames: int = 4
@export var recovery_frames: int = 10

@export_group("Combat Properties")
@export var damage: float = 45.0
@export var chip_damage: float = 5.0
@export var energy_gain: float = 8.0
@export var energy_cost: float = 0.0
@export var knockback: Vector2 = Vector2(3.0, 0.5)
@export var hitstun_duration: float = 0.24
@export var blockstun_duration: float = 0.14
@export var causes_knockdown: bool = false

@export_group("Hitbox Geometry (Relative to Fighter Facing)")
@export var hitbox_offset: Vector3 = Vector3(0.95, 1.1, 0.0)
@export var hitbox_size: Vector3 = Vector3(1.0, 0.7, 0.9)


func get_total_frames() -> int:
	return startup_frames + active_frames + recovery_frames


func get_total_duration() -> float:
	return float(get_total_frames()) / 60.0
