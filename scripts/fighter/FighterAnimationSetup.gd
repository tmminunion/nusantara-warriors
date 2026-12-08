class_name FighterAnimationSetup
extends RefCounted
## Membangun AnimationLibrary prosedural pada AnimationPlayer dan menghubungkannya
## ke AnimationTree (AnimationNodeStateMachine) dengan transisi crossfade halus.

const P_HIPS := "CharacterModel/RigRoot/Hips:position"
const R_TORSO := "CharacterModel/RigRoot/Hips/Torso:rotation"
const R_SCARF := "CharacterModel/RigRoot/Hips/Torso/ScarfTail:rotation"
const R_ARM_L := "CharacterModel/RigRoot/Hips/Torso/ArmL:rotation"
const R_ARM_R := "CharacterModel/RigRoot/Hips/Torso/ArmR:rotation"
const R_LEG_L := "CharacterModel/RigRoot/Hips/LegL:rotation"
const R_LEG_R := "CharacterModel/RigRoot/Hips/LegR:rotation"

const STATE_LIST: Array[String] = [
	"idle",
	"walk_forward",
	"walk_back",
	"jump",
	"fall",
	"crouch",
	"dash",
	"dodge",
	"hit",
	"block",
	"victory",
	"light_1",
	"light_2",
	"heavy",
	"special",
	"air_attack",
	"knockdown",
	"defeat"
]


static func setup_animations(_model_root: Node3D, anim_player: AnimationPlayer, anim_tree: AnimationTree) -> void:
	if anim_player == null:
		return

	var lib := AnimationLibrary.new()
	lib.add_animation("idle", _build_idle())
	lib.add_animation("walk_forward", _build_walk(1.0))
	lib.add_animation("walk_back", _build_walk(-1.0))
	lib.add_animation("jump", _build_jump())
	lib.add_animation("fall", _build_fall())
	lib.add_animation("crouch", _build_crouch())
	lib.add_animation("dash", _build_dash())
	lib.add_animation("dodge", _build_dodge())
	lib.add_animation("hit", _build_hit())
	lib.add_animation("block", _build_block())
	lib.add_animation("victory", _build_victory())
	lib.add_animation("light_1", _build_light_1())
	lib.add_animation("light_2", _build_light_2())
	lib.add_animation("heavy", _build_heavy())
	lib.add_animation("special", _build_special())
	lib.add_animation("air_attack", _build_air_attack())
	lib.add_animation("knockdown", _build_knockdown())
	lib.add_animation("defeat", _build_defeat())

	if anim_player.has_animation_library(""):
		anim_player.remove_animation_library("")
	anim_player.add_animation_library("", lib)

	if anim_tree == null:
		return

	var sm := AnimationNodeStateMachine.new()
	for i in range(STATE_LIST.size()):
		var state_name: String = STATE_LIST[i]
		var node := AnimationNodeAnimation.new()
		node.animation = state_name
		var col: int = i % 4
		var row: int = i / 4
		sm.add_node(state_name, node, Vector2(180 + col * 190, 80 + row * 120))

	var start_tr := AnimationNodeStateMachineTransition.new()
	start_tr.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_AUTO
	sm.add_transition("Start", "idle", start_tr)

	# Transisi antar-state agar playback.travel() selalu mulus tanpa pop
	for from_state in STATE_LIST:
		for to_state in STATE_LIST:
			if from_state == to_state:
				continue
			var tr := AnimationNodeStateMachineTransition.new()
			tr.xfade_time = 0.08
			sm.add_transition(from_state, to_state, tr)

	anim_tree.tree_root = sm
	anim_tree.anim_player = anim_tree.get_path_to(anim_player)
	anim_tree.active = true


static func _add_vec3_track(anim: Animation, path: String, keys: Array) -> void:
	var idx: int = anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(idx, NodePath(path))
	anim.track_set_interpolation_type(idx, Animation.INTERPOLATION_LINEAR)
	for pair in keys:
		anim.track_insert_key(idx, float(pair[0]), pair[1])


