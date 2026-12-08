extends Node

@export var world_env_path: NodePath
@export var sun_light_path: NodePath

var _world_env: WorldEnvironment
var _sun: DirectionalLight3D

const BLOCK_CONFIG := {
	"MORNING": {
		"sun_rot": Vector3(-28, 35, 0),
		"sun_col": Color(0.88, 0.90, 0.95),
		"sun_energy": 0.95,
		"amb_col": Color(0.28, 0.32, 0.38),
		"amb_energy": 0.65,
		"bg_col": Color(0.32, 0.38, 0.46),
		"fog_col": Color(0.45, 0.50, 0.56),
		"fog_density": 0.018,
	},
	"MIDDAY": {
		"sun_rot": Vector3(-55, 18, 0),
		"sun_col": Color(0.95, 0.94, 0.90),
		"sun_energy": 1.15,
		"amb_col": Color(0.34, 0.36, 0.40),
		"amb_energy": 0.72,
		"bg_col": Color(0.42, 0.48, 0.56),
		"fog_col": Color(0.52, 0.56, 0.62),
		"fog_density": 0.012,
	},
	"AFTERNOON": {
		"sun_rot": Vector3(-22, -32, 0),
		"sun_col": Color(0.95, 0.84, 0.68),
		"sun_energy": 0.80,
		"amb_col": Color(0.24, 0.27, 0.33),
		"amb_energy": 0.55,
		"bg_col": Color(0.24, 0.28, 0.35),
		"fog_col": Color(0.34, 0.38, 0.44),
		"fog_density": 0.018,
	},
	"SUNSET": {
		"sun_rot": Vector3(-8, -58, 0),
		"sun_col": Color(0.92, 0.58, 0.38),
		"sun_energy": 0.50,
		"amb_col": Color(0.18, 0.19, 0.25),
		"amb_energy": 0.44,
		"bg_col": Color(0.14, 0.15, 0.21),
		"fog_col": Color(0.22, 0.22, 0.28),
		"fog_density": 0.024,
	},
	"EVENING": {
		"sun_rot": Vector3(12, -70, 0),
		"sun_col": Color(0.55, 0.64, 0.80),
		"sun_energy": 0.22,
		"amb_col": Color(0.12, 0.14, 0.19),
		"amb_energy": 0.36,
		"bg_col": Color(0.06, 0.08, 0.12),
		"fog_col": Color(0.11, 0.13, 0.17),
		"fog_density": 0.026,
	},
	"NIGHT": {
		"sun_rot": Vector3(30, -80, 0),
		"sun_col": Color(0.52, 0.62, 0.82),
		"sun_energy": 0.16,
		"amb_col": Color(0.08, 0.10, 0.14),
		"amb_energy": 0.26,
		"bg_col": Color(0.03, 0.04, 0.06),
		"fog_col": Color(0.07, 0.09, 0.12),
		"fog_density": 0.028,
	},
}


func _ready() -> void:
	_world_env = get_node_or_null(world_env_path) as WorldEnvironment
	_sun = get_node_or_null(sun_light_path) as DirectionalLight3D
	GameState.time_block_changed.connect(_apply_time_block)
	SettingsManager.settings_changed.connect(_apply_quality)
	_apply_time_block(GameState.time_block)
	_apply_quality()


func _apply_time_block(block: String) -> void:
	var cfg: Dictionary = BLOCK_CONFIG.get(block, BLOCK_CONFIG["AFTERNOON"])
	if _sun:
		_sun.rotation_degrees = cfg["sun_rot"]
		_sun.light_color = cfg["sun_col"]
		_sun.light_energy = cfg["sun_energy"]
	if _world_env and _world_env.environment:
		var env := _world_env.environment
		env.background_color = cfg["bg_col"]
		env.ambient_light_color = cfg["amb_col"]
		env.ambient_light_energy = cfg["amb_energy"]
		env.fog_light_color = cfg["fog_col"]
		var fog_mult := 0.7 if SettingsManager.fog_quality == 0 else (1.0 if SettingsManager.fog_quality == 1 else 1.2)
		env.fog_density = float(cfg["fog_density"]) * fog_mult


func _apply_quality() -> void:
	if _sun:
		_sun.shadow_enabled = SettingsManager.shadow_quality >= 1
	_apply_time_block(GameState.time_block)
