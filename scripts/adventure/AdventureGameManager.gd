class_name AdventureGameManager
extends Node3D
## Koordinator utama Spin-Off "Petualangan The Cup Tip" (2.5D Mario-style Platformer).

var _stage_idx: int = 0
var _coins: int = 0
var _score: int = 0
var _time_left: float = 180.0
var _stage_active: bool = false

@onready var level_builder: AdventureLevelBuilder = $LevelBuilder
@onready var player: CupTipPlayer = $CupTipPlayer
@onready var camera_rig: AdventureCamera = $AdventureCamera
@onready var hud: AdventureHUD = $AdventureHUD
@onready var controls: AdventureControls = $AdventureControls


func _ready() -> void:
	player.bind_controls(controls)
	camera_rig.set_target(player)

	player.hp_changed.connect(_on_hp_changed)
	player.shield_changed.connect(_on_shield_changed)
	player.player_died.connect(_on_player_died)
	player.spark_fired.connect(_on_spark_fired)

	level_builder.coin_collected.connect(_on_coin_collected)
	level_builder.enemy_defeated.connect(_on_enemy_defeated)
	level_builder.mystery_bonked.connect(_on_mystery_bonked)
	level_builder.flag_reached.connect(_on_flag_reached)

	hud.retry_requested.connect(_on_retry_requested)
	hud.next_stage_requested.connect(_on_next_stage_requested)

	_start_stage(0)


func _start_stage(idx: int) -> void:
	_stage_idx = clampi(idx, 0, 2)
	var title: String = level_builder.build_stage(_stage_idx)
	player.reset_at(level_builder.spawn_point, true)
	camera_rig.set_target(player)
	_time_left = 180.0
	_stage_active = true

	hud.hide_overlay()
	hud.update_stage(title)
	hud.update_hearts(player.current_hp, player.max_hp, player.has_shield)
	hud.update_stats(_coins, _score, int(ceil(_time_left)))
	hud.show_callout(title, Color(1.0, 0.88, 0.28), 1.4)


func _process(delta: float) -> void:
	if not _stage_active:
		return
	_time_left = maxf(0.0, _time_left - delta)
	hud.update_stats(_coins, _score, int(ceil(_time_left)))
	if _time_left <= 0.0:
		_on_player_died()


func _on_hp_changed(hp: int, max_hp: int) -> void:
	hud.update_hearts(hp, max_hp, player.has_shield)
	camera_rig.add_trauma(0.32)


func _on_shield_changed(active: bool) -> void:
	hud.update_hearts(player.current_hp, player.max_hp, active)
	if active:
		hud.show_callout("SHIELD AKTIF!", Color(0.28, 0.92, 1.0), 0.9)


func _on_spark_fired(origin: Vector3, dir_x: float) -> void:
	var sp := SparkProjectile.new()
	sp.position = origin
	sp.dir_x = dir_x
	add_child(sp)


func _on_coin_collected(amount: int) -> void:
	_coins += amount
	_score += amount * 50
	hud.update_stats(_coins, _score, int(ceil(_time_left)))


func _on_enemy_defeated(points: int, _pos: Vector3) -> void:
	_score += points
	camera_rig.add_trauma(0.24)
	hud.update_stats(_coins, _score, int(ceil(_time_left)))


func _on_mystery_bonked(reward_type: String, _pos: Vector3) -> void:
	camera_rig.add_trauma(0.18)
	if reward_type == "coin":
		_coins += 5
		_score += 250
		hud.show_callout("+5 KOIN!", Color(1.0, 0.86, 0.22), 0.7)
	elif reward_type == "heart":
		_score += 150
		hud.show_callout("+1 NYAWA ♥", Color(1.0, 0.36, 0.48), 0.85)
	else:
		_score += 200
	hud.update_stats(_coins, _score, int(ceil(_time_left)))


func _on_flag_reached(is_checkpoint: bool, pos: Vector3) -> void:
	if is_checkpoint:
		player.set_checkpoint(pos + Vector3(0.0, 1.5, 0.0))
		hud.show_callout("CHECKPOINT!", Color(0.24, 0.92, 1.0), 1.1)
		return

	_stage_active = false
	player.controls_locked = true
	var bonus: int = int(_time_left) * 10
	_score += bonus + 500
	hud.update_stats(_coins, _score, int(ceil(_time_left)))
	camera_rig.add_trauma(0.35)

	var has_next: bool = _stage_idx < 2
	var title: String = "STAGE CLEAR!" if has_next else "JUARA THE CUP TIP!"
	var sub: String = "Koin: %d  |  Skor: %d  (+%d Bonus Waktu)" % [_coins, _score, bonus]
	hud.show_overlay(title, sub, has_next)


func _on_player_died() -> void:
	_stage_active = false
	player.controls_locked = true
	hud.show_overlay("GAME OVER", "Koin: %d  |  Skor: %d" % [_coins, _score], false)


func _on_retry_requested() -> void:
	_start_stage(_stage_idx)


func _on_next_stage_requested() -> void:
	_start_stage(_stage_idx + 1)
