class_name FighterState
extends Node
## Base class untuk semua state di dalam FighterStateMachine.

var fighter: FighterController
var state_machine: FighterStateMachine


func enter(_prev_state_name: String, _data: Dictionary = {}) -> void:
	pass


func exit() -> void:
	pass


func physics_update(_delta: float) -> void:
	pass


func update(_delta: float) -> void:
	pass
