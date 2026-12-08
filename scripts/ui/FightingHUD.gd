class_name FightingHUD
extends CanvasLayer
## Fighting HUD modern & clean:
## HP bar P1 & P2, Energy meter, Nama karakter, Round timer, AI Difficulty toggle,
## Combo counter, Callout (FIGHT! / PERFECT GUARD!), dan overlay K.O. + REMATCH.

signal rematch_requested
signal difficulty_cycled

var _p1: FighterController
var _p2: FighterController

var _p1_name_label: Label
var _p2_name_label: Label
var _p1_hp_bar: ProgressBar
var _p2_hp_bar: ProgressBar
var _p1_energy_bar: ProgressBar
var _p2_energy_bar: ProgressBar
var _timer_label: Label
var _arena_label: Label
var _ai_diff_btn: Button
var _combo_label: Label
var _callout_label: Label
var _callout_timer: float = 0.0
var _result_panel: PanelContainer
var _result_label: Label
var _telemetry_label: Label


func _ready() -> void:
	_build_hud()


func bind_fighters(p1: FighterController, p2: FighterController) -> void:
	_p1 = p1
	_p2 = p2
	if _p1:
		_p1_name_label.text = "%s — %s" % [_p1.fighter_data.display_name, _p1.fighter_data.title]
		_p1_hp_bar.max_value = _p1.fighter_data.max_hp
		_p1_hp_bar.value = _p1.current_hp
		_p1_energy_bar.max_value = _p1.fighter_data.max_energy
		_p1_energy_bar.value = _p1.current_energy
		_p1.hp_changed.connect(_on_p1_hp_changed)
		_p1.energy_changed.connect(_on_p1_energy_changed)
	if _p2:
		_p2_name_label.text = "%s — %s" % [_p2.fighter_data.display_name, _p2.fighter_data.title]
		_p2_hp_bar.max_value = _p2.fighter_data.max_hp
		_p2_hp_bar.value = _p2.current_hp
		_p2_energy_bar.max_value = _p2.fighter_data.max_energy
		_p2_energy_bar.value = _p2.current_energy
		_p2.hp_changed.connect(_on_p2_hp_changed)
		_p2.energy_changed.connect(_on_p2_energy_changed)


func set_arena_label(text_val: String) -> void:
	if _arena_label:
		_arena_label.text = text_val


func set_ai_difficulty_label(diff_name: String) -> void:
	if _ai_diff_btn:
		_ai_diff_btn.text = "AI: %s" % diff_name


func update_timer(seconds_left: int) -> void:
	if _timer_label:
		_timer_label.text = "%02d" % seconds_left


func update_combo(hit_count: int) -> void:
	if _combo_label == null:
		return
	if hit_count >= 2:
		_combo_label.text = "%d HIT COMBO!" % hit_count
		_combo_label.visible = true
	else:
		_combo_label.visible = false


func show_callout(text_val: String, color: Color, duration: float = 0.9) -> void:
	if _callout_label == null:
		return
	_callout_label.text = text_val
	_callout_label.modulate = color
	_callout_label.visible = true
	_callout_timer = duration


func show_match_result(title_text: String, accent_color: Color) -> void:
	if _result_panel == null or _result_label == null:
		return
	_result_label.text = title_text
	_result_label.modulate = accent_color
	_result_panel.visible = true


func hide_match_result() -> void:
	if _result_panel:
		_result_panel.visible = false


func _process(delta: float) -> void:
	if _callout_timer > 0.0:
		_callout_timer -= delta
		if _callout_timer <= 0.0 and _callout_label:
			_callout_label.visible = false

	if _telemetry_label and _p1 and _p2:
		var p1_st: String = _p1.state_machine.current_state_name if _p1.state_machine else "-"
		var p2_st: String = _p2.state_machine.current_state_name if _p2.state_machine else "-"
		_telemetry_label.text = "FPS: %d | JATI: %s | AI: %s" % [
			Engine.get_frames_per_second(),
			p1_st.to_upper(),
			p2_st.to_upper()
		]


