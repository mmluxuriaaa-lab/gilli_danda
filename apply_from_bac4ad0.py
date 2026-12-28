gm = open("scripts/game_main.gd").read()

gm = gm.replace(
    "enum State { READY_TIP, AIR_SWIPE, FLYING, FIELD_RETURN, OUT_PHASE, WIN, GAMEOVER }",
    "enum State { READY_TIP, AIR_SWIPE, FLYING, FIELDER_CHASE, FIELD_RETURN, OUT_PHASE, WIN, GAMEOVER }"
)
gm = gm.replace("var shake_timer: float = 0.0", "var shake_timer: float = 0.0\nvar chaser_f: Node3D")
gm = gm.replace("gilli_node.position.y > 0.45 and gilli_node.position.y < 2.15", "gilli_node.position.y > 1.75 and gilli_node.position.y < 2.50")
gm = gm.replace("gilli_node.position = best_f.position + Vector3(0.0, 1.48, 0.18)", "gilli_node.position = best_f.position + Vector3(0.42, 1.95, 0.15)")

# 1. Start FIELDER_CHASE when Gilli stops on ground
gm = gm.replace(
    "\t\t\t\t\tstate = State.FIELD_RETURN",
    '\t\t\t\t\tchaser_f = null\n\t\t\t\t\tvar min_d = 99999.0\n\t\t\t\t\tfor f in fielders:\n\t\t\t\t\t\tvar df = f.position.distance_to(gilli_node.position)\n\t\t\t\t\t\tif df < min_d:\n\t\t\t\t\t\t\tmin_d = df\n\t\t\t\t\t\t\tchaser_f = f\n\t\t\t\t\tlbl_banner.text = "फील्डर गिल्ली लेने दौड़ रहा है..."\n\t\t\t\t\tstate = State.FIELDER_CHASE',
    1
)

# 2. Add FIELDER_CHASE logic right before FIELD_RETURN
chase_block = """\telif state == State.FIELDER_CHASE:
\t\tif chaser_f and is_instance_valid(chaser_f):
\t\t\tvar gp = Vector3(gilli_node.position.x, 0.0, gilli_node.position.z)
\t\t\tvar diff = gp - chaser_f.position
\t\t\tchaser_f.rotation.y = atan2(diff.x, diff.z) + PI
\t\t\tWorldBuilder.play_anim(chaser_f, "Run", true)
\t\t\tchaser_f.position = chaser_f.position.move_toward(gp, maxf(34.0, diff.length() * 2.4) * dt)
\t\t\tcam.position = cam.position.lerp(chaser_f.position + Vector3(1.8, 2.6, -5.8), 7.5 * dt)
\t\t\tcam.look_at(gilli_node.position + Vector3(0, 0.6, 0), Vector3.UP)
\t\t\tif diff.length() < 1.35:
\t\t\t\tchaser_f.rotation.y = 0.0
\t\t\t\tgilli_node.position = chaser_f.position + Vector3(0.38, 1.55, -0.25)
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

assert "\telif state == State.FIELD_RETURN:" in gm, "FIELD_RETURN_NOT_FOUND"
gm = gm.replace("\telif state == State.FIELD_RETURN:", chase_block, 1)

open("scripts/game_main.gd", "w").write(gm)
print("FINAL_CHASE_AND_RETURN_100_OK")