static func _build_idle() -> Animation:
	var a := Animation.new()
	a.length = 1.0
	a.loop_mode = Animation.LOOP_LINEAR
	_add_vec3_track(a, P_HIPS, [[0.0, Vector3(0, 0.90, 0)], [0.5, Vector3(0, 0.94, 0)], [1.0, Vector3(0, 0.90, 0)]])
	_add_vec3_track(a, R_TORSO, [[0.0, Vector3(0, 0, -0.06)], [0.5, Vector3(0, 0, -0.02)], [1.0, Vector3(0, 0, -0.06)]])
	_add_vec3_track(a, R_SCARF, [[0.0, Vector3(0, 0, 0.12)], [0.5, Vector3(0, 0, -0.10)], [1.0, Vector3(0, 0, 0.12)]])
	_add_vec3_track(a, R_ARM_L, [[0.0, Vector3(0, 0, 0.35)], [0.5, Vector3(0, 0, 0.45)], [1.0, Vector3(0, 0, 0.35)]])
	_add_vec3_track(a, R_ARM_R, [[0.0, Vector3(0, 0, 0.20)], [0.5, Vector3(0, 0, 0.30)], [1.0, Vector3(0, 0, 0.20)]])
	_add_vec3_track(a, R_LEG_L, [[0.0, Vector3(0, 0, -0.18)], [1.0, Vector3(0, 0, -0.18)]])
	_add_vec3_track(a, R_LEG_R, [[0.0, Vector3(0, 0, 0.18)], [1.0, Vector3(0, 0, 0.18)]])
	return a


static func _build_walk(dir_sign: float) -> Animation:
	var a := Animation.new()
	a.length = 0.56
	a.loop_mode = Animation.LOOP_LINEAR
	var swing: float = 0.52 * dir_sign
	_add_vec3_track(a, P_HIPS, [[0.0, Vector3(0, 0.91, 0)], [0.14, Vector3(0, 0.96, 0)], [0.28, Vector3(0, 0.91, 0)], [0.42, Vector3(0, 0.96, 0)], [0.56, Vector3(0, 0.91, 0)]])
	_add_vec3_track(a, R_TORSO, [[0.0, Vector3(0, 0, -0.14 * dir_sign)], [0.56, Vector3(0, 0, -0.14 * dir_sign)]])
	_add_vec3_track(a, R_SCARF, [[0.0, Vector3(0, 0, 0.28)], [0.28, Vector3(0, 0, 0.05)], [0.56, Vector3(0, 0, 0.28)]])
	_add_vec3_track(a, R_LEG_L, [[0.0, Vector3(0, 0, swing)], [0.28, Vector3(0, 0, -swing)], [0.56, Vector3(0, 0, swing)]])
	_add_vec3_track(a, R_LEG_R, [[0.0, Vector3(0, 0, -swing)], [0.28, Vector3(0, 0, swing)], [0.56, Vector3(0, 0, -swing)]])
	_add_vec3_track(a, R_ARM_L, [[0.0, Vector3(0, 0, 0.35 - swing * 0.45)], [0.28, Vector3(0, 0, 0.35 + swing * 0.45)], [0.56, Vector3(0, 0, 0.35 - swing * 0.45)]])
	_add_vec3_track(a, R_ARM_R, [[0.0, Vector3(0, 0, 0.25 + swing * 0.35)], [0.28, Vector3(0, 0, 0.25 - swing * 0.35)], [0.56, Vector3(0, 0, 0.25 + swing * 0.35)]])
	return a


static func _build_jump() -> Animation:
	var a := Animation.new()
	a.length = 0.3
	_add_vec3_track(a, P_HIPS, [[0.0, Vector3(0, 0.85, 0)], [0.15, Vector3(0, 1.02, 0)], [0.3, Vector3(0, 0.98, 0)]])
	_add_vec3_track(a, R_TORSO, [[0.0, Vector3(0, 0, -0.18)], [0.3, Vector3(0, 0, -0.10)]])
	_add_vec3_track(a, R_ARM_L, [[0.0, Vector3(0, 0, 0.95)], [0.3, Vector3(0, 0, 0.85)]])
	_add_vec3_track(a, R_ARM_R, [[0.0, Vector3(0, 0, 0.70)], [0.3, Vector3(0, 0, 0.65)]])
	_add_vec3_track(a, R_LEG_L, [[0.0, Vector3(0, 0, 0.45)], [0.3, Vector3(0, 0, 0.35)]])
	_add_vec3_track(a, R_LEG_R, [[0.0, Vector3(0, 0, -0.35)], [0.3, Vector3(0, 0, -0.25)]])
	return a


