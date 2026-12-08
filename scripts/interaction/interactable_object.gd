extends StaticBody3D

@export var prompt_label: String = "[E] Interact"
@export var item_title: String = "Household Object"
@export var item_note: String = ""
@export var clue_id: String = ""
@export var pickup_item_id: String = ""
@export var interaction_type: String = "inspect" # inspect | pickup | dehleez | nagra | light_switch | mirror
@export var target_light_path: NodePath

@onready var mesh_node: MeshInstance3D = get_node_or_null("Mesh") as MeshInstance3D

var _base_mat: StandardMaterial3D = null
var _hovered: bool = false


func _ready() -> void:
	if mesh_node and mesh_node.get_active_material(0) is StandardMaterial3D:
		_base_mat = (mesh_node.get_active_material(0) as StandardMaterial3D).duplicate()
		mesh_node.set_surface_override_material(0, _base_mat)


func get_interact_prompt() -> String:
	return prompt_label


func set_hovered(active: bool) -> void:
	_hovered = active
	if _base_mat:
		# Very slight realistic specular/roughness shift only — zero outlines or glowing colors
		_base_mat.rim_enabled = active
		_base_mat.rim = 0.08 if active else 0.0
		_base_mat.rim_tint = 0.2


func interact(player: Node) -> void:
	match interaction_type:
		"pickup":
			if not pickup_item_id.is_empty() and has_node("/root/InventorySystem"):
				get_node("/root/InventorySystem").add_item(pickup_item_id)
			if not clue_id.is_empty() and has_node("/root/GameState"):
				get_node("/root/GameState").discover_clue(clue_id)
			queue_free()
		"light_switch":
			var l := get_node_or_null(target_light_path) as Light3D
			if l:
				l.visible = not l.visible
			_play_sfx("res://assets/audio/sfx/switch_latch_click.wav")
		"dehleez":
			player.ui_overlay_requested.emit("dehleez")
		"nagra":
			player.ui_overlay_requested.emit("nagra")
		"mirror":
			if has_node("/root/BehaviourTracker"):
				get_node("/root/BehaviourTracker").record_mirror_inspect()
			if player.has_method("begin_inspection"):
				# Non-pickup examination via subtitle/note notice
				var hud := get_tree().get_first_node_in_group("kothi_hud")
				if hud and hud.has_method("show_subtitle"):
					hud.show_subtitle("Aarav", "The mirror is draped in clean white cotton.")
		_:
			if player.has_method("begin_inspection"):
				player.begin_inspection(self, item_title, item_note, clue_id)


func _play_sfx(path: String) -> void:
	if not ResourceLoader.exists(path):
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = load(path)
	p.bus = &"Effects"
	get_parent().add_child(p)
	p.global_position = global_position
	p.finished.connect(p.queue_free)
	p.play()
