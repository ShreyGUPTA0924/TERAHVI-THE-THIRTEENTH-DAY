extends Node

signal objectives_updated

var active_objectives: Array[Dictionary] = []
var completed_objectives: Array[String] = []


func reset_to_defaults() -> void:
	active_objectives = [
		{"id": "obj_explore_kothi", "text": "Walk through Rawat Kothi and get your bearings."},
		{"id": "obj_inspect_dehleez", "text": "Examine the main wooden Dehleez at the entrance."},
		{"id": "obj_visit_study", "text": "Inspect Devendra's study and the Nagra tape deck."},
	]
	completed_objectives.clear()
	objectives_updated.emit()


func add_objective(obj_id: String, text: String) -> void:
	if obj_id in completed_objectives:
		return
	for o in active_objectives:
		if o["id"] == obj_id:
			return
	active_objectives.append({"id": obj_id, "text": text})
	objectives_updated.emit()


func complete_objective(obj_id: String) -> void:
	for i in range(active_objectives.size()):
		if active_objectives[i]["id"] == obj_id:
			active_objectives.remove_at(i)
			if not (obj_id in completed_objectives):
				completed_objectives.append(obj_id)
			objectives_updated.emit()
			return


func get_current_objective_text() -> String:
	if active_objectives.is_empty():
		return "Settle in for the evening at Rawat Kothi."
	return str(active_objectives[0]["text"])


func to_dict() -> Dictionary:
	return {
		"active": active_objectives.duplicate(true),
		"completed": completed_objectives.duplicate(),
	}


func from_dict(data: Dictionary) -> void:
	active_objectives.clear()
	for o in data.get("active", []):
		if o is Dictionary and o.has("id") and o.has("text"):
			active_objectives.append({"id": str(o["id"]), "text": str(o["text"])})
	completed_objectives.clear()
	for c in data.get("completed", []):
		completed_objectives.append(str(c))
	objectives_updated.emit()