static func _build_fall() -> Animation:
	var a := Animation.new()
	a.length = 0.25
	_add_vec3_track(a, P_HIPS, [[0.0, Vector3(0, 0.96, 0)], [0.25, Vector3(0, 0.92, 0)]])
	_add_vec3_track(a, R_TORSO, [[0.0, Vector3(0, 0, 0.08)], [0.25, Vector3(0, 0, 0.12)]])
	_add_vec3_track(a, R_ARM_L, [[0.0, Vector3(0, 0, 1.15)], [0.25, Vector3(0, 0, 1.25)]])
	_add_vec3_track(a, R_ARM_R, [[0.0, Vector3(0, 0, 0.85)], [0.25, Vector3(0, 0, 0.95)]])
	_add_vec3_track(a, R_LEG_L, [[0.0, Vector3(0, 0, 0.25)], [0.25, Vector3(0, 0, 0.15)]])
	_add_vec3_track(a, R_LEG_R, [[0.0, Vector3(0, 0, -0.25)], [0.25, Vector3(0, 0, -0.15)]])
	return a


static func _build_crouch() -> Animation:
	var a := Animation.new()
	a.length = 0.25
	_add_vec3_track(a, P_HIPS, [[0.0, Vector3(0, 0.60, 0)], [0.25, Vector3(0, 0.58, 0)]])
	_add_vec3_track(a, R_TORSO, [[0.0, Vector3(0, 0, -0.35)], [0.25, Vector3(0, 0, -0.38)]])
	_add_vec3_track(a, R_ARM_L, [[0.0, Vector3(0, 0, 0.65)], [0.25, Vector3(0, 0, 0.65)]])
	_add_vec3_track(a, R_ARM_R, [[0.0, Vector3(0, 0, 0.35)], [0.25, Vector3(0, 0, 0.35)]])
	_add_vec3_track(a, R_LEG_L, [[0.0, Vector3(0, 0, 0.68)], [0.25, Vector3(0, 0, 0.68)]])
	_add_vec3_track(a, R_LEG_R, [[0.0, Vector3(0, 0, -0.58)], [0.25, Vector3(0, 0, -0.58)]])
	return a


static func _build_dash() -> Animation:
	var a := Animation.new()
	a.length = 0.22
	_add_vec3_track(a, P_HIPS, [[0.0, Vector3(0, 0.82, 0)], [0.22, Vector3(0, 0.86, 0)]])
	_add_vec3_track(a, R_TORSO, [[0.0, Vector3(0, 0, -0.45)], [0.22, Vector3(0, 0, -0.38)]])
	_add_vec3_track(a, R_SCARF, [[0.0, Vector3(0, 0, 0.55)], [0.22, Vector3(0, 0, 0.45)]])
	_add_vec3_track(a, R_ARM_L, [[0.0, Vector3(0, 0, -0.55)], [0.22, Vector3(0, 0, -0.45)]])
	_add_vec3_track(a, R_ARM_R, [[0.0, Vector3(0, 0, -0.40)], [0.22, Vector3(0, 0, -0.30)]])
	_add_vec3_track(a, R_LEG_L, [[0.0, Vector3(0, 0, -0.65)], [0.22, Vector3(0, 0, -0.55)]])
	_add_vec3_track(a, R_LEG_R, [[0.0, Vector3(0, 0, 0.55)], [0.22, Vector3(0, 0, 0.45)]])
	return a


static func _build_dodge() -> Animation:
	var a := Animation.new()
	a.length = 0.26
	_add_vec3_track(a, P_HIPS, [[0.0, Vector3(0, 0.72, 0)], [0.13, Vector3(0, 0.64, 0)], [0.26, Vector3(0, 0.86, 0)]])
	_add_vec3_track(a, R_TORSO, [[0.0, Vector3(0, 0, 0.35)], [0.13, Vector3(0, 0, 0.50)], [0.26, Vector3(0, 0, 0.10)]])
	_add_vec3_track(a, R_ARM_L, [[0.0, Vector3(0, 0, 0.85)], [0.26, Vector3(0, 0, 0.40)]])
	_add_vec3_track(a, R_ARM_R, [[0.0, Vector3(0, 0, 0.75)], [0.26, Vector3(0, 0, 0.25)]])
	_add_vec3_track(a, R_LEG_L, [[0.0, Vector3(0, 0, 0.45)], [0.26, Vector3(0, 0, -0.15)]])
	_add_vec3_track(a, R_LEG_R, [[0.0, Vector3(0, 0, -0.45)], [0.26, Vector3(0, 0, 0.15)]])
	return a


