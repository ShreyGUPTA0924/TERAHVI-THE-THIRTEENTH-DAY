extends Node

const CLUE_CSV_PATH := "res://story/MASTER_CLUE_MATRIX.csv"

var clues_by_id: Dictionary = {}
var ordered_ids: Array[String] = []
var validation_errors: Array[String] = []


func _ready() -> void:
	load_clues()


func load_clues() -> void:
	clues_by_id.clear()
	ordered_ids.clear()
	validation_errors.clear()

	if not FileAccess.file_exists(CLUE_CSV_PATH):
		validation_errors.append("Missing MASTER_CLUE_MATRIX.csv")
		return

	var f := FileAccess.open(CLUE_CSV_PATH, FileAccess.READ)
	if not f:
		validation_errors.append("Could not open MASTER_CLUE_MATRIX.csv")
		return

	var headers := f.get_csv_line()
	if headers.size() < 15:
		validation_errors.append("Invalid CSV header count in MASTER_CLUE_MATRIX.csv")
		return

	while not f.eof_reached():
		var row := f.get_csv_line()
		if row.size() < 15 or row[0].strip_edges().is_empty():
			continue
		var clue := {
			"id": row[0].strip_edges(),
			"day": int(row[1]),
			"date": row[2].strip_edges(),
			"location": row[3].strip_edges(),
			"object": row[4].strip_edges(),
			"description": row[5].strip_edges(),
			"initial_interpretation": row[6].strip_edges(),
			"actual_meaning": row[7].strip_edges(),
			"required_previous_clue": row[8].strip_edges(),
			"required_flag": row[9].strip_edges(),
			"character_involved": row[10].strip_edges(),
			"audio_component": row[11].strip_edges(),
			"visual_component": row[12].strip_edges(),
			"reveal_chapter": row[13].strip_edges(),
			"ending_relevance": row[14].strip_edges(),
		}
		var cid: String = clue["id"]
		clues_by_id[cid] = clue
		ordered_ids.append(cid)

	_validate_prerequisites()


func _validate_prerequisites() -> void:
	for cid in ordered_ids:
		var req_str: String = clues_by_id[cid]["required_previous_clue"]
		if req_str == "NONE" or req_str.is_empty():
			continue
		for part in req_str.split(";"):
			var token := part.strip_edges()
			if not token.is_empty() and not clues_by_id.has(token):
				validation_errors.append("Clue %s references missing prerequisite %s" % [cid, token])


func has_clue_id(clue_id: String) -> bool:
	return clues_by_id.has(clue_id)


func get_clue(clue_id: String) -> Dictionary:
	return clues_by_id.get(clue_id, {})


func get_all_clues() -> Array[Dictionary]:
	var res: Array[Dictionary] = []
	for cid in ordered_ids:
		res.append(clues_by_id[cid])
	return res
