extends Control

signal back_requested

var _status_label: Label
var _waiting_remap_action: String = ""
var _remap_buttons: Dictionary = {}


func _ready() -> void:
	visible = false
	_build_ui()


func open_menu() -> void:
	_build_ui()
	visible = true


func _build_ui() -> void:
	for c in get_children():
		c.queue_free()
	_remap_buttons.clear()

	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.05, 0.06, 0.92)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(760, 560)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	panel.add_child(margin)

	var root_box := VBoxContainer.new()
	root_box.add_theme_constant_override("separation", 10)
	margin.add_child(root_box)

	var title := Label.new()
	title.text = "SETTINGS & ACCESSIBILITY"
	title.add_theme_font_size_override("font_size", 22)
	root_box.add_child(title)

	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_box.add_child(tabs)

	tabs.add_child(_build_graphics_tab())
	tabs.add_child(_build_audio_tab())
	tabs.add_child(_build_accessibility_tab())

	_status_label = Label.new()
	_status_label.text = "Changes apply immediately and persist across sessions."
	root_box.add_child(_status_label)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	root_box.add_child(btn_row)

	var save_btn := Button.new()
	save_btn.text = "Save & Apply"
	save_btn.pressed.connect(func() -> void:
		SettingsManager.apply_all_settings()
		SettingsManager.save_settings()
		_status_label.text = "Settings saved."
	)
	btn_row.add_child(save_btn)

	var back_btn := Button.new()
	back_btn.text = "Back"
	back_btn.pressed.connect(func() -> void:
		SettingsManager.save_settings()
		visible = false
		back_requested.emit()
	)
	btn_row.add_child(back_btn)


func _build_graphics_tab() -> Control:
	var scroll := ScrollContainer.new()
	scroll.name = "Graphics"
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(vb)

	var preset_row := HBoxContainer.new()
	var p_lbl := Label.new()
	p_lbl.text = "Quality Preset:"
	p_lbl.custom_minimum_size = Vector2(220, 0)
	preset_row.add_child(p_lbl)
	for p in ["low", "medium", "high"]:
		var b := Button.new()
		b.text = p.capitalize()
		b.pressed.connect(func() -> void:
			SettingsManager.apply_preset(p)
			SettingsManager.save_settings()
			_build_ui()
			visible = true
		)
		preset_row.add_child(b)
	vb.add_child(preset_row)

	var res_opt := OptionButton.new()
	res_opt.add_item("1280 x 720 (HD)", 0)
	res_opt.add_item("1600 x 900", 1)
	res_opt.add_item("1920 x 1080 (Full HD)", 2)
	res_opt.selected = SettingsManager.resolution_index
	res_opt.item_selected.connect(func(idx: int) -> void:
		SettingsManager.resolution_index = idx
		SettingsManager.apply_all_settings()
	)
	vb.add_child(_row("Resolution", res_opt))

	vb.add_child(_slider_row("Resolution Scale", 0.65, 1.0, 0.05, SettingsManager.resolution_scale, func(v: float) -> void:
		SettingsManager.resolution_scale = v
		SettingsManager.apply_all_settings()
	))

	var fs_chk := CheckButton.new()
	fs_chk.button_pressed = SettingsManager.fullscreen
	fs_chk.toggled.connect(func(on: bool) -> void:
		SettingsManager.fullscreen = on
		SettingsManager.apply_all_settings()
	)
	vb.add_child(_row("Fullscreen Mode", fs_chk))

	var vs_chk := CheckButton.new()
	vs_chk.button_pressed = SettingsManager.vsync
	vs_chk.toggled.connect(func(on: bool) -> void:
		SettingsManager.vsync = on
		SettingsManager.apply_all_settings()
	)
	vb.add_child(_row("VSync", vs_chk))

	vb.add_child(_quality_opt("Shadow Quality", SettingsManager.shadow_quality, func(i: int) -> void:
		SettingsManager.shadow_quality = i
		SettingsManager.apply_all_settings()
	))
	vb.add_child(_quality_opt("Texture Quality", SettingsManager.texture_quality, func(i: int) -> void:
		SettingsManager.texture_quality = i
		SettingsManager.apply_all_settings()
	))
	vb.add_child(_quality_opt("Fog Quality", SettingsManager.fog_quality, func(i: int) -> void:
		SettingsManager.fog_quality = i
		SettingsManager.apply_all_settings()
	))

	var pp_chk := CheckButton.new()
	pp_chk.button_pressed = SettingsManager.post_processing
	pp_chk.toggled.connect(func(on: bool) -> void:
		SettingsManager.post_processing = on
		SettingsManager.apply_all_settings()
	)
	vb.add_child(_row("Bodycam Optics / Post-Processing", pp_chk))

	var aa_chk := CheckButton.new()
	aa_chk.button_pressed = SettingsManager.anti_aliasing > 0
	aa_chk.toggled.connect(func(on: bool) -> void:
		SettingsManager.anti_aliasing = 1 if on else 0
		SettingsManager.apply_all_settings()
	)
	vb.add_child(_row("Anti-Aliasing (FXAA)", aa_chk))

	return scroll


