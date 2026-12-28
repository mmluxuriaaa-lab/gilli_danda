extends Node3D
class_name ScenicWorld

static func spawn_glb(parent: Node3D, path: String, pos: Vector3, sc: float, rot_y: float = 0.0):
	var scene: PackedScene = load(path)
	if scene:
		var inst = scene.instantiate()
		inst.position = pos
		inst.scale = Vector3(sc, sc, sc)
		inst.rotation_degrees = Vector3(0.0, rot_y, 0.0)
		parent.add_child(inst)

static var house_boxes: Array = []
static var tree_spots: Array = []

static func build_zones(parent: Node3D) -> Array:
	house_boxes.clear()
	tree_spots.clear()
	var drops: Array = []

	# 1. 200m+ Barren Clean Mud Ground Zone
	var barren = MeshInstance3D.new()
	var bzm = BoxMesh.new()
	bzm.size = Vector3(700, 0.52, 420)
	barren.mesh = bzm
	var bz_mat = WorldBuilder.make_mat(Color(0.84, 0.68, 0.46), 0.90)
	bz_mat.albedo_texture = load("res://assets/ui/dirt_tex.png")
	bz_mat.uv1_scale = Vector3(55, 55, 55)
	barren.material_override = bz_mat
	barren.position = Vector3(0, -0.22, 410.0)
	parent.add_child(barren)

	# 2. Full Village Colony: Real 3D Huts & Big Houses across the whole ground
	for h_i in range(28):
		var hz = 25.0 + h_i * 18.0
		var hx = (18.0 + (h_i % 3) * 14.0) * (1.0 if h_i % 2 == 0 else -1.0)
		var rot = -90.0 if hx > 0 else 90.0
		if h_i % 2 == 0:
			spawn_glb(parent, "res://assets/models/hut.glb", Vector3(hx, 0.0, hz), 4.2, rot)
			house_boxes.append(Vector3(hx, 0.0, hz))
		else:
			spawn_glb(parent, "res://assets/models/house.glb", Vector3(hx, 0.0, hz), 3.8, rot)
			house_boxes.append(Vector3(hx, 0.0, hz))

	# 3. Dense Real 3D Trees & 50m Colorful Flower Gardens across the entire field
	for t_i in range(60):
		var tz = 10.0 + t_i * 9.0
		var offset = (t_i % 4) * 9.0
		spawn_glb(parent, "res://assets/models/trees.glb", Vector3(11.0 + offset, 0.0, tz), 2.8, t_i * 35.0)
		tree_spots.append(Vector3(11.0 + offset, 0.0, tz))
		spawn_glb(parent, "res://assets/models/trees.glb", Vector3(-11.0 - offset, 0.0, tz), 1.8, -t_i * 35.0)

	for fl_i in range(36):
		var fz = 125.0 + (fl_i % 12) * 5.5
		var fx = (7.5 + (fl_i % 3) * 6.5) * (1.0 if fl_i < 18 else -1.0)
		spawn_glb(parent, "res://assets/models/nature.glb", Vector3(fx, 0.0, fz), 3.2, fl_i * 25.0)

	# 4. Rocky Cliff & Flowing Animated Waterfall (x = 26m, z = 115m)
	var cliff = MeshInstance3D.new()
	var clm = BoxMesh.new()
	clm.size = Vector3(8.0, 14.0, 12.0)
	cliff.mesh = clm
	cliff.material_override = WorldBuilder.make_mat(Color(0.36, 0.34, 0.32), 0.95)
	cliff.position = Vector3(28.0, 7.0, 115.0)
	parent.add_child(cliff)

	var wf_mat = WorldBuilder.make_mat(Color(0.45, 0.85, 1.0), 0.1, 0.4, Color(0.25, 0.65, 0.95))
	for w_i in range(14):
		var drop = MeshInstance3D.new()
		var dm = BoxMesh.new()
		dm.size = Vector3(0.9, 1.4, 4.8)
		drop.mesh = dm
		drop.material_override = wf_mat
		drop.position = Vector3(23.6, 0.8 + w_i * 0.95, 115.0)
		parent.add_child(drop)
		drops.append(drop)

	return drops
