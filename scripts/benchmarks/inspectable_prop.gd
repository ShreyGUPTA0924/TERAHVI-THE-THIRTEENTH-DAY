extends StaticBody3D

@export var item_title: String = "Nagra Tape Box — 14TH DAY"
@export var item_note: String = "DO NOT PLAY BEFORE TERAHVI. Magnetic splice visible near reel midpoint."


func get_interact_prompt() -> String:
	return "[E] Inspect " + item_title


func interact(player: Node) -> void:
	if player.has_method("begin_inspection"):
		player.begin_inspection(self, item_title, item_note)
