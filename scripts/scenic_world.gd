extends Node3D
class_name ScenicWorld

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

	# 2. Scattered Village Houses
	var wall_mat = WorldBuilder.make_mat(Color(0.94, 0.88, 0.76), 0.8)
	var roof_mat = WorldBuilder.make_mat(Color(0.80, 0.28, 0.16), 0.7)
	for h_i in range(10):
		var hz = 45.0 + h_i * 38.0
		var hx = 21.0 if h_i % 2 == 0 else -21.0
		var house = MeshInstance3D.new()
		var hm = BoxMesh.new()
		hm.size = Vector3(4.5, 2.8, 4.5)
		house.mesh = hm
		house.material_override = wall_mat
		house.position = Vector3(hx, 1.4, hz)
		parent.add_child(house)
		var roof = MeshInstance3D.new()
		var rm = CylinderMesh.new()
		rm.top_radius = 0.1
		rm.bottom_radius = 3.5
		rm.height = 1.8
		roof.mesh = rm
		roof.material_override = roof_mat
		roof.position = Vector3(hx, 3.7, hz)
		parent.add_child(roof)

	# 3. 50m Colorful Flower Garden (z = 140m to 190m)
	var f_cols = [Color(1.0, 0.20, 0.45), Color(1.0, 0.85, 0.10), Color(0.95, 0.45, 0.95), Color(1.0, 0.50, 0.15)]
	for fl_i in range(70):
		var fz = 142.0 + (fl_i % 25) * 1.9
		var fx = -14.0 + (fl_i % 15) * 2.0
		if abs(fx) < 3.4:
			continue
		var fl = MeshInstance3D.new()
		var fm = SphereMesh.new()
		fm.radius = 0.30
		fm.height = 0.26
		fl.mesh = fm
		fl.material_override = WorldBuilder.make_mat(f_cols[fl_i % f_cols.size()], 0.4, 0.1)
		fl.position = Vector3(fx, 0.15, fz)
		parent.add_child(fl)

	# 4. Rocky Cliff & Animated Waterfall (x = 26m, z = 120m)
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
