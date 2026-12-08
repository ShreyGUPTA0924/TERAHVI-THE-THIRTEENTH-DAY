extends Node

signal clue_discovered(clue_id: String)
signal location_changed(location_id: String)
signal time_block_changed(time_block: String)
signal state_reset

const TIME_BLOCKS := ["MORNING", "MIDDAY", "AFTERNOON", "SUNSET", "EVENING", "NIGHT"]

var current_day: int = 1
var time_block: String = "AFTERNOON"
var current_location: String = "Entrance & Dehleez"
var discovered_clues: Array[String] = []
var unlocked_interactions: Array[String] = []
var story_flags: Dictionary = {}
var completed_tasks: Array[String] = []
var conversation_flags: Dictionary = {}
var map_bedroom_label: String = "MY BEDROOM"
var ledger_entries: Array[Dictionary] = []

var saved_player_position: Vector3 = Vector3(0.0, 0.15, 7.2)
var saved_player_rotation_y: float = 0.0
var door_states: Dictionary = {} # door_id -> bool (is_open)
var light_states: Dictionary = {} # switch_id -> bool (is_on)
var ending_requirements: Dictionary = {
	"landslide_names_found": 0,
	"full_1986_interview_unlocked": false,
	"both_birth_records_found": false,
	"nagra_4stem_completed": false,
}


func _ready() -> void:
	reset_new_game()


func reset_new_game() -> void:
	current_day = 1
	time_block = "AFTERNOON"
	current_location = "Entrance & Dehleez"
	discovered_clues.clear()
	unlocked_interactions.clear()
	story_flags = {
		"aipan_extra_line_drawn": false,
		"corridor_vent_sealed": false,
		"wall_breached": false,
		"second_register_read": false,
		"archive_burned": false,
	}
	completed_tasks.clear()
	conversation_flags.clear()
	map_bedroom_label = "MY BEDROOM"
	ledger_entries = [
		{
			"id": "entry_arrival",
			"day": 1,
			"time": "4:36 PM",
			"title": "Arrival at Devgarh",
			"body": "Returned to Rawat Kothi after nine years in Delhi. The air smells of damp slate, woodsmoke, and pine. Dadi insisted I stay until Terahvi.",
		},
		{
			"id": "entry_study_note",
			"day": 1,
			"time": "5:10 PM",
			"title": "The House Is Still",
			"body": "Everything upstairs looks untouched since 1994. I should check Devendra's study and inspect the Nagra equipment before night settles in.",
		},
	]
	saved_player_position = Vector3(0.0, 0.15, 7.2)
	saved_player_rotation_y = 0.0
	door_states.clear()
	light_states.clear()
	ending_requirements = {
		"landslide_names_found": 0,
		"full_1986_interview_unlocked": false,
		"both_birth_records_found": false,
		"nagra_4stem_completed": false,
	}
	InventorySystem.reset_to_defaults()
	ObjectiveSystem.reset_to_defaults()
	BehaviourTracker.reset()
	DehleezSystem.reset()
	state_reset.emit()


func discover_clue(clue_id: String) -> bool:
	if not ClueDatabase.has_clue_id(clue_id):
		push_warning("Attempted to discover unknown clue_id: %s" % clue_id)
		return false
	if clue_id in discovered_clues:
		return false
	discovered_clues.append(clue_id)
	var c := ClueDatabase.get_clue(clue_id)
	add_ledger_entry(
		"clue_" + clue_id,
		current_day,
		time_block,
		str(c.get("object", clue_id)),
		str(c.get("description", ""))
	)
	clue_discovered.emit(clue_id)
	return true


func add_ledger_entry(entry_id: String, day: int, time_lbl: String, title: String, body: String) -> void:
	for e in ledger_entries:
		if e["id"] == entry_id:
			return
	ledger_entries.append({
		"id": entry_id,
		"day": day,
		"time": time_lbl,
		"title": title,
		"body": body,
	})


func set_location(loc_name: String) -> void:
	if current_location != loc_name:
		current_location = loc_name
		location_changed.emit(loc_name)


func set_time_block(block: String) -> void:
	var upper := block.to_upper()
	if upper in TIME_BLOCKS and time_block != upper:
		time_block = upper
		time_block_changed.emit(time_block)


func cycle_time_block() -> void:
	var idx := TIME_BLOCKS.find(time_block)
	var next_idx := (idx + 1) % TIME_BLOCKS.size()
	set_time_block(TIME_BLOCKS[next_idx])


func to_dict() -> Dictionary:
	return {
		"current_day": current_day,
		"time_block": time_block,
		"current_location": current_location,
		"discovered_clues": discovered_clues.duplicate(),
		"unlocked_interactions": unlocked_interactions.duplicate(),
		"story_flags": story_flags.duplicate(),
		"completed_tasks": completed_tasks.duplicate(),
		"conversation_flags": conversation_flags.duplicate(),
		"map_bedroom_label": map_bedroom_label,
		"ledger_entries": ledger_entries.duplicate(true),
		"player_pos": [saved_player_position.x, saved_player_position.y, saved_player_position.z],
		"player_rot_y": saved_player_rotation_y,
		"door_states": door_states.duplicate(),
		"light_states": light_states.duplicate(),
		"ending_requirements": ending_requirements.duplicate(),
	}


func from_dict(data: Dictionary) -> void:
	current_day = int(data.get("current_day", 1))
	time_block = str(data.get("time_block", "AFTERNOON"))
	current_location = str(data.get("current_location", "Entrance & Dehleez"))
	discovered_clues.clear()
	for c in data.get("discovered_clues", []):
		if ClueDatabase.has_clue_id(str(c)):
			discovered_clues.append(str(c))
	unlocked_interactions.clear()
	for u in data.get("unlocked_interactions", []):
		unlocked_interactions.append(str(u))
	story_flags = data.get("story_flags", {}).duplicate()
	completed_tasks.clear()
	for t in data.get("completed_tasks", []):
		completed_tasks.append(str(t))
	conversation_flags = data.get("conversation_flags", {}).duplicate()
	map_bedroom_label = str(data.get("map_bedroom_label", "MY BEDROOM"))
	ledger_entries.clear()
	for entry in data.get("ledger_entries", []):
		if entry is Dictionary:
			ledger_entries.append((entry as Dictionary).duplicate(true))
	var pos_arr: Array = data.get("player_pos", [0.0, 0.15, 7.2])
	if pos_arr.size() >= 3:
		saved_player_position = Vector3(float(pos_arr[0]), float(pos_arr[1]), float(pos_arr[2]))
	saved_player_rotation_y = float(data.get("player_rot_y", 0.0))
	door_states = data.get("door_states", {}).duplicate()
	light_states = data.get("light_states", {}).duplicate()
	ending_requirements = data.get("ending_requirements", {}).duplicate()
	location_changed.emit(current_location)
	time_block_changed.emit(time_block)
