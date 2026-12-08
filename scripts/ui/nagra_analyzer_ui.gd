extends Control

signal closed

const STEM_PATHS := {
	"env": "res://assets/audio/nagra_poc/stem_1_environment.wav",
	"hum": "res://assets/audio/nagra_poc/stem_2_electrical_hum.wav",
	"voice": "res://assets/audio/nagra_poc/stem_3_voices.wav",
	"anom": "res://assets/audio/nagra_poc/stem_4_room_anomaly.wav",
}
const PEAKS_PATH := "res://assets/audio/nagra_poc/waveform_peaks.json"

var _players: Dictionary = {}
var _stem_gains: Dictionary = {"env": 0.45, "hum": 0.35, "voice": 0.90, "anom": 0.85}
var _is_playing: bool = false
var _playhead: float = 0.0
var _duration: float = 10.0
var _peaks: Dictionary = {}
var _splice_repaired: bool = false

var _scrub_slider: HSlider
var _time_label: Label
var _reel_l: Label
var _reel_r: Label
var _wave_draw: Control
var _splice_status: Label
var _sync_ignore: bool = false


func _ready() -> void:
	visible = false
	_load_stems_and_peaks()
	_build_ui()


func open_nagra() -> void:
	visible = true


func close_nagra() -> void:
	_stop_all()
	visible = false
	closed.emit()


