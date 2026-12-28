extends Node
class_name FielderAI

static func get_nearest(fielders: Array, pos: Vector3) -> Node3D:
	var best: Node3D = null
	var min_d = 99999.0
	for f in fielders:
		if is_instance_valid(f):
			var d = f.position.distance_to(pos)
			if d < min_d:
				min_d = d
				best = f
	return best

static func step_chase(chaser: Node3D, gilli: Node3D, cam: Camera3D, dt: float) -> bool:
	if not chaser or not is_instance_valid(chaser):
		return true
	var gp = Vector3(gilli.position.x, 0.0, gilli.position.z)
	var diff = gp - chaser.position
	chaser.rotation.y = atan2(diff.x, diff.z) + PI
	WorldBuilder.play_anim(chaser, "Run", true)
	chaser.position = chaser.position.move_toward(gp, maxf(34.0, diff.length() * 2.4) * dt)
	cam.position = cam.position.lerp(chaser.position + Vector3(1.8, 2.6, -5.8), 7.5 * dt)
	cam.look_at(gilli.position + Vector3(0, 0.6, 0), Vector3.UP)
	if diff.length() < 1.35:
		chaser.rotation.y = 0.0
		gilli.position = chaser.position + Vector3(0.38, 1.55, -0.25)
		WorldBuilder.play_anim(chaser, "SwordSlash", false)
		return true
	return false
