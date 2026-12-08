class_name FighterMoveset
extends RefCounted
## Membangun daftar AttackData (frame data 60 FPS, damage, hitbox, knockback) untuk fighter.


static func build_moveset(data: FighterData) -> Dictionary:
	var is_jati: bool = (data != null and data.fighter_id == "jati")
	var moves: Dictionary = {}

	if is_jati:
		moves["light_1"] = _make_attack("light_1", "Tebasan Bayu I", AttackData.AttackCategory.LIGHT, "light_1", 5, 4, 9, 55.0, 6.0, 10.0, 0.0, Vector2(3.2, 0.4), 0.24, 0.12, false, Vector3(1.05, 1.05, 0.0), Vector3(1.15, 0.80, 1.0))
		moves["light_2"] = _make_attack("light_2", "Tebasan Bayu II", AttackData.AttackCategory.LIGHT, "light_2", 6, 4, 11, 65.0, 8.0, 12.0, 0.0, Vector2(3.8, 0.6), 0.26, 0.14, false, Vector3(1.15, 1.08, 0.0), Vector3(1.25, 0.85, 1.0))
		moves["heavy"] = _make_attack("heavy", "Belah Angin", AttackData.AttackCategory.HEAVY, "heavy", 10, 6, 16, 115.0, 16.0, 16.0, 0.0, Vector2(6.8, 3.2), 0.36, 0.20, true, Vector3(1.25, 1.10, 0.0), Vector3(1.45, 1.05, 1.1))
		moves["special"] = _make_attack("special", "Puting Beliung Bayu", AttackData.AttackCategory.SPECIAL, "special", 9, 8, 18, 160.0, 24.0, 0.0, 25.0, Vector2(8.5, 4.6), 0.44, 0.24, true, Vector3(1.55, 1.15, 0.0), Vector3(2.10, 1.35, 1.2))
		moves["air_attack"] = _make_attack("air_attack", "Sabetan Udara", AttackData.AttackCategory.AIR, "air_attack", 6, 6, 12, 85.0, 10.0, 12.0, 0.0, Vector2(4.6, 1.2), 0.28, 0.16, false, Vector3(1.05, 0.85, 0.0), Vector3(1.30, 1.10, 1.0))
		moves["dash_attack"] = _make_attack("dash_attack", "Tusukan Semilir", AttackData.AttackCategory.DASH, "light_2", 6, 5, 12, 80.0, 10.0, 14.0, 0.0, Vector2(5.4, 1.4), 0.30, 0.16, false, Vector3(1.25, 1.05, 0.0), Vector3(1.40, 0.85, 1.0))
	else:
		# Arca Latih / Sentinel AI moveset (sedikit lebih berat, jangkauan solid)
		moves["light_1"] = _make_attack("light_1", "Pukulan Arca", AttackData.AttackCategory.LIGHT, "light_1", 7, 4, 11, 50.0, 6.0, 10.0, 0.0, Vector2(3.4, 0.4), 0.24, 0.12, false, Vector3(1.05, 1.05, 0.0), Vector3(1.15, 0.85, 1.0))
		moves["light_2"] = _make_attack("light_2", "Hantaman Batu", AttackData.AttackCategory.LIGHT, "light_2", 8, 5, 12, 65.0, 8.0, 12.0, 0.0, Vector2(4.2, 0.8), 0.28, 0.15, false, Vector3(1.15, 1.08, 0.0), Vector3(1.25, 0.90, 1.0))
		moves["heavy"] = _make_attack("heavy", "Gada Candi", AttackData.AttackCategory.HEAVY, "heavy", 12, 6, 18, 110.0, 15.0, 15.0, 0.0, Vector2(7.0, 3.0), 0.36, 0.20, true, Vector3(1.28, 1.10, 0.0), Vector3(1.48, 1.05, 1.1))
		moves["special"] = _make_attack("special", "Gelombang Arunika", AttackData.AttackCategory.SPECIAL, "special", 11, 8, 20, 145.0, 22.0, 0.0, 25.0, Vector2(8.2, 4.2), 0.42, 0.24, true, Vector3(1.50, 1.15, 0.0), Vector3(2.05, 1.30, 1.2))
		moves["air_attack"] = _make_attack("air_attack", "Hantaman Jatuh", AttackData.AttackCategory.AIR, "air_attack", 7, 6, 13, 80.0, 10.0, 12.0, 0.0, Vector2(4.8, 1.0), 0.28, 0.16, false, Vector3(1.05, 0.85, 0.0), Vector3(1.30, 1.05, 1.0))
		moves["dash_attack"] = _make_attack("dash_attack", "Seruduk Batu", AttackData.AttackCategory.DASH, "light_2", 8, 5, 14, 75.0, 10.0, 12.0, 0.0, Vector2(5.5, 1.2), 0.30, 0.16, false, Vector3(1.25, 1.05, 0.0), Vector3(1.40, 0.85, 1.0))

	return moves


static func _make_attack(
	id: String,
	title: String,
	cat: AttackData.AttackCategory,
	anim_name: String,
	startup: int,
	active: int,
	recovery: int,
	dmg: float,
	chip: float,
	e_gain: float,
	e_cost: float,
	kb: Vector2,
	hstun: float,
	bstun: float,
	knockdown: bool,
	hb_offset: Vector3,
	hb_size: Vector3
) -> AttackData:
	var a := AttackData.new()
	a.attack_id = id
	a.display_name = title
	a.category = cat
	a.animation_name = anim_name
	a.startup_frames = startup
	a.active_frames = active
	a.recovery_frames = recovery
	a.damage = dmg
	a.chip_damage = chip
	a.energy_gain = e_gain
	a.energy_cost = e_cost
	a.knockback = kb
	a.hitstun_duration = hstun
	a.blockstun_duration = bstun
	a.causes_knockdown = knockdown
	a.hitbox_offset = hb_offset
	a.hitbox_size = hb_size
	return a
