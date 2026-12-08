class_name RoundManager
extends Node
## Mengatur ronde, timer pertarungan, dan skor kemenangan ronde (fondasi M1 -> penuh di M4).

signal round_started(round_number: int)
signal timer_updated(seconds_left: int)
signal round_ended(winner_slot: int)

@export var max_rounds_to_win: int = 2
@export var round_duration_seconds: float = 99.0

var current_round: int = 1
var p1_wins: int = 0
var p2_wins: int = 0
var time_remaining: float = 99.0
var is_round_active: bool = false
var _last_reported_second: int = -1


func start_prototype_round() -> void:
	current_round = 1
	time_remaining = round_duration_seconds
	is_round_active = true
	_last_reported_second = int(ceil(time_remaining))
	round_started.emit(current_round)
	timer_updated.emit(_last_reported_second)


func _process(delta: float) -> void:
	if not is_round_active:
		return
	time_remaining = maxf(0.0, time_remaining - delta)
	var whole_sec: int = int(ceil(time_remaining))
	if whole_sec != _last_reported_second:
		_last_reported_second = whole_sec
		timer_updated.emit(whole_sec)
	if time_remaining <= 0.0:
		is_round_active = false
		round_ended.emit(0)
