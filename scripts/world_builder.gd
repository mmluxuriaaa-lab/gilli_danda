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

	# Golden decorative rings on Danda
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
