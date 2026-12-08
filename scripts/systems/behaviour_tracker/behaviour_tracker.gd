extends Node

signal behaviour_event_recorded(event_name: String)

var mirror_stare_seconds: float = 0.0
var mirror_inspect_count: int = 0
var photo_1986_revisits: int = 0
var first_cupboard_opened: String = ""
var hidden_door_hesitation_sec: float = 0.0
var avg_walk_speed_ratio: float = 0.0
var tape_14_rewinds: int = 0
var object_inspect_seconds: Dictionary = {}

var _speed_samples: int = 0


func reset() -> void:
	mirror_stare_seconds = 0.0
	mirror_inspect_count = 0
	photo_1986_revisits = 0
	first_cupboard_opened = ""
	hidden_door_hesitation_sec = 0.0
	avg_walk_speed_ratio = 0.0
	tape_14_rewinds = 0
	object_inspect_seconds.clear()
	_speed_samples = 0


func add_mirror_stare(delta: float) -> void:
	mirror_stare_seconds += delta


func record_mirror_inspect() -> void:
	mirror_inspect_count += 1
	behaviour_event_recorded.emit("mirror_inspect")


func record_photo_revisit() -> void:
	photo_1986_revisits += 1
	behaviour_event_recorded.emit("photo_revisit")


func record_cupboard_opened(side: String) -> void:
	if first_cupboard_opened.is_empty():
		first_cupboard_opened = side
		behaviour_event_recorded.emit("first_cupboard_" + side)


func add_hidden_door_hesitation(delta: float) -> void:
	hidden_door_hesitation_sec += delta


func record_walk_speed_sample(speed_ratio: float) -> void:
	_speed_samples += 1
	avg_walk_speed_ratio = ((avg_walk_speed_ratio * float(_speed_samples - 1)) + speed_ratio) / float(_speed_samples)


func record_tape_rewind() -> void:
	tape_14_rewinds += 1
	behaviour_event_recorded.emit("tape_rewind")


func add_object_inspect_time(obj_id: String, delta: float) -> void:
	object_inspect_seconds[obj_id] = float(object_inspect_seconds.get(obj_id, 0.0)) + delta


func to_dict() -> Dictionary:
	return {
		"mirror_stare_seconds": mirror_stare_seconds,
		"mirror_inspect_count": mirror_inspect_count,
		"photo_1986_revisits": photo_1986_revisits,
		"first_cupboard_opened": first_cupboard_opened,
		"hidden_door_hesitation_sec": hidden_door_hesitation_sec,
		"avg_walk_speed_ratio": avg_walk_speed_ratio,
		"tape_14_rewinds": tape_14_rewinds,
		"object_inspect_seconds": object_inspect_seconds.duplicate(),
	}


func from_dict(data: Dictionary) -> void:
	mirror_stare_seconds = float(data.get("mirror_stare_seconds", 0.0))
	mirror_inspect_count = int(data.get("mirror_inspect_count", 0))
	photo_1986_revisits = int(data.get("photo_1986_revisits", 0))
	first_cupboard_opened = str(data.get("first_cupboard_opened", ""))
	hidden_door_hesitation_sec = float(data.get("hidden_door_hesitation_sec", 0.0))
	avg_walk_speed_ratio = float(data.get("avg_walk_speed_ratio", 0.0))
	tape_14_rewinds = int(data.get("tape_14_rewinds", 0))
	object_inspect_seconds = data.get("object_inspect_seconds", {}).duplicate()
