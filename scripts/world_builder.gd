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

static func tint_shirt(node: Node, col: Color):
	for c in node.get_children():
		if c is MeshInstance3D:
			var mat = c.get_active_material(0)
			if mat and mat is StandardMaterial3D:
				var dup = mat.duplicate()
				dup.albedo_color = col
				c.set_surface_override_material(0, dup)
		tint_shirt(c, col)

static func play_anim(node: Node, hint: String, loop: bool = true):
	for c in node.get_children():
		if c is AnimationPlayer:
			for a in c.get_animation_list():
				if hint in a:
					var anim = c.get_animation(a)
					if anim:
						anim.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
					c.play(a)
					return
		play_anim(c, hint, loop)

static func create_gucchi_pit(parent: Node3D) -> Node3D:
	var pit = Node3D.new()
	parent.add_child(pit)
	var hole = MeshInstance3D.new()
	var hm = BoxMesh.new()
	hm.size = Vector3(0.28, 0.04, 0.60)
	hole.mesh = hm
	hole.material_override = make_mat(Color(0.20, 0.12, 0.05), 0.95)
	hole.position = Vector3(0.0, 0.025, 0.45)
	pit.add_child(hole)

	var rim_mat = make_mat(Color(0.62, 0.44, 0.25), 0.85)
	for sx in [-0.17, 0.17]:
		var sw = MeshInstance3D.new()
		var sm = BoxMesh.new()
		sm.size = Vector3(0.06, 0.07, 0.66)
		sw.mesh = sm
		sw.material_override = rim_mat
		sw.position = Vector3(sx, 0.04, 0.45)
		pit.add_child(sw)
	return pit

static func add_face(r: Node3D):
	var h = Node3D.new()
	h.position = Vector3(0.0, 1.24, 0.07)
	r.add_child(h)
	var ew = make_mat(Color(0.98, 0.98, 0.98), 0.1)
	var ep = make_mat(Color(0.08, 0.06, 0.05), 0.05)
	var lp = make_mat(Color(0.75, 0.32, 0.28), 0.4)
	for sx in [-0.05, 0.05]:
		var e = MeshInstance3D.new()
		var s = SphereMesh.new()
		s.radius = 0.021
		s.height = 0.036
		e.mesh = s
		e.material_override = ew
		e.position = Vector3(sx, 0.02, 0.0)
		h.add_child(e)
		var p = MeshInstance3D.new()
		var ps = SphereMesh.new()
		ps.radius = 0.012
		ps.height = 0.022
		p.mesh = ps
		p.material_override = ep
		p.position = Vector3(sx, 0.02, 0.013)
		h.add_child(p)
	var m = MeshInstance3D.new()
	var bm = BoxMesh.new()
	bm.size = Vector3(0.055, 0.012, 0.012)
	m.mesh = bm
	m.material_override = lp
	m.position = Vector3(0.0, -0.048, 0.006)
	h.add_child(m)

static func create_batsman_with_danda(parent: Node3D) -> Dictionary:
	var root = Node3D.new()
	parent.add_child(root)

	var scene: PackedScene = load("res://assets/models/human.glb")
	if scene:
		var hum = scene.instantiate()
		hum.scale = Vector3(0.46, 0.46, 0.46)
		hum.rotation_degrees = Vector3(0, 180, 0)
		tint_shirt(hum, Color(0.98, 0.52, 0.08))
		play_anim(hum, "Idle")
		root.add_child(hum)
	add_face(root)

	var hand_pivot = Node3D.new()
	hand_pivot.position = Vector3(0.24, 0.82, 0.22)
	root.add_child(hand_pivot)

	var danda = MeshInstance3D.new()
	var cm = CylinderMesh.new()
	cm.top_radius = 0.036
	cm.bottom_radius = 0.048
	cm.height = 1.18
	danda.mesh = cm
	danda.material_override = make_mat(Color(0.48, 0.25, 0.10), 0.28, 0.15)
	danda.position = Vector3(0.02, -0.32, 0.28)
	danda.rotation_degrees = Vector3(44, 0, -8)
	hand_pivot.add_child(danda)

	return {"root": root, "hand": hand_pivot}

static func create_fielder_3d(parent: Node3D, jersey_col: Color) -> Node3D:
	var root = Node3D.new()
	parent.add_child(root)
	var scene: PackedScene = load("res://assets/models/human.glb")
	if scene:
		var hum = scene.instantiate()
		hum.scale = Vector3(0.46, 0.46, 0.46)
		hum.rotation_degrees = Vector3(0, 180, 0)
		tint_shirt(hum, jersey_col)
		play_anim(hum, "Idle")
		root.add_child(hum)
	add_face(root)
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
