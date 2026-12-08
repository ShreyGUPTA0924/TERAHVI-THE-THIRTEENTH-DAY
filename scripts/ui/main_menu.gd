extends Control

const KOTHI_SCENE_PATH := "res://scenes/environment/rawat_kothi/rawat_kothi.tscn"

@onready var settings_menu: Control = $SettingsMenu
var _load_panel: PanelContainer
var _credits_panel: PanelContainer
var _continue_btn: Button
var _status_lbl: Label


func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_build_menu_ui()
	if settings_menu:
		settings_menu.back_requested.connect(func() -> void: _refresh_buttons())


func _build_menu_ui() -> void:
	var left_margin := MarginContainer.new()
	left_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	left_margin.add_theme_constant_override("margin_left", 72)
	left_margin.add_theme_constant_override("margin_top", 84)
	left_margin.add_theme_constant_override("margin_bottom", 60)
	add_child(left_margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	vbox.custom_minimum_size = Vector2(360, 0)
	left_margin.add_child(vbox)

	var title := Label.new()
	title.text = "TERAHVI"
	title.add_theme_font_size_override("font_size", 46)
	vbox.add_child(title)

	var sub := Label.new()
	sub.text = "THE THIRTEENTH DAY  ·  DEVGARH, NOV 2003"
	sub.add_theme_font_size_override("font_size", 14)
	sub.modulate = Color(0.82, 0.8, 0.76, 0.88)
	vbox.add_child(sub)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 24)
	vbox.add_child(spacer)

	_continue_btn = Button.new()
	_continue_btn.text = "Continue"
	_continue_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_continue_btn.pressed.connect(_on_continue)
	vbox.add_child(_continue_btn)

	var new_btn := Button.new()
	new_btn.text = "New Game"
	new_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	new_btn.pressed.connect(_on_new_game)
	vbox.add_child(new_btn)

	var load_btn := Button.new()
	load_btn.text = "Load Game"
	load_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	load_btn.pressed.connect(func() -> void:
		_refresh_load_panel()
		_load_panel.visible = true
		_credits_panel.visible = false
	)
	vbox.add_child(load_btn)

	var set_btn := Button.new()
	set_btn.text = "Settings"
	set_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	set_btn.pressed.connect(func() -> void:
		_load_panel.visible = false
		_credits_panel.visible = false
		settings_menu.open_menu()
	)
	vbox.add_child(set_btn)

	var cred_btn := Button.new()
	cred_btn.text = "Credits"
	cred_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	cred_btn.pressed.connect(func() -> void:
		_load_panel.visible = false
		_credits_panel.visible = not _credits_panel.visible
	)
	vbox.add_child(cred_btn)

	var exit_btn := Button.new()
	exit_btn.text = "Exit"
	exit_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	exit_btn.pressed.connect(func() -> void: get_tree().quit(0))
	vbox.add_child(exit_btn)

	_status_lbl = Label.new()
	_status_lbl.text = ""
	_status_lbl.modulate = Color(0.9, 0.75, 0.65, 1.0)
	vbox.add_child(_status_lbl)

	_build_load_panel()
	_build_credits_panel()
	_refresh_buttons()


func _refresh_buttons() -> void:
	if _continue_btn:
		_continue_btn.disabled = not SaveSystem.has_any_save()


func _on_new_game() -> void:
	GameState.reset_new_game()
	get_tree().change_scene_to_file(KOTHI_SCENE_PATH)


func _on_continue() -> void:
	var slot := SaveSystem.get_most_recent_slot()
	if slot.is_empty():
		_status_lbl.text = "No saved game found."
		return
	if SaveSystem.load_game(slot):
		get_tree().change_scene_to_file(KOTHI_SCENE_PATH)
	else:
		_status_lbl.text = "Unable to load save slot."


func _build_load_panel() -> void:
	_load_panel = PanelContainer.new()
	_load_panel.visible = false
	_load_panel.position = Vector2(480, 120)
	_load_panel.custom_minimum_size = Vector2(460, 320)
	add_child(_load_panel)
	_refresh_load_panel()


func _refresh_load_panel() -> void:
	for c in _load_panel.get_children():
		c.queue_free()
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_load_panel.add_child(vb)

	var hdr := Label.new()
	hdr.text = "LOAD SAVED GAME"
	vb.add_child(hdr)

	for slot in SaveSystem.SLOTS:
		var info := SaveSystem.get_slot_summary(slot)
		var b := Button.new()
		if not info.get("exists", false):
			b.text = "%s — [Empty]" % slot.to_upper()
			b.disabled = true
		elif info.get("corrupted", false) or info.get("incompatible", false):
			b.text = "%s — [Corrupted / Incompatible]" % slot.to_upper()
			b.disabled = true
		else:
			b.text = "%s — Day %d (%s) — %s" % [slot.to_upper(), info["day"], info["time_block"], info["location"]]
			b.pressed.connect(func() -> void:
				if SaveSystem.load_game(slot):
					get_tree().change_scene_to_file(KOTHI_SCENE_PATH)
			)
		vb.add_child(b)

	var close_b := Button.new()
	close_b.text = "Close"
	close_b.pressed.connect(func() -> void: _load_panel.visible = false)
	vb.add_child(close_b)


func _build_credits_panel() -> void:
	_credits_panel = PanelContainer.new()
	_credits_panel.visible = false
	_credits_panel.position = Vector2(480, 120)
	_credits_panel.custom_minimum_size = Vector2(460, 260)
	add_child(_credits_panel)

	var vb := VBoxContainer.new()
	_credits_panel.add_child(vb)
	var lbl := Label.new()
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.text = "TERAHVI: THE THIRTEENTH DAY\nPhase 1 — Rawat Kothi Shell\n\nEngine: Godot 4.7.2 Stable\nProvisional AI Voice Pipeline: edge-tts + FFmpeg\nPBR & Audio Pipeline: Original Procedural Assets\n\nAll cultural references to Kumaoni Aipan and rites remain strictly respectful and distinct from Rawat family fictional elements."
	vb.add_child(lbl)
	var close_b := Button.new()
	close_b.text = "Close"
	close_b.pressed.connect(func() -> void: _credits_panel.visible = false)
	vb.add_child(close_b)
