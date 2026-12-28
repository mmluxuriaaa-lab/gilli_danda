gm = open("scripts/game_main.gd").read()

# 1. Add FIELDER_CHASE state & chaser_f variable
gm = gm.replace(
    "enum State { READY_TIP, AIR_SWIPE, FLYING, FIELD_RETURN, OUT_PHASE, WIN, GAMEOVER }",
    "enum State { READY_TIP, AIR_SWIPE, FLYING, FIELDER_CHASE, FIELD_RETURN, OUT_PHASE, WIN, GAMEOVER }"
)
gm = gm.replace("var shake_timer: float = 0.0", "var shake_timer: float = 0.0\nvar chaser_f: Node3D")

# 2. When Gilli stops on ground, send nearest fielder sprinting to pick it up!
old_ret = """\t\t\t\t\t# Throw Gilli straight back toward Gucchi pit (z = 0.45)!
\t\t\t\t\tvar back_dir = (Vector3(0.0, 0.25, 0.45) - gilli_node.position).normalized()
\t\t\t\t\tvar miss_x = 0.0 if (randi() % 100) < 22 else (0.75 if randi() % 2 == 0 else -0.75)
\t\t\t\t\tgilli_vel = Vector3(back_dir.x * 38.0 + miss_x, 4.5, back_dir.z * 38.0)
\t\t\t\t\tstate = State.FIELD_RETURN"""

new_ret = """\t\t\t\t\tchaser_f = null
\t\t\t\t\tvar min_d = 99999.0
\t\t\t\t\tfor f in fielders:
\t\t\t\t\t\tvar df = f.position.distance_to(gilli_node.position)
\t\t\t\t\t\tif df < min_d:
\t\t\t\t\t\t\tmin_d = df
\t\t\t\t\t\t\tchaser_f = f
\t\t\t\t\tlbl_banner.text = "फील्डर गिल्ली लेने दौड़ रहा है..."
\t\t\t\t\tstate = State.FIELDER_CHASE"""

assert old_ret in gm, "OLD_RET_MISSING"
gm = gm.replace(old_ret, new_ret)

# 3. FIELDER_CHASE logic: Sprint directly to Gilli -> Pick up into Hand -> Turn & Throw to Pitch!
chase_code = """\telif state == State.FIELDER_CHASE:
\t\tif chaser_f and is_instance_valid(chaser_f):
\t\t\tvar gp = Vector3(gilli_node.position.x, 0.0, gilli_node.position.z)
\t\t\tvar diff = gp - chaser_f.position
\t\t\tchaser_f.rotation.y = atan2(diff.x, diff.z)
\t\t\tWorldBuilder.play_anim(chaser_f, "Run", true)
\t\t\tchaser_f.position += diff.normalized() * maxf(36.0, diff.length() * 2.4) * dt
\t\t\tcam.position = cam.position.lerp(chaser_f.position + Vector3(1.8, 2.6, -5.8), 7.5 * dt)
\t\t\tcam.look_at(gilli_node.position + Vector3(0, 0.6, 0), Vector3.UP)
\t\t\tif diff.length() < 1.35:
\t\t\t\tchaser_f.rotation.y = PI
\t\t\t\tgilli_node.position = chaser_f.position + Vector3(0.32, 1.38, -0.25)
\t\t\t\tWorldBuilder.play_anim(chaser_f, "SwordSlash", false)
\t\t\t\tvar back_dir = (Vector3(0.0, 0.35, 0.45) - gilli_node.position).normalized()
\t\t\t\tvar miss_x = 0.0 if (randi() % 100) < 20 else (0.75 if randi() % 2 == 0 else -0.75)
\t\t\t\tvar throw_spd = maxf(48.0, gilli_node.position.z * 0.85)
\t\t\t\tgilli_vel = Vector3(back_dir.x * throw_spd + miss_x, 5.2, back_dir.z * throw_spd)
\t\t\t\tlbl_banner.text = "फील्डर ने हाथ में गिल्ली उठाकर पिच पर थ्रो मारा!"
\t\t\t\tstate = State.FIELD_RETURN
\t\telse:
\t\t\tstate = State.FIELD_RETURN

\telif state == State.FIELD_RETURN:"""

assert "\telif state == State.FIELD_RETURN:" in gm, "FIELD_RETURN_MISSING"
gm = gm.replace("\telif state == State.FIELD_RETURN:", chase_code)

open("scripts/game_main.gd", "w").write(gm)
print("ADDED_CHASE_100_OK")
