extends Node3D

const KothiMaterialLibrary = preload("res://scripts/environment/kothi_material_library.gd")

var mats: KothiMaterialLibrary
var _wall_col_group: StaticBody3D
var _occluder_root: Node3D
var _player_cam: Camera3D


func build_kothi(player_cam: Camera3D, hud_target: Node) -> Dictionary:
	_player_cam = player_cam
	mats = KothiMaterialLibrary.new()

	_wall_col_group = StaticBody3D.new()
	_wall_col_group.name = "KothiStaticCollision"
	add_child(_wall_col_group)

	_occluder_root = Node3D.new()
	_occluder_root.name = "Occluders"
	add_child(_occluder_root)

	var mat_stone: StandardMaterial3D = mats.get_pbr("kumaon_stone", Vector3(0.45, 0.45, 0.45), 0.05)
	var mat_plaster: StandardMaterial3D = mats.get_pbr("aged_plaster", Vector3(0.5, 0.5, 0.5), 0.08)
	var mat_wood: StandardMaterial3D = mats.get_pbr("deodar_wood", Vector3(0.7, 0.7, 0.7), -0.08)
	var mat_floor: StandardMaterial3D = mats.get_pbr("cement_floor", Vector3(0.5, 0.5, 0.5), 0.0)
	var mat_slate: StandardMaterial3D = mats.get_pbr("slate_roof", Vector3(0.5, 0.5, 0.5), -0.05)
	var mat_brass: StandardMaterial3D = mats.get_solid("brass", Color(0.78, 0.60, 0.24), 0.85, 0.30)
	var mat_steel: StandardMaterial3D = mats.get_solid("steel", Color(0.74, 0.77, 0.79), 0.88, 0.26)
	var mat_copper: StandardMaterial3D = mats.get_solid("copper", Color(0.72, 0.38, 0.24), 0.82, 0.32)
	var mat_glass: StandardMaterial3D = mats.get_solid("glass", Color(0.68, 0.78, 0.86, 0.26), 0.1, 0.08, true)
	var mat_cloth: StandardMaterial3D = mats.get_solid("cloth", Color(0.84, 0.82, 0.76), 0.0, 0.94)
	var mat_dark: StandardMaterial3D = mats.get_solid("dark_device", Color(0.14, 0.14, 0.15), 0.35, 0.48)
	var mat_blanket: StandardMaterial3D = mats.get_solid("blanket", Color(0.42, 0.18, 0.16), 0.0, 0.92)
	var mat_soil: StandardMaterial3D = mats.get_solid("soil", Color(0.18, 0.15, 0.12), 0.0, 0.95)

	# 1. Exterior Himalayan misty ridge ground & approach path
	_add_box(Vector3(0, -0.15, 4.0), Vector3(44.0, 0.3, 44.0), mat_soil, true, false)
	_add_box(Vector3(0, 0.02, 12.5), Vector3(3.2, 0.06, 12.0), mat_floor, true, false)

	# 2. Ground Floor Slab (Y=0) & Entrance Porch Steps (Zone 1)
	_add_box(Vector3(0, -0.05, 0.0), Vector3(19.6, 0.12, 11.4), mat_floor, true, false)
	_add_box(Vector3(0, -0.04, 7.2), Vector3(5.2, 0.12, 3.4), mat_stone, true, false)
	_add_box(Vector3(0, -0.09, 9.2), Vector3(3.4, 0.10, 0.7), mat_stone, true, false)

	# Dehleez wooden threshold beam & Aipan mat (Zone 1)
	_add_box(Vector3(0, 0.055, 5.4), Vector3(1.5, 0.09, 0.26), mat_wood, true, false)
	var aipan_mat: StandardMaterial3D = mats.get_prop_tex("aipan", "res://assets/textures/props/aipan_traditional.png", 0.85)
	_add_box(Vector3(0, 0.018, 4.85), Vector3(1.3, 0.01, 0.65), aipan_mat, false, false)
	_add_interactable(Vector3(0, 0.15, 5.35), Vector3(1.4, 0.4, 0.45), mat_wood, "[E] Examine the Dehleez", "Dehleez Threshold", "", "", "", "dehleez", NodePath(), false)
	# Shoes neatly outside entrance
	_add_box(Vector3(-1.1, 0.06, 6.0), Vector3(0.12, 0.10, 0.26), mat_dark, false, false)
	_add_box(Vector3(-0.92, 0.06, 6.04), Vector3(0.12, 0.10, 0.26), mat_dark, false, false)

	# 3. Outer Mansion Stone Walls (Ground & Upper)
	# South facade with entrance doorway at X=-0.75..0.75
	_add_wall_with_door(Vector3(-5.15, 1.55, 5.4), Vector3(8.9, 3.1, 0.28), mat_stone, true)
	_add_wall_with_door(Vector3(5.15, 1.55, 5.4), Vector3(8.9, 3.1, 0.28), mat_stone, true)
	_add_box(Vector3(0, 2.65, 5.4), Vector3(1.5, 0.9, 0.28), mat_stone, true, true)
	_add_door(Vector3(-0.72, 0, 5.4), "door_main_entrance", mat_wood, 86.0)

	# North exterior wall (Z=-5.6, full 2 stories tall, window cutouts for kitchen/corridor)
	_add_box(Vector3(-5.8, 3.1, -5.6), Vector3(7.6, 6.2, 0.28), mat_stone, true, true)
	_add_box(Vector3(0.0, 3.1, -5.6), Vector3(4.0, 6.2, 0.28), mat_stone, true, true)
	_add_box(Vector3(5.8, 3.1, -5.6), Vector3(7.6, 6.2, 0.28), mat_stone, true, true)
	# Upper North Window Glass (Study / Corridor)
	_add_box(Vector3(2.0, 1.0, -5.6), Vector3(1.6, 2.0, 0.28), mat_stone, true, false)
	_add_box(Vector3(2.0, 4.4, -5.6), Vector3(1.6, 3.6, 0.28), mat_stone, true, false)
	_add_box(Vector3(2.0, 2.3, -5.6), Vector3(1.6, 0.6, 0.06), mat_glass, false, false)

	# West exterior wall (X=-9.6) with transparent window openings in Living (Z=2.6) & Bedroom (Y=4.5, Z=1.5)
	_add_box(Vector3(-9.6, 3.1, -2.5), Vector3(0.28, 6.2, 6.2), mat_stone, true, true)
	_add_box(Vector3(-9.6, 3.1, 4.5), Vector3(0.28, 6.2, 1.8), mat_stone, true, true)
	_add_box(Vector3(-9.6, 0.55, 2.1), Vector3(0.28, 1.1, 3.0), mat_stone, true, false)
	_add_box(Vector3(-9.6, 2.9, 2.1), Vector3(0.28, 1.6, 3.0), mat_stone, true, false)
	_add_box(Vector3(-9.6, 1.6, 2.1), Vector3(0.05, 1.0, 2.9), mat_glass, false, false)
	_add_box(Vector3(-9.6, 5.4, 2.1), Vector3(0.28, 1.6, 3.0), mat_stone, true, false)
	_add_box(Vector3(-9.6, 4.15, 2.1), Vector3(0.05, 0.9, 2.9), mat_glass, false, false)

	# East exterior wall (X=+9.6) with window openings in Dining (Z=2.6) & Study (Y=4.5, Z=1.6)
	_add_box(Vector3(9.6, 3.1, -2.5), Vector3(0.28, 6.2, 6.2), mat_stone, true, true)
	_add_box(Vector3(9.6, 3.1, 4.5), Vector3(0.28, 6.2, 1.8), mat_stone, true, true)
	_add_box(Vector3(9.6, 0.55, 2.1), Vector3(0.28, 1.1, 3.0), mat_stone, true, false)
	_add_box(Vector3(9.6, 2.9, 2.1), Vector3(0.28, 1.6, 3.0), mat_stone, true, false)
	_add_box(Vector3(9.6, 1.6, 2.1), Vector3(0.05, 1.0, 2.9), mat_glass, false, false)
	_add_box(Vector3(9.6, 5.4, 2.1), Vector3(0.28, 1.6, 3.0), mat_stone, true, false)
	_add_box(Vector3(9.6, 4.15, 2.1), Vector3(0.05, 0.9, 2.9), mat_glass, false, false)

	# Upper South Exterior Wall (Z=5.4, Y=3.2..6.2)
	_add_box(Vector3(-6.9, 4.7, 5.4), Vector3(5.4, 3.0, 0.28), mat_stone, true, true)
	_add_box(Vector3(6.9, 4.7, 5.4), Vector3(5.4, 3.0, 0.28), mat_stone, true, true)

	# 4. Courtyard Perimeter & Interior Partitions (Ground Floor)
	# West Courtyard Wall (X=-4.2): Door to Living at Z=2.6, Door to Storeroom at Z=-2.8
	_add_box(Vector3(-4.2, 1.55, 4.3), Vector3(0.22, 3.1, 2.2), mat_plaster, true, true)
	_add_box(Vector3(-4.2, 1.55, -0.1), Vector3(0.22, 3.1, 4.2), mat_plaster, true, true)
	_add_box(Vector3(-4.2, 1.55, -4.5), Vector3(0.22, 3.1, 2.2), mat_plaster, true, true)
	_add_box(Vector3(-4.2, 2.65, 2.6), Vector3(0.22, 0.9, 1.2), mat_plaster, true, false)
	_add_box(Vector3(-4.2, 2.65, -2.8), Vector3(0.22, 0.9, 1.2), mat_plaster, true, false)
	_add_door(Vector3(-4.2, 0, 2.05), "door_living", mat_wood, 88.0, -PI * 0.5)
	_add_door(Vector3(-4.2, 0, -3.35), "door_storeroom", mat_wood, 88.0, -PI * 0.5)

	# West Wing Cross Wall (separating Living & Storeroom at Z=0.2)
	_add_box(Vector3(-6.9, 1.55, 0.2), Vector3(5.4, 3.1, 0.22), mat_plaster, true, true)

	# East Courtyard Wall (X=+4.2): Door to Dining at Z=2.6, Open Arch to Kitchen at Z=-2.8
	_add_box(Vector3(4.2, 1.55, 4.3), Vector3(0.22, 3.1, 2.2), mat_plaster, true, true)
	_add_box(Vector3(4.2, 1.55, -0.1), Vector3(0.22, 3.1, 4.2), mat_plaster, true, true)
	_add_box(Vector3(4.2, 1.55, -4.5), Vector3(0.22, 3.1, 2.2), mat_plaster, true, true)
	_add_box(Vector3(4.2, 2.65, 2.6), Vector3(0.22, 0.9, 1.2), mat_plaster, true, false)
	_add_box(Vector3(4.2, 2.65, -2.8), Vector3(0.22, 0.9, 1.2), mat_plaster, true, false)
	_add_door(Vector3(4.2, 0, 2.05), "door_dining", mat_wood, 88.0, PI * 0.5)

	# East Wing Cross Wall (separating Dining & Kitchen at Z=0.2, doorway at X=7.0)
	_add_box(Vector3(5.3, 1.55, 0.2), Vector3(2.2, 3.1, 0.22), mat_plaster, true, true)
	_add_box(Vector3(8.6, 1.55, 0.2), Vector3(2.0, 3.1, 0.22), mat_plaster, true, true)
	_add_box(Vector3(7.0, 2.65, 0.2), Vector3(1.2, 0.9, 0.22), mat_plaster, true, false)

	# Puja Room Walls (Zone 6: X=-1.8..1.2, Z=-5.6..-2.8, doorway Z=-2.8 X=-0.9..0.3)
	_add_box(Vector3(-1.8, 1.55, -4.2), Vector3(0.2, 3.1, 2.8), mat_plaster, true, true)
	_add_box(Vector3(1.2, 1.55, -4.2), Vector3(0.2, 3.1, 2.8), mat_plaster, true, true)
	_add_box(Vector3(-1.35, 1.55, -2.8), Vector3(0.9, 3.1, 0.2), mat_plaster, true, false)
	_add_box(Vector3(0.75, 1.55, -2.8), Vector3(0.9, 3.1, 0.2), mat_plaster, true, false)
	_add_box(Vector3(-0.3, 2.65, -2.8), Vector3(1.2, 0.9, 0.2), mat_plaster, true, false)

	# 5. Upper Floor Slabs (Y=3.2) leaving Aangan Center Open Sky
	_add_box(Vector3(-6.9, 3.15, -0.1), Vector3(5.4, 0.16, 11.0), mat_wood, true, false) # West Wing Floor
	_add_box(Vector3(6.9, 3.15, -0.1), Vector3(5.4, 0.16, 11.0), mat_wood, true, false)  # East Wing Floor
	_add_box(Vector3(-1.0, 3.15, -3.7), Vector3(6.4, 0.16, 3.8), mat_wood, true, false) # North Landing West+Center
	_add_box(Vector3(3.2, 3.15, -5.15), Vector3(2.0, 0.16, 0.9), mat_wood, true, false) # Stair Top Landing
	# Courtyard Gallery Balconies (1.1m wide around Aangan)
	_add_box(Vector3(-3.65, 3.15, 1.8), Vector3(1.1, 0.16, 7.2), mat_wood, true, false)
	_add_box(Vector3(3.65, 3.15, 1.8), Vector3(1.1, 0.16, 7.2), mat_wood, true, false)
	_add_box(Vector3(0.0, 3.15, 4.85), Vector3(6.2, 0.16, 1.1), mat_wood, true, false)
	# Gallery Wooden Railings & Posts
	_add_box(Vector3(-3.12, 3.65, 1.8), Vector3(0.08, 0.9, 7.2), mat_wood, true, false)
	_add_box(Vector3(3.12, 3.65, 1.8), Vector3(0.08, 0.9, 7.2), mat_wood, true, false)
	_add_box(Vector3(0.0, 3.65, 4.32), Vector3(6.2, 0.9, 0.08), mat_wood, true, false)
	_add_box(Vector3(-0.45, 3.65, -1.82), Vector3(5.3, 0.9, 0.08), mat_wood, true, false)
	for px in [-3.12, 3.12]:
		for pz in [-1.8, 1.2, 4.3]:
			_add_box(Vector3(px, 1.6, pz), Vector3(0.18, 3.2, 0.18), mat_wood, true, false)

	# Traditional Deodar Staircase (Zone 8: X=2.2..3.8, climbs Z=-1.6 (Y=0) to Z=-4.7 (Y=3.2))
	for s in range(14):
		var frac := float(s) / 14.0
		var sy := 0.12 + frac * 3.08
		var sz := -1.7 - frac * 3.0
		_add_box(Vector3(3.0, sy, sz), Vector3(1.5, 0.16, 0.26), mat_wood, true, false)
	# Smooth invisible ramp collider for effortless stair traversal
	_add_stair_ramp(Vector3(3.0, 1.6, -3.2), Vector3(1.45, 0.15, 4.5), deg_to_rad(45.5))
	_add_box(Vector3(2.22, 1.9, -3.2), Vector3(0.08, 1.1, 3.4), mat_wood, true, false)

	# Upper Floor Interior Partition Walls (Y=3.2..6.2)
	# Upper West Wall (Bedroom at X=-4.2, doorway Z=1.4)
	_add_box(Vector3(-4.2, 4.7, 3.7), Vector3(0.22, 3.0, 3.4), mat_plaster, true, true)
	_add_box(Vector3(-4.2, 4.7, -1.5), Vector3(0.22, 3.0, 4.8), mat_plaster, true, true)
	_add_box(Vector3(-4.2, 5.75, 1.45), Vector3(0.22, 0.9, 1.1), mat_plaster, true, false)
	_add_door(Vector3(-4.2, 3.2, 0.9), "door_aarav_bedroom", mat_wood, 88.0, -PI * 0.5)

	# Upper East Wall (Devendra's Study at X=4.2, doorway Z=1.4)
	_add_box(Vector3(4.2, 4.7, 3.7), Vector3(0.22, 3.0, 3.4), mat_plaster, true, true)
	_add_box(Vector3(4.2, 4.7, -1.5), Vector3(0.22, 3.0, 4.8), mat_plaster, true, true)
	_add_box(Vector3(4.2, 5.75, 1.45), Vector3(0.22, 0.9, 1.1), mat_plaster, true, false)
	_add_door(Vector3(4.2, 3.2, 0.9), "door_study", mat_wood, 88.0, PI * 0.5)

	# Kaka's Bedroom (North-Center Upper: X=-4.2..1.4, Z=-5.6..-3.2, door at X=-1.4, Z=-3.2)
	_add_box(Vector3(1.4, 4.7, -4.4), Vector3(0.22, 3.0, 2.4), mat_plaster, true, true)
	_add_box(Vector3(-3.0, 4.7, -3.2), Vector3(2.4, 3.0, 0.22), mat_plaster, true, true)
	_add_box(Vector3(0.3, 4.7, -3.2), Vector3(2.2, 3.0, 0.22), mat_plaster, true, true)
	_add_box(Vector3(-1.3, 5.75, -3.2), Vector3(1.2, 0.9, 0.22), mat_plaster, true, false)
	_add_door(Vector3(-1.85, 3.2, -3.2), "door_kaka_bedroom", mat_wood, 85.0, 0.0)

	# 6. Kumaoni Slate Roofing & Ceilings (keeping central Aangan sky open)
	_add_box(Vector3(-6.9, 6.25, -0.1), Vector3(5.6, 0.2, 11.4), mat_slate, false, false)
	_add_box(Vector3(6.9, 6.25, -0.1), Vector3(5.6, 0.2, 11.4), mat_slate, false, false)
	_add_box(Vector3(0.0, 6.25, -3.7), Vector3(8.6, 0.2, 4.0), mat_slate, false, false)
	_add_box(Vector3(0.0, 6.25, 4.85), Vector3(8.6, 0.2, 1.3), mat_slate, false, false)

	# 7. Populate All Zones With Lived-In 2003 Furnishings & Interactables
	_populate_courtyard(mat_stone, mat_wood, mat_brass, mat_soil)
	var lights := {}
	lights["living"] = _populate_living_room(mat_wood, mat_cloth, mat_dark, mat_glass)
	lights["dining"] = _populate_dining_room(mat_wood, mat_steel, mat_brass)
	lights["kitchen"] = _populate_kitchen(mat_wood, mat_steel, mat_copper, mat_brass)
	var mirror_node := _populate_puja_and_mirror(mat_wood, mat_brass, mat_cloth)
	lights["bedroom"] = _populate_protagonist_bedroom(mat_wood, mat_blanket, mat_dark)
	lights["study"] = _populate_devendra_study(mat_wood, mat_dark, mat_brass)
	_populate_storeroom_and_cavity(mat_wood, mat_plaster, mat_stone)
	_populate_lighting(lights)
	_populate_room_zones_and_audio(mirror_node)

	return {"lights": lights, "mirror": mirror_node}


