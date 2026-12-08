extends StaticBody3D

@export var door_id: String = "door_generic"
@export var open_angle_deg: float = 88.0
@onready var hinge_pivot: Node3D = get_parent() as Node3D

var is_open: bool = false
var target_rot_y: float = 0.0
var _sfx_player: AudioStreamPlayer3D = null


func _ready() -> void:
	_sfx_player = AudioStreamPlayer3D.new()
	_sfx_player.bus = &"Effects"
	_sfx_player.max_distance = 12.0
	add_child(_sfx_player)
	if has_node("/root/GameState"):
		var gs := get_node("/root/GameState")
		if gs.door_states.has(door_id):
			is_open = bool(gs.door_states[door_id])
			target_rot_y = deg_to_rad(open_angle_deg) if is_open else 0.0
			if hinge_pivot:
				hinge_pivot.rotation.y = target_rot_y


func get_interact_prompt() -> String:
	return "[E] Close door" if is_open else "[E] Open door"


func set_hovered(_active: bool) -> void:
	pass


func interact(_player: Node) -> void:
	is_open = not is_open
	target_rot_y = deg_to_rad(open_angle_deg) if is_open else 0.0
	if has_node("/root/GameState"):
		get_node("/root/GameState").door_states[door_id] = is_open
	if _sfx_player and ResourceLoader.exists("res://assets/audio/sfx/door_creak.wav"):
		_sfx_player.stream = load("res://assets/audio/sfx/door_creak.wav")
		_sfx_player.pitch_scale = randf_range(0.95, 1.05)
		_sfx_player.play()


func _process(delta: float) -> void:
	if hinge_pivot:
		hinge_pivot.rotation.y = lerp(hinge_pivot.rotation.y, target_rot_y, clamp(delta * 7.0, 0.0, 1.0))
