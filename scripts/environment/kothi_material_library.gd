class_name KothiMaterialLibrary
extends RefCounted

var cache: Dictionary = {}


func get_pbr(name: String, uv_scale: Vector3 = Vector3(1, 1, 1), extra_roughness: float = 0.0) -> StandardMaterial3D:
	var key := "%s_%.2f_%.2f_%.2f" % [name, uv_scale.x, uv_scale.y, extra_roughness]
	if cache.has(key):
		return cache[key]

	var mat := StandardMaterial3D.new()
	var base_dir := "res://assets/textures/kothi/%s" % name
	if ResourceLoader.exists(base_dir + "/albedo.png"):
		mat.albedo_texture = load(base_dir + "/albedo.png")
	if ResourceLoader.exists(base_dir + "/normal.png"):
		mat.normal_enabled = true
		mat.normal_texture = load(base_dir + "/normal.png")
		mat.normal_scale = 0.85
	if ResourceLoader.exists(base_dir + "/roughness.png"):
		mat.roughness_texture = load(base_dir + "/roughness.png")
	if ResourceLoader.exists(base_dir + "/ao.png"):
		mat.ao_enabled = true
		mat.ao_texture = load(base_dir + "/ao.png")

	mat.roughness = clampf(0.82 + extra_roughness, 0.1, 1.0)
	mat.uv1_scale = uv_scale
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	cache[key] = mat
	return mat


func get_solid(key: String, color: Color, metallic: float = 0.0, roughness: float = 0.65, alpha: bool = false) -> StandardMaterial3D:
	if cache.has(key):
		return cache[key]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = metallic
	mat.roughness = roughness
	if alpha:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cache[key] = mat
	return mat


func get_prop_tex(key: String, tex_path: String, roughness: float = 0.82) -> StandardMaterial3D:
	if cache.has(key):
		return cache[key]
	var mat := StandardMaterial3D.new()
	if ResourceLoader.exists(tex_path):
		mat.albedo_texture = load(tex_path)
	mat.roughness = roughness
	cache[key] = mat
	return mat
