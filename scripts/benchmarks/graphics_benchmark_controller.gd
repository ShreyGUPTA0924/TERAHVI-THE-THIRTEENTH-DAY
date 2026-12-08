extends Node3D

@onready var player: CharacterBody3D = $PlayerBodycam
@onready var dir_light: DirectionalLight3D = $DirectionalLight3D
@onready var dining_bulb: OmniLight3D = $DiningBulb
@onready var corridor_bulb: OmniLight3D = $CorridorBulb
@onready var lantern_bulb: OmniLight3D = $LanternBulb
@onready var world_env: WorldEnvironment = $WorldEnvironment
@onready var dust_particles: CPUParticles3D = $IndoorDustParticles
@onready var drizzle_particles: CPUParticles3D = $OutdoorDrizzleParticles
@onready var mirror_viewport: SubViewport = $MirrorRig/MirrorViewport
@onready var metrics_label: Label = $HUD/MetricsLabel

var auto_run: bool = false
var preset_name: String = "medium"
var target_res: Vector2i = Vector2i(1280, 720)
var elapsed: float = 0.0
var frames: int = 0
var frame_times_ms: Array[float] = []
var scene_ready_ms: float = 0.0
var t_init_usec: int = 0


func _enter_tree() -> void:
	t_init_usec = Time.get_ticks_usec()


func _ready() -> void:
	scene_ready_ms = float(Time.get_ticks_usec() - t_init_usec) / 1000.0
	var args := OS.get_cmdline_user_args() + OS.get_cmdline_args()
	for a in args:
		if a == "--benchmark":
			auto_run = true
		elif a.begins_with("--preset="):
			preset_name = a.split("=")[1].to_lower()
		elif a.begins_with("--res=1080"):
			target_res = Vector2i(1920, 1080)
		elif a.begins_with("--res=720"):
			target_res = Vector2i(1280, 720)

	_apply_preset(preset_name, target_res)
	if auto_run:
		player.automated_benchmark = true
		print("GFX_BENCH_START preset=%s res=%dx%d load_ms=%.2f adapter=%s" % [
			preset_name,
			target_res.x,
			target_res.y,
			scene_ready_ms,
			RenderingServer.get_video_adapter_name()
		])


func _apply_preset(preset: String, res: Vector2i) -> void:
	get_window().size = res
	var vp := get_viewport()
	match preset:
		"low":
			vp.scaling_3d_scale = 0.85
			dir_light.shadow_enabled = false
			dining_bulb.shadow_enabled = false
			corridor_bulb.shadow_enabled = true
			lantern_bulb.shadow_enabled = false
			player.flashlight.shadow_enabled = true
			dust_particles.amount = 24
			drizzle_particles.amount = 60
			world_env.environment.fog_density = 0.02
			mirror_viewport.size = Vector2i(256, 256)
			player.set_distortion_intensity(0.35)
		"high":
			vp.scaling_3d_scale = 1.0
			dir_light.shadow_enabled = true
			dining_bulb.shadow_enabled = true
			corridor_bulb.shadow_enabled = true
			lantern_bulb.shadow_enabled = true
			player.flashlight.shadow_enabled = true
			dust_particles.amount = 80
			drizzle_particles.amount = 220
			world_env.environment.fog_density = 0.032
			mirror_viewport.size = Vector2i(768, 768)
			player.set_distortion_intensity(1.0)
		_:
			# medium
			vp.scaling_3d_scale = 1.0
			dir_light.shadow_enabled = true
			dining_bulb.shadow_enabled = false
			corridor_bulb.shadow_enabled = true
			lantern_bulb.shadow_enabled = false
			player.flashlight.shadow_enabled = true
			dust_particles.amount = 50
			drizzle_particles.amount = 140
			world_env.environment.fog_density = 0.026
			mirror_viewport.size = Vector2i(512, 512)
			player.set_distortion_intensity(0.85)


func _physics_process(delta: float) -> void:
	if not auto_run:
		return
	# Scripted first-person camera tour: room -> turn past windows -> shadowed corridor
	if elapsed < 1.6:
		player.rotate_y(0.18 * delta)
	elif elapsed < 3.2:
		player.rotate_y(-0.32 * delta)
	else:
		player.rotate_y(0.12 * delta)


func _process(delta: float) -> void:
	var fps_now: int = Engine.get_frames_per_second()
	var draws := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var prims := int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	var mem_mb: float = Performance.get_monitor(Performance.MEMORY_STATIC) / (1024.0 * 1024.0)
	metrics_label.text = "Preset: %s | %dx%d | FPS: %d (%.2f ms) | Draws: %d | Prims: %d | StaticRAM: %.1f MB" % [
		preset_name.to_upper(),
		target_res.x,
		target_res.y,
		fps_now,
		delta * 1000.0,
		draws,
		prims,
		mem_mb
	]

	if auto_run:
		elapsed += delta
		frames += 1
		if elapsed >= 0.5:
			frame_times_ms.append(delta * 1000.0)
		if elapsed >= 4.5:
			_emit_summary_and_quit(draws, prims, mem_mb)


func _emit_summary_and_quit(draws: int, prims: int, mem_mb: float) -> void:
	frame_times_ms.sort()
	var n: int = frame_times_ms.size()
	var sum_ms: float = 0.0
	for ft in frame_times_ms:
		sum_ms += ft
	var avg_ms: float = sum_ms / max(1, n)
	var avg_fps: float = 1000.0 / max(0.01, avg_ms)
	var p95_ms: float = frame_times_ms[int(floor(0.95 * max(0, n - 1)))] if n > 0 else 0.0
	var max_ms: float = frame_times_ms[n - 1] if n > 0 else 0.0
	var min_fps: float = 1000.0 / max(0.01, max_ms)
	var vram_mb: float = Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / (1024.0 * 1024.0)
	var mem_info: Dictionary = OS.get_memory_info()
	var avail_mb: float = float(mem_info.get("available", 0)) / (1024.0 * 1024.0)
	print("GFX_BENCH_RESULT preset=%s res=%dx%d frames=%d avg_fps=%.2f min_fps=%.2f avg_ms=%.2f p95_ms=%.2f max_ms=%.2f draws=%d prims=%d static_ram_mb=%.2f vram_reported_mb=%.2f sys_avail_mb=%.1f" % [
		preset_name,
		target_res.x,
		target_res.y,
		frames,
		avg_fps,
		min_fps,
		avg_ms,
		p95_ms,
		max_ms,
		draws,
		prims,
		mem_mb,
		vram_mb,
		avail_mb
	])
	get_tree().quit(0)