func _populate_courtyard(mat_stone: Material, mat_wood: Material, mat_brass: Material, mat_soil: Material) -> void:
	# Old stone water trough & brass water vessel (Zone 2)
	_add_box(Vector3(-1.8, 0.35, 1.4), Vector3(0.95, 0.7, 0.95), mat_stone, true, false)
	_add_cyl(Vector3(-1.8, 0.88, 1.4), 0.22, 0.16, 0.35, mat_brass, false)
	# Wooden courtyard bench & potted plants
	_add_box(Vector3(2.2, 0.24, 2.2), Vector3(0.55, 0.45, 1.4), mat_wood, true, false)
	_add_cyl(Vector3(-2.6, 0.22, 3.6), 0.24, 0.18, 0.44, mat_soil, false)
	_add_cyl(Vector3(2.6, 0.22, 3.6), 0.24, 0.18, 0.44, mat_soil, false)
	# Courtyard drizzle / winter air dust particles (lightweight CPUParticles3D)
	var dust := CPUParticles3D.new()
	dust.position = Vector3(0, 2.8, 1.8)
	dust.amount = 36 if SettingsManager.fog_quality == 0 else 64
	dust.lifetime = 3.5
	var qm := QuadMesh.new()
	qm.size = Vector2(0.02, 0.02)
	dust.mesh = qm
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(3.2, 1.4, 3.2)
	dust.gravity = Vector3(0, -0.04, 0)
	dust.initial_velocity_min = 0.05
	dust.initial_velocity_max = 0.12
	add_child(dust)


