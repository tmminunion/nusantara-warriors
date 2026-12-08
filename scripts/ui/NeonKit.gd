class_name NeonKit
extends RefCounted
## Kit UI neon-cyber bergaya lobi The Cup Tip: label, pill, panel neon, tombol panah sayap,
## tombol heksagon 3D, pita heksagon, dan logo judul bersayap.

const NEON: Color = Color(0.18, 0.88, 1.0)
const GOLD: Color = Color(1.0, 0.80, 0.16)
const INK: Color = Color(0.02, 0.04, 0.10, 0.95)


static func label(txt: String, fs: int, col: Color, outline: int = 0) -> Label:
	var l := Label.new()
	l.text = txt
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	if outline > 0:
		l.add_theme_color_override("font_outline_color", INK)
		l.add_theme_constant_override("outline_size", outline)
	return l


static func neon_box(bg: Color, radius: int, border: Color, bw: int, glow: float) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.border_color = border
	sb.set_border_width_all(bw)
	if glow > 0.0:
		sb.shadow_color = Color(border.r, border.g, border.b, glow)
		sb.shadow_size = 12
	return sb


static func pill(txt: String, bg: Color, fg: Color, fs: int = 12) -> Label:
	var l := label(txt, fs, fg, 3)
	var sb := neon_box(bg, 12, Color(fg.r, fg.g, fg.b, 0.55), 1, 0.0)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	l.add_theme_stylebox_override("normal", sb)
	return l


