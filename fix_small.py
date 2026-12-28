gm = open("scripts/game_main.gd").read()

old_ai = """\t\t\t\t\t\t\tvar ai_cap = 35 + current_level * 6
\t\t\t\t\t\t\tvar ai_gain = mini(measured_dandas, 14)
\t\t\t\t\t\t\tif (randi() % 100) < 42 or (opp_score + ai_gain) >= ai_cap:
\t\t\t\t\t\t\t\topp_wickets -= 1
\t\t\t\t\t\t\t\tplay_sfx(snd_win)
\t\t\t\t\t\t\t\tlbl_banner.text = "शानदार कैच! विपक्षी आउट! (" + str(opp_wickets) + " बाकी)"
\t\t\t\t\t\t\telse:
\t\t\t\t\t\t\t\topp_score += ai_gain
\t\t\t\t\t\t\t\tlbl_banner.text = "विपक्षी टीम: +" + str(ai_gain) + "m! (टैप करें)"
\t\t\t\t\t\t\t\tif innings == 2 and opp_score > team_score:
\t\t\t\t\t\t\t\t\tlbl_over_title.text = "विपक्षी टीम जीत गई!"
\t\t\t\t\t\t\t\t\tover_card.visible = true
\t\t\t\t\t\t\t\t\tstate = State.GAMEOVER
\t\t\t\t\t\t\t\telse:
\t\t\t\t\t\t\t\t\tstate = State.OUT_PHASE"""

new_ai = """\t\t\t\t\t\t\tvar ai_cap = 55 + current_level * 12
\t\t\t\t\t\t\tvar ai_gain = mini(measured_dandas, 48)
\t\t\t\t\t\t\tif (opp_score + ai_gain) >= ai_cap:
\t\t\t\t\t\t\t\tai_gain = maxi(5, ai_cap - opp_score - 2)
\t\t\t\t\t\t\topp_score += ai_gain
\t\t\t\t\t\t\tlbl_banner.text = "विपक्षी ने " + str(ai_gain) + "m मारा! फील्डर दौड़ा..."
\t\t\t\t\t\t\tchase_phase = 1
\t\t\t\t\t\t\tchase_timer = 0.0
\t\t\t\t\t\t\tchase_runner = null
\t\t\t\t\t\t\tvar best_ai_cd = 99999.0
\t\t\t\t\t\t\tfor cf in fielders:
\t\t\t\t\t\t\t\tif is_instance_valid(cf):
\t\t\t\t\t\t\t\t\tWorldBuilder.play_anim(cf, "Idle", true)
\t\t\t\t\t\t\t\t\tvar cd = cf.position.distance_to(gilli_node.position)
\t\t\t\t\t\t\t\t\tif cd < best_ai_cd:
\t\t\t\t\t\t\t\t\t\tbest_ai_cd = cd
\t\t\t\t\t\t\t\t\t\tchase_runner = cf
\t\t\t\t\t\t\tif chase_runner:
\t\t\t\t\t\t\t\tWorldBuilder.play_anim(chase_runner, "Run", true)
\t\t\t\t\t\t\tstate = State.FIELDER_CHASE"""

assert old_ai in gm, "AI block mismatch"
gm = gm.replace(old_ai, new_ai)

gm = gm.replace(
    "chase_runner.position = chase_runner.position.move_toward(c_target, maxf(14.0, c_dist * 1.8) * dt)",
    "chase_runner.position = chase_runner.position.move_toward(c_target, maxf(16.0, c_dist * 2.1) * dt)\n\t\t\tchase_runner.position.y = abs(sin(Time.get_ticks_msec() * 0.018)) * 0.14"
)

gm = gm.replace(
    "var r_hand = chase_runner.transform.basis.x * 0.32 - chase_runner.transform.basis.z * 0.28 + Vector3(0.0, 1.05, 0.0)",
    "var hand_y = lerpf(1.35, 0.25, clampf(chase_timer / 0.45, 0.0, 1.0))\n\t\t\tvar r_hand = chase_runner.transform.basis.x * 0.28 - chase_runner.transform.basis.z * 0.34 + Vector3(0.0, hand_y, 0.0)"
)

gm = gm.replace(
    'lbl_banner.text = "विपक्षी टीम: +" + str(measured_dandas) + "m! (अगली गेंद के लिए टैप करें)"',
    'lbl_banner.text = "विपक्षी टीम: +" + str(mini(measured_dandas, 48)) + "m! (टैप करें)"\n\t\t\t\t\tif innings == 2 and opp_score > team_score:\n\t\t\t\t\t\tlbl_over_title.text = "विपक्षी टीम जीत गई!"\n\t\t\t\t\t\tover_card.visible = true\n\t\t\t\t\t\tstate = State.GAMEOVER\n\t\t\t\t\t\treturn'
)

open("scripts/game_main.gd", "w").write(gm)
print("SMALL_FIX_SUCCESS_100")
