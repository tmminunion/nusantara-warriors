class_name FighterData
extends Resource
## Data profil utama seorang fighter di NUSANTARA: Warriors of the Two Worlds.

enum ElementType {
	BAYU,   ## Angin (Jati)
	TIRTA,  ## Air (Sekar)
	BUMI,   ## Tanah (Raksa)
	SURYA,  ## Matahari (Niskala)
	NETRAL  ## Dummy / Training
}

@export var fighter_id: String = "jati"
@export var display_name: String = "JATI"
@export var title: String = "The Wind Blade"
@export var element: ElementType = ElementType.BAYU

@export_group("Core Stats")
@export var max_hp: float = 1000.0
@export var max_energy: float = 100.0
@export var move_speed_forward: float = 5.8
@export var move_speed_backward: float = 4.5
@export var jump_velocity: float = 11.2
@export var gravity_scale: float = 1.0
@export var dash_speed: float = 12.5
@export var dash_duration: float = 0.22
@export var dodge_speed: float = 9.5
@export var dodge_duration: float = 0.28
@export var weight: float = 1.0

@export_group("Visual Palette (Modern PSX Remake)")
@export var primary_color: Color = Color(0.16, 0.72, 0.64, 1.0)
@export var secondary_color: Color = Color(0.11, 0.14, 0.22, 1.0)
@export var accent_color: Color = Color(0.95, 0.78, 0.32, 1.0)
@export var skin_color: Color = Color(0.76, 0.56, 0.42, 1.0)
@export var weapon_color: Color = Color(0.72, 0.96, 0.92, 1.0)

@export_group("Combat & Skills")
@export var passive_name: String = "Semilir Bayu"
@export var passive_description: String = "Meningkatkan kecepatan dash dan serangan udara."
@export var attacks: Array[AttackData] = []
@export var skills: Array[SkillData] = []
