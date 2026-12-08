extends Node3D

@onready var player: CharacterBody3D = $PlayerBodycam
@onready var prompt_label: Label = $HUD/PromptLabel
@onready var inspect_panel: PanelContainer = $HUD/InspectPanel
@onready var inspect_title: Label = $HUD/InspectPanel/VBox/TitleLabel
@onready var inspect_note: Label = $HUD/InspectPanel/VBox/NoteLabel
@onready var subtitle_label: Label = $HUD/SubtitleLabel
@onready var fps_label: Label = $HUD/FPSLabel
@onready var comfort_panel: PanelContainer = $HUD/ComfortPanel
@onready var sway_slider: HSlider = $HUD/ComfortPanel/VBox/SwaySlider
@onready var dist_slider: HSlider = $HUD/ComfortPanel/VBox/DistortionSlider
@onready var fov_slider: HSlider = $HUD/ComfortPanel/VBox/FovSlider
@onready var sens_slider: HSlider = $HUD/ComfortPanel/VBox/SensSlider
@onready var subtitle_check: CheckButton = $HUD/ComfortPanel/VBox/SubtitlesCheck

var bench_mode: bool = false
var bench_elapsed: float = 0.0
var bench_frames: int = 0
var bench_frame_times_ms: Array[float] = []


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if "--benchmark" in args or "--benchmark" in OS.get_cmdline_args():
		bench_mode = true
		player.automated_benchmark = true
		print("BENCHMARK_START method=", ProjectSettings.get_setting("rendering/renderer/rendering_method"), " adapter=", RenderingServer.get_video_adapter_name())

	player.interaction_prompt_changed.connect(_on_prompt_changed)
	player.inspection_toggled.connect(_on_inspection_toggled)
	player.comfort_menu_toggled.connect(_on_comfort_toggled)

	sway_slider.value_changed.connect(func(v: float) -> void: player.set_sway_intensity(v))
	dist_slider.value_changed.connect(func(v: float) -> void: player.set_distortion_intensity(v))
	fov_slider.value_changed.connect(func(v: float) -> void: player.set_fov_degrees(v))
	sens_slider.value_changed.connect(func(v: float) -> void: player.set_mouse_sensitivity_scale(v))
	subtitle_check.toggled.connect(func(on: bool) -> void: subtitle_label.visible = on)


func _process(delta: float) -> void:
	fps_label.text = "FPS: %d | %.1f ms | [WASD] Move [Shift] Run [C] Crouch [E] Interact [F] Torch [V] Cam [N] NV [Esc] Comfort" % [
		Engine.get_frames_per_second(),
		delta * 1000.0
	]
	if bench_mode:
		bench_elapsed += delta
		bench_frames += 1
		if bench_elapsed > 0.25:
			bench_frame_times_ms.append(delta * 1000.0)
		if bench_elapsed >= 3.0:
			var avg_fps: float = float(bench_frames) / bench_elapsed
			var avg_ms: float = 0.0
			for ft in bench_frame_times_ms:
				avg_ms += ft
			if bench_frame_times_ms.size() > 0:
				avg_ms /= float(bench_frame_times_ms.size())
			print("BENCHMARK_RESULT frames=%d elapsed=%.3f avg_fps=%.2f avg_frame_ms=%.2f adapter=%s" % [
				bench_frames,
				bench_elapsed,
				avg_fps,
				avg_ms,
				RenderingServer.get_video_adapter_name()
			])
			get_tree().quit(0)


func _on_prompt_changed(txt: String) -> void:
	prompt_label.text = txt
	prompt_label.visible = not txt.is_empty()


func _on_inspection_toggled(active: bool, title: String, note: String) -> void:
	inspect_panel.visible = active
	inspect_title.text = title
	inspect_note.text = note


func _on_comfort_toggled(open: bool) -> void:
	comfort_panel.visible = open