func _populate_living_room(mat_wood: Material, mat_cloth: Material, mat_dark: Material, mat_glass: Material) -> OmniLight3D:
	# Sofa / diwan + center coffee table
	_add_box(Vector3(-7.6, 0.26, 3.6), Vector3(2.1, 0.46, 0.88), mat_wood, true, false)
	_add_box(Vector3(-7.6, 0.56, 3.95), Vector3(2.0, 0.45, 0.18), mat_cloth, false, false)
	_add_box(Vector3(-7.4, 0.24, 2.1), Vector3(1.1, 0.46, 0.68), mat_wood, true, false)
	# 2003 Newspaper on table (inspectable)
	var news_mat: StandardMaterial3D = mats.get_prop_tex("news", "res://assets/textures/props/newspaper_2003.png")
	_add_interactable(Vector3(-7.4, 0.49, 2.1), Vector3(0.36, 0.02, 0.42), news_mat, "[E] Read Kumaon Sandesh (Nov 2003)", "Kumaon Sandesh — Nov 2003", "Local winter forecast warns of early frost across Almora hills.", "", "", "inspect", NodePath(), false)
	# Old CRT TV on wooden corner stand
	_add_box(Vector3(-8.8, 0.36, 0.9), Vector3(0.85, 0.72, 0.65), mat_wood, true, false)
	_add_box(Vector3(-8.8, 0.96, 0.9), Vector3(0.56, 0.48, 0.48), mat_dark, true, false)
	_add_box(Vector3(-8.51, 0.96, 0.9), Vector3(0.02, 0.36, 0.40), mat_glass, false, false)
	# Framed 1986 Photo + Nov 2003 Calendar on West Wall
	var photo_mat: StandardMaterial3D = mats.get_prop_tex("photo86", "res://assets/textures/props/family_photo_1986.png")
	_add_interactable(Vector3(-9.42, 1.65, 3.6), Vector3(0.04, 0.48, 0.48), photo_mat, "[E] Inspect Framed Portrait", "Devgarh — Aug 1986", "Two young boys stand in the stone courtyard. The edges are faded.", "", "", "inspect", NodePath(), false)
	var cal_mat: StandardMaterial3D = mats.get_prop_tex("cal03", "res://assets/textures/props/calendar_nov_2003.png")
	_add_box(Vector3(-6.2, 1.65, 0.34), Vector3(0.42, 0.54, 0.03), cal_mat, false, false)

	var bulb := _add_omni(Vector3(-6.9, 2.8, 2.7), Color(1.0, 0.79, 0.52), 1.45, 7.5, false)
	_add_interactable(Vector3(-4.35, 1.32, 3.35), Vector3(0.08, 0.14, 0.1), mat_cloth, "[E] Toggle Living Room Light", "Light Switch", "", "", "", "light_switch", get_path_to(bulb), false)
	return bulb


