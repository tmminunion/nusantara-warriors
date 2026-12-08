class_name AdventureHUD
extends CanvasLayer
## HUD Petualangan The Cup Tip ala Super Mario:
## Hati HP, Status Shield, Nama World, Koin, Skor, Timer, Callout, & Layar Stage Clear / Retry.

signal retry_requested
signal next_stage_requested

var _hearts_label: Label
var _stage_label: Label
var _coins_label: Label
var _score_label: Label
var _timer_label: Label
var _callout_label: Label
var _callout_timer: float = 0.0
var _overlay_panel: PanelContainer
var _overlay_title: Label
var _overlay_sub: Label
var _next_btn: Button
var _retry_btn: Button


func _ready() -> void:
	_build_hud()


func update_hearts(hp: int, max_hp: int, has_shield: bool) -> void:
	var hearts: String = ""
	for i in range(max_hp):
		hearts += "♥ " if i < hp else "♡ "
	if has_shield:
		hearts += " [SHIELD]"
	if _hearts_label:
		_hearts_label.text = hearts.strip_edges()


func update_stage(stage_title: String) -> void:
	if _stage_label:
		_stage_label.text = stage_title


func update_stats(coins: int, score: int, time_left: int) -> void:
	if _coins_label:
		_coins_label.text = "KOIN: %02d" % coins
	if _score_label:
		_score_label.text = "SKOR: %06d" % score
	if _timer_label:
		_timer_label.text = "WAKTU: %03d" % time_left


func show_callout(text_val: String, color: Color, duration: float = 1.2) -> void:
	if _callout_label == null:
		return
	_callout_label.text = text_val
	_callout_label.modulate = color
	_callout_label.visible = true
	_callout_timer = duration


func show_overlay(title: String, subtitle: String, show_next: bool) -> void:
	if _overlay_panel == null:
		return
	_overlay_title.text = title
	_overlay_sub.text = subtitle
	_next_btn.visible = show_next
	_overlay_panel.visible = true


func hide_overlay() -> void:
	if _overlay_panel:
		_overlay_panel.visible = false


func _process(delta: float) -> void:
	if _callout_timer > 0.0:
		_callout_timer -= delta
		if _callout_timer <= 0.0 and _callout_label:
			_callout_label.visible = false


func _build_hud() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var top := MarginContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_bottom = 86.0
	top.add_theme_constant_override("margin_left", 22)
	top.add_theme_constant_override("margin_right", 22)
	top.add_theme_constant_override("margin_top", 14)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top)

	var hbox := HBoxContainer.new()
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(hbox)

	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(left_col)

	_stage_label = Label.new()
	_stage_label.text = "WORLD 1-1: PULAU TEMBAGA"
	_stage_label.add_theme_font_size_override("font_size", 16)
	_stage_label.modulate = Color(1.0, 0.92, 0.62)
	left_col.add_child(_stage_label)

	_hearts_label = Label.new()
	_hearts_label.text = "♥ ♥ ♥"
	_hearts_label.add_theme_font_size_override("font_size", 24)
	_hearts_label.modulate = Color(1.0, 0.34, 0.42)
	left_col.add_child(_hearts_label)

	var right_col := HBoxContainer.new()
	right_col.add_theme_constant_override("separation", 18)
	right_col.alignment = BoxContainer.ALIGNMENT_END
	right_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(right_col)

	_coins_label = _make_pill("KOIN: 00", Color(1.0, 0.84, 0.22))
	_score_label = _make_pill("SKOR: 000000", Color(0.45, 0.94, 1.0))
	_timer_label = _make_pill("WAKTU: 180", Color(1.0, 1.0, 1.0))
	right_col.add_child(_coins_label)
	right_col.add_child(_score_label)
	right_col.add_child(_timer_label)

	_callout_label = Label.new()
	_callout_label.set_anchors_preset(Control.PRESET_CENTER)
	_callout_label.offset_left = -280.0
	_callout_label.offset_right = 280.0
	_callout_label.offset_top = -100.0
	_callout_label.offset_bottom = -30.0
	_callout_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_callout_label.add_theme_font_size_override("font_size", 36)
	_callout_label.visible = false
	root.add_child(_callout_label)

	_overlay_panel = PanelContainer.new()
	_overlay_panel.set_anchors_preset(Control.PRESET_CENTER)
	_overlay_panel.offset_left = -220.0
	_overlay_panel.offset_right = 220.0
	_overlay_panel.offset_top = -100.0
	_overlay_panel.offset_bottom = 100.0
	var psb := StyleBoxFlat.new()
	psb.bg_color = Color(0.05, 0.09, 0.16, 0.92)
	psb.border_color = Color(1.0, 0.78, 0.22, 0.95)
	psb.set_border_width_all(3)
	psb.set_corner_radius_all(18)
	psb.set_content_margin_all(20)
	_overlay_panel.add_theme_stylebox_override("panel", psb)
	_overlay_panel.visible = false
	root.add_child(_overlay_panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 12)
	_overlay_panel.add_child(vbox)

	_overlay_title = Label.new()
	_overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_overlay_title.add_theme_font_size_override("font_size", 28)
	_overlay_title.modulate = Color(1.0, 0.86, 0.28)
	vbox.add_child(_overlay_title)

	_overlay_sub = Label.new()
	_overlay_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_overlay_sub.add_theme_font_size_override("font_size", 15)
	vbox.add_child(_overlay_sub)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 14)
	vbox.add_child(btn_row)

	_next_btn = _make_btn("STAGE BERIKUTNYA", Color(0.12, 0.78, 0.54))
	_next_btn.pressed.connect(func() -> void: next_stage_requested.emit())
	btn_row.add_child(_next_btn)

	_retry_btn = _make_btn("MAIN LAGI", Color(0.92, 0.46, 0.16))
	_retry_btn.pressed.connect(func() -> void: retry_requested.emit())
	btn_row.add_child(_retry_btn)


func _make_pill(txt: String, col: Color) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 16)
	l.modulate = col
	return l


func _make_btn(txt: String, col: Color) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(155.0, 44.0)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 14)
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.border_color = Color(1, 1, 1, 0.75)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	b.add_theme_stylebox_override("normal", sb)
	return b