func _build_audio_tab() -> Control:
	var scroll := ScrollContainer.new()
	scroll.name = "Audio"
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(vb)

	vb.add_child(_slider_row("Master Volume", 0.0, 1.0, 0.05, SettingsManager.master_volume, func(v: float) -> void:
		SettingsManager.master_volume = v
		SettingsManager.apply_all_settings()
	))
	vb.add_child(_slider_row("Music Volume", 0.0, 1.0, 0.05, SettingsManager.music_volume, func(v: float) -> void:
		SettingsManager.music_volume = v
		SettingsManager.apply_all_settings()
	))
	vb.add_child(_slider_row("Environment Volume", 0.0, 1.0, 0.05, SettingsManager.environment_volume, func(v: float) -> void:
		SettingsManager.environment_volume = v
		SettingsManager.apply_all_settings()
	))
	vb.add_child(_slider_row("Dialogue Volume", 0.0, 1.0, 0.05, SettingsManager.dialogue_volume, func(v: float) -> void:
		SettingsManager.dialogue_volume = v
		SettingsManager.apply_all_settings()
	))
	vb.add_child(_slider_row("Effects Volume", 0.0, 1.0, 0.05, SettingsManager.effects_volume, func(v: float) -> void:
		SettingsManager.effects_volume = v
		SettingsManager.apply_all_settings()
	))
	return scroll


func _build_accessibility_tab() -> Control:
	var scroll := ScrollContainer.new()
	scroll.name = "Accessibility & Controls"
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(vb)

	vb.add_child(_slider_row("Mouse Sensitivity", 0.0006, 0.005, 0.0002, SettingsManager.mouse_sensitivity, func(v: float) -> void:
		SettingsManager.mouse_sensitivity = v
		SettingsManager.apply_all_settings()
	))
	vb.add_child(_slider_row("Field of View (FOV)", 75.0, 95.0, 1.0, SettingsManager.fov, func(v: float) -> void:
		SettingsManager.fov = v
		SettingsManager.apply_all_settings()
	))
	vb.add_child(_slider_row("Head Bob Intensity", 0.0, 1.0, 0.05, SettingsManager.head_bob, func(v: float) -> void:
		SettingsManager.head_bob = v
		SettingsManager.apply_all_settings()
	))
	vb.add_child(_slider_row("Camera Sway Intensity", 0.0, 1.0, 0.05, SettingsManager.camera_sway, func(v: float) -> void:
		SettingsManager.camera_sway = v
		SettingsManager.apply_all_settings()
	))

	var mb_chk := CheckButton.new()
	mb_chk.button_pressed = SettingsManager.motion_blur
	mb_chk.toggled.connect(func(on: bool) -> void:
		SettingsManager.motion_blur = on
		SettingsManager.apply_all_settings()
	)
	vb.add_child(_row("Motion Blur", mb_chk))

	var sub_chk := CheckButton.new()
	sub_chk.button_pressed = SettingsManager.subtitles_enabled
	sub_chk.toggled.connect(func(on: bool) -> void:
		SettingsManager.subtitles_enabled = on
		SettingsManager.apply_all_settings()
	)
	vb.add_child(_row("Subtitles", sub_chk))

	vb.add_child(_slider_row("Subtitle Text Size", 14.0, 26.0, 1.0, float(SettingsManager.subtitle_size), func(v: float) -> void:
		SettingsManager.subtitle_size = int(v)
		SettingsManager.apply_all_settings()
	))

	var ret_chk := CheckButton.new()
	ret_chk.button_pressed = SettingsManager.reticle_visible
	ret_chk.toggled.connect(func(on: bool) -> void:
		SettingsManager.reticle_visible = on
		SettingsManager.apply_all_settings()
	)
	vb.add_child(_row("Subtle Reticle Dot", ret_chk))

	vb.add_child(_slider_row("Prompt Text Size", 12.0, 22.0, 1.0, float(SettingsManager.prompt_size), func(v: float) -> void:
		SettingsManager.prompt_size = int(v)
		SettingsManager.apply_all_settings()
	))

	var sep := Label.new()
	sep.text = "--- Keyboard Controls (Click to Remap) ---"
	vb.add_child(sep)

	for act in SettingsManager.REMAPPABLE_ACTIONS:
		var b := Button.new()
		b.text = SettingsManager.get_action_key_label(act)
		b.custom_minimum_size = Vector2(140, 0)
		b.pressed.connect(func() -> void:
			_waiting_remap_action = act
			b.text = "[Press Key]"
			_status_label.text = "Press a new key for %s..." % act
		)
		_remap_buttons[act] = b
		vb.add_child(_row(act.replace("_", " ").capitalize(), b))

	return scroll


func _unhandled_key_input(event: InputEvent) -> void:
	if _waiting_remap_action.is_empty():
		return
	if event is InputEventKey and event.pressed:
		var kev := event as InputEventKey
		var code: Key = kev.physical_keycode if kev.physical_keycode != KEY_NONE else kev.keycode
		if code != KEY_ESCAPE:
			SettingsManager.remap_action_key(_waiting_remap_action, code)
		if _remap_buttons.has(_waiting_remap_action):
			_remap_buttons[_waiting_remap_action].text = SettingsManager.get_action_key_label(_waiting_remap_action)
		_status_label.text = "Updated key binding."
		_waiting_remap_action = ""
		get_viewport().set_input_as_handled()


func _row(lbl_text: String, ctrl: Control) -> HBoxContainer:
	var hb := HBoxContainer.new()
	var l := Label.new()
	l.text = lbl_text
	l.custom_minimum_size = Vector2(260, 0)
	hb.add_child(l)
	ctrl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(ctrl)
	return hb


func _slider_row(lbl_text: String, mn: float, mx: float, stp: float, val: float, cb: Callable) -> HBoxContainer:
	var s := HSlider.new()
	s.min_value = mn
	s.max_value = mx
	s.step = stp
	s.value = val
	s.value_changed.connect(cb)
	return _row(lbl_text, s)


func _quality_opt(lbl_text: String, current_val: int, cb: Callable) -> HBoxContainer:
	var o := OptionButton.new()
	o.add_item("Low", 0)
	o.add_item("Medium", 1)
	o.add_item("High", 2)
	o.selected = clampi(current_val, 0, 2)
	o.item_selected.connect(cb)
	return _row(lbl_text, o)
