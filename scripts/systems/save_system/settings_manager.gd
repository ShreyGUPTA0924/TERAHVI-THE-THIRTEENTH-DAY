extends Node

signal settings_changed

const CONFIG_PATH := "user://settings.cfg"

var graphics_preset: String = "medium" # low, medium, high
var resolution_index: int = 0 # 0: 1280x720, 1: 1600x900, 2: 1920x1080
var resolution_scale: float = 1.0
var fullscreen: bool = false
var vsync: bool = true
var shadow_quality: int = 1 # 0=Low, 1=Med, 2=High
var texture_quality: int = 1 # 0=Low, 1=Med, 2=High
var fog_quality: int = 1 # 0=Low, 1=Med, 2=High
var post_processing: bool = true
var anti_aliasing: int = 1 # 0=Off, 1=FXAA/MSAA Low

var master_volume: float = 0.9
var music_volume: float = 0.8
var environment_volume: float = 0.9
var dialogue_volume: float = 1.0
var effects_volume: float = 0.9

var mouse_sensitivity: float = 0.0022
var fov: float = 84.0
var head_bob: float = 1.0
var camera_sway: float = 1.0
var motion_blur: bool = false
var subtitles_enabled: bool = true
var subtitle_size: int = 18
var reticle_visible: bool = true
var prompt_size: int = 16

const RESOLUTIONS := [
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080),
]

const REMAPPABLE_ACTIONS := [
	"move_forward",
	"move_backward",
	"move_left",
	"move_right",
	"sprint",
	"crouch",
	"interact",
	"flashlight_toggle",
	"camcorder_toggle",
	"night_vision_toggle",
	"inventory_toggle",
	"journal_toggle",
]


func _ready() -> void:
	load_settings()
	apply_all_settings()


func apply_preset(preset: String) -> void:
	graphics_preset = preset.to_lower()
	match graphics_preset:
		"low":
			resolution_index = 0
			resolution_scale = 0.85
			shadow_quality = 0
			texture_quality = 0
			fog_quality = 0
			post_processing = true
			anti_aliasing = 0
		"high":
			resolution_index = 2
			resolution_scale = 1.0
			shadow_quality = 2
			texture_quality = 2
			fog_quality = 2
			post_processing = true
			anti_aliasing = 1
		_:
			graphics_preset = "medium"
			resolution_index = 2
			resolution_scale = 1.0
			shadow_quality = 1
			texture_quality = 1
			fog_quality = 1
			post_processing = true
			anti_aliasing = 1
	apply_all_settings()


func apply_all_settings() -> void:
	if DisplayServer.get_name() != "headless":
		var win := get_window()
		if win:
			win.mode = Window.MODE_FULLSCREEN if fullscreen else Window.MODE_WINDOWED
			if not fullscreen:
				var idx: int = clampi(resolution_index, 0, RESOLUTIONS.size() - 1)
				win.size = RESOLUTIONS[idx]
		DisplayServer.window_set_vsync_mode(
			DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED
		)
	var vp := get_viewport()
	if vp:
		vp.scaling_3d_scale = clampf(resolution_scale, 0.65, 1.0)
		var method := RenderingServer.get_current_rendering_method()
		if method != "gl_compatibility":
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if anti_aliasing > 0 else Viewport.SCREEN_SPACE_AA_DISABLED

	_set_bus_linear("Master", master_volume)
	_set_bus_linear("Music", music_volume)
	_set_bus_linear("Environment", environment_volume)
	_set_bus_linear("Dialogue", dialogue_volume)
	_set_bus_linear("Effects", effects_volume)
	settings_changed.emit()


func _set_bus_linear(bus_name: String, linear_val: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, linear_to_db(clampf(linear_val, 0.0001, 1.0)))


