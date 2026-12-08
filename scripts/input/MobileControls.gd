class_name MobileControls
extends CanvasLayer
## Kontrol layar sentuh Android 3D Glass Multi-Touch bergaya The Cup Tip:
## - Virtual Joystick kaca 3D transparan (kiri bawah): maju/mundur, jump (atas), crouch (bawah), double-flick dash.
## - 4 Tombol aksi bundar 3D kaca dengan efek tekan (extrude), bevel, kilau specular, dan ikon vektor tajam:
##   LIGHT (tebasan cepat), HEAVY (tebasan berat), SPECIAL (badai bayu + cooldown radial), GUARD (perisai: tap=dodge, hold=guard).
## - True multi-touch (joystick + tombol aksi serentak) & haptic feedback Android.

signal action_pressed(action_name: String)
signal action_released(action_name: String)
signal dash_requested(direction: int)

@export var joystick_radius: float = 82.0
@export var deadzone: float = 0.20
@export var jump_threshold: float = -0.54
@export var crouch_threshold: float = 0.54
@export var special_cooldown_duration: float = 4.0
@export var enable_haptics: bool = true

var _canvas: _TouchGlassCanvas
var _joy_touch_id: int = -1
var _joy_center: Vector2 = Vector2(155.0, 565.0)
var _joy_knob_pos: Vector2 = Vector2(155.0, 565.0)
var _joy_vector: Vector2 = Vector2.ZERO
var _jump_latched: bool = false
var _guard_held: bool = false
var _special_cd_left: float = 0.0
var _pulse_phase: float = 0.0

# Deteksi double-flick arah di joystick untuk Dash
var _last_flick_dir: int = 0
var _last_flick_time: float = -10.0
var _prev_flick_dir: int = 0
var _elapsed: float = 0.0

# Ergonomic bottom-right thumb arc (sama seperti The Cup Tip)
var _buttons: Array[Dictionary] = [
	{"id": "heavy_attack", "label": "HEAVY", "pos": Vector2(1158.0, 594.0), "radius": 62.0, "color": Color(0.92, 0.28, 0.18), "touch_id": -1, "pressed": false},
	{"id": "light_attack", "label": "LIGHT", "pos": Vector2(1024.0, 610.0), "radius": 54.0, "color": Color(0.08, 0.78, 0.72), "touch_id": -1, "pressed": false},
	{"id": "special_attack", "label": "SPEC", "pos": Vector2(1166.0, 456.0), "radius": 52.0, "color": Color(0.96, 0.72, 0.12), "touch_id": -1, "pressed": false},
	{"id": "guard", "label": "GUARD", "pos": Vector2(1038.0, 482.0), "radius": 48.0, "color": Color(0.22, 0.48, 0.96), "touch_id": -1, "pressed": false},
]


func _ready() -> void:
	_canvas = _TouchGlassCanvas.new()
	_canvas.owner_controls = self
	_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_canvas)
	get_viewport().size_changed.connect(_reposition_layout)
	_reposition_layout()


func _reposition_layout() -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var scale_f: float = clampf(minf(vp.x / 1280.0, vp.y / 720.0), 0.78, 1.30)
	joystick_radius = 82.0 * scale_f
	_joy_center = Vector2(152.0 * scale_f, vp.y - 148.0 * scale_f)
	if _joy_touch_id == -1:
		_joy_knob_pos = _joy_center

	_buttons[0]["pos"] = Vector2(vp.x - 118.0 * scale_f, vp.y - 122.0 * scale_f) # HEAVY
	_buttons[0]["radius"] = 62.0 * scale_f
	_buttons[1]["pos"] = Vector2(vp.x - 256.0 * scale_f, vp.y - 108.0 * scale_f) # LIGHT
	_buttons[1]["radius"] = 54.0 * scale_f
	_buttons[2]["pos"] = Vector2(vp.x - 110.0 * scale_f, vp.y - 262.0 * scale_f) # SPECIAL
	_buttons[2]["radius"] = 52.0 * scale_f
	_buttons[3]["pos"] = Vector2(vp.x - 242.0 * scale_f, vp.y - 238.0 * scale_f) # GUARD
	_buttons[3]["radius"] = 48.0 * scale_f
	if _canvas:
		_canvas.queue_redraw()


func _process(delta: float) -> void:
	_elapsed += delta
	_pulse_phase = fmod(_pulse_phase + delta * 4.0, TAU)
	if _special_cd_left > 0.0:
		_special_cd_left = maxf(0.0, _special_cd_left - delta)
	if _canvas:
		_canvas.queue_redraw()


