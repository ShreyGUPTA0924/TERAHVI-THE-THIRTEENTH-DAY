extends Node

signal threshold_crossed(day: int, choice: String)
signal preemptive_voice_triggered(day: int)
signal sealed_latch_released(door_id: String)

var nightly_choices: Dictionary = {} # String(day) -> "AARAV" | "SILENT" | "DEV"
var dev_unlocked: bool = false
var announced_dev_once: bool = false
var morning_formality_level: int = 0
var house_aarav_familiarity: int = 0


func reset() -> void:
	nightly_choices.clear()
	dev_unlocked = false
	announced_dev_once = false
	morning_formality_level = 0
	house_aarav_familiarity = 0


func record_choice(day: int, choice: String) -> void:
	var norm := choice.to_upper()
	nightly_choices[str(day)] = norm
	match norm:
		"AARAV":
			house_aarav_familiarity += 1
			if day == 10:
				preemptive_voice_triggered.emit(day)
		"SILENT":
			morning_formality_level += 1
		"DEV":
			if dev_unlocked:
				announced_dev_once = true
				sealed_latch_released.emit("basement_hatch_door")
	threshold_crossed.emit(day, norm)


func get_last_choice(day: int) -> String:
	return str(nightly_choices.get(str(day), ""))


func to_dict() -> Dictionary:
	return {
		"nightly_choices": nightly_choices.duplicate(),
		"dev_unlocked": dev_unlocked,
		"announced_dev_once": announced_dev_once,
		"morning_formality_level": morning_formality_level,
		"house_aarav_familiarity": house_aarav_familiarity,
	}


func from_dict(data: Dictionary) -> void:
	nightly_choices = data.get("nightly_choices", {}).duplicate()
	dev_unlocked = bool(data.get("dev_unlocked", false))
	announced_dev_once = bool(data.get("announced_dev_once", false))
	morning_formality_level = int(data.get("morning_formality_level", 0))
	house_aarav_familiarity = int(data.get("house_aarav_familiarity", 0))
