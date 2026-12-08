extends Area3D

@export var zone_name: String = "Rawat Kothi"
@export var mirror_to_enable: NodePath


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		GameState.set_location(zone_name)
		if mirror_to_enable != NodePath():
			var m := get_node_or_null(mirror_to_enable)
			if m and m.has_method("set_room_active"):
				m.set_room_active(true)


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and mirror_to_enable != NodePath():
		var m := get_node_or_null(mirror_to_enable)
		if m and m.has_method("set_room_active"):
			m.set_room_active(false)