func remap_action_key(action_name: String, keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		return
	InputMap.action_erase_events(action_name)
	var ev := InputEventKey.new()
	ev.physical_keycode = keycode
	InputMap.action_add_event(action_name, ev)
	save_settings()


func get_action_key_label(action_name: String) -> String:
	if not InputMap.has_action(action_name):
		return "?"
	var events := InputMap.action_get_events(action_name)
	for ev in events:
		if ev is InputEventKey:
			var k := ev as InputEventKey
			var code: Key = k.physical_keycode if k.physical_keycode != KEY_NONE else k.keycode
			return OS.get_keycode_string(code)
	return "?"


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("graphics", "preset", graphics_preset)
	cfg.set_value("graphics", "resolution_index", resolution_index)
	cfg.set_value("graphics", "resolution_scale", resolution_scale)
	cfg.set_value("graphics", "fullscreen", fullscreen)
	cfg.set_value("graphics", "vsync", vsync)
	cfg.set_value("graphics", "shadow_quality", shadow_quality)
	cfg.set_value("graphics", "texture_quality", texture_quality)
	cfg.set_value("graphics", "fog_quality", fog_quality)
	cfg.set_value("graphics", "post_processing", post_processing)
	cfg.set_value("graphics", "anti_aliasing", anti_aliasing)

	cfg.set_value("audio", "master", master_volume)
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "environment", environment_volume)
	cfg.set_value("audio", "dialogue", dialogue_volume)
	cfg.set_value("audio", "effects", effects_volume)

	cfg.set_value("accessibility", "mouse_sensitivity", mouse_sensitivity)
	cfg.set_value("accessibility", "fov", fov)
	cfg.set_value("accessibility", "head_bob", head_bob)
	cfg.set_value("accessibility", "camera_sway", camera_sway)
	cfg.set_value("accessibility", "motion_blur", motion_blur)
	cfg.set_value("accessibility", "subtitles", subtitles_enabled)
	cfg.set_value("accessibility", "subtitle_size", subtitle_size)
	cfg.set_value("accessibility", "reticle_visible", reticle_visible)
	cfg.set_value("accessibility", "prompt_size", prompt_size)

	for act in REMAPPABLE_ACTIONS:
		if InputMap.has_action(act):
			var events := InputMap.action_get_events(act)
			if events.size() > 0 and events[0] is InputEventKey:
				var kev := events[0] as InputEventKey
				cfg.set_value("keybinds", act, int(kev.physical_keycode))

	cfg.save(CONFIG_PATH)


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CONFIG_PATH) != OK:
		return
	graphics_preset = str(cfg.get_value("graphics", "preset", graphics_preset))
	resolution_index = int(cfg.get_value("graphics", "resolution_index", resolution_index))
	resolution_scale = float(cfg.get_value("graphics", "resolution_scale", resolution_scale))
	fullscreen = bool(cfg.get_value("graphics", "fullscreen", fullscreen))
	vsync = bool(cfg.get_value("graphics", "vsync", vsync))
	shadow_quality = int(cfg.get_value("graphics", "shadow_quality", shadow_quality))
	texture_quality = int(cfg.get_value("graphics", "texture_quality", texture_quality))
	fog_quality = int(cfg.get_value("graphics", "fog_quality", fog_quality))
	post_processing = bool(cfg.get_value("graphics", "post_processing", post_processing))
	anti_aliasing = int(cfg.get_value("graphics", "anti_aliasing", anti_aliasing))

	master_volume = float(cfg.get_value("audio", "master", master_volume))
	music_volume = float(cfg.get_value("audio", "music", music_volume))
	environment_volume = float(cfg.get_value("audio", "environment", environment_volume))
	dialogue_volume = float(cfg.get_value("audio", "dialogue", dialogue_volume))
	effects_volume = float(cfg.get_value("audio", "effects", effects_volume))

	mouse_sensitivity = float(cfg.get_value("accessibility", "mouse_sensitivity", mouse_sensitivity))
	fov = float(cfg.get_value("accessibility", "fov", fov))
	head_bob = float(cfg.get_value("accessibility", "head_bob", head_bob))
	camera_sway = float(cfg.get_value("accessibility", "camera_sway", camera_sway))
	motion_blur = bool(cfg.get_value("accessibility", "motion_blur", motion_blur))
	subtitles_enabled = bool(cfg.get_value("accessibility", "subtitles", subtitles_enabled))
	subtitle_size = int(cfg.get_value("accessibility", "subtitle_size", subtitle_size))
	reticle_visible = bool(cfg.get_value("accessibility", "reticle_visible", reticle_visible))
	prompt_size = int(cfg.get_value("accessibility", "prompt_size", prompt_size))

	for act in REMAPPABLE_ACTIONS:
		if cfg.has_section_key("keybinds", act):
			var code := int(cfg.get_value("keybinds", act))
			if code > 0:
				InputMap.action_erase_events(act)
				var ev := InputEventKey.new()
				ev.physical_keycode = code as Key
				InputMap.action_add_event(act, ev)
