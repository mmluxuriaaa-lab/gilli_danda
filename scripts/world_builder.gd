extends Node3D
class_name WorldBuilder

static func make_mat(col: Color, rough: float = 0.45, metal: float = 0.05, emission: Color = Color(0,0,0)) -> StandardMaterial3D:
	var m = StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	if emission != Color(0,0,0):
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = 1.4
	return m

static func create_gucchi_pit(parent: Node3D) -> Node3D:
	var pit = Node3D.new()
	parent.add_child(pit)
	var hole = MeshInstance3D.new()
	var hm = BoxMesh.new()
	hm.size = Vector3(0.26, 0.04, 0.58)
	hole.mesh = hm
	hole.material_override = make_mat(Color(0.20, 0.12, 0.05), 0.95)
	hole.position = Vector3(0.0, 0.025, 0.45)
	pit.add_child(hole)

	var rim_mat = make_mat(Color(0.62, 0.44, 0.25), 0.85)
	for sx in [-0.16, 0.16]:
		var sw = MeshInstance3D.new()
		var sm = BoxMesh.new()
		sm.size = Vector3(0.06, 0.07, 0.64)
		sw.mesh = sm
		sw.material_override = rim_mat
		sw.position = Vector3(sx, 0.04, 0.45)
		pit.add_child(sw)
	return pit

static func create_batsman_with_danda(parent: Node3D) -> Dictionary:
	var root = Node3D.new()
	parent.add_child(root)

	var skin = make_mat(Color(0.86, 0.64, 0.46), 0.6)
	var kurta = make_mat(Color(0.98, 0.52, 0.08), 0.5)
	var dhoti = make_mat(Color(0.96, 0.95, 0.90), 0.7)
	var pagdi = make_mat(Color(0.88, 0.18, 0.18), 0.45)

	for sx in [-0.14, 0.14]:
		var leg = MeshInstance3D.new()
		var lm = CapsuleMesh.new()
		lm.radius = 0.085
		lm.height = 0.85
		leg.mesh = lm
		leg.material_override = dhoti
		leg.position = Vector3(sx, 0.42, 0.0)
		root.add_child(leg)

	var torso = MeshInstance3D.new()
	var tm = CapsuleMesh.new()
	tm.radius = 0.19
	tm.height = 0.68
	torso.mesh = tm
	torso.material_override = kurta
	torso.position = Vector3(0.0, 1.14, 0.0)
	root.add_child(torso)

	var head = MeshInstance3D.new()
	var hm = SphereMesh.new()
	hm.radius = 0.15
	hm.height = 0.30
	head.mesh = hm
	head.material_override = skin
	head.position = Vector3(0.0, 1.65, 0.0)
	root.add_child(head)

	var turban = MeshInstance3D.new()
	var tbm = CylinderMesh.new()
	tbm.top_radius = 0.165
	tbm.bottom_radius = 0.16
	tbm.height = 0.13
	turban.mesh = tbm
	turban.material_override = pagdi
	turban.position = Vector3(0.0, 1.77, 0.0)
	root.add_child(turban)

	# Arm + Hand Pivot holding the Danda directly (never floating alone!)
	var hand_pivot = Node3D.new()
	hand_pivot.position = Vector3(0.24, 1.25, 0.10)
	root.add_child(hand_pivot)

	var arm = MeshInstance3D.new()
	var am = CapsuleMesh.new()
	am.radius = 0.055
	am.height = 0.52
	arm.mesh = am
	arm.material_override = skin
	arm.position = Vector3(0.0, -0.18, 0.12)
	arm.rotation_degrees = Vector3(45, 0, 0)
	hand_pivot.add_child(arm)

	var danda = MeshInstance3D.new()
	var cm = CylinderMesh.new()
	cm.top_radius = 0.036
	cm.bottom_radius = 0.048
	cm.height = 1.18
	danda.mesh = cm
	danda.material_override = make_mat(Color(0.48, 0.25, 0.10), 0.28, 0.15)
	danda.position = Vector3(0.08, -0.45, 0.25)
	danda.rotation_degrees = Vector3(28, 0, -12)
	hand_pivot.add_child(danda)

	return {"root": root, "hand": hand_pivot}

static func create_fielder_3d(parent: Node3D, jersey_col: Color) -> Node3D:
	var root = Node3D.new()
	parent.add_child(root)
	var skin = make_mat(Color(0.86, 0.65, 0.48), 0.6)
	var shirt = make_mat(jersey_col, 0.5)
	var pant = make_mat(Color(0.14, 0.20, 0.38), 0.7)

	for sx in [-0.13, 0.13]:
		var leg = MeshInstance3D.new()
		var lm = CapsuleMesh.new()
		lm.radius = 0.08
		lm.height = 0.82
		leg.mesh = lm
		leg.material_override = pant
		leg.position = Vector3(sx, 0.42, 0.0)
		root.add_child(leg)

	var body = MeshInstance3D.new()
	var bm = CapsuleMesh.new()
	bm.radius = 0.18
	bm.height = 0.65
	body.mesh = bm
	body.material_override = shirt
	body.position = Vector3(0.0, 1.12, 0.0)
	root.add_child(body)

	var head = MeshInstance3D.new()
	var hm = SphereMesh.new()
	hm.radius = 0.145
	hm.height = 0.29
	head.mesh = hm
	head.material_override = skin
	head.position = Vector3(0.0, 1.62, 0.0)
	root.add_child(head)
	return root

static func create_polished_gilli(parent: Node3D) -> Node3D:
	var g_root = Node3D.new()
	parent.add_child(g_root)
	var wood = make_mat(Color(0.95, 0.72, 0.18), 0.25, 0.2)
	var tip = make_mat(Color(0.45, 0.22, 0.08), 0.35, 0.1)

	var center = MeshInstance3D.new()
	var cm = CylinderMesh.new()
	cm.top_radius = 0.055
	cm.bottom_radius = 0.055
	cm.height = 0.36
	center.mesh = cm
	center.material_override = wood
	center.rotation_degrees = Vector3(90, 0, 0)
	g_root.add_child(center)

	for z_dir in [-1.0, 1.0]:
		var cone = MeshInstance3D.new()
		var tm = CylinderMesh.new()
		tm.top_radius = 0.008 if z_dir > 0 else 0.055
		tm.bottom_radius = 0.055 if z_dir > 0 else 0.008
		tm.height = 0.14
		cone.mesh = tm
		cone.material_override = tip
		cone.rotation_degrees = Vector3(90, 0, 0)
		cone.position = Vector3(0, 0, z_dir * 0.25)
		g_root.add_child(cone)
	return g_root

static func create_golden_sparkles(parent: Node3D) -> CPUParticles3D:
	var p = CPUParticles3D.new()
	p.emitting = false
	p.one_shot = true
	p.amount = 28
	p.lifetime = 0.75
	p.explosiveness = 0.92
	p.spread = 180.0
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 5.5
	p.gravity = Vector3(0, -6.0, 0)
	var sm = SphereMesh.new()
	sm.radius = 0.045
	sm.height = 0.09
	sm.material = make_mat(Color(1.0, 0.88, 0.25), 0.1, 0.8, Color(1.0, 0.75, 0.1))
	p.mesh = sm
	parent.add_child(p)
	return p
