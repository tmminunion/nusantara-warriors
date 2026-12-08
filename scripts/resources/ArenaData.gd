class_name ArenaData
extends Resource
## Metadata dan konfigurasi visual/boundary untuk setiap arena 3D Nusantara.

@export var arena_id: String = "candi_arunika"
@export var display_name: String = "Candi Arunika"
@export var subtitle: String = "Candi Kuno Saat Matahari Terbenam"
@export var scene_path: String = "res://scenes/arena/CandiArunika.tscn"

@export_group("Gameplay Bounds")
@export var left_bound: float = -9.0
@export var right_bound: float = 9.0
@export var floor_y: float = 0.0
@export var p1_spawn_x: float = -2.8
@export var p2_spawn_x: float = 2.8

@export_group("Atmosphere")
@export var sky_top_color: Color = Color(0.14, 0.09, 0.24, 1.0)
@export var sky_horizon_color: Color = Color(0.92, 0.44, 0.22, 1.0)
@export var ambient_color: Color = Color(0.95, 0.68, 0.48, 1.0)
@export var fog_color: Color = Color(0.74, 0.36, 0.24, 1.0)

@export_group("Menu Lobi")
## false = kartu tampil terkunci ("SEGERA HADIR") dan tidak bisa dimainkan.
@export var playable: bool = true
@export var badge: String = "ARENA"
@export var accent: Color = Color(1.0, 0.58, 0.22, 1.0)
@export var card_top_color: Color = Color(0.14, 0.09, 0.24, 1.0)
@export var card_bottom_color: Color = Color(0.92, 0.44, 0.22, 1.0)
## Kunci tema gambar poster: candi, hutan, gunung, segara, kahyangan.
@export var theme_id: String = "candi"
@export_multiline var description: String = ""
