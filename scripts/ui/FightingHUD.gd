class_name FightingHUD
extends CanvasLayer
## Fighting HUD modern, futuristik, dan clean:
## HP bar P1 & P2, Energy meter, Nama karakter, Round timer, Combo counter, dan status M1.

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
var _combo_label: Label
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


func _process(_delta: float) -> void:
	if _telemetry_label and _p1:
		var st_name: String = _p1.state_machine.current_state_name if _p1.state_machine else "-"
		var buf_str: String = _p1.input_buffer.get_debug_summary()
		_telemetry_label.text = "M1 PROTOTYPE | FPS: %d | JATI STATE: %s | BUFFER: %s" % [
			Engine.get_frames_per_second(),
			st_name.to_upper(),
			buf_str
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
	top_margin.offset_bottom = 112.0
	top_margin.add_theme_constant_override("margin_left", 28)
	top_margin.add_theme_constant_override("margin_right", 28)
	top_margin.add_theme_constant_override("margin_top", 16)
	top_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top_margin)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 18)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_margin.add_child(hbox)

	# P1 Column
	var p1_box := VBoxContainer.new()
	p1_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p1_box.add_theme_constant_override("separation", 5)
	hbox.add_child(p1_box)

	_p1_name_label = Label.new()
	_p1_name_label.text = "JATI — The Wind Blade"
	_p1_name_label.add_theme_font_size_override("font_size", 16)
	p1_box.add_child(_p1_name_label)

	_p1_hp_bar = _make_bar(Color(0.14, 0.82, 0.68, 1.0), 22.0, false)
	p1_box.add_child(_p1_hp_bar)

	_p1_energy_bar = _make_bar(Color(0.95, 0.78, 0.24, 1.0), 10.0, false)
	p1_box.add_child(_p1_energy_bar)

	# Center Timer & Arena
	var center_box := VBoxContainer.new()
	center_box.custom_minimum_size = Vector2(116.0, 0.0)
	center_box.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_child(center_box)

	_timer_label = Label.new()
	_timer_label.text = "99"
	_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_timer_label.add_theme_font_size_override("font_size", 34)
	center_box.add_child(_timer_label)

	_arena_label = Label.new()
	_arena_label.text = "CANDI ARUNIKA"
	_arena_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_arena_label.add_theme_font_size_override("font_size", 11)
	_arena_label.modulate = Color(0.96, 0.80, 0.56, 0.9)
	center_box.add_child(_arena_label)

	# P2 Column
	var p2_box := VBoxContainer.new()
	p2_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p2_box.add_theme_constant_override("separation", 5)
	hbox.add_child(p2_box)

	_p2_name_label = Label.new()
	_p2_name_label.text = "ARCA LATIH — Training Sentinel"
	_p2_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_p2_name_label.add_theme_font_size_override("font_size", 16)
	p2_box.add_child(_p2_name_label)

	_p2_hp_bar = _make_bar(Color(0.88, 0.30, 0.24, 1.0), 22.0, true)
	p2_box.add_child(_p2_hp_bar)

	_p2_energy_bar = _make_bar(Color(0.95, 0.78, 0.24, 1.0), 10.0, true)
	p2_box.add_child(_p2_energy_bar)

	# Combo Counter (Left mid)
	_combo_label = Label.new()
	_combo_label.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	_combo_label.offset_left = 36.0
	_combo_label.offset_top = -40.0
	_combo_label.add_theme_font_size_override("font_size", 28)
	_combo_label.modulate = Color(1.0, 0.86, 0.32, 1.0)
	_combo_label.visible = false
	root.add_child(_combo_label)

	# Prototype Telemetry Bar (Bottom Center)
	_telemetry_label = Label.new()
	_telemetry_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_telemetry_label.offset_top = -30.0
	_telemetry_label.offset_bottom = -8.0
	_telemetry_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_telemetry_label.add_theme_font_size_override("font_size", 12)
	_telemetry_label.modulate = Color(0.85, 0.92, 0.95, 0.72)
	root.add_child(_telemetry_label)


func _make_bar(fill_color: Color, height: float, right_to_left: bool) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(0.0, height)
	bar.show_percentage = false
	bar.fill_mode = ProgressBar.FILL_END_TO_BEGIN if right_to_left else ProgressBar.FILL_BEGIN_TO_END

	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.08, 0.09, 0.14, 0.78)
	bg.border_color = Color(0.85, 0.88, 0.95, 0.35)
	bg.set_border_width_all(2)
	bg.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("background", bg)

	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("fill", fill)
	return bar
