class_name ComboManager
extends Node
## Melacak jumlah hit combo aktif per fighter (fondasi M1 -> penuh di M3).

signal combo_updated(attacker_slot: int, hit_count: int)
signal combo_reset(attacker_slot: int)

@export var combo_reset_window: float = 1.6

var _counts: Dictionary = {1: 0, 2: 0}
var _timers: Dictionary = {1: 0.0, 2: 0.0}


func _process(delta: float) -> void:
	for slot in [1, 2]:
		if int(_counts[slot]) > 0:
			_timers[slot] = float(_timers[slot]) - delta
			if float(_timers[slot]) <= 0.0:
				_counts[slot] = 0
				combo_reset.emit(slot)


func register_hit(attacker_slot: int) -> int:
	_counts[attacker_slot] = int(_counts.get(attacker_slot, 0)) + 1
	_timers[attacker_slot] = combo_reset_window
	combo_updated.emit(attacker_slot, int(_counts[attacker_slot]))
	return int(_counts[attacker_slot])


func get_combo_count(attacker_slot: int) -> int:
	return int(_counts.get(attacker_slot, 0))