func get_move_x() -> float:
	if absf(_joy_vector.x) < deadzone:
		return 0.0
	return clampf(_joy_vector.x, -1.0, 1.0)


func is_crouch_active() -> bool:
	return _joy_vector.y >= crouch_threshold


func is_guard_held() -> bool:
	return _guard_held


func is_special_ready() -> bool:
	return _special_cd_left <= 0.0


func trigger_special_cooldown(duration: float = -1.0) -> void:
	_special_cd_left = duration if duration > 0.0 else special_cooldown_duration


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var te := event as InputEventScreenTouch
		if te.pressed:
			_handle_touch_down(te.index, te.position)
		else:
			_handle_touch_up(te.index)
	elif event is InputEventScreenDrag:
		var de := event as InputEventScreenDrag
		if de.index == _joy_touch_id:
			_update_joystick(de.position)


func _handle_touch_down(touch_id: int, pos: Vector2) -> void:
	# 1. Cek tombol bundar 3D di kanan terlebih dahulu (true multi-touch per touch_id)
	for b in _buttons:
		var c: Vector2 = b["pos"]
		var r: float = float(b["radius"]) * 1.18
		if int(b["touch_id"]) == -1 and pos.distance_to(c) <= r:
			var act: String = str(b["id"])
			if act == "special_attack" and _special_cd_left > 0.0:
				return
			b["touch_id"] = touch_id
			b["pressed"] = true
			if act == "guard":
				_guard_held = true
			if act == "special_attack":
				trigger_special_cooldown()
			action_pressed.emit(act)
			_vibrate(22 if act in ["heavy_attack", "special_attack"] else 13)
			if _canvas:
				_canvas.queue_redraw()
			return

	# 2. Cek Virtual Joystick di area kiri bawah
	var vp: Vector2 = get_viewport().get_visible_rect().size
	if _joy_touch_id == -1 and pos.x < vp.x * 0.48 and pos.y > vp.y * 0.35:
		_joy_touch_id = touch_id
		_update_joystick(pos)


func _handle_touch_up(touch_id: int) -> void:
	if touch_id == _joy_touch_id:
		_reset_joystick()
		return
	for b in _buttons:
		if int(b["touch_id"]) == touch_id:
			var act: String = str(b["id"])
			b["touch_id"] = -1
			b["pressed"] = false
			if act == "guard":
				_guard_held = false
			action_released.emit(act)
			if _canvas:
				_canvas.queue_redraw()
			return


func _update_joystick(touch_pos: Vector2) -> void:
	var offset: Vector2 = touch_pos - _joy_center
	var clamped: Vector2 = offset.limit_length(joystick_radius)
	_joy_knob_pos = _joy_center + clamped
	_joy_vector = clamped / maxf(1.0, joystick_radius)

	if _joy_vector.y <= jump_threshold and not _jump_latched:
		_jump_latched = true
		action_pressed.emit("jump")
		_vibrate(14)
	elif _joy_vector.y > jump_threshold * 0.52:
		_jump_latched = false

	# Double-flick kiri/kanan -> Dash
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
	if _canvas:
		_canvas.queue_redraw()


func _reset_joystick() -> void:
	_joy_touch_id = -1
	_joy_vector = Vector2.ZERO
	_joy_knob_pos = _joy_center
	_jump_latched = false
	_prev_flick_dir = 0
	if _canvas:
		_canvas.queue_redraw()


func _vibrate(duration_ms: int) -> void:
	if enable_haptics and (OS.has_feature("android") or OS.has_feature("ios")):
		Input.vibrate_handheld(duration_ms)