func _populate_dining_room(mat_wood: Material, mat_steel: Material, mat_brass: Material) -> OmniLight3D:
	# Large dining table (space for 13 chairs later)
	_add_box(Vector3(7.0, 0.76, 2.7), Vector3(2.8, 0.08, 1.15), mat_wood, true, false)
	for lx in [5.75, 8.25]:
		for lz in [2.22, 3.18]:
			_add_box(Vector3(lx, 0.37, lz), Vector3(0.09, 0.74, 0.09), mat_wood, false, false)
	# 6 chairs around table + steel thalis & glasses
	var chair_positions := [
		Vector3(6.1, 0.23, 3.65), Vector3(7.0, 0.23, 3.65), Vector3(7.9, 0.23, 3.65),
		Vector3(6.1, 0.23, 1.75), Vector3(7.0, 0.23, 1.75), Vector3(7.9, 0.23, 1.75),
	]
	for cp in chair_positions:
		_add_box(cp, Vector3(0.44, 0.46, 0.44), mat_wood, true, false)
	for px in [6.1, 7.0, 7.9]:
		_add_cyl(Vector3(px, 0.82, 3.05), 0.16, 0.13, 0.025, mat_steel, false)
		_add_cyl(Vector3(px, 0.82, 2.35), 0.16, 0.13, 0.025, mat_steel, false)
		_add_cyl(Vector3(px + 0.18, 0.85, 2.95), 0.036, 0.03, 0.10, mat_steel, false)
	_add_cyl(Vector3(7.0, 0.90, 2.7), 0.09, 0.07, 0.22, mat_brass, false) # Water jug

	return _add_omni(Vector3(7.0, 2.8, 2.7), Color(1.0, 0.80, 0.54), 1.5, 7.5, false)


