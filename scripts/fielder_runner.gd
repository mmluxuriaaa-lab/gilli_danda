extends Node
class_name FielderRunner

static var phase: int = 0
static var runner: Node3D = null
static var hold_timer: float = 0.0

static func start_chase(fielders: Array, gilli: Node3D):
	phase = 1
	hold_timer = 0.0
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
	if phase == 1:
		var target = Vector3(gilli.position.x, 0.0, gilli.position.z)
		var diff = target - runner.position
		var dist = diff.length()
		runner.rotation.y = atan2(diff.x, diff.z) + PI
		runner.position = runner.position.move_toward(target, maxf(30.0, dist * 2.1) * dt)
		cam.position = cam.position.lerp(runner.position + Vector3(1.6, 2.4, -5.2), 7.5 * dt)
		cam.look_at(gilli.position + Vector3(0.0, 0.7, 0.0), Vector3.UP)
		if dist < 1.25:
			phase = 2
			hold_timer = 0.45
			runner.rotation.y = 0.0
			WorldBuilder.play_anim(runner, "SwordSlash", false)
		return true
	elif phase == 2:
		hold_timer -= dt
		gilli.position = runner.position + Vector3(0.24, 1.38, -0.18)
		cam.position = cam.position.lerp(runner.position + Vector3(1.5, 2.2, -4.8), 8.0 * dt)
		cam.look_at(gilli.position, Vector3.UP)
		if hold_timer <= 0.0:
			phase = 0
			WorldBuilder.play_anim(runner, "Idle", true)
			return false
		return true
	return false