# ---------------------------------------------------------------- Tombol panah sayap « »
class CyberArrowBtn extends Control:
	signal pressed
	var dir: int = -1
	var accent: Color = Color(0.18, 0.88, 1.0)
	var _enabled: bool = true
	var _down: bool = false
	var _hover: bool = false
	var _t: float = 0.0
	var _hover_t: float = 0.0
	var _press_t: float = 0.0

	func _init(d: int, col: Color = Color(0.18, 0.88, 1.0)) -> void:
		dir = -1 if d < 0 else 1
		accent = col
		custom_minimum_size = Vector2(54, 114)
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_entered.connect(func(): _hover = true)
		mouse_exited.connect(func():
			_hover = false
			_down = false
		)

	func set_active(v: bool) -> void:
		_enabled = v
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if v else Control.CURSOR_ARROW
		if not v:
			_hover = false
			_down = false
		queue_redraw()

	func set_accent(col: Color) -> void:
		accent = col
		queue_redraw()

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_t += delta
		var target_h: float = 1.0 if (_hover and _enabled) else 0.0
		var target_p: float = 1.0 if (_down and _enabled) else 0.0
		_hover_t = lerpf(_hover_t, target_h, minf(1.0, delta * 14.0))
		_press_t = lerpf(_press_t, target_p, minf(1.0, delta * 22.0))
		queue_redraw()

	func _gui_input(ev: InputEvent) -> void:
		if not _enabled:
			return
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			var mb := ev as InputEventMouseButton
			_down = mb.pressed
			if not _down and Rect2(Vector2.ZERO, size).has_point(mb.position):
				pressed.emit()
			queue_redraw()

	func _draw_chevron(tip: Vector2, arm_w: float, arm_h: float, thickness: float, col: Color, glow_col: Color) -> void:
		var d: float = float(dir)
		var pts := PackedVector2Array([
			Vector2(tip.x - d * arm_w, tip.y - arm_h),
			tip,
			Vector2(tip.x - d * arm_w, tip.y + arm_h),
		])
		draw_polyline(pts, Color(glow_col.r, glow_col.g, glow_col.b, glow_col.a * 0.42), thickness + 5.5, true)
		draw_polyline(pts, glow_col, thickness + 2.5, true)
		draw_polyline(pts, col, thickness, true)
		draw_circle(tip, thickness * 0.52, col)

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w < 14.0 or h < 24.0:
			return
		var cy: float = h * 0.5
		var d: float = float(dir)
		var pulse: float = (0.5 + 0.5 * sin(_t * 2.8)) if _enabled else 0.0
		var alpha_mul: float = 1.0 if _enabled else 0.30
		var top_y: float = 9.0
		var bot_y: float = h - 9.0
		var x_tip: float = 6.0 if dir < 0 else (w - 6.0)
		var x_sh: float = 25.0 if dir < 0 else (w - 25.0)
		var x_in: float = (w - 8.0) if dir < 0 else 8.0
		var poly := PackedVector2Array([
			Vector2(x_tip, cy),
			Vector2(x_sh, top_y),
			Vector2(x_in, top_y + 7.0),
			Vector2(x_in - d * 9.0, cy),
			Vector2(x_in, bot_y - 7.0),
			Vector2(x_sh, bot_y),
		])
		var bg_alpha: float = (0.56 + 0.22 * _hover_t + 0.16 * _press_t) * alpha_mul
		draw_colored_polygon(poly, Color(0.03, 0.09, 0.22, bg_alpha))
		var sheen := PackedVector2Array([poly[0], poly[1], poly[2], poly[3]])
		var sheen_alpha: float = (0.10 + 0.14 * _hover_t + 0.18 * _press_t) * alpha_mul
		draw_colored_polygon(sheen, Color(accent.r, accent.g, accent.b, sheen_alpha))
		var loop := poly.duplicate()
		loop.append(poly[0])
		var outer_a: float = (0.12 + 0.06 * pulse + 0.14 * _hover_t) * alpha_mul
		var mid_a: float = (0.28 + 0.10 * pulse + 0.22 * _hover_t) * alpha_mul
		var rim_col: Color = accent.lerp(Color(1.0, 1.0, 1.0), 0.20 + 0.35 * _hover_t + 0.45 * _press_t)
		rim_col.a = (0.85 + 0.15 * _hover_t) * alpha_mul
		draw_polyline(loop, Color(accent.r, accent.g, accent.b, outer_a), 8.0, true)
		draw_polyline(loop, Color(accent.r, accent.g, accent.b, mid_a), 4.0, true)
		draw_polyline(loop, rim_col, 1.7, true)
		var tick_col := Color(1.0, 0.90, 0.42, 0.85 * alpha_mul)
		var tick_dx: float = -d * 5.0
		draw_line(Vector2(x_sh, top_y + 1.5), Vector2(x_sh + tick_dx, top_y + 4.5), tick_col, 2.0, true)
		draw_line(Vector2(x_sh, bot_y - 1.5), Vector2(x_sh + tick_dx, bot_y - 4.5), tick_col, 2.0, true)
		var shift: float = d * (pulse * 1.6 + _hover_t * 2.5 + _press_t * 3.5)
		var primary_x: float = w * 0.5 + d * 4.0 + shift
		var primary_glow := Color(accent.r, accent.g, accent.b, (0.35 + 0.25 * _hover_t) * alpha_mul)
		var primary_core := Color(0.96, 0.99, 1.0, alpha_mul)
		_draw_chevron(Vector2(primary_x, cy), 11.5, 15.0, 3.2, primary_core, primary_glow)
		var echo_x: float = primary_x - d * (10.5 + pulse * 0.8)
		var echo_col: Color = accent.lightened(0.35)
		echo_col.a = (0.58 + 0.22 * pulse + 0.20 * _hover_t) * alpha_mul
		var echo_glow := Color(accent.r, accent.g, accent.b, 0.22 * alpha_mul)
		_draw_chevron(Vector2(echo_x, cy), 8.5, 10.5, 2.0, echo_col, echo_glow)


