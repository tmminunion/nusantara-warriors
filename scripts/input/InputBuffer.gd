class_name InputBuffer
extends RefCounted
## Combo input buffer dengan prioritas input, deteksi tap vs hold, dan jendela waktu.
## Dipakai oleh FighterController agar input dari layar sentuh Android terasa responsif.

const ACTION_PRIORITY: Dictionary = {
	"special_attack": 50,
	"heavy_attack": 40,
	"light_attack": 30,
	"dodge": 25,
	"dash": 20,
	"jump": 15,
	"guard": 10
}

var buffer_window: float = 0.18
var hold_threshold: float = 0.22

# Array of { "action": String, "timestamp": float, "priority": int, "direction": int }
var _queue: Array[Dictionary] = []
var _hold_timers: Dictionary = {}
var _held_actions: Dictionary = {}
var _elapsed_time: float = 0.0


func tick(delta: float) -> void:
	_elapsed_time += delta
	# Update durasi tahan tombol (hold detection)
	for action_name in _held_actions.keys():
		if _held_actions[action_name]:
			_hold_timers[action_name] = float(_hold_timers.get(action_name, 0.0)) + delta
	# Bersihkan input yang sudah kadaluarsa
	_prune_expired()


func push_action(action_name: String, direction_hint: int = 0) -> void:
	var prio: int = int(ACTION_PRIORITY.get(action_name, 5))
	_queue.append({
		"action": action_name,
		"timestamp": _elapsed_time,
		"priority": prio,
		"direction": direction_hint
	})
	_held_actions[action_name] = true
	_hold_timers[action_name] = 0.0


func release_action(action_name: String) -> bool:
	## Mengembalikan true jika dilepas sebelum hold_threshold (Tap), false jika sudah Hold.
	var duration: float = float(_hold_timers.get(action_name, 0.0))
	_held_actions[action_name] = false
	_hold_timers[action_name] = 0.0
	return duration < hold_threshold


func is_action_held(action_name: String) -> bool:
	return bool(_held_actions.get(action_name, false))


func is_action_long_held(action_name: String) -> bool:
	return is_action_held(action_name) and float(_hold_timers.get(action_name, 0.0)) >= hold_threshold


func has_buffered_action(action_name: String) -> bool:
	_prune_expired()
	for entry in _queue:
		if entry["action"] == action_name:
			return true
	return false


func consume_action(action_name: String) -> bool:
	_prune_expired()
	for i in range(_queue.size()):
		if _queue[i]["action"] == action_name:
			_queue.remove_at(i)
			return true
	return false


func consume_highest_priority(allowed_actions: Array[String]) -> Dictionary:
	## Mengambil dan menghapus input dengan prioritas tertinggi yang cocok.
	_prune_expired()
	var best_idx: int = -1
	var best_prio: int = -1
	for i in range(_queue.size()):
		var entry: Dictionary = _queue[i]
		if entry["action"] in allowed_actions and int(entry["priority"]) > best_prio:
			best_prio = int(entry["priority"])
			best_idx = i
	if best_idx != -1:
		var picked: Dictionary = _queue[best_idx]
		_queue.remove_at(best_idx)
		return picked
	return {}


func clear() -> void:
	_queue.clear()


func get_debug_summary() -> String:
	_prune_expired()
	if _queue.is_empty():
		return "-"
	var names: PackedStringArray = PackedStringArray()
	for entry in _queue:
		names.append(str(entry["action"]))
	return ", ".join(names)


func _prune_expired() -> void:
	var keep: Array[Dictionary] = []
	for entry in _queue:
		if (_elapsed_time - float(entry["timestamp"])) <= buffer_window:
			keep.append(entry)
	_queue = keep
