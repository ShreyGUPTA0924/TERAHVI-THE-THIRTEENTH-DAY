extends CharacterBody3D

signal interaction_prompt_changed(prompt_text: String, hovering: bool)
signal inspection_toggled(active: bool, title: String, note: String)
signal comfort_menu_toggled(open: bool)
signal ui_overlay_requested(panel_name: String)

@export var walk_speed: float = 2.85
@export var run_speed: float = 4.45
@export var crouch_speed: float = 1.65
@export var ground_accel: float = 10.0
@export var ground_decel: float = 12.0
@export var mouse_sensitivity: float = 0.0022
@export var base_fov: float = 84.0
@export var sway_intensity: float = 1.0
@export var head_bob_intensity: float = 1.0
@export var distortion_intensity: float = 1.0

@onready var head_pivot: Node3D = $HeadPivot
@onready var camera_offset: Node3D = $HeadPivot/CameraOffset
@onready var camera: Camera3D = $HeadPivot/CameraOffset/Camera3D
@onready var body_rig: Node3D = $BodyRig
@onready var left_leg: MeshInstance3D = $BodyRig/LeftLeg
@onready var right_leg: MeshInstance3D = $BodyRig/RightLeg
@onready var right_arm: MeshInstance3D = $BodyRig/RightArm
@onready var left_arm: MeshInstance3D = get_node_or_null("BodyRig/LeftArm") as MeshInstance3D
@onready var camcorder_mesh: Node3D = get_node_or_null("HeadPivot/CamcorderProp") as Node3D
@onready var lantern_mesh: Node3D = get_node_or_null("HeadPivot/LanternProp") as Node3D
@onready var recorder_mesh: Node3D = get_node_or_null("HeadPivot/RecorderProp") as Node3D
@onready var flashlight: SpotLight3D = get_node_or_null("HeadPivot/Flashlight") as SpotLight3D
@onready var lantern_light: OmniLight3D = get_node_or_null("HeadPivot/LanternLight") as OmniLight3D
@onready var ir_light: SpotLight3D = get_node_or_null("HeadPivot/IRLight") as SpotLight3D
@onready var raycast: RayCast3D = $HeadPivot/CameraOffset/Camera3D/InteractionRayCast3D
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var optics_rect: ColorRect = $OpticsLayer/BodycamOpticsRect
@onready var camcorder_layer: CanvasLayer = $CamcorderLayer
@onready var camcorder_rect: ColorRect = $CamcorderLayer/CamcorderShaderRect
@onready var inspect_anchor: Node3D = $HeadPivot/CameraOffset/Camera3D/InspectAnchor
@onready var footstep_player: AudioStreamPlayer3D = get_node_or_null("FootstepPlayer3D") as AudioStreamPlayer3D

var pitch: float = 0.0
var is_crouching: bool = false
var is_camcorder_up: bool = false
var is_night_vision: bool = false
var is_flashlight_on: bool = true
var is_inspecting: bool = false
var menu_open: bool = false
var external_ui_open: bool = false
var stride_phase: float = 0.0
var breath_phase: float = 0.0
var cam_roll_lag: float = 0.0
var hand_reach_timer: float = 0.0
var last_step_half: int = 0
var inspect_elapsed: float = 0.0
var inspected_id: String = ""
var inspected_node: Node3D = null
var inspected_prev_parent: Node = null
var inspected_prev_transform: Transform3D
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var automated_benchmark: bool = false
var current_hover_target: Object = null

var _stone_step_sfx: AudioStream = null
var _wood_step_sfx: AudioStream = null