func _populate_kitchen(mat_wood: Material, mat_steel: Material, mat_copper: Material, mat_brass: Material) -> OmniLight3D:
	# Lived-in cooking counter along East wall (X=9.0, Z=-4.8..-0.4)
	_add_box(Vector3(9.05, 0.44, -2.6), Vector3(0.9, 0.88, 4.4), mat_wood, true, false)
	# Pressure cooker & copper/brass pots
	_add_cyl(Vector3(8.95, 1.01, -1.8), 0.14, 0.13, 0.22, mat_steel, false)
	_add_cyl(Vector3(8.95, 1.15, -1.8), 0.03, 0.03, 0.06, mat_steel, false) # Whistle
	_add_cyl(Vector3(9.0, 0.99, -2.7), 0.15, 0.12, 0.20, mat_copper, false)
	_add_cyl(Vector3(9.0, 0.96, -3.5), 0.12, 0.10, 0.16, mat_brass, false)
	# Wooden shelf with masala steel dabbas + pickup Old Brass Key
	_add_box(Vector3(9.2, 1.65, -2.5), Vector3(0.38, 0.06, 2.6), mat_wood, false, false)
	for sz in [-3.1, -2.7, -2.3]:
		_add_cyl(Vector3(9.18, 1.76, sz), 0.06, 0.06, 0.14, mat_steel, false)
	_add_interactable(Vector3(9.05, 1.72, -1.5), Vector3(0.14, 0.04, 0.08), mat_brass, "[E] Take Old Brass Key", "Old Brass Key", "Tarnished storeroom key.", "", "storeroom_brass_key", "pickup", NodePath(), false)
	# Sweeping broom leaning in corner
	_add_box(Vector3(4.55, 0.55, -5.25), Vector3(0.05, 1.1, 0.05), mat_wood, false, false)

	return _add_omni(Vector3(7.0, 2.8, -2.6), Color(1.0, 0.78, 0.5), 1.4, 7.0, false)


