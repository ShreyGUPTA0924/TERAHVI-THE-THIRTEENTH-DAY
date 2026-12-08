extends CharacterBody3D

signal interaction_prompt_changed(prompt_text: String)
signal inspection_toggled(active: bool, title: String, note: String)
signal comfort_menu_toggled(open: bool)

@export var walk_speed: float = 3.1
@export var run_speed: float = 4.9
@export var crouch_speed: float = 1.75
@export var ground_accel: float = 10.0
@export var ground_decel: float = 12.0
@export var mouse_sensitivity: float = 0.0022
@export var base_fov: float = 84.0
@export var sway_intensity: float = 1.0
@export var distortion_intensity: float = 1.0

@onready var head_pivot: Node3D = $HeadPivot
@onready var camera_offset: Node3D = $HeadPivot/CameraOffset
@onready var camera: Camera3D = $HeadPivot/CameraOffset/Camera3D
@onready var body_rig: Node3D = $BodyRig
@onready var left_leg: MeshInstance3D = $BodyRig/LeftLeg
@onready var right_leg: MeshInstance3D = $BodyRig/RightLeg
@onready var right_arm: MeshInstance3D = $BodyRig/RightArm
@onready var camcorder_mesh: MeshInstance3D = $HeadPivot/CamcorderProp
@onready var flashlight: SpotLight3D = $HeadPivot/Flashlight
@onready var ir_light: SpotLight3D = $HeadPivot/IRLight
@onready var raycast: RayCast3D = $HeadPivot/CameraOffset/Camera3D/InteractionRayCast3D
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var optics_rect: ColorRect = $OpticsLayer/BodycamOpticsRect
@onready var camcorder_layer: CanvasLayer = $CamcorderLayer
@onready var camcorder_rect: ColorRect = $CamcorderLayer/CamcorderShaderRect
@onready var inspect_anchor: Node3D = $HeadPivot/CameraOffset/Camera3D/InspectAnchor

var pitch: float = 0.0
var is_crouching: bool = false
var is_camcorder_up: bool = false
var is_night_vision: bool = false
var is_flashlight_on: bool = true
var is_inspecting: bool = false
var menu_open: bool = false
var stride_phase: float = 0.0
var breath_phase: float = 0.0
var cam_roll_lag: float = 0.0
var inspected_node: Node3D = null
var inspected_prev_parent: Node = null
var inspected_prev_transform: Transform3D
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var automated_benchmark: bool = false


func _ready() -> void:
	if not automated_benchmark:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	camera.fov = base_fov
	_apply_accessibility_shaders()
	_update_camcorder_visuals()


