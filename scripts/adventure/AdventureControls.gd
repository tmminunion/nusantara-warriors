class_name AdventureControls
extends CanvasLayer
## Kontrol layar sentuh 3D Glass Multi-Touch ala The Cup Tip untuk Petualangan Platformer:
## - Joystick kaca 3D (kiri bawah): jalan kiri/kanan.
## - 3 Tombol bundar kaca 3D (kanan bawah): JUMP (lompat / double jump), SPARK (tembak percikan las), DASH (lari kilat).

signal jump_pressed
signal jump_released
signal dash_pressed
signal spark_pressed

@export var joystick_radius: float = 82.0
@export var deadzone: float = 0.18
@export var enable_haptics: bool = true

var _canvas: _AdventureGlassCanvas
var _joy_touch_id: int = -1
var _joy_center: Vector2 = Vector2(152.0, 568.0)
var _joy_knob_pos: Vector2 = Vector2(152.0, 568.0)
var _joy_vector: Vector2 = Vector2.ZERO

var _buttons: Array[Dictionary] = [
	{"id": "jump", "label": "JUMP", "pos": Vector2(1156.0, 594.0), "radius": 66.0, "color": Color(0.10, 0.80, 0.56), "touch_id": -1, "pressed": false},
	{"id": "spark", "label": "SPARK", "pos": Vector2(1018.0, 610.0), "radius": 54.0, "color": Color(0.95, 0.36, 0.14), "touch_id": -1, "pressed": false},
	{"id": "dash", "label": "DASH", "pos": Vector2(1162.0, 452.0), "radius": 52.0, "color": Color(0.96, 0.72, 0.12), "touch_id": -1, "pressed": false},
]


func _ready() -> void:
	_canvas = _AdventureGlassCanvas.new()
	_canvas.owner_ctrl = self
	_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_canvas)
	get_viewport().size_changed.connect(_reposition)
	_reposition()


func _reposition() -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var sf: float = clampf(minf(vp.x / 1280.0, vp.y / 720.0), 0.78, 1.30)
	joystick_radius = 82.0 * sf
	_joy_center = Vector2(152.0 * sf, vp.y - 148.0 * sf)
	if _joy_touch_id == -1:
		_joy_knob_pos = _joy_center

	_buttons[0]["pos"] = Vector2(vp.x - 118.0 * sf, vp.y - 122.0 * sf)
	_buttons[0]["radius"] = 66.0 * sf
	_buttons[1]["pos"] = Vector2(vp.x - 258.0 * sf, vp.y - 108.0 * sf)
	_buttons[1]["radius"] = 54.0 * sf
	_buttons[2]["pos"] = Vector2(vp.x - 110.0 * sf, vp.y - 266.0 * sf)
	_buttons[2]["radius"] = 52.0 * sf
	if _canvas:
		_canvas.queue_redraw()


func get_move_x() -> float:
	if absf(_joy_vector.x) < deadzone:
		return 0.0
	return clampf(_joy_vector.x, -1.0, 1.0)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var te := event as InputEventScreenTouch
		if te.pressed:
			_on_touch_down(te.index, te.position)
		else:
			_on_touch_up(te.index)
	elif event is InputEventScreenDrag:
		var de := event as InputEventScreenDrag
		if de.index == _joy_touch_id:
			_update_joystick(de.position)


func _on_touch_down(tid: int, pos: Vector2) -> void:
	for b in _buttons:
		var c: Vector2 = b["pos"]
		var r: float = float(b["radius"]) * 1.18
		if int(b["touch_id"]) == -1 and pos.distance_to(c) <= r:
			b["touch_id"] = tid
			b["pressed"] = true
			var act: String = str(b["id"])
			if act == "jump":
				jump_pressed.emit()
			elif act == "spark":
				spark_pressed.emit()
			elif act == "dash":
				dash_pressed.emit()
			_vibrate(16)
			if _canvas:
				_canvas.queue_redraw()
			return

	var vp: Vector2 = get_viewport().get_visible_rect().size
	if _joy_touch_id == -1 and pos.x < vp.x * 0.48 and pos.y > vp.y * 0.35:
		_joy_touch_id = tid
		_update_joystick(pos)


