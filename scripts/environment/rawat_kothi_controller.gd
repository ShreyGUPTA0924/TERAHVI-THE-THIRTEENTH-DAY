extends Node3D

@onready var player: CharacterBody3D = $PlayerBodycam
@onready var kothi_builder: Node3D = $KothiBuilder
@onready var atmosphere: Node = $NovemberAtmosphere
@onready var pause_menu: Control = $UI/PauseMenu
@onready var inventory_ui: Control = $UI/InventoryUI
@onready var ledger_ui: Control = $UI/HouseLedgerUI
@onready var nagra_ui: Control = $UI/NagraAnalyzerUI
@onready var dehleez_ui: Control = $UI/DehleezPromptUI

@onready var reticle_dot: ColorRect = $HUD/ReticleDot
@onready var prompt_label: Label = $HUD/PromptLabel
@onready var location_label: Label = $HUD/TopInfoLabel
@onready var inspect_panel: PanelContainer = $HUD/InspectPanel
@onready var inspect_title: Label = $HUD/InspectPanel/VBox/TitleLabel
@onready var inspect_note: Label = $HUD/InspectPanel/VBox/NoteLabel
@onready var subtitle_panel: PanelContainer = $HUD/SubtitlePanel
@onready var subtitle_label: Label = $HUD/SubtitlePanel/SubtitleLabel

var _sub_timer: float = 0.0
var _bench_mode: bool = false
var _bench_preset: String = "medium"
var _bench_res: Vector2i = Vector2i(1280, 720)
var _bench_elapsed: float = 0.0
var _bench_frames: int = 0
var _bench_ft: Array[float] = []
var _t_init_usec: int = 0
var _load_ms: float = 0.0


func _enter_tree() -> void:
	_t_init_usec = Time.get_ticks_usec()


func _ready() -> void:
	_load_ms = float(Time.get_ticks_usec() - _t_init_usec) / 1000.0
	var cam := player.get_node("HeadPivot/CameraOffset/Camera3D") as Camera3D
	kothi_builder.build_kothi(cam, self)

	# Restore saved player position/rotation if loaded from save slot
	player.global_position = GameState.saved_player_position
	player.rotation.y = GameState.saved_player_rotation_y

	player.interaction_prompt_changed.connect(_on_prompt_changed)
	player.inspection_toggled.connect(_on_inspection_toggled)
	player.comfort_menu_toggled.connect(_on_pause_toggled)
	player.ui_overlay_requested.connect(_on_ui_overlay_requested)

	pause_menu.resume_requested.connect(func() -> void:
		player.menu_open = false
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	)
	pause_menu.save_requested.connect(func(slot: String) -> void:
		SaveSystem.save_game(slot, player)
	)
	pause_menu.load_requested.connect(func(slot: String) -> void:
		if SaveSystem.load_game(slot):
			get_tree().reload_current_scene()
	)
	pause_menu.exit_to_menu_requested.connect(func() -> void:
		get_tree().change_scene_to_file("res://scenes/ui/main_menu/main_menu.tscn")
	)

	inventory_ui.closed.connect(func() -> void: player.set_external_ui_open(false))
	ledger_ui.closed.connect(func() -> void: player.set_external_ui_open(false))
	nagra_ui.closed.connect(func() -> void: player.set_external_ui_open(false))
	dehleez_ui.closed.connect(func() -> void: player.set_external_ui_open(false))
	dehleez_ui.choice_selected.connect(func(choice: String) -> void:
		show_subtitle("Aarav", 'Spoke "%s" at the Dehleez.' % choice)
	)

	GameState.location_changed.connect(_update_top_info)
	GameState.time_block_changed.connect(_update_top_info)
	SettingsManager.settings_changed.connect(_sync_hud_settings)
	_sync_hud_settings()
	_update_top_info("")

	show_subtitle("Dadi", "Beta, andar aa ja... chai thandi ho rahi hai.")

	# Check benchmark CLI flags for Phase 1 representative telemetry
	var args := OS.get_cmdline_user_args() + OS.get_cmdline_args()
	for a in args:
		if a == "--kothi-bench":
			_bench_mode = true
		elif a.begins_with("--preset="):
			_bench_preset = a.split("=")[1].to_lower()
		elif a.begins_with("--res=1080"):
			_bench_res = Vector2i(1920, 1080)
		elif a.begins_with("--res=720"):
			_bench_res = Vector2i(1280, 720)
	if _bench_mode:
		SettingsManager.apply_preset(_bench_preset)
		get_window().size = _bench_res
		player.automated_benchmark = true
		player.global_position = Vector3(0.0, 0.15, 4.4)
		print("KOTHI_BENCH_START preset=%s res=%dx%d load_ms=%.2f adapter=%s" % [
			_bench_preset, _bench_res.x, _bench_res.y, _load_ms, RenderingServer.get_video_adapter_name()
		])


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_T and not player.menu_open and not player.external_ui_open:
		GameState.cycle_time_block()
		show_subtitle("Atmosphere", "Time shifted to %s (November Kumaon)." % GameState.time_block)


