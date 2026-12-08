class_name MobileControls
extends CanvasLayer
## Kontrol layar sentuh Android multi-touch responsif:
## - Joystick kiri: gerak maju/mundur, jump (atas), crouch (bawah), double-flick dash.
## - Tombol kanan: Light, Heavy, Special (dengan cooldown), Guard (tap=dodge, hold=guard).
## - Mendukung haptic feedback Android (Input.vibrate_handheld).

signal action_pressed(action_name: String)
signal action_released(action_name: String)
signal dash_requested(direction: int)

@export var joystick_radius: float = 78.0
@export var deadzone: float = 0.22
@export var jump_threshold: float = -0.55
@export var crouch_threshold: float = 0.55
@export var special_cooldown_duration: float = 4.0
@export var enable_haptics: bool = true

var _joy_touch_id: int = -1
var _joy_vector: Vector2 = Vector2.ZERO
var _jump_latched: bool = false
var _guard_held: bool = false
var _special_cd_left: float = 0.0

# Deteksi double-flick arah di joystick untuk Dash
var _last_flick_dir: int = 0
var _last_flick_time: float = -10.0
var _prev_flick_dir: int = 0
var _elapsed: float = 0.0

var _joy_base: Panel
var _joy_knob: Panel
var _btn_light: Button
var _btn_heavy: Button
var _btn_special: Button
var _btn_guard: Button
var _special_cd_label: Label


func _ready() -> void:
	_build_touch_ui()


func _process(delta: float) -> void:
	_elapsed += delta
	if _special_cd_left > 0.0:
		_special_cd_left = maxf(0.0, _special_cd_left - delta)
		if _special_cd_label:
			if _special_cd_left > 0.0:
				_special_cd_label.text = "%.1fs" % _special_cd_left
				_special_cd_label.visible = true
			else:
				_special_cd_label.visible = false
		if _btn_special:
			_btn_special.modulate = Color(0.65, 0.65, 0.72, 0.85) if _special_cd_left > 0.0 else Color(1, 1, 1, 1)


func get_move_x() -> float:
	if absf(_joy_vector.x) < deadzone:
		return 0.0
	return clampf(_joy_vector.x, -1.0, 1.0)


func is_crouch_active() -> bool:
	return _joy_vector.y >= crouch_threshold


func is_guard_held() -> bool:
	return _guard_held


func trigger_special_cooldown(duration: float = -1.0) -> void:
	_special_cd_left = duration if duration > 0.0 else special_cooldown_duration


func _input(event: InputEvent) -> void:
	if _joy_base == null:
		return

	if event is InputEventScreenTouch:
		var te := event as InputEventScreenTouch
		var base_rect: Rect2 = _joy_base.get_global_rect().grow(36.0)
		if te.pressed:
			if _joy_touch_id == -1 and base_rect.has_point(te.position):
				_joy_touch_id = te.index
				_update_joystick(te.position)
		else:
			if te.index == _joy_touch_id:
				_reset_joystick()
	elif event is InputEventScreenDrag:
		var de := event as InputEventScreenDrag
		if de.index == _joy_touch_id:
			_update_joystick(de.position)


func _update_joystick(touch_pos: Vector2) -> void:
	var center: Vector2 = _joy_base.get_global_rect().get_center()
	var offset: Vector2 = touch_pos - center
	var clamped: Vector2 = offset.limit_length(joystick_radius)
	_joy_vector = clamped / joystick_radius

	if _joy_knob:
		var knob_half: Vector2 = _joy_knob.size * 0.5
		_joy_knob.position = (_joy_base.size * 0.5) + clamped - knob_half

	# Trigger Jump sekali saat dorong ke atas melewati threshold
	if _joy_vector.y <= jump_threshold and not _jump_latched:
		_jump_latched = true
		action_pressed.emit("jump")
		_vibrate(14)
	elif _joy_vector.y > jump_threshold * 0.55:
		_jump_latched = false

	# Deteksi double-flick kiri/kanan untuk Dash
	var curr_dir: int = 0
	if _joy_vector.x > 0.65:
		curr_dir = 1
	elif _joy_vector.x < -0.65:
		curr_dir = -1
	if curr_dir != 0 and _prev_flick_dir == 0:
		if curr_dir == _last_flick_dir and (_elapsed - _last_flick_time) <= 0.28:
			dash_requested.emit(curr_dir)
			_vibrate(18)
			_last_flick_dir = 0
		else:
			_last_flick_dir = curr_dir
			_last_flick_time = _elapsed
	_prev_flick_dir = curr_dir


func _reset_joystick() -> void:
	_joy_touch_id = -1
	_joy_vector = Vector2.ZERO
	_jump_latched = false
	_prev_flick_dir = 0
	if _joy_knob and _joy_base:
		_joy_knob.position = (_joy_base.size * 0.5) - (_joy_knob.size * 0.5)


