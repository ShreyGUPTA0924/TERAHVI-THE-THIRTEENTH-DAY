extends Node3D

@export var player_camera_path: NodePath
@export var start_active: bool = true

@onready var mirror_viewport: SubViewport = $MirrorViewport
@onready var mirror_camera: Camera3D = $MirrorViewport/MirrorCamera3D
@onready var mirror_mesh: MeshInstance3D = $MirrorMesh

var player_camera: Camera3D = null
var _room_active: bool = true


func _ready() -> void:
	_room_active = start_active
	if player_camera_path != NodePath():
		player_camera = get_node_or_null(player_camera_path) as Camera3D
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = mirror_viewport.get_texture()
	mat.roughness = 0.06
	mat.metallic = 0.15
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mirror_mesh.set_surface_override_material(0, mat)
	if has_node("/root/SettingsManager"):
		get_node("/root/SettingsManager").settings_changed.connect(_apply_mirror_quality)
		_apply_mirror_quality()
	set_room_active(_room_active)


func _apply_mirror_quality() -> void:
	var sm := get_node_or_null("/root/SettingsManager")
	if not sm:
		return
	var res: int = 256 if sm.shadow_quality == 0 else (512 if sm.shadow_quality == 1 else 768)
	mirror_viewport.size = Vector2i(res, res)


func set_room_active(active: bool) -> void:
	_room_active = active
	if mirror_viewport:
		mirror_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS if active else SubViewport.UPDATE_DISABLED


func _process(_delta: float) -> void:
	if not _room_active or not player_camera:
		return
	var mirror_plane_pos: Vector3 = mirror_mesh.global_position
	var mirror_normal: Vector3 = mirror_mesh.global_transform.basis.z.normalized()
	var cam_pos: Vector3 = player_camera.global_position
	var dist_to_plane: float = (cam_pos - mirror_plane_pos).dot(mirror_normal)
	var reflected_pos: Vector3 = cam_pos - 2.0 * dist_to_plane * mirror_normal

	var cam_forward: Vector3 = -player_camera.global_transform.basis.z
	var reflected_forward: Vector3 = cam_forward - 2.0 * cam_forward.dot(mirror_normal) * mirror_normal
	var cam_up: Vector3 = player_camera.global_transform.basis.y
	var reflected_up: Vector3 = cam_up - 2.0 * cam_up.dot(mirror_normal) * mirror_normal

	mirror_camera.fov = player_camera.fov
	mirror_camera.global_position = reflected_pos
	mirror_camera.look_at(reflected_pos + reflected_forward, reflected_up)
