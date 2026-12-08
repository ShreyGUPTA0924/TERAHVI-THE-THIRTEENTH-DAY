extends Control

signal closed

var _journal_text: RichTextLabel
var _clues_text: RichTextLabel
var _obj_text: RichTextLabel
var _map_label: Label
var _photo_status: Label


func _ready() -> void:
	visible = false
	_build_ui()


func open_ledger() -> void:
	_refresh()
	visible = true


func close_ledger() -> void:
	visible = false
	closed.emit()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.04, 0.03, 0.78)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	# Restrained warm paper-inspired notebook panel
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(780, 520)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.86, 0.82, 0.74, 1.0)
	style.border_color = Color(0.28, 0.22, 0.16, 1.0)
	style.set_border_width_all(3)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	margin.add_child(vb)

	var title := Label.new()
	title.text = "HOUSE LEDGER — RAWAT KOTHI, DEVGARH"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.14, 0.11, 0.09, 1.0))
	vb.add_child(title)

	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(tabs)

	# Tab 1: Journal
	_journal_text = RichTextLabel.new()
	_journal_text.name = "Journal"
	_journal_text.add_theme_color_override("default_color", Color(0.14, 0.11, 0.09, 1.0))
	tabs.add_child(_journal_text)

	# Tab 2: Clues & Evidence
	_clues_text = RichTextLabel.new()
	_clues_text.name = "Clues & Evidence"
	_clues_text.add_theme_color_override("default_color", Color(0.14, 0.11, 0.09, 1.0))
	tabs.add_child(_clues_text)

	# Tab 3: Photographs
	var photo_box := VBoxContainer.new()
	photo_box.name = "Photographs"
	var photo_rect := TextureRect.new()
	photo_rect.custom_minimum_size = Vector2(300, 300)
	photo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists("res://assets/textures/props/family_photo_1986.png"):
		photo_rect.texture = load("res://assets/textures/props/family_photo_1986.png")
	photo_box.add_child(photo_rect)
	_photo_status = Label.new()
	_photo_status.add_theme_color_override("font_color", Color(0.14, 0.11, 0.09, 1.0))
	_photo_status.text = "Devgarh — Aug 1986. Archived in House Ledger."
	photo_box.add_child(_photo_status)
	var inspect_p_btn := Button.new()
	inspect_p_btn.text = "Examine Photograph Closely"
	inspect_p_btn.pressed.connect(func() -> void:
		BehaviourTracker.record_photo_revisit()
		_photo_status.text = "Inspected closely (%d times). Two silhouettes stand in the aangan." % BehaviourTracker.photo_1986_revisits
	)
	photo_box.add_child(inspect_p_btn)
	tabs.add_child(photo_box)

	# Tab 4: House Map
	var map_box := VBoxContainer.new()
	map_box.name = "House Map"
	_map_label = Label.new()
	_map_label.add_theme_color_override("font_color", Color(0.14, 0.11, 0.09, 1.0))
	map_box.add_child(_map_label)
	tabs.add_child(map_box)

	# Tab 5: Objectives & People
	_obj_text = RichTextLabel.new()
	_obj_text.name = "Objectives & Notes"
	_obj_text.add_theme_color_override("default_color", Color(0.14, 0.11, 0.09, 1.0))
	tabs.add_child(_obj_text)

	var close_b := Button.new()
	close_b.text = "Close Ledger [J / Esc]"
	close_b.pressed.connect(close_ledger)
	vb.add_child(close_b)


func _refresh() -> void:
	var j_str := ""
	for e in GameState.ledger_entries:
		j_str += "DAY %d (%s) — %s\n%s\n\n" % [e["day"], e["time"], e["title"], e["body"]]
	_journal_text.text = j_str

	var c_str := ""
	if GameState.discovered_clues.is_empty():
		c_str = "No formal clues logged yet. Inspect objects and documents around Rawat Kothi."
	else:
		for cid in GameState.discovered_clues:
			var c := ClueDatabase.get_clue(cid)
			c_str += "[%s] %s (%s)\n%s\n\n" % [cid, c.get("object", ""), c.get("location", ""), c.get("description", "")]
	_clues_text.text = c_str

	_map_label.text = """RAWAT KOTHI FLOOR PLAN (PROVISIONAL SKETCH)

GROUND FLOOR:
  [Entrance & Dehleez] ---> [Aangan Courtyard] ---> [Dining Room] & [Kitchen]
                                   │
                    ┌──────────────┴──────────────┐
              [Living Room]                  [Puja Room]
                                                  │
                                      [Storeroom & Sealed Wall]

UPPER FLOOR:
  [Staircase Landing] ---> [%s] | [Kaka's Room] | [Devendra's Study]

Current Location: %s
""" % [GameState.map_bedroom_label, GameState.current_location]

	var o_str := "CURRENT OBJECTIVES:\n"
	for o in ObjectiveSystem.active_objectives:
		o_str += " • %s\n" % o["text"]
	o_str += "\nFAMILY IN RESIDENCE:\n"
	o_str += " • Savitri Devi (Dadi, 76) — Matriarch\n"
	o_str += " • Mahendra Rawat (Kaka, 51) — Uncle\n"
	o_str += " • Kamla (47) — Housekeeper\n"
	o_str += " • Pandit Harish Joshi (64) — Family Priest\n"
	_obj_text.text = o_str
