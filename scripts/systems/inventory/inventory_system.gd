extends Node

signal item_added(item_id: String)
signal item_removed(item_id: String)
signal active_equipment_changed(slot_id: String)

const ITEM_CATALOG := {
	"kerosene_lantern": {
		"name": "Brass Kerosene Lantern",
		"category": "Equipment",
		"description": "Old household hurricane lantern. Smells faintly of kerosene and soot.",
		"equippable": true,
	},
	"minidv_camcorder": {
		"name": "2003 MiniDV Camcorder",
		"category": "Equipment",
		"description": "Aarav's personal handheld digital camcorder with IR night-vision assist.",
		"equippable": true,
	},
	"nagra_recorder": {
		"name": "Portable Field Recorder",
		"category": "Equipment",
		"description": "Compact audio recorder carried from Delhi for field sampling.",
		"equippable": true,
	},
	"house_ledger": {
		"name": "House Ledger",
		"category": "Journal",
		"description": "Handwritten notebook tracking household notes, clues, and room layout.",
		"equippable": false,
	},
	"storeroom_brass_key": {
		"name": "Old Brass Key",
		"category": "Key",
		"description": "Tarnished brass key found on the kitchen shelf hook.",
		"equippable": false,
	},
	"study_desk_note": {
		"name": "Devendra's Desk Note (Nov 2003)",
		"category": "Document",
		"description": "Folded slip on Devendra's desk: 'Do not unlock the lower storeroom until Terahvi.'",
		"equippable": false,
	},
	"family_photo_sample": {
		"name": "Framed Kothi Photograph",
		"category": "Photograph",
		"description": "Dusty portrait of Rawat Kothi's stone courtyard from earlier years.",
		"equippable": false,
	},
	"reel_14th_day": {
		"name": "Nagra Reel: 14TH DAY",
		"category": "Audio",
		"description": "1/4-inch magnetic tape box labelled DO NOT PLAY BEFORE TERAHVI.",
		"equippable": false,
	},
}

var owned_items: Array[String] = []
var equipped_slot: String = "kerosene_lantern"


func reset_to_defaults() -> void:
	owned_items = ["kerosene_lantern", "minidv_camcorder", "nagra_recorder", "house_ledger"]
	equipped_slot = "kerosene_lantern"
	active_equipment_changed.emit(equipped_slot)


func add_item(item_id: String) -> bool:
	if not ITEM_CATALOG.has(item_id):
		return false
	if item_id in owned_items:
		return false
	owned_items.append(item_id)
	item_added.emit(item_id)
	return true


func remove_item(item_id: String) -> bool:
	if item_id in owned_items:
		owned_items.erase(item_id)
		item_removed.emit(item_id)
		return true
	return false


func has_item(item_id: String) -> bool:
	return item_id in owned_items


func set_equipped(slot_id: String) -> void:
	if slot_id == "none" or (has_item(slot_id) and ITEM_CATALOG.get(slot_id, {}).get("equippable", false)):
		equipped_slot = slot_id
		active_equipment_changed.emit(equipped_slot)


func cycle_equipment(dir: int) -> void:
	var equippables: Array[String] = []
	for id in owned_items:
		if ITEM_CATALOG.get(id, {}).get("equippable", false):
			equippables.append(id)
	if equippables.is_empty():
		return
	var idx := equippables.find(equipped_slot)
	if idx < 0:
		set_equipped(equippables[0])
	else:
		var next_idx := wrapi(idx + dir, 0, equippables.size())
		set_equipped(equippables[next_idx])


func get_item_info(item_id: String) -> Dictionary:
	return ITEM_CATALOG.get(item_id, {})


func to_dict() -> Dictionary:
	return {
		"owned_items": owned_items.duplicate(),
		"equipped_slot": equipped_slot,
	}


func from_dict(data: Dictionary) -> void:
	owned_items.clear()
	for id in data.get("owned_items", []):
		if ITEM_CATALOG.has(str(id)):
			owned_items.append(str(id))
	if owned_items.is_empty():
		reset_to_defaults()
		return
	equipped_slot = str(data.get("equipped_slot", "kerosene_lantern"))
	active_equipment_changed.emit(equipped_slot)
