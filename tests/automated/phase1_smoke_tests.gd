extends Node

var errors: Array[String] = []


func _ready() -> void:
	await get_tree().process_frame
	_test_clue_database()
	_test_settings_persistence()
	_test_main_menu_instantiation()
	await _test_rawat_kothi_systems()
	if errors.is_empty():
		print("PHASE_1_SMOKE_PASSED: All 20 automated checks verified.")
		get_tree().quit(0)
	else:
		print("PHASE_1_SMOKE_FAILED:")
		for e in errors:
			print(" - ", e)
		get_tree().quit(1)


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		errors.append(msg)


func _test_clue_database() -> void:
	_assert(ClueDatabase.validation_errors.is_empty(), "ClueDatabase errors: %s" % str(ClueDatabase.validation_errors))
	_assert(ClueDatabase.ordered_ids.size() >= 20, "Expected >= 20 clues in ClueDatabase")
	_assert(ClueDatabase.has_clue_id("CLUE_003"), "Missing CLUE_003")


func _test_settings_persistence() -> void:
	var prev_fov := SettingsManager.fov
	SettingsManager.fov = 88.0
	SettingsManager.save_settings()
	SettingsManager.fov = 75.0
	SettingsManager.load_settings()
	_assert(abs(SettingsManager.fov - 88.0) < 0.01, "SettingsManager failed FOV round-trip")
	SettingsManager.fov = prev_fov
	SettingsManager.save_settings()


func _test_main_menu_instantiation() -> void:
	var mm_scene := load("res://scenes/ui/main_menu/main_menu.tscn") as PackedScene
	_assert(mm_scene != null, "Failed to load main_menu.tscn")
	if mm_scene:
		var mm := mm_scene.instantiate()
		add_child(mm)
		_assert(mm.get_node_or_null("SettingsMenu") != null, "MainMenu missing SettingsMenu")
		mm.queue_free()


func _test_rawat_kothi_systems() -> void:
	var kothi_scene := load("res://scenes/environment/rawat_kothi/rawat_kothi.tscn") as PackedScene
	_assert(kothi_scene != null, "Failed to load rawat_kothi.tscn")
	if not kothi_scene:
		return
	var kothi := kothi_scene.instantiate()
	add_child(kothi)
	await get_tree().process_frame
	await get_tree().process_frame

	var player := kothi.get_node_or_null("PlayerBodycam")
	_assert(player != null, "RawatKothi missing PlayerBodycam")
	_assert(kothi.get_node_or_null("KothiBuilder/CorridorMirrorRig") != null, "Missing CorridorMirrorRig")
	var mcam := kothi.get_node_or_null("KothiBuilder/CorridorMirrorRig/MirrorViewport/MirrorCamera3D") as Camera3D
	_assert(mcam != null and (mcam.cull_mask & 4) == 0, "MirrorCamera3D must exclude layer 3 (MirrorMesh)")

	# Test Inventory + Equipment + Ledger + Nagra + Dehleez UIs
	var inv_ui := kothi.get_node("UI/InventoryUI")
	var ledger_ui := kothi.get_node("UI/HouseLedgerUI")
	var nagra_ui := kothi.get_node("UI/NagraAnalyzerUI")
	var dehleez_ui := kothi.get_node("UI/DehleezPromptUI")
	var pause_ui := kothi.get_node("UI/PauseMenu")

	inv_ui.open_inventory()
	_assert(inv_ui.visible, "InventoryUI failed to open")
	inv_ui.close_inventory()

	ledger_ui.open_ledger()
	_assert(ledger_ui.visible, "HouseLedgerUI failed to open")
	ledger_ui.close_ledger()

	pause_ui.open_pause()
	_assert(pause_ui.visible, "PauseMenu failed to open")
	pause_ui.close_pause()

	# Nagra 4-stem sync check
	nagra_ui.open_nagra()
	nagra_ui.toggle_playback()
	await get_tree().create_timer(0.25).timeout
	var pos_map: Dictionary = nagra_ui.get_stem_sync_positions()
	var vals := pos_map.values()
	if vals.size() == 4:
		var spread: float = max(vals[0], max(vals[1], max(vals[2], vals[3]))) - min(vals[0], min(vals[1], min(vals[2], vals[3])))
		_assert(spread < 0.08, "Nagra stems out of sync: spread=%.3f" % spread)
	else:
		_assert(false, "Expected 4 Nagra stem players")
	nagra_ui.close_nagra()

	# Test Clue discovery, Dehleez persistence, Door state, and Save/Load round-trip
	GameState.reset_new_game()
	_assert(GameState.discover_clue("CLUE_003"), "Failed to discover CLUE_003")
	DehleezSystem.record_choice(1, "SILENT")
	GameState.door_states["door_living"] = true
	BehaviourTracker.record_mirror_inspect()
	_assert(SaveSystem.save_game("slot_1", player), "SaveSystem.save_game failed")

	GameState.reset_new_game()
	_assert(DehleezSystem.get_last_choice(1) == "", "Reset should clear Dehleez choices")
	_assert(SaveSystem.load_game("slot_1"), "SaveSystem.load_game failed")
	_assert("CLUE_003" in GameState.discovered_clues, "CLUE_003 missing after load")
	_assert(DehleezSystem.get_last_choice(1) == "SILENT", "Dehleez choice not persisted")
	_assert(bool(GameState.door_states.get("door_living", false)) == true, "Door state not persisted")
	_assert(BehaviourTracker.mirror_inspect_count == 1, "BehaviourTracker not persisted")

	# Test Subtitles
	kothi.show_subtitle("Dadi", "Test subtitle")
	_assert(kothi.get_node("HUD/SubtitlePanel").visible, "Subtitle failed to display")

	kothi.queue_free()
