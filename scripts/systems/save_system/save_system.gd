extends Node

signal game_saved(slot_id: String)
signal game_loaded(slot_id: String)
signal save_error(message: String)

const SAVE_SCHEMA_VERSION := 1
const SAVE_DIR := "user://saves"
const SLOTS := ["autosave", "slot_1", "slot_2", "slot_3"]


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAVE_DIR))


func get_slot_path(slot_id: String) -> String:
	return "%s/%s.json" % [SAVE_DIR, slot_id]


func slot_exists(slot_id: String) -> bool:
	return FileAccess.file_exists(get_slot_path(slot_id))


func has_any_save() -> bool:
	for s in SLOTS:
		if slot_exists(s):
			return true
	return false


func get_most_recent_slot() -> String:
	var best_slot := ""
	var best_time := -1
	for s in SLOTS:
		var path := get_slot_path(s)
		if FileAccess.file_exists(path):
			var mod_t := FileAccess.get_modified_time(path)
			if mod_t > best_time:
				best_time = mod_t
				best_slot = s
	return best_slot


func get_slot_summary(slot_id: String) -> Dictionary:
	var path := get_slot_path(slot_id)
	if not FileAccess.file_exists(path):
		return {"exists": false}
	var raw := FileAccess.get_file_as_string(path)
	var j := JSON.new()
	if j.parse(raw) != OK or not (j.data is Dictionary):
		return {"exists": true, "corrupted": true}
	var d: Dictionary = j.data
	if int(d.get("schema_version", -1)) != SAVE_SCHEMA_VERSION:
		return {"exists": true, "incompatible": true}
	var gs: Dictionary = d.get("game_state", {})
	return {
		"exists": true,
		"corrupted": false,
		"day": int(gs.get("current_day", 1)),
		"time_block": str(gs.get("time_block", "AFTERNOON")),
		"location": str(gs.get("current_location", "Rawat Kothi")),
		"saved_at": str(d.get("saved_at", "")),
	}


func save_game(slot_id: String, player_node: Node3D = null) -> bool:
	if not (slot_id in SLOTS):
		save_error.emit("Unknown save slot: " + slot_id)
		return false
	if player_node:
		GameState.saved_player_position = player_node.global_position
		GameState.saved_player_rotation_y = player_node.rotation.y

	var payload := {
		"schema_version": SAVE_SCHEMA_VERSION,
		"saved_at": Time.get_datetime_string_from_system(false, true),
		"game_state": GameState.to_dict(),
		"inventory": InventorySystem.to_dict(),
		"objectives": ObjectiveSystem.to_dict(),
		"behaviour": BehaviourTracker.to_dict(),
		"dehleez": DehleezSystem.to_dict(),
	}
	var path := get_slot_path(slot_id)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if not f:
		save_error.emit("Unable to open save file for writing.")
		return false
	f.store_string(JSON.stringify(payload, "\t"))
	f.close()
	game_saved.emit(slot_id)
	return true


func load_game(slot_id: String) -> bool:
	var path := get_slot_path(slot_id)
	if not FileAccess.file_exists(path):
		save_error.emit("Save slot does not exist.")
		return false
	var raw := FileAccess.get_file_as_string(path)
	var j := JSON.new()
	if j.parse(raw) != OK or not (j.data is Dictionary):
		save_error.emit("Corrupted save file (invalid JSON).")
		return false
	var d: Dictionary = j.data
	if int(d.get("schema_version", -1)) != SAVE_SCHEMA_VERSION:
		save_error.emit("Incompatible save schema version.")
		return false
	if not d.has("game_state") or not (d["game_state"] is Dictionary):
		save_error.emit("Corrupted save file (missing game_state).")
		return false

	GameState.from_dict(d["game_state"])
	InventorySystem.from_dict(d.get("inventory", {}))
	ObjectiveSystem.from_dict(d.get("objectives", {}))
	BehaviourTracker.from_dict(d.get("behaviour", {}))
	DehleezSystem.from_dict(d.get("dehleez", {}))
	game_loaded.emit(slot_id)
	return true
