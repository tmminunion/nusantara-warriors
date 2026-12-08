class_name FighterStateMachine
extends Node
## Finite State Machine modular untuk Fighter.

signal state_changed(previous_state: String, new_state: String)

@export var initial_state_name: String = "Idle"

var current_state: FighterState
var current_state_name: String = ""
var states: Dictionary = {}
var fighter: FighterController


func initialize(owner_fighter: FighterController) -> void:
	fighter = owner_fighter
	states.clear()
	for child in get_children():
		if child is FighterState:
			var st: FighterState = child as FighterState
			st.fighter = fighter
			st.state_machine = self
			states[st.name] = st

	if states.has(initial_state_name):
		transition_to(initial_state_name)


func transition_to(target_state_name: String, data: Dictionary = {}) -> void:
	if not states.has(target_state_name):
		push_warning("FighterStateMachine: State '%s' tidak ditemukan." % target_state_name)
		return
	if current_state_name == target_state_name and data.is_empty():
		return

	var prev_name: String = current_state_name
	if current_state:
		current_state.exit()

	current_state = states[target_state_name]
	current_state_name = target_state_name
	current_state.enter(prev_name, data)
	state_changed.emit(prev_name, current_state_name)


func physics_update(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)


func update(delta: float) -> void:
	if current_state:
		current_state.update(delta)