func _populate_puja_and_mirror(mat_wood: Material, mat_brass: Material, mat_cloth: Material) -> Node3D:
	# Puja platform (Zone 6)
	_add_box(Vector3(-0.3, 0.24, -4.9), Vector3(1.5, 0.46, 0.78), mat_wood, true, false)
	_add_cyl(Vector3(-0.7, 0.52, -4.85), 0.05, 0.04, 0.08, mat_brass, false)
	_add_cyl(Vector3(0.1, 0.52, -4.85), 0.05, 0.04, 0.08, mat_brass, false)
	_add_omni(Vector3(-0.3, 1.0, -4.7), Color(1.0, 0.66, 0.32), 0.75, 4.2, false)

	# Synchronized Mirror Prototype in Corridor Alcove (Zone 6/8 adjacent: X=-2.8, Z=-5.405)
	var mirror_rig := Node3D.new()
	mirror_rig.name = "CorridorMirrorRig"
	mirror_rig.position = Vector3(-2.8, 1.42, -5.405)
	mirror_rig.set_script(load("res://scripts/benchmarks/mirror_reflection.gd"))
	mirror_rig.start_active = false

	var vp := SubViewport.new()
	vp.name = "MirrorViewport"
	vp.size = Vector2i(512, 512)
	mirror_rig.add_child(vp)

	var mcam := Camera3D.new()
	mcam.name = "MirrorCamera3D"
	mcam.cull_mask = 1048571 # Excludes layer 3 (MirrorMesh)
	vp.add_child(mcam)

	var mmesh := MeshInstance3D.new()
	mmesh.name = "MirrorMesh"
	mmesh.layers = 4
	var q := QuadMesh.new()
	q.size = Vector2(0.95, 1.55)
	mmesh.mesh = q
	mirror_rig.add_child(mmesh)
	add_child(mirror_rig)
	mirror_rig.player_camera = _player_cam

	# Wooden mirror frame + partially draped white cotton mourning cloth (so reflection prototype stays testable!)
	_add_box(Vector3(-2.8, 1.42, -5.43), Vector3(1.06, 1.66, 0.04), mat_wood, false, false)
	_add_interactable(Vector3(-2.8, 1.98, -5.37), Vector3(1.02, 0.55, 0.03), mat_cloth, "[E] Examine Mourning Cloth", "Covered Mirror", "White cloth draped across the upper half of the mirror.", "", "", "mirror", NodePath(), false)
	return mirror_rig


func _populate_protagonist_bedroom(mat_wood: Material, mat_blanket: Material, mat_dark: Material) -> OmniLight3D:
	# Upper West Wing (Y=3.2)
	_add_box(Vector3(-8.2, 3.45, 3.5), Vector3(1.9, 0.48, 1.25), mat_wood, true, false)
	_add_box(Vector3(-8.2, 3.74, 3.5), Vector3(1.82, 0.12, 1.18), mat_blanket, false, false)
	_add_box(Vector3(-8.8, 4.3, -1.1), Vector3(0.65, 2.1, 1.3), mat_wood, true, false) # Cupboard
	_add_box(Vector3(-5.6, 3.58, -1.2), Vector3(1.3, 0.76, 0.7), mat_wood, true, false) # Desk
	_add_box(Vector3(-5.6, 4.02, -1.2), Vector3(0.28, 0.10, 0.22), mat_dark, false, false) # Old book
	return _add_omni(Vector3(-6.9, 5.9, 1.6), Color(1.0, 0.80, 0.54), 1.4, 7.5, false)


