extends Control

signal closed

var _list_box: VBoxContainer
var _desc_label: Label


func _ready() -> void:
	visible = false
	_build_ui()


func open_inventory() -> void:
	_refresh()
	visible = true


func close_inventory() -> void:
	visible = false
	closed.emit()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.04, 0.04, 0.04, 0.72)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(620, 420)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	margin.add_child(vb)

	var hdr := Label.new()
	hdr.text = "SATCHEL & EVIDENCE INVENTORY  [Tab]"
	hdr.add_theme_font_size_override("font_size", 20)
	vb.add_child(hdr)

	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 16)
	vb.add_child(split)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(280, 0)
	split.add_child(scroll)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list_box)

	_desc_label = Label.new()
	_desc_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_label.text = "Select an item to inspect."
	split.add_child(_desc_label)

	var close_b := Button.new()
	close_b.text = "Close [Esc / Tab]"
	close_b.pressed.connect(close_inventory)
	vb.add_child(close_b)


func _refresh() -> void:
	for c in _list_box.get_children():
		c.queue_free()
	for item_id in InventorySystem.owned_items:
		var info := InventorySystem.get_item_info(item_id)
		var b := Button.new()
		var eq_tag := " [EQUIPPED]" if InventorySystem.equipped_slot == item_id else ""
		b.text = str(info.get("name", item_id)) + eq_tag
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(func() -> void:
			_desc_label.text = "%s\nCategory: %s\n\n%s" % [
				info.get("name", item_id),
				info.get("category", ""),
				info.get("description", "")
			]
			if bool(info.get("equippable", false)):
				InventorySystem.set_equipped(item_id)
				_refresh()
		)
		_list_box.add_child(b)