# ---------------------------------------------------------------- Tombol heksagon 3D
class HexBulletButton extends Button:
	var bg_col: Color = Color(0.14, 0.72, 0.44)
	var rim_col: Color = Color(0.55, 1.0, 0.76)
	var selected_glow: bool = true
	var _lbl: Label = null

	func _init(txt: String = "MAIN", bg: Color = Color(0.14, 0.72, 0.44), fs: int = 21, min_sz: Vector2 = Vector2(232, 52), rim: Color = Color(0.55, 1.0, 0.76)) -> void:
		text = txt
		bg_col = bg
		rim_col = rim
		focus_mode = Control.FOCUS_NONE
		custom_minimum_size = min_sz
		flat = true
		add_theme_font_size_override("font_size", fs)
		var clear := Color(0, 0, 0, 0)
		add_theme_color_override("font_color", clear)
		add_theme_color_override("font_hover_color", clear)
		add_theme_color_override("font_pressed_color", clear)
		add_theme_color_override("font_focus_color", clear)
		add_theme_color_override("font_outline_color", clear)
		add_theme_constant_override("outline_size", 0)
		var empty_sb := StyleBoxEmpty.new()
		add_theme_stylebox_override("normal", empty_sb)
		add_theme_stylebox_override("hover", empty_sb)
		add_theme_stylebox_override("pressed", empty_sb)
		add_theme_stylebox_override("focus", empty_sb)

		_lbl = Label.new()
		_lbl.text = txt
		_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_lbl.offset_top = -3.0
		_lbl.offset_bottom = -3.0
		_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_lbl.add_theme_font_size_override("font_size", fs)
		_lbl.add_theme_color_override("font_color", Color(1, 1, 1))
		_lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.06, 0.14, 0.96))
		_lbl.add_theme_constant_override("outline_size", 6)
		_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.65))
		_lbl.add_theme_constant_override("shadow_offset_y", 2)
		add_child(_lbl)

		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)
		button_down.connect(queue_redraw)
		button_up.connect(queue_redraw)

	func set_palette(bg: Color, rim: Color, is_sel: bool) -> void:
		bg_col = bg
		rim_col = rim
		selected_glow = is_sel
		queue_redraw()

	func _hex_poly(x0: float, y0: float, w: float, h: float, ch_l: float, ch_r: float) -> PackedVector2Array:
		return PackedVector2Array([
			Vector2(x0, y0 + h * 0.5),
			Vector2(x0 + ch_l, y0),
			Vector2(x0 + w - ch_r, y0),
			Vector2(x0 + w, y0 + h * 0.5),
			Vector2(x0 + w - ch_r, y0 + h),
			Vector2(x0 + ch_l, y0 + h),
		])

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w < 24.0 or h < 16.0:
			return
		var pressed_now: bool = is_pressed()
		var hovered_now: bool = is_hovered()
		if _lbl != null:
			if _lbl.text != text:
				_lbl.text = text
			var ty: float = 0.0 if pressed_now else -3.0
			_lbl.offset_top = ty
			_lbl.offset_bottom = ty
		var depth: float = 2.0 if pressed_now else 5.0
		var y_off: float = 3.0 if pressed_now else 0.0
		var body_h: float = maxf(14.0, h - 6.0)
		var pad_x: float = 3.0
		var body_w: float = w - pad_x * 2.0
		var ch_l: float = body_h * 0.40
		var ch_r: float = body_h * 0.48

		if selected_glow or hovered_now:
			var glow_a: float = 0.26 if hovered_now else 0.18
			var glow_poly := _hex_poly(pad_x - 2.5, y_off - 1.5, body_w + 5.0, body_h + depth + 3.0, ch_l + 2.0, ch_r + 2.0)
			draw_colored_polygon(glow_poly, Color(rim_col.r, rim_col.g, rim_col.b, glow_a))

		var base_poly := _hex_poly(pad_x, y_off + depth, body_w, body_h, ch_l, ch_r)
		draw_colored_polygon(base_poly, bg_col.darkened(0.58))
		var base_loop := base_poly.duplicate()
		base_loop.append(base_poly[0])
		draw_polyline(base_loop, rim_col.darkened(0.38), 1.8, true)

		var face_col: Color = bg_col.lightened(0.14) if hovered_now else (bg_col.darkened(0.10) if pressed_now else bg_col)
		var face_poly := _hex_poly(pad_x, y_off, body_w, body_h, ch_l, ch_r)
		draw_colored_polygon(face_poly, face_col)

		var mid_y: float = y_off + body_h * 0.46
		var top_gloss := PackedVector2Array([
			Vector2(pad_x + 3.0, mid_y),
			Vector2(pad_x + ch_l + 1.0, y_off + 2.0),
			Vector2(pad_x + body_w - ch_r - 1.0, y_off + 2.0),
			Vector2(pad_x + body_w - 3.0, mid_y),
		])
		draw_colored_polygon(top_gloss, Color(1.0, 1.0, 1.0, 0.26 if selected_glow else 0.15))

		var bot_y: float = y_off + body_h * 0.56
		var bot_shade := PackedVector2Array([
			Vector2(pad_x + 4.0, bot_y),
			Vector2(pad_x + body_w - 4.0, bot_y),
			Vector2(pad_x + body_w - ch_r - 1.0, y_off + body_h - 2.0),
			Vector2(pad_x + ch_l + 1.0, y_off + body_h - 2.0),
		])
		draw_colored_polygon(bot_shade, Color(0.0, 0.02, 0.08, 0.28))

		var inner_poly := _hex_poly(pad_x + 5.0, y_off + 4.0, body_w - 10.0, body_h - 8.0, ch_l - 3.0, ch_r - 3.0)
		var inner_loop := inner_poly.duplicate()
		inner_loop.append(inner_poly[0])
		draw_polyline(inner_loop, Color(1.0, 1.0, 1.0, 0.24 if selected_glow else 0.12), 1.2, true)

		var cy: float = y_off + body_h * 0.5
		var chev_col := Color(1.0, 1.0, 1.0, 0.58 if selected_glow else 0.30)
		draw_polyline(PackedVector2Array([
			Vector2(pad_x + 12.0, cy - 6.0),
			Vector2(pad_x + 18.0, cy),
			Vector2(pad_x + 12.0, cy + 6.0),
		]), chev_col, 2.0, true)
		draw_polyline(PackedVector2Array([
			Vector2(pad_x + body_w - 14.0, cy - 6.0),
			Vector2(pad_x + body_w - 8.0, cy),
			Vector2(pad_x + body_w - 14.0, cy + 6.0),
		]), chev_col, 2.0, true)

		draw_line(
			Vector2(pad_x + ch_l + 6.0, y_off + 2.5),
			Vector2(pad_x + body_w - ch_r - 6.0, y_off + 2.5),
			Color(1.0, 1.0, 1.0, 0.78 if selected_glow else 0.42),
			2.0,
			true
		)
		var rim_loop := face_poly.duplicate()
		rim_loop.append(face_poly[0])
		var rim_w: float = 2.8 if (selected_glow or hovered_now) else 1.9
		var draw_rim: Color = rim_col.lightened(0.20) if hovered_now else rim_col
		draw_polyline(rim_loop, draw_rim, rim_w, true)