static func _build_hit() -> Animation:
	var a := Animation.new()
	a.length = 0.24
	_add_vec3_track(a, P_HIPS, [[0.0, Vector3(0, 0.90, 0)], [0.12, Vector3(-0.08, 0.86, 0)], [0.24, Vector3(0, 0.90, 0)]])
	_add_vec3_track(a, R_TORSO, [[0.0, Vector3(0, 0, 0.42)], [0.24, Vector3(0, 0, 0.15)]])
	return a


static func _build_block() -> Animation:
	var a := Animation.new()
	a.length = 0.20
	_add_vec3_track(a, P_HIPS, [[0.0, Vector3(0, 0.82, 0)], [0.20, Vector3(0, 0.82, 0)]])
	_add_vec3_track(a, R_TORSO, [[0.0, Vector3(0, 0, 0.12)], [0.20, Vector3(0, 0, 0.12)]])
	_add_vec3_track(a, R_ARM_L, [[0.0, Vector3(0, 0, 1.25)], [0.20, Vector3(0, 0, 1.25)]])
	_add_vec3_track(a, R_ARM_R, [[0.0, Vector3(0, 0, 1.15)], [0.20, Vector3(0, 0, 1.15)]])
	return a


static func _build_victory() -> Animation:
	var a := Animation.new()
	a.length = 0.8
	_add_vec3_track(a, P_HIPS, [[0.0, Vector3(0, 0.92, 0)], [0.4, Vector3(0, 0.98, 0)], [0.8, Vector3(0, 0.94, 0)]])
	_add_vec3_track(a, R_ARM_R, [[0.0, Vector3(0, 0, 0.30)], [0.4, Vector3(0, 0, 2.25)], [0.8, Vector3(0, 0, 2.15)]])
	_add_vec3_track(a, R_ARM_L, [[0.0, Vector3(0, 0, 0.35)], [0.4, Vector3(0, 0, -0.35)], [0.8, Vector3(0, 0, -0.30)]])
	return a


static func _build_light_1() -> Animation:
	var a := Animation.new()
	a.length = 0.30
	_add_vec3_track(a, P_HIPS, [[0.0, Vector3(0, 0.90, 0)], [0.10, Vector3(0.10, 0.88, 0)], [0.30, Vector3(0, 0.90, 0)]])
	_add_vec3_track(a, R_TORSO, [[0.0, Vector3(0, 0.25, -0.08)], [0.10, Vector3(0, -0.45, -0.22)], [0.30, Vector3(0, 0, -0.06)]])
	_add_vec3_track(a, R_ARM_R, [[0.0, Vector3(0, 0, -0.45)], [0.10, Vector3(0, 0, 1.55)], [0.30, Vector3(0, 0, 0.25)]])
	_add_vec3_track(a, R_ARM_L, [[0.0, Vector3(0, 0, 0.45)], [0.10, Vector3(0, 0, -0.35)], [0.30, Vector3(0, 0, 0.35)]])
	return a


static func _build_light_2() -> Animation:
	var a := Animation.new()
	a.length = 0.35
	_add_vec3_track(a, P_HIPS, [[0.0, Vector3(0, 0.88, 0)], [0.12, Vector3(0.14, 0.92, 0)], [0.35, Vector3(0, 0.90, 0)]])
	_add_vec3_track(a, R_TORSO, [[0.0, Vector3(0, -0.45, -0.15)], [0.12, Vector3(0, 0.55, -0.24)], [0.35, Vector3(0, 0, -0.06)]])
	_add_vec3_track(a, R_ARM_R, [[0.0, Vector3(0, 0, 1.85)], [0.12, Vector3(0, 0, 0.35)], [0.35, Vector3(0, 0, 0.25)]])
	_add_vec3_track(a, R_ARM_L, [[0.0, Vector3(0, 0, -0.25)], [0.12, Vector3(0, 0, 1.35)], [0.35, Vector3(0, 0, 0.35)]])
	return a


