extends Node3D
class_name ScenicWorld

static func spawn_glb(parent: Node3D, path: String, pos: Vector3, sc: float, rot_y: float = 0.0):
	if not ResourceLoader.exists(path):
		return
	var scene: PackedScene = load(path)
	if scene:
		var inst = scene.instantiate()
		inst.position = pos
		inst.scale = Vector3(sc, sc, sc)
		inst.rotation_degrees = Vector3(0.0, rot_y, 0.0)
		parent.add_child(inst)

static func build_zones(parent: Node3D) -> Array:
	var drops: Array = []

	# 1. 200m+ Barren Clean Mud Ground Zone
	var barren = MeshInstance3D.new()
	var bzm = BoxMesh.new()
	bzm.size = Vector3(500, 0.52, 320)
	barren.mesh = bzm
	var bz_mat = WorldBuilder.make_mat(Color(0.84, 0.68, 0.46), 0.90)
	bz_mat.albedo_texture = load("res://assets/ui/dirt_tex.png")
	bz_mat.uv1_scale = Vector3(45, 45, 45)
	barren.material_override = bz_mat
	barren.position = Vector3(0, -0.22, 360.0)
	parent.add_child(barren)

	# 2. Real 3D Village Huts & Big Houses along both sides of the ground
	for h_i in range(14):
		var hz = 35.0 + h_i * 26.0
		var hx = 22.0 if h_i % 2 == 0 else -22.0
		var rot = -90.0 if hx > 0 else 90.0
		if h_i % 2 == 0:
			spawn_glb(parent, "res://assets/models/hut.glb", Vector3(hx, 0.0, hz), 2.4, rot)
		else:
			spawn_glb(parent, "res://assets/models/house.glb", Vector3(hx, 0.0, hz), 2.2, rot)

	# 3. Real 3D Lush Trees & 50m Colorful Flower Garden (nature.glb + trees.glb)
	for t_i in range(24):
		var tz = 18.0 + t_i * 15.0
		spawn_glb(parent, "res://assets/models/trees.glb", Vector3(13.5, 0.0, tz), 1.6, t_i * 45.0)
		spawn_glb(parent, "res://assets/models/trees.glb", Vector3(-13.5, 0.0, tz), 1.6, -t_i * 45.0)

	for fl_i in range(16):
		var fz = 140.0 + (fl_i % 8) * 6.0
		var fx = 8.5 if fl_i < 8 else -8.5
		spawn_glb(parent, "res://assets/models/nature.glb", Vector3(fx, 0.0, fz), 1.8, fl_i * 30.0)

	# 4. Rocky Cliff & Animated Flowing Waterfall (x = 28m, z = 120m)
	var cliff = MeshInstance3D.new()
	var clm = BoxMesh.new()
	clm.size = Vector3(8.0, 14.0, 12.0)
	cliff.mesh = clm
	cliff.material_override = WorldBuilder.make_mat(Color(0.36, 0.34, 0.32), 0.95)
	cliff.position = Vector3(28.0, 7.0, 120.0)
	parent.add_child(cliff)

	var wf_mat = WorldBuilder.make_mat(Color(0.45, 0.85, 1.0), 0.1, 0.4, Color(0.25, 0.65, 0.95))
	for w_i in range(14):
		var drop = MeshInstance3D.new()
		var dm = BoxMesh.new()
		dm.size = Vector3(0.9, 1.4, 4.8)
		drop.mesh = dm
		drop.material_override = wf_mat
		drop.position = Vector3(23.6, 0.8 + w_i * 0.95, 120.0)
		parent.add_child(drop)
		drops.append(drop)

	return drops
