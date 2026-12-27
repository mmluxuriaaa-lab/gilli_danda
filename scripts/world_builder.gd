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

	# Dark inner rectangular-oval hole
	var hole = MeshInstance3D.new()
	var hm = BoxMesh.new()
	hm.size = Vector3(0.24, 0.04, 0.56)
	hole.mesh = hm
	hole.material_override = make_mat(Color(0.22, 0.13, 0.06), 0.95)
	hole.position = Vector3(0.0, 0.025, 0.45)
	pit.add_child(hole)

	# Raised mud rim around the rectangular pit
	var rim_mat = make_mat(Color(0.62, 0.44, 0.25), 0.85)
	for sx in [-0.15, 0.15]:
		var side_wall = MeshInstance3D.new()
		var sm = BoxMesh.new()
		sm.size = Vector3(0.06, 0.07, 0.62)
		side_wall.mesh = sm
		side_wall.material_override = rim_mat
		side_wall.position = Vector3(sx, 0.04, 0.45)
		pit.add_child(side_wall)

	for sz in [0.14, 0.76]:
		var end_wall = MeshInstance3D.new()
		var em = BoxMesh.new()
		em.size = Vector3(0.36, 0.07, 0.06)
		end_wall.mesh = em
		end_wall.material_override = rim_mat
		end_wall.position = Vector3(0.0, 0.04, sz)
		pit.add_child(end_wall)

	return pit

static func create_fielder_3d(parent: Node3D, jersey_col: Color) -> Node3D:
	var root = Node3D.new()
	parent.add_child(root)

	var skin_mat = make_mat(Color(0.86, 0.65, 0.48), 0.6)
	var shirt_mat = make_mat(jersey_col, 0.5)
	var pant_mat = make_mat(Color(0.14, 0.20, 0.38), 0.7)
	var cap_mat = make_mat(Color(0.95, 0.80, 0.15), 0.4)

	for sx in [-0.13, 0.13]:
		var leg = MeshInstance3D.new()
		var lm = CapsuleMesh.new()
		lm.radius = 0.08
		lm.height = 0.82
		leg.mesh = lm
		leg.material_override = pant_mat
		leg.position = Vector3(sx, 0.42, 0.0)
		leg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		root.add_child(leg)

	var body = MeshInstance3D.new()
	var bm = CapsuleMesh.new()
	bm.radius = 0.18
	bm.height = 0.65
	body.mesh = bm
	body.material_override = shirt_mat
	body.position = Vector3(0.0, 1.12, 0.0)
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	root.add_child(body)

	var head = MeshInstance3D.new()
	var hm = SphereMesh.new()
	hm.radius = 0.145
	hm.height = 0.29
	head.mesh = hm
	head.material_override = skin_mat
	head.position = Vector3(0.0, 1.62, 0.0)
	head.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	root.add_child(head)

	var cap = MeshInstance3D.new()
	var cm = CylinderMesh.new()
	cm.top_radius = 0.15
	cm.bottom_radius = 0.16
	cm.height = 0.10
	cap.mesh = cm
	cap.material_override = cap_mat
	cap.position = Vector3(0.0, 1.74, 0.0)
	root.add_child(cap)

	# Raised catching arms
	for sx in [-0.24, 0.24]:
		var arm = MeshInstance3D.new()
		var am = CapsuleMesh.new()
		am.radius = 0.055
		am.height = 0.52
		arm.mesh = am
		arm.material_override = skin_mat
		arm.position = Vector3(sx, 1.38, -0.14)
		arm.rotation_degrees = Vector3(55, 0, -sx * 45)
		root.add_child(arm)

	return root

static func create_polished_danda(parent: Node3D) -> Node3D:
	var pivot = Node3D.new()
	parent.add_child(pivot)

	var danda = MeshInstance3D.new()
	var cm = CylinderMesh.new()
	cm.top_radius = 0.036
	cm.bottom_radius = 0.048
	cm.height = 1.15
	danda.mesh = cm
	danda.material_override = make_mat(Color(0.48, 0.25, 0.10), 0.28, 0.15)
	danda.position = Vector3(0.0, 0.55, 0.0)
	danda.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	pivot.add_child(danda)

	var ring_mat = make_mat(Color(0.98, 0.80, 0.20), 0.2, 0.8)
	for y_pos in [0.12, 0.98]:
		var band = MeshInstance3D.new()
		var bm = CylinderMesh.new()
		bm.top_radius = 0.049
		bm.bottom_radius = 0.049
		bm.height = 0.04
		band.mesh = bm
		band.material_override = ring_mat
		band.position = Vector3(0.0, y_pos, 0.0)
		pivot.add_child(band)

	return pivot

static func create_polished_gilli(parent: Node3D) -> Node3D:
	var g_root = Node3D.new()
	parent.add_child(g_root)

	var wood_mat = make_mat(Color(0.95, 0.72, 0.18), 0.25, 0.2)
	var tip_mat = make_mat(Color(0.45, 0.22, 0.08), 0.35, 0.1)

	var center = MeshInstance3D.new()
	var cm = CylinderMesh.new()
	cm.top_radius = 0.055
	cm.bottom_radius = 0.055
	cm.height = 0.36
	center.mesh = cm
	center.material_override = wood_mat
	center.rotation_degrees = Vector3(90, 0, 0)
	center.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	g_root.add_child(center)

	for z_dir in [-1.0, 1.0]:
		var cone = MeshInstance3D.new()
		var tm = CylinderMesh.new()
		tm.top_radius = 0.008 if z_dir > 0 else 0.055
		tm.bottom_radius = 0.055 if z_dir > 0 else 0.008
		tm.height = 0.14
		cone.mesh = tm
		cone.material_override = tip_mat
		cone.rotation_degrees = Vector3(90, 0, 0)
		cone.position = Vector3(0, 0, z_dir * 0.25)
		cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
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