func _ready() -> void:
	if not automated_benchmark:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if ResourceLoader.exists("res://assets/audio/sfx/footstep_stone.wav"):
		_stone_step_sfx = load("res://assets/audio/sfx/footstep_stone.wav")
	if ResourceLoader.exists("res://assets/audio/sfx/footstep_wood.wav"):
		_wood_step_sfx = load("res://assets/audio/sfx/footstep_wood.wav")

	if has_node("/root/SettingsManager"):
		var sm := get_node("/root/SettingsManager")
		sm.settings_changed.connect(_sync_from_settings)
		_sync_from_settings()
	else:
		camera.fov = base_fov
		_apply_accessibility_shaders()

	if has_node("/root/InventorySystem"):
		var inv := get_node("/root/InventorySystem")
		inv.active_equipment_changed.connect(_on_equipment_changed)
		_on_equipment_changed(inv.equipped_slot)
	else:
		_update_camcorder_visuals()


func _sync_from_settings() -> void:
	var sm := get_node_or_null("/root/SettingsManager")
	if not sm:
		return
	base_fov = float(sm.fov)
	mouse_sensitivity = float(sm.mouse_sensitivity)
	head_bob_intensity = float(sm.head_bob)
	sway_intensity = float(sm.camera_sway)
	distortion_intensity = 1.0 if bool(sm.post_processing) else 0.0
	camera.fov = base_fov
	_apply_accessibility_shaders()
	_refresh_light_shadows(int(sm.shadow_quality))


func _refresh_light_shadows(shadow_q: int) -> void:
	if flashlight:
		flashlight.shadow_enabled = shadow_q >= 1
	if lantern_light:
		lantern_light.shadow_enabled = shadow_q >= 2


func _on_equipment_changed(slot_id: String) -> void:
	if slot_id == "minidv_camcorder":
		is_camcorder_up = true
	else:
		is_camcorder_up = false
		is_night_vision = false
	if lantern_mesh:
		lantern_mesh.visible = (slot_id == "kerosene_lantern")
	if lantern_light:
		lantern_light.visible = (slot_id == "kerosene_lantern" and is_flashlight_on)
	if flashlight:
		flashlight.visible = (slot_id == "kerosene_lantern" and is_flashlight_on)
	if recorder_mesh:
		recorder_mesh.visible = (slot_id == "nagra_recorder")
	_update_camcorder_visuals()


func set_external_ui_open(open: bool) -> void:
	external_ui_open = open
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if (open or menu_open) else Input.MOUSE_MODE_CAPTURED)


