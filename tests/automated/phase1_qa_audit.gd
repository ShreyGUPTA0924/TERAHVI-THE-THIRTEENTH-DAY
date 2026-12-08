extends Node

var errors: Array[String] = []
var notes: Array[String] = []


func _ready() -> void:
	await get_tree().process_frame
	await _audit_kothi_and_conventions()
	_audit_graphics_presets()
	_audit_audio_buses()
	_audit_invalid_save_handling()

	if errors.is_empty():
		print("PHASE_1_QA_AUDIT_PASSED: %s" % " | ".join(notes))
		get_tree().quit(0)
	else:
		print("PHASE_1_QA_AUDIT_FAILED:")
		for e in errors:
			print(" - ", e)
		get_tree().quit(1)


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		errors.append(msg)


func _audit_kothi_and_conventions() -> void:
	var scene := load("res://scenes/environment/rawat_kothi/rawat_kothi.tscn") as PackedScene
	_assert(scene != null, "Failed to load rawat_kothi.tscn")
	var kothi := scene.instantiate()
	add_child(kothi)
	await get_tree().process_frame
	await get_tree().process_frame

	# 1. Verify strictly first-person cameras only (Player FPS cam + Mirror SubViewport cam)
	var cams: Array[Camera3D] = []
	_collect_cameras(kothi, cams)
	_assert(cams.size() == 2, "Expected strictly 2 Camera3D nodes (FPS + Mirror), found %d" % cams.size())
	var player := kothi.get_node("PlayerBodycam")
	_assert(player.get_node("BodyRig/Torso") != null, "Missing player Torso")
	_assert(player.get_node("BodyRig/LeftLeg/LeftFoot") != null, "Missing player LeftFoot")
	_assert(player.get_node("BodyRig/RightArm/RightHand") != null, "Missing player RightHand")

	# 2. Verify all 10 Rawat Kothi zones exist
	var found_zones: Array[String] = []
	var builder := kothi.get_node("KothiBuilder")
	for c in builder.get_children():
		if c is Area3D and "zone_name" in c:
			found_zones.append(str(c.zone_name))
	_assert(found_zones.size() == 10, "Expected 10 Rawat Kothi zones, found %d" % found_zones.size())

	# 3. Verify all MeshInstance3Ds have valid meshes and NO glowing/emissive clue markers
	var mesh_count := 0
	var emissive_count := 0
	_check_meshes(builder, mesh_count, emissive_count)
	_assert(emissive_count == 0, "Found %d emissive materials violating subtle clue policy" % emissive_count)

	# 4. Verify interactive drawer in Devendra's Study works
	var drawer := builder.get_node_or_null("StudyDeskDrawer")
	_assert(drawer != null, "Missing StudyDeskDrawer")
	if drawer:
		var start_x: float = drawer.position.x
		drawer.interact(player)
		await get_tree().create_timer(0.25).timeout
		_assert(abs(drawer.position.x - start_x) > 0.05, "StudyDeskDrawer did not slide on interact()")

	# 5. Verify Old Brass Key pickup adds to InventorySystem
	GameState.reset_new_game()
	var key_node: Node = null
	for c in builder.get_children():
		if c is StaticBody3D and "pickup_item_id" in c and str(c.pickup_item_id) == "storeroom_brass_key":
			key_node = c
			break
	_assert(key_node != null, "Missing Old Brass Key interactable in Kitchen")
	if key_node:
		key_node.interact(player)
		_assert(InventorySystem.has_item("storeroom_brass_key"), "Old Brass Key failed to enter InventorySystem")

	# 6. Verify tiny reticle & subtle hover prompt
	var reticle := kothi.get_node("HUD/ReticleDot") as ColorRect
	_assert(reticle != null and reticle.size.x <= 4.0, "Reticle exceeds tiny size threshold")

	notes.append("10 zones verified")
	notes.append("2 cameras only (strict FPS)")
	notes.append("Drawer + Key pickup verified")
	notes.append("Zero glowing markers")
	kothi.queue_free()


func _collect_cameras(node: Node, out: Array[Camera3D]) -> void:
	if node is Camera3D:
		out.append(node)
	for c in node.get_children():
		_collect_cameras(c, out)


func _check_meshes(node: Node, count_ref: int, emissive_ref: int) -> void:
	for c in node.get_children():
		if c is MeshInstance3D:
			var mi := c as MeshInstance3D
			_assert(mi.mesh != null, "MeshInstance3D missing mesh: " + mi.name)
			var mat := mi.get_active_material(0)
			if mat is StandardMaterial3D and (mat as StandardMaterial3D).emission_enabled:
				errors.append("Emissive material found on: " + mi.name)
		_check_meshes(c, count_ref, emissive_ref)


func _audit_graphics_presets() -> void:
	var orig_preset := SettingsManager.graphics_preset
	for p in ["low", "medium", "high"]:
		SettingsManager.apply_preset(p)
		SettingsManager.save_settings()
		SettingsManager.load_settings()
		_assert(SettingsManager.graphics_preset == p, "Preset failed persistence: " + p)
	SettingsManager.apply_preset(orig_preset)
	SettingsManager.save_settings()
	notes.append("Low/Med/High persistence verified")


func _audit_audio_buses() -> void:
	for b in ["Master", "Music", "Environment", "Dialogue", "Effects", "Stem_Environment", "Stem_Hum", "Stem_Voice", "Stem_RoomAnomaly"]:
		_assert(AudioServer.get_bus_index(b) >= 0, "Missing AudioBus: " + b)
	notes.append("9 audio buses verified")


func _audit_invalid_save_handling() -> void:
	var corrupt_path := SaveSystem.get_slot_path("slot_3")
	var f := FileAccess.open(corrupt_path, FileAccess.WRITE)
	if f:
		f.store_string("{NOT_VALID_JSON!!!")
		f.close()
	var loaded := SaveSystem.load_game("slot_3")
	_assert(not loaded, "Corrupted save file should return false safely")
	var summary := SaveSystem.get_slot_summary("slot_3")
	_assert(bool(summary.get("corrupted", false)) == true, "Slot summary did not flag corrupted save")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(corrupt_path))
	notes.append("Corrupted save handling verified")
