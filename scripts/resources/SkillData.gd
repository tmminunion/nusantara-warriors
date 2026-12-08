class_name SkillData
extends Resource
## Definisi Special Skill dan Ultimate Skill untuk masing-masing fighter.

@export var skill_id: String = "bayu_slash"
@export var display_name: String = "Tebasan Angin Puting"
@export var is_ultimate: bool = false
@export var cooldown_seconds: float = 4.0
@export var energy_cost: float = 25.0
@export var attack_data: AttackData
@export var vfx_color: Color = Color(0.28, 0.92, 0.80, 1.0)