func _unhandled_input(event: InputEvent) -> void:
	if automated_benchmark:
		return

	if event.is_action_pressed("toggle_comfort_menu"):
		menu_open = not menu_open
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if menu_open else Input.MOUSE_MODE_CAPTURED)
		comfort_menu_toggled.emit(menu_open)
		return

	if menu_open:
		return

	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		var look_scale: float = 0.35 if is_inspecting else 1.0
		rotate_y(-event.relative.x * mouse_sensitivity * look_scale)
		pitch = clamp(pitch - event.relative.y * mouse_sensitivity * look_scale, deg_to_rad(-78.0), deg_to_rad(82.0))
		head_pivot.rotation.x = pitch
		cam_roll_lag = clamp(cam_roll_lag - event.relative.x * 0.0007 * sway_intensity, -0.035, 0.035)

	if event.is_action_pressed("flashlight_toggle") and not is_inspecting:
		is_flashlight_on = not is_flashlight_on
		flashlight.visible = is_flashlight_on

	if event.is_action_pressed("camcorder_toggle") and not is_inspecting:
		is_camcorder_up = not is_camcorder_up
		if not is_camcorder_up:
			is_night_vision = false
		_update_camcorder_visuals()

	if event.is_action_pressed("night_vision_toggle") and is_camcorder_up:
		is_night_vision = not is_night_vision
		_update_camcorder_visuals()

	if event.is_action_pressed("interact"):
		if is_inspecting:
			_end_inspection()
		else:
			_try_interact()


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	var input_dir := Vector2.ZERO
	if not menu_open and not is_inspecting and not automated_benchmark:
		input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	elif automated_benchmark:
		input_dir = Vector2(0.0, -1.0)

	var crouching_wanted: bool = (not menu_open and not is_inspecting and Input.is_action_pressed("crouch"))
	is_crouching = crouching_wanted
	var target_head_y: float = 0.96 if is_crouching else 1.50
	head_pivot.position.y = lerp(head_pivot.position.y, target_head_y, clamp(delta * 9.0, 0.0, 1.0))

	var capsule := collision_shape.shape as CapsuleShape3D
	if capsule:
		var target_h: float = 1.08 if is_crouching else 1.70
		capsule.height = lerp(capsule.height, target_h, clamp(delta * 9.0, 0.0, 1.0))
		collision_shape.position.y = capsule.height * 0.5

	var target_speed: float = crouch_speed if is_crouching else (run_speed if Input.is_action_pressed("sprint") and input_dir.y < 0.0 else walk_speed)
	var move_dir: Vector3 = (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()

	if move_dir.length() > 0.01:
		velocity.x = lerp(velocity.x, move_dir.x * target_speed, clamp(delta * ground_accel, 0.0, 1.0))
		velocity.z = lerp(velocity.z, move_dir.z * target_speed, clamp(delta * ground_accel, 0.0, 1.0))
	else:
		velocity.x = lerp(velocity.x, 0.0, clamp(delta * ground_decel, 0.0, 1.0))
		velocity.z = lerp(velocity.z, 0.0, clamp(delta * ground_decel, 0.0, 1.0))

	move_and_slide()
	_update_body_and_camera_motion(delta)
	_update_raycast_prompt()


func _update_body_and_camera_motion(delta: float) -> void:
	var horiz_speed: float = Vector2(velocity.x, velocity.z).length()
	breath_phase += delta * 1.65
	var breath_y: float = sin(breath_phase) * 0.004 * sway_intensity

	if horiz_speed > 0.25:
		stride_phase += delta * horiz_speed * 2.6
		var bob_y: float = abs(sin(stride_phase)) * -0.022 * sway_intensity
		var bob_x: float = cos(stride_phase * 0.5) * 0.014 * sway_intensity
		camera_offset.position = camera_offset.position.lerp(Vector3(bob_x, breath_y + bob_y, 0.0), clamp(delta * 12.0, 0.0, 1.0))
		# Synchronized full-body legs swing
		var leg_swing: float = sin(stride_phase) * 0.38
		left_leg.rotation.x = leg_swing
		right_leg.rotation.x = -leg_swing
	else:
		camera_offset.position = camera_offset.position.lerp(Vector3(0.0, breath_y, 0.0), clamp(delta * 8.0, 0.0, 1.0))
		left_leg.rotation.x = lerp(left_leg.rotation.x, 0.0, clamp(delta * 10.0, 0.0, 1.0))
		right_leg.rotation.x = lerp(right_leg.rotation.x, 0.0, clamp(delta * 10.0, 0.0, 1.0))

	cam_roll_lag = lerp(cam_roll_lag, 0.0, clamp(delta * 8.0, 0.0, 1.0))
	camera_offset.rotation.z = cam_roll_lag
	right_arm.rotation.x = lerp(right_arm.rotation.x, 0.85 if is_camcorder_up else 0.12, clamp(delta * 10.0, 0.0, 1.0))


func _update_raycast_prompt() -> void:
	if is_inspecting:
		interaction_prompt_changed.emit("[E] Put down object")
		return
	if raycast.is_colliding():
		var target := raycast.get_collider()
		if target and target.has_method("get_interact_prompt"):
			interaction_prompt_changed.emit(target.get_interact_prompt())
			return
	interaction_prompt_changed.emit("")


func _try_interact() -> void:
	if not raycast.is_colliding():
		return
	var target := raycast.get_collider()
	if target and target.has_method("interact"):
		target.interact(self)


func begin_inspection(prop: Node3D, title: String, note: String) -> void:
	if is_inspecting:
		return
	is_inspecting = true
	inspected_node = prop
	inspected_prev_parent = prop.get_parent()
	inspected_prev_transform = prop.global_transform
	inspected_prev_parent.remove_child(prop)
	inspect_anchor.add_child(prop)
	prop.position = Vector3.ZERO
	prop.rotation = Vector3(0.25, 0.4, 0.0)
	inspection_toggled.emit(true, title, note)


func _end_inspection() -> void:
	if not is_inspecting or not inspected_node:
		return
	inspect_anchor.remove_child(inspected_node)
	inspected_prev_parent.add_child(inspected_node)
	inspected_node.global_transform = inspected_prev_transform
	inspected_node = null
	is_inspecting = false
	inspection_toggled.emit(false, "", "")


func _update_camcorder_visuals() -> void:
	camcorder_mesh.visible = is_camcorder_up
	camcorder_layer.visible = is_camcorder_up
	ir_light.visible = is_camcorder_up and is_night_vision
	var mat := camcorder_rect.material as ShaderMaterial
	if mat:
		mat.set_shader_parameter("night_vision_enabled", is_night_vision)


func _apply_accessibility_shaders() -> void:
	camera.fov = base_fov
	var mat := optics_rect.material as ShaderMaterial
	if mat:
		mat.set_shader_parameter("distortion_amount", distortion_intensity)


func set_sway_intensity(value: float) -> void:
	sway_intensity = clamp(value, 0.0, 1.0)


func set_distortion_intensity(value: float) -> void:
	distortion_intensity = clamp(value, 0.0, 1.0)
	_apply_accessibility_shaders()


func set_fov_degrees(value: float) -> void:
	base_fov = clamp(value, 75.0, 95.0)
	camera.fov = base_fov


func set_mouse_sensitivity_scale(value: float) -> void:
	mouse_sensitivity = clamp(value, 0.0005, 0.006)