func _on_action_btn_down(action_name: String) -> void:
	if action_name == "special_attack" and _special_cd_left > 0.0:
		return
	if action_name == "guard":
		_guard_held = true
	if action_name == "special_attack":
		trigger_special_cooldown()
	action_pressed.emit(action_name)
	_vibrate(20 if action_name in ["heavy_attack", "special_attack"] else 12)


func _on_action_btn_up(action_name: String) -> void:
	if action_name == "guard":
		_guard_held = false
	action_released.emit(action_name)


func _vibrate(duration_ms: int) -> void:
	if enable_haptics and (OS.has_feature("android") or OS.has_feature("ios")):
		Input.vibrate_handheld(duration_ms)


func _build_touch_ui() -> void:
	var root := Control.new()
	root.name = "TouchRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# --- LEFT VIRTUAL JOYSTICK ---
	_joy_base = Panel.new()
	_joy_base.name = "JoystickBase"
	_joy_base.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_joy_base.offset_left = 48.0
	_joy_base.offset_top = -228.0
	_joy_base.offset_right = 216.0
	_joy_base.offset_bottom = -60.0
	_joy_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_joy_base.add_theme_stylebox_override("panel", _make_circle_style(Color(0.06, 0.09, 0.14, 0.48), Color(0.28, 0.85, 0.78, 0.55), 84))
	root.add_child(_joy_base)

	_joy_knob = Panel.new()
	_joy_knob.name = "JoystickKnob"
	_joy_knob.size = Vector2(70.0, 70.0)
	_joy_knob.position = Vector2(49.0, 49.0)
	_joy_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_joy_knob.add_theme_stylebox_override("panel", _make_circle_style(Color(0.22, 0.84, 0.76, 0.78), Color(0.95, 0.82, 0.42, 0.9), 35))
	_joy_base.add_child(_joy_knob)

	var joy_hint := Label.new()
	joy_hint.text = "MOVE / JUMP / CROUCH"
	joy_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	joy_hint.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joy_hint.offset_left = 32.0
	joy_hint.offset_top = -48.0
	joy_hint.offset_right = 232.0
	joy_hint.offset_bottom = -24.0
	joy_hint.add_theme_font_size_override("font_size", 12)
	joy_hint.modulate = Color(0.88, 0.92, 0.96, 0.72)
	root.add_child(joy_hint)

	# --- RIGHT ACTION CLUSTER (Diamond Arcade Layout) ---
	var right_anchor := Control.new()
	right_anchor.name = "ActionCluster"
	right_anchor.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	right_anchor.offset_left = -310.0
	right_anchor.offset_top = -255.0
	right_anchor.offset_right = -24.0
	right_anchor.offset_bottom = -24.0
	right_anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(right_anchor)

	_btn_light = _make_action_button("LIGHT", Vector2(20, 96), Vector2(86, 86), Color(0.14, 0.68, 0.64, 0.85), "light_attack")
	_btn_heavy = _make_action_button("HEAVY", Vector2(118, 134), Vector2(92, 92), Color(0.84, 0.42, 0.18, 0.88), "heavy_attack")
	_btn_special = _make_action_button("SPEC", Vector2(182, 34), Vector2(86, 86), Color(0.86, 0.68, 0.20, 0.90), "special_attack")
	_btn_guard = _make_action_button("GUARD", Vector2(82, 16), Vector2(80, 80), Color(0.24, 0.36, 0.74, 0.85), "guard")

	right_anchor.add_child(_btn_light)
	right_anchor.add_child(_btn_heavy)
	right_anchor.add_child(_btn_special)
	right_anchor.add_child(_btn_guard)

	_special_cd_label = Label.new()
	_special_cd_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_special_cd_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_special_cd_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_special_cd_label.add_theme_font_size_override("font_size", 18)
	_special_cd_label.visible = false
	_btn_special.add_child(_special_cd_label)


func _make_action_button(label_text: String, pos: Vector2, sz: Vector2, tint: Color, action_name: String) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.position = pos
	btn.size = sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	btn.add_theme_font_size_override("font_size", 15)
	var radius: int = int(sz.x * 0.5)
	btn.add_theme_stylebox_override("normal", _make_circle_style(tint, Color(1, 1, 1, 0.65), radius))
	btn.add_theme_stylebox_override("hover", _make_circle_style(tint.lightened(0.12), Color(1, 1, 1, 0.85), radius))
	btn.add_theme_stylebox_override("pressed", _make_circle_style(tint.darkened(0.22), Color(1, 0.92, 0.55, 1.0), radius))
	btn.button_down.connect(_on_action_btn_down.bind(action_name))
	btn.button_up.connect(_on_action_btn_up.bind(action_name))
	return btn


func _make_circle_style(bg: Color, border: Color, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(radius)
	return sb
