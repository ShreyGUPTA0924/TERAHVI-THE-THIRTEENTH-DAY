extends StaticBody3D

@export var drawer_id: String = "study_desk_drawer"
@export var slide_distance: float = 0.34
@export var slide_axis: Vector3 = Vector3(-1, 0, 0)

var is_open: bool = false
var _closed_pos: Vector3
var _target_pos: Vector3
var _sfx: AudioStreamPlayer3D


func _ready() -> void:
	_closed_pos = position
	_target_pos = _closed_pos
	_sfx = AudioStreamPlayer3D.new()
	_sfx.bus = &"Effects"
	_sfx.max_distance = 8.0
	add_child(_sfx)


func get_interact_prompt() -> String:
	return "[E] Close desk drawer" if is_open else "[E] Open desk drawer"


func set_hovered(_active: bool) -> void:
	pass


func interact(_player: Node) -> void:
	is_open = not is_open
	_target_pos = _closed_pos + slide_axis.normalized() * (slide_distance if is_open else 0.0)
	if _sfx and ResourceLoader.exists("res://assets/audio/sfx/switch_latch_click.wav"):
		_sfx.stream = load("res://assets/audio/sfx/switch_latch_click.wav")
		_sfx.play()


func _process(delta: float) -> void:
	position = position.lerp(_target_pos, clamp(delta * 8.0, 0.0, 1.0))
