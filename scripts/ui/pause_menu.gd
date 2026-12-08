extends Control

signal resume_requested
signal save_requested(slot_id: String)
signal load_requested(slot_id: String)
signal exit_to_menu_requested

@onready var settings_menu: Control = $SettingsMenu
var _slots_box: VBoxContainer
var _status_lbl: Label


func _ready() -> void:
	visible = false
	_build_ui()
	if settings_menu:
		settings_menu.back_requested.connect(func() -> void: _refresh_slots())


func open_pause() -> void:
	_refresh_slots()
	visible = true


func close_pause() -> void:
	if settings_menu:
		settings_menu.visible = false
	visible = false


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.03, 0.04, 0.78)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(540, 440)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	panel.add_child(margin)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	margin.add_child(vb)

	var title := Label.new()
	title.text = "PAUSED — RAWAT KOTHI"
	title.add_theme_font_size_override("font_size", 22)
	vb.add_child(title)

	var res_btn := Button.new()
	res_btn.text = "Resume"
	res_btn.pressed.connect(func() -> void:
		close_pause()
		resume_requested.emit()
	)
	vb.add_child(res_btn)

	var set_btn := Button.new()
	set_btn.text = "Settings & Accessibility"
	set_btn.pressed.connect(func() -> void:
		if settings_menu:
			settings_menu.open_menu()
	)
	vb.add_child(set_btn)

	var slots_hdr := Label.new()
	slots_hdr.text = "Save / Load Slots"
	vb.add_child(slots_hdr)

	_slots_box = VBoxContainer.new()
	_slots_box.add_theme_constant_override("separation", 6)
	vb.add_child(_slots_box)

	_status_lbl = Label.new()
	_status_lbl.text = ""
	vb.add_child(_status_lbl)

	var mm_btn := Button.new()
	mm_btn.text = "Return to Main Menu"
	mm_btn.pressed.connect(func() -> void:
		close_pause()
		exit_to_menu_requested.emit()
	)
	vb.add_child(mm_btn)

	var quit_btn := Button.new()
	quit_btn.text = "Exit Game"
	quit_btn.pressed.connect(func() -> void: get_tree().quit(0))
	vb.add_child(quit_btn)

	move_child(settings_menu, get_child_count() - 1)


func _refresh_slots() -> void:
	if not _slots_box:
		return
	for c in _slots_box.get_children():
		c.queue_free()
	for slot in ["slot_1", "slot_2", "slot_3"]:
		var row := HBoxContainer.new()
		var info := SaveSystem.get_slot_summary(slot)
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if info.get("exists", false) and not info.get("corrupted", false):
			lbl.text = "%s: Day %d (%s)" % [slot.to_upper(), info["day"], info["time_block"]]
		else:
			lbl.text = "%s: Empty" % slot.to_upper()
		row.add_child(lbl)

		var sb := Button.new()
		sb.text = "Save"
		sb.pressed.connect(func() -> void:
			save_requested.emit(slot)
			_status_lbl.text = "Saved to " + slot.to_upper()
			_refresh_slots()
		)
		row.add_child(sb)

		var lb := Button.new()
		lb.text = "Load"
		lb.disabled = not (info.get("exists", false) and not info.get("corrupted", false))
		lb.pressed.connect(func() -> void:
			load_requested.emit(slot)
		)
		row.add_child(lb)
		_slots_box.add_child(row)