func _unhandled_input(event: InputEvent) -> void:
	if automated_benchmark:
		return

	if event.is_action_pressed("toggle_comfort_menu"):
		if is_inspecting:
			_end_inspection()
			return
		if external_ui_open:
			ui_overlay_requested.emit("close_all")
			return
		menu_open = not menu_open
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if menu_open else Input.MOUSE_MODE_CAPTURED)
		comfort_menu_toggled.emit(menu_open)
		return

	if menu_open or external_ui_open:
		return

	if event.is_action_pressed("inventory_toggle"):
		ui_overlay_requested.emit("inventory")
		return

	if event.is_action_pressed("journal_toggle"):
		ui_overlay_requested.emit("ledger")
		return

	if event is InputEventMouseButton and event.pressed and not is_inspecting:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and has_node("/root/InventorySystem"):
			get_node("/root/InventorySystem").cycle_equipment(1)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and has_node("/root/InventorySystem"):
			get_node("/root/InventorySystem").cycle_equipment(-1)

	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		var look_scale: float = 0.35 if is_inspecting else 1.0
		rotate_y(-event.relative.x * mouse_sensitivity * look_scale)
		pitch = clamp(pitch - event.relative.y * mouse_sensitivity * look_scale, deg_to_rad(-78.0), deg_to_rad(82.0))
		head_pivot.rotation.x = pitch
		cam_roll_lag = clamp(cam_roll_lag - event.relative.x * 0.0007 * sway_intensity, -0.032, 0.032)

	if event.is_action_pressed("flashlight_toggle") and not is_inspecting:
		is_flashlight_on = not is_flashlight_on
		if flashlight and (not lantern_mesh or lantern_mesh.visible):
			flashlight.visible = is_flashlight_on
		if lantern_light and (not lantern_mesh or lantern_mesh.visible):
			lantern_light.visible = is_flashlight_on

	if event.is_action_pressed("camcorder_toggle") and not is_inspecting:
		if has_node("/root/InventorySystem"):
			var inv := get_node("/root/InventorySystem")
			inv.set_equipped("kerosene_lantern" if is_camcorder_up else "minidv_camcorder")
		else:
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
	if not menu_open and not external_ui_open and not is_inspecting and not automated_benchmark:
		input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	elif automated_benchmark:
		input_dir = Vector2(0.0, -1.0)

	var crouching_wanted: bool = (not menu_open and not external_ui_open and not is_inspecting and Input.is_action_pressed("crouch"))
	is_crouching = crouching_wanted
	var target_head_y: float = 0.96 if is_crouching else 1.50
	head_pivot.position.y = lerp(head_pivot.position.y, target_head_y, clamp(delta * 9.0, 0.0, 1.0))

	var capsule := collision_shape.shape as CapsuleShape3D
	if capsule:
		var target_h: float = 1.08 if is_crouching else 1.70
		capsule.height = lerp(capsule.height, target_h, clamp(delta * 9.0, 0.0, 1.0))
		collision_shape.position.y = capsule.height * 0.5

	var sprinting: bool = Input.is_action_pressed("sprint") and input_dir.y < 0.0 and not is_crouching
	var target_speed: float = crouch_speed if is_crouching else (run_speed if sprinting else walk_speed)
	var move_dir: Vector3 = (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()

	if move_dir.length() > 0.01:
		velocity.x = lerp(velocity.x, move_dir.x * target_speed, clamp(delta * ground_accel, 0.0, 1.0))
		velocity.z = lerp(velocity.z, move_dir.z * target_speed, clamp(delta * ground_accel, 0.0, 1.0))
		if has_node("/root/BehaviourTracker") and not automated_benchmark:
			get_node("/root/BehaviourTracker").record_walk_speed_sample(1.0 if sprinting else 0.5)
	else:
		velocity.x = lerp(velocity.x, 0.0, clamp(delta * ground_decel, 0.0, 1.0))
		velocity.z = lerp(velocity.z, 0.0, clamp(delta * ground_decel, 0.0, 1.0))

	move_and_slide()
	_update_body_and_camera_motion(delta)
	_update_raycast_prompt()

	if is_inspecting and has_node("/root/BehaviourTracker") and not inspected_id.is_empty():
		inspect_elapsed += delta
		get_node("/root/BehaviourTracker").add_object_inspect_time(inspected_id, delta)


func _update_body_and_camera_motion(delta: float) -> void:
	var horiz_speed: float = Vector2(velocity.x, velocity.z).length()
	breath_phase += delta * 1.65
	var breath_y: float = sin(breath_phase) * 0.004 * sway_intensity

	if horiz_speed > 0.25 and is_on_floor():
		stride_phase += delta * horiz_speed * 2.55
		var bob_y: float = abs(sin(stride_phase)) * -0.022 * head_bob_intensity
		var bob_x: float = cos(stride_phase * 0.5) * 0.014 * head_bob_intensity
		camera_offset.position = camera_offset.position.lerp(Vector3(bob_x, breath_y + bob_y, 0.0), clamp(delta * 12.0, 0.0, 1.0))
		var leg_swing: float = sin(stride_phase) * 0.36
		left_leg.rotation.x = leg_swing
		right_leg.rotation.x = -leg_swing
		var half_step := int(floor(stride_phase / PI))
		if half_step != last_step_half:
			last_step_half = half_step
			_play_footstep()
	else:
		camera_offset.position = camera_offset.position.lerp(Vector3(0.0, breath_y, 0.0), clamp(delta * 8.0, 0.0, 1.0))
		left_leg.rotation.x = lerp(left_leg.rotation.x, 0.0, clamp(delta * 10.0, 0.0, 1.0))
		right_leg.rotation.x = lerp(right_leg.rotation.x, 0.0, clamp(delta * 10.0, 0.0, 1.0))

	cam_roll_lag = lerp(cam_roll_lag, 0.0, clamp(delta * 8.0, 0.0, 1.0))
	camera_offset.rotation.z = cam_roll_lag

	if hand_reach_timer > 0.0:
		hand_reach_timer = max(0.0, hand_reach_timer - delta)
	var reach_angle: float = 1.05 if hand_reach_timer > 0.0 else (0.85 if is_camcorder_up else 0.22)
	right_arm.rotation.x = lerp(right_arm.rotation.x, reach_angle, clamp(delta * 12.0, 0.0, 1.0))
	if left_arm:
		left_arm.rotation.x = lerp(left_arm.rotation.x, 0.55 if is_inspecting else 0.08, clamp(delta * 10.0, 0.0, 1.0))

	if lantern_mesh and lantern_mesh.visible:
		lantern_mesh.rotation.z = sin(stride_phase * 0.5) * 0.05 * sway_intensity


func _play_footstep() -> void:
	if not footstep_player or automated_benchmark:
		return
	var use_wood: bool = false
	if has_node("/root/GameState"):
		var loc: String = get_node("/root/GameState").current_location
		if "Study" in loc or "Bedroom" in loc or "Upper" in loc or "Staircase" in loc:
			use_wood = true
	footstep_player.stream = _wood_step_sfx if (use_wood and _wood_step_sfx) else _stone_step_sfx
	if footstep_player.stream:
		footstep_player.pitch_scale = randf_range(0.92, 1.08)
		footstep_player.play()


func _update_raycast_prompt() -> void:
	if is_inspecting:
		_set_hover_target(null)
		interaction_prompt_changed.emit("[E] Put down", true)
		return
	if not menu_open and not external_ui_open and raycast.is_colliding():
		var target := raycast.get_collider()
		if target and target.has_method("get_interact_prompt"):
			_set_hover_target(target)
			interaction_prompt_changed.emit(target.get_interact_prompt(), true)
			return
	_set_hover_target(null)
	interaction_prompt_changed.emit("", false)


func _set_hover_target(new_target: Object) -> void:
	if current_hover_target == new_target:
		return
	if current_hover_target and is_instance_valid(current_hover_target) and current_hover_target.has_method("set_hovered"):
		current_hover_target.set_hovered(false)
	current_hover_target = new_target
	if current_hover_target and is_instance_valid(current_hover_target) and current_hover_target.has_method("set_hovered"):
		current_hover_target.set_hovered(true)


func _try_interact() -> void:
	if not raycast.is_colliding():
		return
	var target := raycast.get_collider()
	if target and target.has_method("interact"):
		hand_reach_timer = 0.25
		target.interact(self)


func begin_inspection(prop: Node3D, title: String, note: String, clue_id: String = "") -> void:
	if is_inspecting:
		return
	is_inspecting = true
	inspected_id = title
	inspect_elapsed = 0.0
	inspected_node = prop
	inspected_prev_parent = prop.get_parent()
	inspected_prev_transform = prop.global_transform
	inspected_prev_parent.remove_child(prop)
	inspect_anchor.add_child(prop)
	prop.position = Vector3.ZERO
	prop.rotation = Vector3(0.22, 0.35, 0.0)
	if not clue_id.is_empty() and has_node("/root/GameState"):
		get_node("/root/GameState").discover_clue(clue_id)
	inspection_toggled.emit(true, title, note)


func _end_inspection() -> void:
	if not is_inspecting or not inspected_node:
		return
	inspect_anchor.remove_child(inspected_node)
	inspected_prev_parent.add_child(inspected_node)
	inspected_node.global_transform = inspected_prev_transform
	inspected_node = null
	inspected_id = ""
	is_inspecting = false
	inspection_toggled.emit(false, "", "")


func _update_camcorder_visuals() -> void:
	if camcorder_mesh:
		camcorder_mesh.visible = is_camcorder_up
	camcorder_layer.visible = is_camcorder_up
	if ir_light:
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