class _TouchGlassCanvas extends Control:
	var owner_controls: MobileControls

	func _draw() -> void:
		if owner_controls == null:
			return
		_draw_joystick_3d()
		_draw_buttons_3d()

	func _draw_joystick_3d() -> void:
		var jc: Vector2 = owner_controls._joy_center
		var jr: float = owner_controls.joystick_radius
		var kc: Vector2 = owner_controls._joy_knob_pos
		var kr: float = jr * 0.42

		# Basis kaca 3D transparan (identik The Cup Tip)
		draw_circle(jc + Vector2(0.0, 8.0), jr, Color(0.0, 0.0, 0.0, 0.20))
		draw_circle(jc, jr, Color(0.06, 0.10, 0.18, 0.26))
		draw_arc(jc, jr, 0.0, TAU, 56, Color(0.32, 0.90, 0.88, 0.56), 3.0, true)
		draw_arc(jc, jr * 0.62, 0.0, TAU, 40, Color(0.32, 0.90, 0.88, 0.20), 2.0, true)
		draw_arc(jc, jr - 3.0, deg_to_rad(200.0), deg_to_rad(340.0), 20, Color(1.0, 1.0, 1.0, 0.36), 3.0, true)

		# 4 chevron arah (kiri/kanan/atas/bawah)
		for dir_v in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
			var tip: Vector2 = jc + dir_v * (jr * 0.82)
			var perp := Vector2(-dir_v.y, dir_v.x)
			draw_colored_polygon(PackedVector2Array([
				tip,
				tip - dir_v * 11.0 + perp * 8.0,
				tip - dir_v * 11.0 - perp * 8.0
			]), Color(1.0, 1.0, 1.0, 0.32))

		# Knob 3D kaca timbul
		draw_circle(kc + Vector2(0.0, 9.0), kr, Color(0.0, 0.0, 0.0, 0.24))
		draw_circle(kc + Vector2(0.0, 5.0), kr, Color(0.05, 0.34, 0.38, 0.62))
		draw_circle(kc, kr, Color(0.18, 0.86, 0.84, 0.42))
		draw_circle(kc + Vector2(0.0, -3.0), kr * 0.72, Color(0.56, 0.96, 0.94, 0.20))
		draw_arc(kc, kr, 0.0, TAU, 32, Color(0.76, 0.98, 0.96, 0.88), 3.0, true)
		draw_arc(kc, kr * 0.76, deg_to_rad(205.0), deg_to_rad(335.0), 16, Color(1.0, 1.0, 1.0, 0.60), 4.0, true)

	func _draw_buttons_3d() -> void:
		var font: Font = ThemeDB.fallback_font
		for b in owner_controls._buttons:
			var c: Vector2 = b["pos"]
			var r: float = float(b["radius"])
			var col: Color = b["color"]
			var is_down: bool = bool(b["pressed"])
			var act: String = str(b["id"])
			var on_cd: bool = (act == "special_attack" and owner_controls._special_cd_left > 0.0)
			var base_c: Color = col.darkened(0.35) if on_cd else col
			var press_off: float = 5.5 if is_down else 0.0
			var face_c: Vector2 = c + Vector2(0.0, press_off)

			# Glow aktif saat ditekan atau Special siap dipakai
			if is_down:
				draw_circle(c, r * 1.18, Color(base_c.r, base_c.g, base_c.b, 0.28))
			elif act == "special_attack" and not on_cd:
				var pulse_r: float = r + 5.0 + sin(owner_controls._pulse_phase) * 2.5
				draw_arc(c, pulse_r, 0.0, TAU, 36, Color(1.0, 0.82, 0.28, 0.48), 2.4, true)

			# Bayangan lembut + sisi extrude 3D (kaca tebal ala The Cup Tip)
			draw_circle(c + Vector2(0.0, 12.0), r * 0.98, Color(0.0, 0.0, 0.0, 0.22))
			draw_circle(c + Vector2(0.0, 2.0 if is_down else 6.5), r, Color(base_c.r * 0.35, base_c.g * 0.35, base_c.b * 0.35, 0.68))

			# Permukaan kaca transparan + kubah gradasi 3D
			draw_circle(face_c, r, Color(base_c.r, base_c.g, base_c.b, 0.60 if is_down else 0.38))
			for k in range(1, 5):
				var kr: float = r * (1.0 - float(k) * 0.16)
				draw_circle(face_c + Vector2(0.0, -float(k) * 1.5), kr, Color(1.0, 1.0, 1.0, 0.038 + float(k) * 0.008))

			# Bevel 3D atas (terang) & bawah (gelap) + rim luar + specular sheen
			draw_arc(face_c, r - 1.5, deg_to_rad(190.0), deg_to_rad(350.0), 24, Color(1.0, 1.0, 1.0, 0.82), 3.5, true)
			draw_arc(face_c, r - 1.5, deg_to_rad(10.0), deg_to_rad(170.0), 24, Color(0.0, 0.0, 0.0, 0.36), 3.5, true)
			var rim_c: Color = base_c.lightened(0.45)
			draw_arc(face_c, r, 0.0, TAU, 40, Color(rim_c.r, rim_c.g, rim_c.b, 0.74), 2.2, true)
			draw_arc(face_c, r * 0.72, deg_to_rad(205.0), deg_to_rad(320.0), 18, Color(1.0, 1.0, 1.0, 0.52), r * 0.10, true)

			# Ikon vektor tajam + bayangan lembut
			var sh := Color(0.0, 0.0, 0.0, 0.35)
			var ic := Color(1.0, 1.0, 1.0, 0.96 if not on_cd else 0.45)
			match act:
				"light_attack":
					_draw_icon_slash(face_c + Vector2(0, 2.5), r * 0.46, sh)
					_draw_icon_slash(face_c, r * 0.46, ic)
				"heavy_attack":
					_draw_icon_heavy_blades(face_c + Vector2(0, 2.5), r * 0.48, sh)
					_draw_icon_heavy_blades(face_c, r * 0.48, ic)
				"special_attack":
					_draw_icon_wind_burst(face_c + Vector2(0, 2.5), r * 0.46, sh)
					_draw_icon_wind_burst(face_c, r * 0.46, ic)
					if on_cd:
						var frac: float = clampf(owner_controls._special_cd_left / maxf(0.1, owner_controls.special_cooldown_duration), 0.0, 1.0)
						draw_arc(face_c, r * 0.86, -PI * 0.5, -PI * 0.5 + TAU * frac, 32, Color(1.0, 0.86, 0.32, 0.95), 4.5, true)
						if font:
							var cd_txt: String = "%.1f" % owner_controls._special_cd_left
							var tsz: Vector2 = font.get_string_size(cd_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 18)
							draw_string(font, face_c + Vector2(-tsz.x * 0.5, tsz.y * 0.32), cd_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 1, 1))
				"guard":
					_draw_icon_shield(face_c + Vector2(0, 2.5), r * 0.45, sh)
					_draw_icon_shield(face_c, r * 0.45, ic)

			# Badge label kecil di tepi bawah tombol (seperti order badge The Cup Tip)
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

	func _draw_icon_slash(c: Vector2, s: float, col: Color) -> void:
		# Sabitan bilah cepat (Light Attack)
		draw_arc(c + Vector2(s * 0.12, s * 0.12), s * 0.95, deg_to_rad(200.0), deg_to_rad(325.0), 18, col, 4.4, true)
		draw_line(c + Vector2(-s * 0.72, s * 0.62), c + Vector2(s * 0.78, -s * 0.68), col, 4.2)
		draw_line(c + Vector2(-s * 0.38, s * 0.14), c + Vector2(s * 0.02, s * 0.54), col, 3.2)

	func _draw_icon_heavy_blades(c: Vector2, s: float, col: Color) -> void:
		# Pedang silang Nusantara (Heavy Attack)
		for sx in [-1.0, 1.0]:
			var tip: Vector2 = c + Vector2(sx * s * 0.86, -s * 0.84)
			var hilt: Vector2 = c + Vector2(-sx * s * 0.72, s * 0.72)
			draw_line(hilt, tip, col, 4.4)
			var g_mid: Vector2 = c + Vector2(-sx * s * 0.34, s * 0.34)
			var perp := Vector2(sx * s * 0.28, s * 0.28)
			draw_line(g_mid - perp, g_mid + perp, col, 3.4)

	func _draw_icon_wind_burst(c: Vector2, s: float, col: Color) -> void:
		# Pusaran Bayu / Elemental Burst (Special Attack)
		draw_arc(c, s * 0.82, deg_to_rad(20.0), deg_to_rad(260.0), 22, col, 3.8, true)
		draw_arc(c, s * 0.44, deg_to_rad(140.0), deg_to_rad(380.0), 18, col, 3.4, true)
		draw_circle(c, s * 0.16, col)

	func _draw_icon_shield(c: Vector2, s: float, col: Color) -> void:
		# Perisai Nusantara (Guard / Tap = Dodge)
		var pts := PackedVector2Array([
			c + Vector2(0.0, -s * 0.95),
			c + Vector2(s * 0.80, -s * 0.55),
			c + Vector2(s * 0.68, s * 0.30),
			c + Vector2(0.0, s * 0.98),
			c + Vector2(-s * 0.68, s * 0.30),
			c + Vector2(-s * 0.80, -s * 0.55),
		])
		draw_colored_polygon(pts, Color(col.r, col.g, col.b, 0.22))
		var outline := PackedVector2Array(pts)
		outline.append(pts[0])
		draw_polyline(outline, col, 3.6, true)
		draw_line(c + Vector2(0.0, -s * 0.62), c + Vector2(0.0, s * 0.62), col, 2.6)