func _populate_devendra_study(mat_wood: Material, mat_dark: Material, mat_brass: Material) -> OmniLight3D:
	# Upper East Wing (Y=3.2): Zone 9
	# Heavy writing desk + interactive sliding drawer + chair
	_add_box(Vector3(7.4, 3.58, 1.6), Vector3(1.6, 0.76, 0.85), mat_wood, true, false)
	_add_drawer(Vector3(6.62, 3.74, 1.6), Vector3(0.46, 0.16, 0.56), mat_wood, mat_brass)
	_add_box(Vector3(6.2, 3.45, 1.6), Vector3(0.5, 0.5, 0.5), mat_wood, true, false)
	# Nagra IV-S Tape Recorder on desk (interactive!)
	_add_interactable(Vector3(7.35, 4.03, 1.45), Vector3(0.42, 0.14, 0.34), mat_dark, "[E] Operate Nagra IV-S Recorder", "Nagra IV-S Recorder", "", "", "", "nagra", NodePath(), false)
	# 14TH DAY Tape Box (Clue CLUE_003 test entry + Inventory item)
	_add_interactable(Vector3(7.45, 4.00, 1.92), Vector3(0.24, 0.06, 0.24), mat_wood, "[E] Inspect Reel Box: 14TH DAY", "Nagra Reel: 14TH DAY", "Labelled in Devendra's handwriting: DO NOT PLAY BEFORE TERAHVI.", "CLUE_003", "", "inspect", NodePath(), false)
	# Rotary Landline Telephone + Desk Note
	_add_box(Vector3(7.7, 4.04, 1.15), Vector3(0.22, 0.16, 0.24), mat_dark, false, false)
	_add_interactable(Vector3(7.05, 3.98, 1.82), Vector3(0.22, 0.02, 0.28), mat_brass, "[E] Read Devendra's Desk Note", "Devendra's Desk Note", "Do not unlock the lower storeroom until Terahvi.", "", "study_desk_note", "pickup", NodePath(), false)
	# Reel archive shelves against East Wall
	_add_box(Vector3(9.1, 4.3, 1.6), Vector3(0.55, 2.2, 2.4), mat_wood, true, false)
	for ry in [3.8, 4.3, 4.8]:
		for rz in [0.9, 1.3, 1.7, 2.1]:
			_add_box(Vector3(9.0, ry, rz), Vector3(0.24, 0.06, 0.24), mat_dark, false, false)

	return _add_omni(Vector3(7.0, 5.9, 1.6), Color(1.0, 0.76, 0.48), 1.45, 7.5, true)


func _populate_storeroom_and_cavity(mat_wood: Material, mat_plaster: Material, mat_stone: Material) -> void:
	# Zone 10: Ground NW Storeroom (X=-9.5..-4.2, Z=-5.6..0.2)
	_add_box(Vector3(-8.4, 0.35, -1.2), Vector3(1.1, 0.7, 0.7), mat_wood, true, false) # Trunk 1
	_add_box(Vector3(-8.4, 0.35, -2.5), Vector3(0.95, 0.65, 0.7), mat_wood, true, false) # Trunk 2
	_add_box(Vector3(-5.2, 1.1, -4.9), Vector3(1.3, 2.2, 0.65), mat_wood, true, false) # Almirah against North wall
	# Sealed wall patch & ventilation slit behind almirah (structural shell for Phase 2/3)
	_add_interactable(Vector3(-6.9, 1.35, -5.42), Vector3(1.1, 1.8, 0.08), mat_plaster, "[E] Inspect Patched Corridor Wall", "Sealed Plaster Section", "A damp plaster patch covers an older wooden frame and narrow ventilation slit.", "", "", "inspect", NodePath(), false)
	_add_box(Vector3(-6.9, 0.1, -5.2), Vector3(2.2, 0.2, 0.4), mat_stone, true, false)


func _populate_lighting(lights: Dictionary) -> void:
	# Entrance porch warm bulb + Aangan subtle light + Corridor / Upper landing bulbs (shadow-controlled!)
	_add_omni(Vector3(0, 2.7, 6.1), Color(1.0, 0.74, 0.44), 1.35, 7.0, false)
	_add_omni(Vector3(0, 2.8, -2.3), Color(1.0, 0.76, 0.48), 1.25, 6.8, true)
	_add_omni(Vector3(0, 5.8, -2.4), Color(1.0, 0.76, 0.48), 1.15, 6.8, false)
	_add_omni(Vector3(-6.9, 2.7, -2.8), Color(0.95, 0.78, 0.55), 0.9, 6.0, false)


func _populate_room_zones_and_audio(mirror_node: Node3D) -> void:
	var zones := [
		["Entrance & Dehleez", Vector3(0, 1.5, 6.5), Vector3(5.0, 3.0, 3.2), NodePath()],
		["Aangan Courtyard", Vector3(0, 1.5, 1.8), Vector3(8.0, 3.0, 7.0), NodePath()],
		["Main Living Room", Vector3(-6.9, 1.5, 2.8), Vector3(5.2, 3.0, 5.0), NodePath()],
		["Dining Room", Vector3(7.0, 1.5, 2.8), Vector3(5.2, 3.0, 5.0), NodePath()],
		["Traditional Kitchen", Vector3(7.0, 1.5, -2.7), Vector3(5.2, 3.0, 5.2), NodePath()],
		["Puja Room & Mirror Corridor", Vector3(-1.4, 1.5, -4.0), Vector3(5.2, 3.0, 3.2), get_path_to(mirror_node)],
		["Storeroom & Sealed Wall", Vector3(-6.9, 1.5, -2.7), Vector3(5.2, 3.0, 5.2), NodePath()],
		["Upper Corridor & Landing", Vector3(0, 4.7, -2.4), Vector3(8.0, 3.0, 3.2), NodePath()],
		["Protagonist's Bedroom", Vector3(-6.9, 4.7, 1.7), Vector3(5.2, 3.0, 7.2), NodePath()],
		["Devendra's Study", Vector3(7.0, 4.7, 1.7), Vector3(5.2, 3.0, 7.2), NodePath()],
	]
	var zone_script := load("res://scripts/environment/kothi_room_zone.gd")
	for z in zones:
		var area := Area3D.new()
		area.position = z[1]
		area.set_script(zone_script)
		area.zone_name = z[0]
		area.mirror_to_enable = z[3]
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = z[2]
		cs.shape = bs
		area.add_child(cs)
		add_child(area)

	# 3D Spatial Room Ambience Emitters
	_add_spatial_ambience(Vector3(0, 2.2, 1.8), "res://assets/audio/ambience/courtyard_november_ambience.ogg", 16.0, -6.0)
	_add_spatial_ambience(Vector3(7.4, 4.2, 1.6), "res://assets/audio/ambience/study_clock_hum.ogg", 9.0, -7.0)
	_add_spatial_ambience(Vector3(8.8, 1.3, -2.4), "res://assets/audio/ambience/kitchen_room_tone.ogg", 9.0, -8.0)


