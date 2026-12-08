extends Control

signal choice_selected(choice_name: String)
signal closed

var _status_lbl: Label
var _dev_btn: Button


func _ready() -> void:
	visible = false
	_build_ui()


func open_prompt() -> void:
	_refresh()
	visible = true


func close_prompt() -> void:
	visible = false
	closed.emit()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.02, 0.03, 0.68)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(520, 310)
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

	var hdr := Label.new()
	hdr.text = "THE DEHLEEZ — WOODEN THRESHOLD"
	hdr.add_theme_font_size_override("font_size", 19)
	vb.add_child(hdr)

	var desc := Label.new()
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.text = "The Rawat family rule: announce your name before stepping across the threshold at night."
	vb.add_child(desc)

	var b_aarav := Button.new()
	b_aarav.text = 'Announce "Aarav"'
	b_aarav.pressed.connect(func() -> void: _pick("AARAV"))
	vb.add_child(b_aarav)

	var b_silent := Button.new()
	b_silent.text = "Remain Silent"
	b_silent.pressed.connect(func() -> void: _pick("SILENT"))
	vb.add_child(b_silent)

	_dev_btn = Button.new()
	_dev_btn.text = 'Announce "Dev" [Locked until truth discovered]'
	_dev_btn.pressed.connect(func() -> void: _pick("DEV"))
	vb.add_child(_dev_btn)

	_status_lbl = Label.new()
	_status_lbl.text = ""
	vb.add_child(_status_lbl)

	var cancel_b := Button.new()
	cancel_b.text = "Step Back [Esc]"
	cancel_b.pressed.connect(close_prompt)
	vb.add_child(cancel_b)


func _refresh() -> void:
	_dev_btn.disabled = not DehleezSystem.dev_unlocked
	_dev_btn.text = 'Announce "Dev"' if DehleezSystem.dev_unlocked else 'Announce "Dev" [Locked]'
	var prev := DehleezSystem.get_last_choice(GameState.current_day)
	_status_lbl.text = "Saved for Day %d: %s" % [GameState.current_day, prev if not prev.is_empty() else "None yet"]


func _pick(choice: String) -> void:
	DehleezSystem.record_choice(GameState.current_day, choice)
	_refresh()
	choice_selected.emit(choice)
	close_prompt()