static func _build_heavy() -> Animation:
	var a := Animation.new()
	a.length = 0.53
	_add_vec3_track(a, P_HIPS, [[0.0, Vector3(-0.08, 0.84, 0)], [0.18, Vector3(0.18, 0.82, 0)], [0.53, Vector3(0, 0.90, 0)]])
	_add_vec3_track(a, R_TORSO, [[0.0, Vector3(0, 0.55, 0.16)], [0.18, Vector3(0, -0.65, -0.38)], [0.53, Vector3(0, 0, -0.06)]])
	_add_vec3_track(a, R_ARM_R, [[0.0, Vector3(0, 0, 2.45)], [0.18, Vector3(0, 0, 0.15)], [0.53, Vector3(0, 0, 0.25)]])
	_add_vec3_track(a, R_ARM_L, [[0.0, Vector3(0, 0, 1.15)], [0.18, Vector3(0, 0, -0.65)], [0.53, Vector3(0, 0, 0.35)]])
	_add_vec3_track(a, R_LEG_R, [[0.0, Vector3(0, 0, 0.25)], [0.18, Vector3(0, 0, 0.65)], [0.53, Vector3(0, 0, 0.18)]])
	return a


static func _build_special() -> Animation:
	var a := Animation.new()
	a.length = 0.58
	_add_vec3_track(a, P_HIPS, [[0.0, Vector3(0, 0.78, 0)], [0.18, Vector3(0.22, 1.04, 0)], [0.36, Vector3(0.10, 0.92, 0)], [0.58, Vector3(0, 0.90, 0)]])
	_add_vec3_track(a, R_TORSO, [[0.0, Vector3(0, 0.0, -0.25)], [0.22, Vector3(0, TAU, -0.30)], [0.58, Vector3(0, TAU, -0.06)]])
	_add_vec3_track(a, R_ARM_R, [[0.0, Vector3(0, 0, 1.50)], [0.22, Vector3(0, 0, 1.65)], [0.58, Vector3(0, 0, 0.25)]])
	_add_vec3_track(a, R_ARM_L, [[0.0, Vector3(0, 0, 1.50)], [0.22, Vector3(0, 0, -1.20)], [0.58, Vector3(0, 0, 0.35)]])
	return a


static func _build_air_attack() -> Animation:
	var a := Animation.new()
	a.length = 0.40
	_add_vec3_track(a, R_TORSO, [[0.0, Vector3(0, 0.25, -0.20)], [0.14, Vector3(0, -0.45, -0.45)], [0.40, Vector3(0, 0, 0.0)]])
	_add_vec3_track(a, R_ARM_R, [[0.0, Vector3(0, 0, 2.20)], [0.14, Vector3(0, 0, 0.15)], [0.40, Vector3(0, 0, 0.70)]])
	_add_vec3_track(a, R_LEG_L, [[0.0, Vector3(0, 0, 0.55)], [0.14, Vector3(0, 0, 0.85)], [0.40, Vector3(0, 0, 0.25)]])
	return a


static func _build_knockdown() -> Animation:
	var a := Animation.new()
	a.length = 0.65
	_add_vec3_track(a, P_HIPS, [[0.0, Vector3(0, 0.88, 0)], [0.25, Vector3(-0.10, 0.32, 0)], [0.50, Vector3(-0.10, 0.32, 0)], [0.65, Vector3(0, 0.82, 0)]])
	_add_vec3_track(a, R_TORSO, [[0.0, Vector3(0, 0, 0.55)], [0.25, Vector3(0, 0, 1.38)], [0.50, Vector3(0, 0, 1.38)], [0.65, Vector3(0, 0, 0.15)]])
	_add_vec3_track(a, R_ARM_R, [[0.0, Vector3(0, 0, 1.25)], [0.25, Vector3(0, 0, 2.10)], [0.65, Vector3(0, 0, 0.30)]])
	return a


static func _build_defeat() -> Animation:
	var a := Animation.new()
	a.length = 0.60
	_add_vec3_track(a, P_HIPS, [[0.0, Vector3(0, 0.88, 0)], [0.35, Vector3(-0.12, 0.28, 0)], [0.60, Vector3(-0.12, 0.28, 0)]])
	_add_vec3_track(a, R_TORSO, [[0.0, Vector3(0, 0, 0.60)], [0.35, Vector3(0, 0, 1.50)], [0.60, Vector3(0, 0, 1.50)]])
	_add_vec3_track(a, R_ARM_R, [[0.0, Vector3(0, 0, 1.40)], [0.35, Vector3(0, 0, 2.40)], [0.60, Vector3(0, 0, 2.40)]])
	return a