func _add_spatial_ambience(pos: Vector3, path: String, max_dist: float, vol_db: float) -> void:
	if not ResourceLoader.exists(path):
		return
	var p := AudioStreamPlayer3D.new()
	p.position = pos
	p.stream = load(path)
	p.bus = &"Environment"
	p.max_distance = max_dist
	p.volume_db = vol_db
	p.autoplay = true
	if p.stream is AudioStreamOggVorbis:
		(p.stream as AudioStreamOggVorbis).loop = true
	add_child(p)


func _add_box(pos: Vector3, size: Vector3, mat: Material, with_col: bool, with_occluder: bool) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.position = pos
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	add_child(mi)
	if with_col:
		var cs := CollisionShape3D.new()
		cs.position = pos
		var bs := BoxShape3D.new()
		bs.size = size
		cs.shape = bs
		_wall_col_group.add_child(cs)
	if with_occluder and (size.x * size.y * size.z) > 1.5:
		var occ := OccluderInstance3D.new()
		occ.position = pos
		var bo := BoxOccluder3D.new()
		bo.size = size * 0.96
		occ.occluder = bo
		_occluder_root.add_child(occ)
	return mi


func _add_cyl(pos: Vector3, r_top: float, r_bot: float, h: float, mat: Material, with_col: bool) -> void:
	var mi := MeshInstance3D.new()
	mi.position = pos
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	mi.mesh = cm
	mi.material_override = mat
	add_child(mi)
	if with_col:
		var cs := CollisionShape3D.new()
		cs.position = pos
		var cy := CylinderShape3D.new()
		cy.radius = max(r_top, r_bot)
		cy.height = h
		cs.shape = cy
		_wall_col_group.add_child(cs)


func _add_stair_ramp(pos: Vector3, size: Vector3, rot_x: float) -> void:
	var cs := CollisionShape3D.new()
	cs.position = pos
	cs.rotation.x = rot_x
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	_wall_col_group.add_child(cs)


func _add_wall_with_door(pos: Vector3, size: Vector3, mat: Material, with_occ: bool) -> void:
	_add_box(pos, size, mat, true, with_occ)


func _add_door(hinge_pos: Vector3, door_id: String, mat: Material, open_deg: float, base_rot_y: float = 0.0) -> void:
	var hinge := Node3D.new()
	hinge.position = hinge_pos
	hinge.rotation.y = base_rot_y
	add_child(hinge)

	var body := StaticBody3D.new()
	body.position = Vector3(0.55, 1.1, 0)
	body.set_script(load("res://scripts/interaction/kothi_door.gd"))
	body.door_id = door_id
	body.open_angle_deg = open_deg
	hinge.add_child(body)

	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.1, 2.2, 0.08)
	mi.mesh = bm
	mi.material_override = mat
	body.add_child(mi)

	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.1, 2.2, 0.08)
	cs.shape = bs
	body.add_child(cs)


func _add_interactable(pos: Vector3, size: Vector3, mat: Material, prompt: String, title: String, note: String, clue_id: String, pickup_id: String, itype: String, target_light: NodePath, with_col: bool) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	body.set_script(load("res://scripts/interaction/interactable_object.gd"))
	body.prompt_label = prompt
	body.item_title = title
	body.item_note = note
	body.clue_id = clue_id
	body.pickup_item_id = pickup_id
	body.interaction_type = itype
	body.target_light_path = target_light
	add_child(body)

	var mi := MeshInstance3D.new()
	mi.name = "Mesh"
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	body.add_child(mi)

	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size + Vector3(0.06, 0.06, 0.06)
	cs.shape = bs
	body.add_child(cs)


func _add_omni(pos: Vector3, col: Color, energy: float, range_m: float, shadow: bool) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = col
	l.light_energy = energy
	l.omni_range = range_m
	l.shadow_enabled = shadow and (SettingsManager.shadow_quality >= 1)
	add_child(l)
	return l


func _add_drawer(pos: Vector3, size: Vector3, mat_wood: Material, mat_handle: Material) -> void:
	var body := StaticBody3D.new()
	body.name = "StudyDeskDrawer"
	body.position = pos
	body.set_script(load("res://scripts/interaction/kothi_drawer.gd"))
	add_child(body)

	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat_wood
	body.add_child(mi)

	var knob := MeshInstance3D.new()
	knob.position = Vector3(-size.x * 0.5 - 0.02, 0, 0)
	var km := BoxMesh.new()
	km.size = Vector3(0.03, 0.04, 0.08)
	knob.mesh = km
	knob.material_override = mat_handle
	body.add_child(knob)

	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size + Vector3(0.04, 0.02, 0.02)
	cs.shape = bs
	body.add_child(cs)