func _load_stems_and_peaks() -> void:
	var bus_map := {
		"env": &"Stem_Environment",
		"hum": &"Stem_Hum",
		"voice": &"Stem_Voice",
		"anom": &"Stem_RoomAnomaly",
	}
	for k in STEM_PATHS.keys():
		var p := AudioStreamPlayer.new()
		p.bus = bus_map[k]
		if ResourceLoader.exists(STEM_PATHS[k]):
			p.stream = load(STEM_PATHS[k])
		add_child(p)
		_players[k] = p
		if p.stream:
			_duration = max(_duration, p.stream.get_length())

	if FileAccess.file_exists(PEAKS_PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PEAKS_PATH))
		if parsed is Dictionary:
			_peaks = parsed.get("stems", {})
			_duration = float(parsed.get("duration_sec", _duration))


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.03, 0.03, 0.85)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(820, 540)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.14, 0.13, 1.0)
	style.border_color = Color(0.45, 0.42, 0.35, 1.0)
	style.set_border_width_all(3)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	margin.add_child(vb)

	var hdr := Label.new()
	hdr.text = "NAGRA IV-S ANALOGUE WORKSTATION — REEL: PROTOTYPE 4-STEM ARCHIVE"
	hdr.add_theme_font_size_override("font_size", 18)
	vb.add_child(hdr)

	var meta := Label.new()
	meta.text = "44.1 kHz / 16-bit Master | Origin: Devendra Rawat Archive | Sync Status: Locked"
	meta.modulate = Color(0.8, 0.78, 0.7, 0.85)
	vb.add_child(meta)

	# Reel visual + Waveform oscilloscope
	var reel_row := HBoxContainer.new()
	reel_row.add_theme_constant_override("separation", 24)
	vb.add_child(reel_row)

	_reel_l = Label.new()
	_reel_l.text = "( ◉ )"
	_reel_l.add_theme_font_size_override("font_size", 28)
	reel_row.add_child(_reel_l)

	_wave_draw = _WaveformView.new()
	_wave_draw.custom_minimum_size = Vector2(600, 110)
	_wave_draw.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	(_wave_draw as _WaveformView).setup(self)
	reel_row.add_child(_wave_draw)

	_reel_r = Label.new()
	_reel_r.text = "( ◉ )"
	_reel_r.add_theme_font_size_override("font_size", 28)
	reel_row.add_child(_reel_r)

	# Timeline & scrub
	var scrub_row := HBoxContainer.new()
	vb.add_child(scrub_row)
	_scrub_slider = HSlider.new()
	_scrub_slider.min_value = 0.0
	_scrub_slider.max_value = _duration
	_scrub_slider.step = 0.05
	_scrub_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scrub_slider.value_changed.connect(func(v: float) -> void:
		if _sync_ignore:
			return
		_seek_all(v)
	)
	scrub_row.add_child(_scrub_slider)

	_time_label = Label.new()
	_time_label.custom_minimum_size = Vector2(120, 0)
	_time_label.text = "00.0 / 10.0 s"
	scrub_row.add_child(_time_label)

	# Transport buttons
	var tr := HBoxContainer.new()
	tr.add_theme_constant_override("separation", 10)
	vb.add_child(tr)

	var play_b := Button.new()
	play_b.text = "Play / Pause"
	play_b.pressed.connect(toggle_playback)
	tr.add_child(play_b)

	var rew_b := Button.new()
	rew_b.text = "<< Rewind (-2s)"
	rew_b.pressed.connect(func() -> void:
		BehaviourTracker.record_tape_rewind()
		_seek_all(max(0.0, _playhead - 2.0))
	)
	tr.add_child(rew_b)

	var ff_b := Button.new()
	ff_b.text = "Fast-Fwd (+2s) >>"
	ff_b.pressed.connect(func() -> void: _seek_all(min(_duration - 0.1, _playhead + 2.0)))
	tr.add_child(ff_b)

	var notch_b := CheckButton.new()
	notch_b.text = "50Hz Hum Notch"
	notch_b.toggled.connect(func(on: bool) -> void:
		var idx := AudioServer.get_bus_index("Stem_Hum")
		if idx >= 0:
			AudioServer.set_bus_effect_enabled(idx, 0, on)
	)
	tr.add_child(notch_b)

	var bp_b := CheckButton.new()
	bp_b.text = "Voice Bandpass"
	bp_b.toggled.connect(func(on: bool) -> void:
		var idx := AudioServer.get_bus_index("Stem_Voice")
		if idx >= 0:
			AudioServer.set_bus_effect_enabled(idx, 0, on)
	)
	tr.add_child(bp_b)

	# 4 Stem Mixers
	var stems_grid := VBoxContainer.new()
	vb.add_child(stems_grid)
	stems_grid.add_child(_stem_slider("Stem 1 — Wind / Environment", "env"))
	stems_grid.add_child(_stem_slider("Stem 2 — 50Hz Hum & Tape Hiss", "hum"))
	stems_grid.add_child(_stem_slider("Stem 3 — Devendra Voice", "voice"))
	stems_grid.add_child(_stem_slider("Stem 4 — Ceiling Footsteps & Anomaly", "anom"))

	# Splice Repair Prototype
	var sp_row := HBoxContainer.new()
	sp_row.add_theme_constant_override("separation", 12)
	vb.add_child(sp_row)
	var sp_btn := Button.new()
	sp_btn.text = "Align & Repair Magnetic Splice (Prototype)"
	sp_btn.pressed.connect(func() -> void:
		_splice_repaired = true
		_splice_status.text = "Splice aligned (6.30s–7.80s): Hidden whisper & -0.30s pre-clap breath clarified."
	)
	sp_row.add_child(sp_btn)
	_splice_status = Label.new()
	_splice_status.text = "Splice status: Raw unaligned seam near 6.5s."
	sp_row.add_child(_splice_status)

	var close_b := Button.new()
	close_b.text = "Step Back from Nagra [Esc]"
	close_b.pressed.connect(close_nagra)
	vb.add_child(close_b)


func _stem_slider(label_txt: String, key: String) -> HBoxContainer:
	var hb := HBoxContainer.new()
	var l := Label.new()
	l.text = label_txt
	l.custom_minimum_size = Vector2(280, 0)
	hb.add_child(l)
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.4
	s.step = 0.05
	s.value = _stem_gains[key]
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.value_changed.connect(func(v: float) -> void:
		_stem_gains[key] = v
		var p: AudioStreamPlayer = _players.get(key)
		if p:
			p.volume_db = linear_to_db(max(0.0001, v))
		_wave_draw.queue_redraw()
	)
	hb.add_child(s)
	return hb


