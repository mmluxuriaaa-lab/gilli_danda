extends Node
class_name FielderRunner

static var phase: int = 0
static var runner: Node3D = null

static func start_chase(fielders: Array, gilli: Node3D):
	phase = 1
	runner = null
	var best_d = 99999.0
	for f in fielders:
		if is_instance_valid(f):
			WorldBuilder.play_anim(f, "Idle", true)
			var d = f.position.distance_to(gilli.position)
			if d < best_d:
				best_d = d
				runner = f
	if runner:
		WorldBuilder.play_anim(runner, "Run", true)

static func update_chase(gilli: Node3D, cam: Camera3D, dt: float) -> bool:
	if phase == 0 or not runner or not is_instance_valid(runner):
		phase = 0
		return false
	var target = Vector3(gilli.position.x, 0.0, gilli.position.z)
	var diff = target - runner.position
	var dist = diff.length()
	runner.rotation.y = atan2(diff.x, diff.z) + PI
	runner.position = runner.position.move_toward(target, maxf(32.0, dist * 2.2) * dt)
	cam.position = cam.position.lerp(runner.position + Vector3(1.8, 2.6, -5.8), 7.5 * dt)
	cam.look_at(gilli.position + Vector3(0.0, 0.6, 0.0), Vector3.UP)
	if dist < 1.35:
		runner.rotation.y = 0.0
		gilli.position = runner.position + Vector3(0.38, 1.55, -0.25)
		WorldBuilder.play_anim(runner, "SwordSlash", false)
		phase = 0
		return false
	return true