func _on_touch_up(tid: int) -> void:
	if tid == _joy_touch_id:
		_joy_touch_id = -1
		_joy_vector = Vector2.ZERO
		_joy_knob_pos = _joy_center
		if _canvas:
			_canvas.queue_redraw()
		return
	for b in _buttons:
		if int(b["touch_id"]) == tid:
			b["touch_id"] = -1
			b["pressed"] = false
			if str(b["id"]) == "jump":
				jump_released.emit()
			if _canvas:
				_canvas.queue_redraw()
			return


func _update_joystick(pos: Vector2) -> void:
	var offset: Vector2 = (pos - _joy_center).limit_length(joystick_radius)
	_joy_knob_pos = _joy_center + offset
	_joy_vector = offset / maxf(1.0, joystick_radius)
	if _canvas:
		_canvas.queue_redraw()


func _vibrate(ms: int) -> void:
	if enable_haptics and (OS.has_feature("android") or OS.has_feature("ios")):
		Input.vibrate_handheld(ms)


class _AdventureGlassCanvas extends Control:
	var owner_ctrl: AdventureControls

	func _draw() -> void:
		if owner_ctrl == null:
			return
		_draw_joystick()
		_draw_buttons()

	func _draw_joystick() -> void:
		var jc: Vector2 = owner_ctrl._joy_center
		var jr: float = owner_ctrl.joystick_radius
		var kc: Vector2 = owner_ctrl._joy_knob_pos
		var kr: float = jr * 0.42

		draw_circle(jc + Vector2(0.0, 8.0), jr, Color(0, 0, 0, 0.20))
		draw_circle(jc, jr, Color(0.06, 0.10, 0.18, 0.26))
		draw_arc(jc, jr, 0.0, TAU, 56, Color(0.42, 0.90, 1.0, 0.56), 3.0, true)
		draw_arc(jc, jr * 0.62, 0.0, TAU, 40, Color(0.42, 0.90, 1.0, 0.20), 2.0, true)
		draw_arc(jc, jr - 3.0, deg_to_rad(200.0), deg_to_rad(340.0), 20, Color(1, 1, 1, 0.36), 3.0, true)
		for sgn in [-1.0, 1.0]:
			var tip: Vector2 = jc + Vector2(float(sgn) * jr * 0.80, 0.0)
			draw_colored_polygon(PackedVector2Array([
				tip,
				tip + Vector2(-float(sgn) * 12.0, -9.0),
				tip + Vector2(-float(sgn) * 12.0, 9.0)
			]), Color(1, 1, 1, 0.34))

		draw_circle(kc + Vector2(0.0, 9.0), kr, Color(0, 0, 0, 0.24))
		draw_circle(kc + Vector2(0.0, 5.0), kr, Color(0.32, 0.16, 0.05, 0.62))
		draw_circle(kc, kr, Color(0.92, 0.56, 0.22, 0.48))
		draw_circle(kc + Vector2(0.0, -3.0), kr * 0.72, Color(1.0, 0.84, 0.45, 0.24))
		draw_arc(kc, kr, 0.0, TAU, 32, Color(1.0, 0.88, 0.62, 0.90), 3.0, true)
		draw_arc(kc, kr * 0.76, deg_to_rad(205.0), deg_to_rad(335.0), 16, Color(1, 1, 1, 0.62), 4.0, true)

	func _draw_buttons() -> void:
		var font: Font = ThemeDB.fallback_font
		for b in owner_ctrl._buttons:
			var c: Vector2 = b["pos"]
			var r: float = float(b["radius"])
			var col: Color = b["color"]
			var is_down: bool = bool(b["pressed"])
			var press_off: float = 5.5 if is_down else 0.0
			var face_c: Vector2 = c + Vector2(0.0, press_off)

			if is_down:
				draw_circle(c, r * 1.18, Color(col.r, col.g, col.b, 0.28))
			draw_circle(c + Vector2(0.0, 12.0), r * 0.98, Color(0, 0, 0, 0.22))
			draw_circle(c + Vector2(0.0, 2.0 if is_down else 6.5), r, Color(col.r * 0.35, col.g * 0.35, col.b * 0.35, 0.68))
			draw_circle(face_c, r, Color(col.r, col.g, col.b, 0.60 if is_down else 0.38))
			for k in range(1, 5):
				var kr: float = r * (1.0 - float(k) * 0.16)
				draw_circle(face_c + Vector2(0.0, -float(k) * 1.5), kr, Color(1, 1, 1, 0.038 + float(k) * 0.008))
			draw_arc(face_c, r - 1.5, deg_to_rad(190.0), deg_to_rad(350.0), 24, Color(1, 1, 1, 0.82), 3.5, true)
			draw_arc(face_c, r - 1.5, deg_to_rad(10.0), deg_to_rad(170.0), 24, Color(0, 0, 0, 0.36), 3.5, true)
			var rim_c: Color = col.lightened(0.45)
			draw_arc(face_c, r, 0.0, TAU, 40, Color(rim_c.r, rim_c.g, rim_c.b, 0.74), 2.2, true)
			draw_arc(face_c, r * 0.72, deg_to_rad(205.0), deg_to_rad(320.0), 18, Color(1, 1, 1, 0.52), r * 0.10, true)

			var sh := Color(0, 0, 0, 0.34)
			var ic := Color(1, 1, 1, 0.96)
			match str(b["id"]):
				"jump":
					_draw_icon_up(face_c + Vector2(0, 2.5), r * 0.45, sh)
					_draw_icon_up(face_c, r * 0.45, ic)
				"spark":
					_draw_icon_spark(face_c + Vector2(0, 2.5), r * 0.44, sh)
					_draw_icon_spark(face_c, r * 0.44, ic)
				"dash":
					_draw_icon_dash(face_c + Vector2(0, 2.5), r * 0.44, sh)
					_draw_icon_dash(face_c, r * 0.44, ic)

			if font:
				var lbl: String = str(b["label"])
				var lsz: Vector2 = font.get_string_size(lbl, HORIZONTAL_ALIGNMENT_CENTER, -1, 10)
				var bp: Vector2 = face_c + Vector2(0.0, r - 3.0)
				var bw: float = lsz.x + 12.0
				var bh: float = 16.0
				var brect := Rect2(bp.x - bw * 0.5, bp.y - bh * 0.5, bw, bh)
				draw_rect(brect, Color(0.04, 0.07, 0.14, 0.88), true)
				draw_rect(brect, rim_c, false, 1.4)
				draw_string(font, Vector2(bp.x - lsz.x * 0.5, bp.y + lsz.y * 0.28), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1, 1, 1))

	func _draw_icon_up(c: Vector2, s: float, col: Color) -> void:
		draw_line(c + Vector2(0, s * 0.78), c + Vector2(0, -s * 0.78), col, 5.2)
		draw_line(c + Vector2(-s * 0.68, -s * 0.12), c + Vector2(0, -s * 0.82), col, 5.2)
		draw_line(c + Vector2(s * 0.68, -s * 0.12), c + Vector2(0, -s * 0.82), col, 5.2)

	func _draw_icon_spark(c: Vector2, s: float, col: Color) -> void:
		draw_circle(c, s * 0.34, col)
		for i in range(6):
			var a: float = float(i) * PI / 3.0
			var v := Vector2(cos(a), sin(a))
			draw_line(c + v * (s * 0.45), c + v * (s * 0.98), col, 3.6)

	func _draw_icon_dash(c: Vector2, s: float, col: Color) -> void:
		var pts := PackedVector2Array([
			c + Vector2(-s * 0.15, -s * 0.88),
			c + Vector2(s * 0.65, -s * 0.10),
			c + Vector2(s * 0.05, -s * 0.05),
			c + Vector2(s * 0.35, s * 0.88),
			c + Vector2(-s * 0.62, s * 0.05),
			c + Vector2(-s * 0.05, 0.0),
		])
		draw_colored_polygon(pts, col)
