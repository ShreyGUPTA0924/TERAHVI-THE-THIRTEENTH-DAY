extends StaticBody3D

@export var open_angle_deg: float = 88.0
@onready var hinge_pivot: Node3D = get_parent() as Node3D
var is_open: bool = false
var target_rot_y: float = 0.0


func get_interact_prompt() -> String:
	return "[E] Close wooden door" if is_open else "[E] Open wooden door"


func interact(_player: Node) -> void:
	is_open = not is_open
	target_rot_y = deg_to_rad(open_angle_deg) if is_open else 0.0


func _process(delta: float) -> void:
	if hinge_pivot:
		hinge_pivot.rotation.y = lerp(hinge_pivot.rotation.y, target_rot_y, clamp(delta * 7.0, 0.0, 1.0))
