extends Node3D
class_name WorldBuilder

static func make_mat(col: Color, rough: float = 0.5, metal: float = 0.0, emission: Color = Color(0,0,0)) -> StandardMaterial3D:
	var m = StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	if emission != Color(0,0,0):
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = 1.6
	return m

static func create_human_character(parent: Node3D, shirt_col: Color, pant_col: Color, turban_col: Color, is_batsman: bool) -> Dictionary:
	var root = Node3D.new()
	parent.add_child(root)
	var skin_mat = make_mat(Color(0.88, 0.67, 0.50), 0.6)
	var shirt_mat = make_mat(shirt_col, 0.55)
	var pant_mat = make_mat(pant_col, 0.7)
	var turban_mat = make_mat(turban_col, 0.45)
	var shoe_mat = make_mat(Color(0.25, 0.14, 0.06), 0.4)

	for side in [-0.14, 0.14]:
		var leg = MeshInstance3D.new()
		var cap = CapsuleMesh.new()
		cap.radius = 0.085
		cap.height = 0.85
		leg.mesh = cap
		leg.material_override = pant_mat
		leg.position = Vector3(side, 0.45, 0.0)
		leg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		root.add_child(leg)

		var shoe = MeshInstance3D.new()
		var sm = BoxMesh.new()
		sm.size = Vector3(0.14, 0.09, 0.24)
		shoe.mesh = sm
		shoe.material_override = shoe_mat
		shoe.position = Vector3(side, 0.05, 0.04)
		root.add_child(shoe)

	var torso_pivot = Node3D.new()
	torso_pivot.position = Vector3(0.0, 0.88, 0.0)
	root.add_child(torso_pivot)

	var torso = MeshInstance3D.new()
	var tm = CapsuleMesh.new()
	tm.radius = 0.19
	tm.height = 0.68
	torso.mesh = tm
	torso.material_override = shirt_mat
	torso.position = Vector3(0.0, 0.30, 0.0)
	torso.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	torso_pivot.add_child(torso)

	var head = MeshInstance3D.new()
	var hm = SphereMesh.new()
	hm.radius = 0.15
	hm.height = 0.30
	head.mesh = hm
	head.material_override = skin_mat
	head.position = Vector3(0.0, 0.78, 0.02)
	head.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	torso_pivot.add_child(head)

	var pagdi = MeshInstance3D.new()
	var pm = CylinderMesh.new()
	pm.top_radius = 0.17
	pm.bottom_radius = 0.18
	pm.height = 0.13
	pagdi.mesh = pm
	pagdi.material_override = turban_mat
	pagdi.position = Vector3(0.0, 0.89, 0.01)
	torso_pivot.add_child(pagdi)

	var arm_pivot = Node3D.new()
	arm_pivot.position = Vector3(0.0, 0.52, 0.08)
	torso_pivot.add_child(arm_pivot)

	for side in [-0.23, 0.23]:
		var arm = MeshInstance3D.new()
		var am = CapsuleMesh.new()
		am.radius = 0.06
		am.height = 0.56
		arm.mesh = am
		arm.material_override = skin_mat
		arm.position = Vector3(side * 0.75, -0.18, 0.18)
		arm.rotation_degrees = Vector3(-55, 0, -side * 35)
		arm_pivot.add_child(arm)

	var danda_mesh: MeshInstance3D = null
	if is_batsman:
		danda_mesh = MeshInstance3D.new()
		var dm = CylinderMesh.new()
		dm.top_radius = 0.032
		dm.bottom_radius = 0.042
		dm.height = 1.05
		danda_mesh.mesh = dm
		danda_mesh.material_override = make_mat(Color(0.45, 0.24, 0.10), 0.35, 0.1)
		danda_mesh.position = Vector3(0.0, -0.35, 0.55)
		danda_mesh.rotation_degrees = Vector3(65, 0, 0)
		danda_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		arm_pivot.add_child(danda_mesh)

	return {"root": root, "torso": torso_pivot, "arms": arm_pivot, "danda": danda_mesh}