func _on_p1_hp_changed(cur: float, max_v: float) -> void:
	_p1_hp_bar.max_value = max_v
	_p1_hp_bar.value = cur


func _on_p2_hp_changed(cur: float, max_v: float) -> void:
	_p2_hp_bar.max_value = max_v
	_p2_hp_bar.value = cur


func _on_p1_energy_changed(cur: float, max_v: float) -> void:
	_p1_energy_bar.max_value = max_v
	_p1_energy_bar.value = cur


func _on_p2_energy_changed(cur: float, max_v: float) -> void:
	_p2_energy_bar.max_value = max_v
	_p2_energy_bar.value = cur


func _build_hud() -> void:
	var root := Control.new()
	root.name = "HUDRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# Top bar container
	var top_margin := MarginContainer.new()
	top_margin.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_margin.offset_bottom = 128.0
	top_margin.add_theme_constant_override("margin_left", 24)
	top_margin.add_theme_constant_override("margin_right", 24)
	top_margin.add_theme_constant_override("margin_top", 14)
	top_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top_margin)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 16)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_margin.add_child(hbox)

	# P1 Column
	var p1_box := VBoxContainer.new()
	p1_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p1_box.add_theme_constant_override("separation", 5)
	p1_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(p1_box)

	_p1_name_label = Label.new()
	_p1_name_label.text = "JATI — The Wind Blade"
	_p1_name_label.add_theme_font_size_override("font_size", 15)
	p1_box.add_child(_p1_name_label)

	_p1_hp_bar = _make_bar(Color(0.14, 0.84, 0.70, 1.0), 22.0, false)
	p1_box.add_child(_p1_hp_bar)

	_p1_energy_bar = _make_bar(Color(0.96, 0.78, 0.22, 1.0), 10.0, false)
	p1_box.add_child(_p1_energy_bar)

	# Center Timer, Arena & AI Toggle
	var center_box := VBoxContainer.new()
	center_box.custom_minimum_size = Vector2(130.0, 0.0)
	center_box.alignment = BoxContainer.ALIGNMENT_CENTER
	center_box.add_theme_constant_override("separation", 2)
	hbox.add_child(center_box)

	_timer_label = Label.new()
	_timer_label.text = "99"
	_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_timer_label.add_theme_font_size_override("font_size", 32)
	center_box.add_child(_timer_label)

	_arena_label = Label.new()
	_arena_label.text = "CANDI ARUNIKA"
	_arena_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_arena_label.add_theme_font_size_override("font_size", 10)
	_arena_label.modulate = Color(0.96, 0.80, 0.56, 0.9)
	center_box.add_child(_arena_label)

	_ai_diff_btn = Button.new()
	_ai_diff_btn.text = "AI: NORMAL"
	_ai_diff_btn.focus_mode = Control.FOCUS_NONE
	_ai_diff_btn.add_theme_font_size_override("font_size", 11)
	var pill_sb := StyleBoxFlat.new()
	pill_sb.bg_color = Color(0.08, 0.12, 0.20, 0.82)
	pill_sb.border_color = Color(0.95, 0.78, 0.30, 0.75)
	pill_sb.set_border_width_all(1)
	pill_sb.set_corner_radius_all(8)
	_ai_diff_btn.add_theme_stylebox_override("normal", pill_sb)
	_ai_diff_btn.pressed.connect(func() -> void: difficulty_cycled.emit())
	center_box.add_child(_ai_diff_btn)

	# P2 Column
	var p2_box := VBoxContainer.new()
	p2_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p2_box.add_theme_constant_override("separation", 5)
	p2_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(p2_box)

	_p2_name_label = Label.new()
	_p2_name_label.text = "ARCA LATIH — AI Sentinel"
	_p2_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_p2_name_label.add_theme_font_size_override("font_size", 15)
	p2_box.add_child(_p2_name_label)

	_p2_hp_bar = _make_bar(Color(0.90, 0.28, 0.22, 1.0), 22.0, true)
	p2_box.add_child(_p2_hp_bar)

	_p2_energy_bar = _make_bar(Color(0.96, 0.78, 0.22, 1.0), 10.0, true)
	p2_box.add_child(_p2_energy_bar)

	# Combo Counter (Left mid)
	_combo_label = Label.new()
	_combo_label.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	_combo_label.offset_left = 36.0
	_combo_label.offset_top = -54.0
	_combo_label.add_theme_font_size_override("font_size", 28)
	_combo_label.modulate = Color(1.0, 0.86, 0.32, 1.0)
	_combo_label.visible = false
	root.add_child(_combo_label)

	# Center Callout (FIGHT! / PERFECT GUARD!)
	_callout_label = Label.new()
	_callout_label.set_anchors_preset(Control.PRESET_CENTER)
	_callout_label.offset_left = -220.0
	_callout_label.offset_right = 220.0
	_callout_label.offset_top = -90.0
	_callout_label.offset_bottom = -30.0
	_callout_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_callout_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_callout_label.add_theme_font_size_override("font_size", 42)
	_callout_label.visible = false
	root.add_child(_callout_label)

	# Match Result Overlay + Rematch Button
	_result_panel = PanelContainer.new()
	_result_panel.set_anchors_preset(Control.PRESET_CENTER)
	_result_panel.offset_left = -210.0
	_result_panel.offset_right = 210.0
	_result_panel.offset_top = -84.0
	_result_panel.offset_bottom = 84.0
	var r_sb := StyleBoxFlat.new()
	r_sb.bg_color = Color(0.05, 0.08, 0.14, 0.90)
	r_sb.border_color = Color(0.95, 0.78, 0.32, 0.90)
	r_sb.set_border_width_all(3)
	r_sb.set_corner_radius_all(16)
	r_sb.set_content_margin_all(20)
	_result_panel.add_theme_stylebox_override("panel", r_sb)
	_result_panel.visible = false
	root.add_child(_result_panel)

	var r_vbox := VBoxContainer.new()
	r_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	r_vbox.add_theme_constant_override("separation", 14)
	_result_panel.add_child(r_vbox)

	_result_label = Label.new()
	_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_label.add_theme_font_size_override("font_size", 26)
	r_vbox.add_child(_result_label)

	var rematch_btn := Button.new()
	rematch_btn.text = "REMATCH"
	rematch_btn.custom_minimum_size = Vector2(180.0, 48.0)
	rematch_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rematch_btn.focus_mode = Control.FOCUS_NONE
	rematch_btn.add_theme_font_size_override("font_size", 18)
	var btn_sb := StyleBoxFlat.new()
	btn_sb.bg_color = Color(0.14, 0.72, 0.64, 0.95)
	btn_sb.border_color = Color(1.0, 0.92, 0.56, 1.0)
	btn_sb.set_border_width_all(2)
	btn_sb.set_corner_radius_all(12)
	rematch_btn.add_theme_stylebox_override("normal", btn_sb)
	rematch_btn.pressed.connect(func() -> void: rematch_requested.emit())
	r_vbox.add_child(rematch_btn)

	# Telemetry Bar (Bottom Center)
	_telemetry_label = Label.new()
	_telemetry_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_telemetry_label.offset_top = -26.0
	_telemetry_label.offset_bottom = -6.0
	_telemetry_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_telemetry_label.add_theme_font_size_override("font_size", 11)
	_telemetry_label.modulate = Color(0.85, 0.92, 0.95, 0.68)
	root.add_child(_telemetry_label)


func _make_bar(fill_color: Color, height: float, right_to_left: bool) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(0.0, height)
	bar.show_percentage = false
	bar.fill_mode = ProgressBar.FILL_END_TO_BEGIN if right_to_left else ProgressBar.FILL_BEGIN_TO_END

	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.08, 0.09, 0.14, 0.80)
	bg.border_color = Color(0.85, 0.88, 0.95, 0.35)
	bg.set_border_width_all(2)
	bg.set_corner_radius_all(5)
	bar.add_theme_stylebox_override("background", bg)

	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("fill", fill)
	return bar