func toggle_playback() -> void:
	if _is_playing:
		_stop_all()
	else:
		_start_all(_playhead)


func _start_all(pos_sec: float) -> void:
	_playhead = clamp(pos_sec, 0.0, max(0.0, _duration - 0.05))
	for k in _players.keys():
		var p: AudioStreamPlayer = _players[k]
		if p.stream:
			p.volume_db = linear_to_db(max(0.0001, float(_stem_gains[k])))
			p.play(_playhead)
	_is_playing = true


func _stop_all() -> void:
	for k in _players.keys():
		(_players[k] as AudioStreamPlayer).stop()
	_is_playing = false


func _seek_all(pos_sec: float) -> void:
	_playhead = clamp(pos_sec, 0.0, max(0.0, _duration - 0.05))
	if _is_playing:
		for k in _players.keys():
			var p: AudioStreamPlayer = _players[k]
			if p.stream:
				p.play(_playhead)
	_update_readouts()


func get_stem_sync_positions() -> Dictionary:
	var out := {}
	for k in _players.keys():
		out[k] = (_players[k] as AudioStreamPlayer).get_playback_position()
	return out


func _process(delta: float) -> void:
	if _is_playing:
		var ref_p: AudioStreamPlayer = _players.get("voice")
		if ref_p and ref_p.playing:
			_playhead = ref_p.get_playback_position()
		else:
			_playhead += delta
		if _playhead >= _duration:
			_stop_all()
			_playhead = 0.0
		_update_readouts()


func _update_readouts() -> void:
	_sync_ignore = true
	_scrub_slider.value = _playhead
	_sync_ignore = false
	_time_label.text = "%04.1f / %04.1f s" % [_playhead, _duration]
	var spin := ["( ◉ )", "( ◎ )", "( ● )", "( ◎ )"]
	var f := int(_playhead * 6.0) % 4
	_reel_l.text = spin[f] if _is_playing else "( ◉ )"
	_reel_r.text = spin[(f + 2) % 4] if _is_playing else "( ◉ )"
	_wave_draw.queue_redraw()


class _WaveformView extends Control:
	var owner_ui: Control

	func setup(ui: Control) -> void:
		owner_ui = ui

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.08, 0.06, 1.0))
		if not owner_ui:
			return
		var peaks: Dictionary = owner_ui._peaks
		var env_arr: Array = peaks.get("environment", [])
		var v_arr: Array = peaks.get("voices", [])
		var a_arr: Array = peaks.get("room_anomaly", [])
		var count: int = min(env_arr.size(), min(v_arr.size(), a_arr.size()))
		if count > 0:
			var step_x: float = size.x / float(count)
			var mid_y: float = size.y * 0.5
			for i in range(count):
				var amp: float = (
					float(env_arr[i]) * float(owner_ui._stem_gains["env"]) * 0.5
					+ float(v_arr[i]) * float(owner_ui._stem_gains["voice"])
					+ float(a_arr[i]) * float(owner_ui._stem_gains["anom"])
				)
				var h: float = clamp(amp * mid_y * 0.85, 2.0, mid_y - 4.0)
				var x: float = float(i) * step_x
				var col := Color(0.45, 0.85, 0.55, 0.9) if not owner_ui._splice_repaired else Color(0.7, 0.95, 0.65, 0.95)
				draw_line(Vector2(x, mid_y - h), Vector2(x, mid_y + h), col, 1.5)
		var px: float = (owner_ui._playhead / max(0.01, owner_ui._duration)) * size.x
		draw_line(Vector2(px, 0.0), Vector2(px, size.y), Color(0.95, 0.45, 0.3, 1.0), 2.0)