# ---------------------------------------------------------------- Pita heksagon (judul seksi)
class HexBanner extends Control:
	func _init() -> void:
		custom_minimum_size = Vector2(260, 36)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var ch: float = h * 0.5
		var outer := PackedVector2Array([Vector2(0, h * 0.5), Vector2(ch, 0), Vector2(w - ch, 0), Vector2(w, h * 0.5), Vector2(w - ch, h), Vector2(ch, h)])
		draw_colored_polygon(outer, Color(0.03, 0.12, 0.30, 0.94))
		var l1 := outer.duplicate()
		l1.append(outer[0])
		draw_polyline(l1, Color(0.30, 0.90, 1.0, 0.95), 3.0, true)
		var inner := PackedVector2Array([Vector2(8, h * 0.5), Vector2(ch + 2, 5), Vector2(w - ch - 2, 5), Vector2(w - 8, h * 0.5), Vector2(w - ch - 2, h - 5), Vector2(ch + 2, h - 5)])
		var l2 := inner.duplicate()
		l2.append(inner[0])
		draw_polyline(l2, Color(0.30, 0.90, 1.0, 0.30), 1.5, true)


# ---------------------------------------------------------------- Logo judul: sayap emas + mahkota
class WingedLogoArt extends Control:
	var _t: float = 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(420, 74)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var cx: float = size.x * 0.5
		var cy: float = size.y * 0.54
		var gold := Color(1.0, 0.80, 0.16)
		var gold_hi := Color(1.0, 0.94, 0.56)
		var orange := Color(1.0, 0.48, 0.08)
		for side in [-1.0, 1.0]:
			for wi in range(3):
				var y_off: float = -10.0 + float(wi) * 10.0
				var reach: float = 196.0 - float(wi) * 18.0
				var pts := PackedVector2Array([
					Vector2(cx + side * 112.0, cy + y_off - 4.0),
					Vector2(cx + side * reach, cy + y_off - 10.0),
					Vector2(cx + side * (reach - 14.0), cy + y_off + 2.0),
					Vector2(cx + side * 108.0, cy + y_off + 5.0),
				])
				draw_colored_polygon(pts, gold if wi == 0 else (orange if wi == 2 else gold_hi))
		var cr_y: float = cy - 30.0 + sin(_t * 2.8) * 1.5
		var crown := PackedVector2Array([
			Vector2(cx - 22.0, cr_y + 10.0),
			Vector2(cx - 28.0, cr_y - 4.0),
			Vector2(cx - 15.0, cr_y + 2.0),
			Vector2(cx, cr_y - 10.0),
			Vector2(cx + 15.0, cr_y + 2.0),
			Vector2(cx + 28.0, cr_y - 4.0),
			Vector2(cx + 22.0, cr_y + 10.0),
		])
		draw_colored_polygon(crown, gold)
		var crown_loop := crown.duplicate()
		crown_loop.append(crown[0])
		draw_polyline(crown_loop, gold_hi, 1.6, true)
		draw_circle(Vector2(cx, cy), 52.0, Color(0.18, 0.78, 1.0, 0.12))
