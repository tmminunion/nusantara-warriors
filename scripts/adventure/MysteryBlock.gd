class_name MysteryBlock
extends StaticBody3D
## Peti '?' khas The Cup Tip x Super Mario!
## Disundul dari bawah oleh Cup Tip -> memantul, mengeluarkan koin / hati / shield!

signal block_bonked(reward_type: String, world_pos: Vector3)

@export var reward_type: String = "coin" ## "coin", "heart", "shield"

var _used: bool = false
var _mesh: MeshInstance3D
var _q_label: Label3D
var _base_y: float = 0.0


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_base_y = position.y
	_build_visual()


func bonk_from_below(player: CupTipPlayer) -> void:
	if _used:
		return
	_used = true

	# Animasi pantul peti ke atas
	var tw: Tween = create_tween()
	tw.tween_property(self, "position:y", _base_y + 0.36, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "position:y", _base_y, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	# Ubah warna peti menjadi sudah terpakai (perunggu gelap)
	if _mesh and _mesh.material_override is StandardMaterial3D:
		var m := (_mesh.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
		m.albedo_color = Color(0.32, 0.25, 0.20, 1.0)
		m.emission_enabled = false
		_mesh.material_override = m
	if _q_label:
		_q_label.visible = false

	# Terapkan reward langsung + efek visual
	var fx_pos: Vector3 = global_position + Vector3(0.0, 0.95, 0.0)
	if reward_type == "heart" and player:
		player.heal_one()
		CombatVFX.spawn_hit_spark(get_parent(), fx_pos, Color(1.0, 0.28, 0.42), true)
	elif reward_type == "shield" and player:
		player.grant_shield()
		CombatVFX.spawn_hit_spark(get_parent(), fx_pos, Color(0.24, 0.90, 1.0), true)
	else:
		CombatVFX.spawn_hit_spark(get_parent(), fx_pos, Color(1.0, 0.84, 0.20), false)

	block_bonked.emit(reward_type, fx_pos)


func _build_visual() -> void:
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.15, 1.15, 1.4)
	col.shape = box
	add_child(col)

	_mesh = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.12, 1.12, 1.12)
	_mesh.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.98, 0.74, 0.14, 1.0)
	mat.roughness = 0.35
	mat.metallic = 0.55
	mat.emission_enabled = true
	mat.emission = Color(0.95, 0.65, 0.10, 1.0)
	mat.emission_energy_multiplier = 0.35
	_mesh.material_override = mat
	add_child(_mesh)

	_q_label = Label3D.new()
	_q_label.text = "?" if reward_type == "coin" else ("♥" if reward_type == "heart" else "★")
	_q_label.font_size = 128
	_q_label.modulate = Color(1.0, 0.98, 0.92, 1.0)
	_q_label.outline_size = 16
	_q_label.position = Vector3(0.0, 0.0, 0.59)
	add_child(_q_label)