func _process(delta: float) -> void:
	if _sub_timer > 0.0:
		_sub_timer -= delta
		if _sub_timer <= 0.0:
			subtitle_panel.visible = false

	if _bench_mode:
		_bench_elapsed += delta
		_bench_frames += 1
		if _bench_elapsed < 1.5:
			player.rotation.y = lerp(player.rotation.y, 0.35, delta * 1.2)
		elif _bench_elapsed < 3.0:
			player.rotation.y = lerp(player.rotation.y, -0.45, delta * 1.2)
		else:
			player.rotation.y = lerp(player.rotation.y, 0.0, delta * 1.2)
		if _bench_elapsed >= 0.4:
			_bench_ft.append(delta * 1000.0)
		if _bench_elapsed >= 4.0:
			_emit_kothi_bench()


func _emit_kothi_bench() -> void:
	_bench_ft.sort()
	var n: int = _bench_ft.size()
	var sum_ms: float = 0.0
	for ft in _bench_ft:
		sum_ms += ft
	var avg_ms: float = sum_ms / float(max(1, n))
	var avg_fps: float = 1000.0 / max(0.01, avg_ms)
	# 1% low FPS corresponds to 99th-percentile frame time
	var p99_ms: float = _bench_ft[int(floor(0.99 * float(max(0, n - 1))))] if n > 0 else avg_ms
	var one_pct_low_fps: float = 1000.0 / max(0.01, p99_ms)
	var draws := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var prims := int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	var ram_mb := Performance.get_monitor(Performance.MEMORY_STATIC) / (1024.0 * 1024.0)
	var vram_mb := Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / (1024.0 * 1024.0)
	print("KOTHI_BENCH_RESULT preset=%s res=%dx%d frames=%d avg_fps=%.2f one_pct_low_fps=%.2f avg_ms=%.2f p99_ms=%.2f draws=%d prims=%d static_ram_mb=%.2f vram_mb=%.2f" % [
		_bench_preset, _bench_res.x, _bench_res.y, _bench_frames, avg_fps, one_pct_low_fps, avg_ms, p99_ms, draws, prims, ram_mb, vram_mb
	])
	get_tree().quit(0)


func show_subtitle(speaker: String, line: String, duration: float = 4.2) -> void:
	if not SettingsManager.subtitles_enabled:
		subtitle_panel.visible = false
		return
	subtitle_label.text = '%s: "%s"' % [speaker, line]
	subtitle_panel.visible = true
	_sub_timer = duration


func _sync_hud_settings() -> void:
	reticle_dot.visible = SettingsManager.reticle_visible
	prompt_label.add_theme_font_size_override("font_size", SettingsManager.prompt_size)
	subtitle_label.add_theme_font_size_override("font_size", SettingsManager.subtitle_size)
	if not SettingsManager.subtitles_enabled:
		subtitle_panel.visible = false


func _update_top_info(_arg: String) -> void:
	location_label.text = "Day %d · %s · %s  |  [Tab] Inventory  [J] Ledger  [T] Time  [Esc] Pause" % [
		GameState.current_day, GameState.time_block, GameState.current_location
	]


func _on_prompt_changed(txt: String, hovering: bool) -> void:
	prompt_label.text = txt
	prompt_label.visible = not txt.is_empty()
	# Tiny subtle reticle opacity lift on hover only
	reticle_dot.color = Color(0.96, 0.94, 0.88, 0.92 if hovering else 0.35)
	reticle_dot.size = Vector2(4, 4) if hovering else Vector2(2, 2)


func _on_inspection_toggled(active: bool, title: String, note: String) -> void:
	inspect_panel.visible = active
	inspect_title.text = title
	inspect_note.text = note


func _on_pause_toggled(open: bool) -> void:
	if open:
		pause_menu.open_pause()
	else:
		pause_menu.close_pause()


func _on_ui_overlay_requested(panel_name: String) -> void:
	match panel_name:
		"close_all":
			inventory_ui.close_inventory()
			ledger_ui.close_ledger()
			nagra_ui.close_nagra()
			dehleez_ui.close_prompt()
			player.set_external_ui_open(false)
		"inventory":
			player.set_external_ui_open(true)
			inventory_ui.open_inventory()
		"ledger":
			player.set_external_ui_open(true)
			ledger_ui.open_ledger()
		"nagra":
			player.set_external_ui_open(true)
			nagra_ui.open_nagra()
		"dehleez":
			player.set_external_ui_open(true)
			dehleez_ui.open_prompt()
