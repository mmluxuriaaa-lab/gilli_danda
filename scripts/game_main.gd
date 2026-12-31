extends Node3D

enum Screen { HOME, MAP, SHOP, PLAY }
enum State { READY_TIP, AIR_SWIPE, FLYING, FIELDER_CHASE, FIELD_RETURN, OUT_PHASE, WIN, GAMEOVER }

var screen: Screen = Screen.HOME
var state: State = State.READY_TIP
var lang: int = 1
var paused: bool = false
var music_on: bool = true
var sfx_on: bool = true

var unlocked_level: int = 1
var current_level: int = 1
var coins: int = 150
var diamonds: int = 25
var owned_bats = [true, false, false]
var selected_bat: int = 0

var team_size: int = 4
var lives: int = 4
var opp_wickets: int = 4
var team_score: int = 0
var opp_score: int = 0
var innings: int = 1
var player_bats_first: bool = true
var best_dandas: int = 0
var measured_dandas: int = 0
var power_acc: float = 0.0
var bounce_count: int = 0
var swipe_start: Vector2 = Vector2.ZERO
var input_lock_timer: float = 0.0
var shake_timer: float = 0.0
var chaser_f: Node3D
var chaser_fielder: Node3D
var replay_timer: float = 0.0

var gilli_node: Node3D
var batsman_root: Node3D
var batsman_hand: Node3D
var danda_pivot: Node3D
var gilli_vel: Vector3 = Vector3.ZERO
var sparkles: CPUParticles3D
var cam: Camera3D
var ui_font: FontVariation
var fielders: Array = []
var weather_idx: int = 0
var weather_names: Array = ["दोपहर (Sunny)", "सुबह (Morning)", "शाम (Sunset)", "बारिश (Rainy)", "धुंध (Winter Fog)", "रात (Night)"]
var weather_names_multi: Array = [
	["मौसम: दोपहर", "मौसम: सुबह", "मौसम: शाम", "मौसम: बारिश", "मौसम: धुंध", "मौसम: रात"],
	["Weather: Sunny", "Weather: Morning", "Weather: Sunset", "Weather: Rainy", "Weather: Fog", "Weather: Night"],
	["હવામાન: બપોર", "હવામાન: સવાર", "હવામાન: સાંજ", "હવામાન: વરસાદ", "હવામાન: ધુમ્મસ", "હવામાન: રાત"]
]
var btn_share_home = null
var share_modal = null
var btn_set_weather = null
var env_ref = null
var sky_mat_ref = null
var sun_ref = null
var sun_disc = null
var moon_disc = null
var stars_group = null


var chase_phase: int = 0
var chase_runner: Node3D = null
var chase_timer: float = 0.0
var chase_throw_vel: Vector3 = Vector3.ZERO

var teammates: Array = []
var water_plane: MeshInstance3D
var wf_drops: Array = []

var snd_bg: AudioStreamPlayer
var snd_tip: AudioStreamPlayer
var snd_hit: AudioStreamPlayer
var snd_win: AudioStreamPlayer
var snd_applause: AudioStreamPlayer
var snd_wicket: AudioStreamPlayer
var snd_whoosh: AudioStreamPlayer
var snd_bounce: AudioStreamPlayer

var ui_root: Control
var home_panel: Control
var map_panel: Control
var shop_panel: Control
var hud_panel: Control
var setting_modal: Control
var team_card: Panel
var toss_card: Panel
var innings_card: Panel
var win_card: Control
var over_card: Control
var map_scroll: ScrollContainer

var lbl_title: Label
var lbl_home_stats: Label
var btn_play: Button
var btn_map: Button
var btn_shop: Button
var btn_reset: Button
var btn_exit: Button
var btn_lang_home: Button
var btn_mute_home: Button

var lbl_map_title: Label
var btn_map_back: Button
var map_orbs: Array = []

var lbl_shop_title: Label
var btn_shop_back: Button
var shop_btns: Array = []

var lbl_hud_lvl: Label
var lbl_hud_target: Label
var lbl_hud_info: Label
var lbl_banner: Label
var btn_hud_setting: Button
var power_bar_fill: ColorRect

var lbl_toss_res: Label
var btn_heads: Button
var btn_tails: Button
var btn_bat_first: Button
var btn_field_first: Button
var lbl_innings_txt: Label

var btn_set_music: Button
var btn_set_sfx: Button
var btn_set_lang: Button
var btn_set_home: Button
var btn_set_resume: Button

var lbl_win_title: Label
var lbl_win_details: Label
var btn_next_lvl: Button
var lbl_over_title: Label
var btn_retry: Button

func _ready():
	ui_font = LangUI.build_multilang_font()
	load_game()
	setup_zen_environment()
	setup_zen_audio()
	setup_3d_objects()
	build_luxury_ui()
	switch_screen(Screen.HOME)

func setup_zen_environment():
	var env_node = WorldEnvironment.new()
	var env = Environment.new()
	var sky = Sky.new()
	var sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.14, 0.38, 0.72)
	sky_mat.sky_horizon_color = Color(0.96, 0.74, 0.50)
	sky_mat.ground_bottom_color = Color(0.16, 0.34, 0.18)
	sky_mat.ground_horizon_color = Color(0.45, 0.65, 0.45)
	sky.sky_material = sky_mat
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.78
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.45
	env.fog_enabled = true
	env.fog_light_color = Color(0.88, 0.82, 0.68)
	env.fog_density = 0.0022
	env_node.environment = env
	add_child(env_node)
	env_ref = env
	sky_mat_ref = sky_mat

	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-34, 28, 0)
	sun.light_color = Color(1.0, 0.93, 0.80)
	sun.light_energy = 1.55
	sun.shadow_enabled = true
	sun.shadow_blur = 2.4
	sun.directional_shadow_max_distance = 130.0
	add_child(sun)
	sun_ref = sun
	sun_disc = MeshInstance3D.new()
	var sd_m = SphereMesh.new()
	sd_m.radius = 6.5
	sd_m.height = 13.0
	sun_disc.mesh = sd_m
	var sd_mat = StandardMaterial3D.new()
	sd_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sd_mat.albedo_color = Color(1.0, 0.95, 0.72)
	sun_disc.material_override = sd_mat
	sun_disc.position = Vector3(45.0, 95.0, 165.0)
	add_child(sun_disc)
	moon_disc = MeshInstance3D.new()
	var md_m = SphereMesh.new()
	md_m.radius = 6.2
	md_m.height = 12.4
	moon_disc.mesh = md_m
	var md_mat = StandardMaterial3D.new()
	md_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	md_mat.albedo_color = Color(1.0, 0.99, 0.92)
	moon_disc.material_override = md_mat
	moon_disc.position = Vector3(-38.0, 84.0, 155.0)
	var halo = MeshInstance3D.new()
	var hm = SphereMesh.new()
	hm.radius = 10.5
	hm.height = 21.0
	halo.mesh = hm
	var hmat = StandardMaterial3D.new()
	hmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hmat.albedo_color = Color(0.85, 0.92, 1.0, 0.22)
	halo.material_override = hmat
	moon_disc.add_child(halo)
	moon_disc.visible = false
	add_child(moon_disc)
	stars_group = Node3D.new()
	var st_mat_w = StandardMaterial3D.new()
	st_mat_w.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	st_mat_w.albedo_color = Color(1.0, 1.0, 0.96)
	var st_mat_b = StandardMaterial3D.new()
	st_mat_b.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	st_mat_b.albedo_color = Color(0.78, 0.88, 1.0)
	var st_sm = SphereMesh.new()
	st_sm.radius = 0.26
	st_sm.height = 0.52
	var st_lg = SphereMesh.new()
	st_lg.radius = 0.58
	st_lg.height = 1.16
	for si in range(650):
		var st = MeshInstance3D.new()
		st.mesh = st_lg if (si % 7 == 0) else st_sm
		st.material_override = st_mat_b if (si % 3 == 0) else st_mat_w
		var yaw = randf() * TAU
		var pitch = randf_range(0.14, 1.48)
		var dist_sky = randf_range(165.0, 195.0)
		st.position = Vector3(cos(yaw) * cos(pitch) * dist_sky, sin(pitch) * dist_sky, sin(yaw) * cos(pitch) * dist_sky + 35.0)
		stars_group.add_child(st)
	stars_group.visible = false
	add_child(stars_group)
	var b_mat = StandardMaterial3D.new()
	b_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	b_mat.albedo_color = Color(0.98, 0.98, 0.98)
	var rope_mat = StandardMaterial3D.new()
	rope_mat.albedo_color = Color(0.95, 0.16, 0.12)
	for side_x in [-115.0, 115.0]:
		var side_line = MeshInstance3D.new()
		var slm = BoxMesh.new()
		slm.size = Vector3(0.65, 0.04, 1230.0)
		side_line.mesh = slm
		side_line.material_override = b_mat
		side_line.position = Vector3(side_x, 0.03, 600.0)
		add_child(side_line)
		var side_rope = MeshInstance3D.new()
		var srm = CylinderMesh.new()
		srm.top_radius = 0.08
		srm.bottom_radius = 0.08
		srm.height = 1230.0
		side_rope.mesh = srm
		side_rope.material_override = rope_mat
		side_rope.rotation_degrees = Vector3(90, 0, 0)
		side_rope.position = Vector3(side_x + (0.45 if side_x > 0 else -0.45), 0.12, 600.0)
		add_child(side_rope)
	for dist_200 in [-15.0, 200.0, 400.0, 600.0, 800.0, 1000.0, 1200.0]:
		var bl = MeshInstance3D.new()
		var blm = BoxMesh.new()
		blm.size = Vector3(230.0, 0.04, 0.65)
		bl.mesh = blm
		bl.material_override = b_mat
		bl.position = Vector3(0.0, 0.03, dist_200)
		add_child(bl)
		var rp = MeshInstance3D.new()
		var rpm = CylinderMesh.new()
		rpm.top_radius = 0.08
		rpm.bottom_radius = 0.08
		rpm.height = 230.0
		rp.mesh = rpm
		rp.material_override = rope_mat
		rp.rotation_degrees = Vector3(0, 0, 90)
		rp.position = Vector3(0.0, 0.12, dist_200 + 0.45)
		add_child(rp)
	for dist_400 in [400.0, 800.0, 1200.0]:
		for sx in [-26.0, 26.0]:
			var pole = MeshInstance3D.new()
			var pm = CylinderMesh.new()
			pm.top_radius = 0.07
			pm.bottom_radius = 0.07
			pm.height = 4.2
			pole.mesh = pm
			pole.material_override = b_mat
			pole.position = Vector3(sx, 2.1, dist_400)
			add_child(pole)
			var fl = MeshInstance3D.new()
			var fm = BoxMesh.new()
			fm.size = Vector3(1.6, 0.9, 0.06)
			fl.mesh = fm
			fl.material_override = rope_mat
			fl.position = Vector3(sx + (0.85 if sx < 0 else -0.85), 3.7, dist_400)
			add_child(fl)

	cam = Camera3D.new()
	cam.fov = 68.0
	get_viewport().msaa_3d = Viewport.MSAA_4X
	cam.position = Vector3(2.35, 2.45, -6.4)
	cam.look_at(Vector3(0.35, 1.05, 8.0), Vector3.UP)
	add_child(cam)

func setup_zen_audio():
	snd_bg = AudioStreamPlayer.new()
	var bg_stream: AudioStreamWAV = load("res://assets/audio/bg_sukoon.wav")
	bg_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	bg_stream.loop_end = int(44100 * 16.0)
	snd_bg.stream = bg_stream
	snd_bg.volume_db = -16.0
	add_child(snd_bg)
	if music_on:
		snd_bg.play()

	snd_tip = AudioStreamPlayer.new()
	snd_tip.stream = load("res://assets/audio/tip.wav")
	snd_tip.volume_db = -6.0
	add_child(snd_tip)

	snd_hit = AudioStreamPlayer.new()
	snd_hit.stream = load("res://assets/audio/hit.wav")
	snd_hit.volume_db = -4.0
	add_child(snd_hit)

	snd_win = AudioStreamPlayer.new()
	snd_win.stream = load("res://assets/audio/win.wav")
	snd_win.volume_db = -4.0
	add_child(snd_win)

	snd_applause = AudioStreamPlayer.new()
	snd_applause.stream = load("res://assets/audio/applause.wav")
	snd_applause.volume_db = 2.5
	add_child(snd_applause)

	snd_wicket = AudioStreamPlayer.new()
	snd_wicket.stream = load("res://assets/audio/wicket.wav")
	snd_wicket.volume_db = -2.0
	add_child(snd_wicket)
	snd_whoosh = AudioStreamPlayer.new()
	snd_whoosh.stream = load("res://assets/audio/whoosh.wav")
	snd_whoosh.volume_db = -4.0
	add_child(snd_whoosh)
	snd_bounce = AudioStreamPlayer.new()
	snd_bounce.stream = load("res://assets/audio/bounce_dirt.wav")
	snd_bounce.volume_db = -5.0
	add_child(snd_bounce)

func play_sfx(p: AudioStreamPlayer):
	if not sfx_on:
		return
	for s in [snd_tip, snd_hit, snd_win, snd_applause, snd_wicket]:
		if s and s.playing:
			s.stop()
	p.play()

func setup_3d_objects():
	var ground = MeshInstance3D.new()
	var gm = CylinderMesh.new()
	gm.top_radius = 1200.0
	gm.bottom_radius = 1200.0
	gm.height = 0.5
	ground.mesh = gm
	var g_mat = WorldBuilder.make_mat(Color.WHITE, 0.85)
	g_mat.albedo_texture = load("res://assets/ui/grass_tex.png")
	g_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	g_mat.uv1_scale = Vector3(140, 140, 140)
	ground.material_override = g_mat
	ground.position = Vector3(0, -0.25, 95)
	add_child(ground)

	# Center Dirt Batting Square + Circular Village Boundary Rope
	var pitch = MeshInstance3D.new()
	var pm = BoxMesh.new()
	pm.size = Vector3(4.6, 0.52, 24.0)
	pitch.mesh = pm
	var p_mat = WorldBuilder.make_mat(Color.WHITE, 0.75)
	p_mat.albedo_texture = load("res://assets/ui/dirt_tex.png")
	p_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	p_mat.uv1_scale = Vector3(2, 10, 2)
	pitch.material_override = p_mat
	pitch.position = Vector3(0, -0.23, 10.0)
	add_child(pitch)

	# Wooden Audience Benches & Seated Spectators around the Village Arena
	var bench_mat = WorldBuilder.make_mat(Color(0.55, 0.30, 0.12), 0.7)
	var crowd_cols = [Color(0.95, 0.25, 0.25), Color(0.20, 0.65, 0.95), Color(0.98, 0.80, 0.15), Color(0.25, 0.85, 0.45), Color(0.85, 0.35, 0.90)]
	for b_i in range(24):
		var ang = (float(b_i) / 24.0) * TAU
		var rad = 145.0
		var bx = sin(ang) * rad
		var bz = 145.0 + cos(ang) * rad
		if bz < 40.0 and abs(bx) < 28.0:
			continue
		var bench = MeshInstance3D.new()
		var bm = BoxMesh.new()
		bm.size = Vector3(11.0, 0.8, 1.4)
		bench.mesh = bm
		bench.material_override = bench_mat
		bench.position = Vector3(bx, 0.4, bz)
		bench.look_at(Vector3(0, 0.4, 95.0), Vector3.UP)
		add_child(bench)
		for s_i in [-3.2, 0.0, 3.2]:
			var spec = WorldBuilder.create_fielder_3d(self, crowd_cols[(b_i + int(abs(s_i))) % crowd_cols.size()])
			spec.position = Vector3(bx + cos(ang) * s_i, 0.35, bz - sin(ang) * s_i)
			spec.scale = Vector3(0.9, 0.78, 0.9)
			spec.look_at(Vector3(0, 0.8, 95.0), Vector3.UP)

	# Animated Flowing River Strip across mid-field
	water_plane = MeshInstance3D.new()
	var wm = BoxMesh.new()
	wm.size = Vector3(180, 0.53, 14.0)
	water_plane.mesh = wm
	var w_mat = WorldBuilder.make_mat(Color(0.10, 0.58, 0.92), 0.15, 0.3, Color(0.05, 0.25, 0.45))
	water_plane.material_override = w_mat
	water_plane.position = Vector3(0, -0.22, 115.0)
	add_child(water_plane)



	wf_drops = ScenicWorld.build_zones(self)
	WorldBuilder.create_gucchi_pit(self)

	# 3D Desi Batsman holding the Danda in hands (never floating alone!)
	var bat_pack = WorldBuilder.create_batsman_with_danda(self)
	batsman_root = bat_pack["root"]
	batsman_hand = bat_pack["hand"]
	batsman_root.position = Vector3(-0.55, 0.0, 0.35)
	batsman_root.rotation_degrees = Vector3(0, -15, 0)
	WorldBuilder.play_anim(batsman_root, "Idle")
	danda_pivot = batsman_hand

	for t_i in range(5):
		var mate = WorldBuilder.create_fielder_3d(self, Color(0.98, 0.52, 0.08))
		mate.position = Vector3(-2.6, 0.0, 1.4 + t_i * 1.2)
		mate.rotation_degrees = Vector3(0, -75, 0)
		teammates.append(mate)

	gilli_node = WorldBuilder.create_polished_gilli(self)
	sparkles = WorldBuilder.create_golden_sparkles(self)

func make_lbl(pos: Vector2, sz: int, col: Color = Color.WHITE) -> Label:
	var l = Label.new()
	l.position = pos
	l.add_theme_font_override("font", ui_font)
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	return l

func build_luxury_ui():
	var layer = CanvasLayer.new()
	add_child(layer)
	ui_root = Control.new()
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui_root)

	var glass_sb = StyleBoxFlat.new()
	glass_sb.bg_color = Color(0.05, 0.11, 0.24, 0.92)
	glass_sb.corner_radius_top_left = 30
	glass_sb.corner_radius_top_right = 30
	glass_sb.corner_radius_bottom_left = 30
	glass_sb.corner_radius_bottom_right = 30
	glass_sb.border_width_bottom = 5
	glass_sb.border_color = Color.GOLD

	var wood_sb = StyleBoxFlat.new()
	wood_sb.bg_color = Color(0.36, 0.19, 0.08, 0.96)
	wood_sb.corner_radius_top_left = 18
	wood_sb.corner_radius_top_right = 18
	wood_sb.corner_radius_bottom_left = 18
	wood_sb.corner_radius_bottom_right = 18
	wood_sb.border_width_left = 3
	wood_sb.border_width_top = 3
	wood_sb.border_width_right = 3
	wood_sb.border_width_bottom = 5
	wood_sb.border_color = Color(0.88, 0.65, 0.25)

	home_panel = Control.new()
	home_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(home_panel)

	# Top Row: Language Button (Left) & Big Music Mute/Unmute Button (Right)
	btn_lang_home = LangUI.make_pill_button("res://assets/ui/pill_amber.png", ui_font, "भाषा: हिन्दी", Vector2(40, 32), Vector2(305, 72), 21)
	btn_lang_home.pressed.connect(on_cycle_lang)
	home_panel.add_child(btn_lang_home)

	btn_mute_home = LangUI.make_pill_button("res://assets/ui/pill_sapphire.png", ui_font, "संगीत: चालू", Vector2(375, 32), Vector2(305, 72), 21)
	btn_mute_home.pressed.connect(on_toggle_music)
	home_panel.add_child(btn_mute_home)

	var title_box = Panel.new()
	title_box.position = Vector2(45, 128)
	title_box.size = Vector2(630, 185)
	title_box.add_theme_stylebox_override("panel", glass_sb)
	home_panel.add_child(title_box)

	lbl_title = make_lbl(Vector2(20, 26), 34, Color.GOLD)
	lbl_title.size = Vector2(590, 56)
	lbl_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_box.add_child(lbl_title)

	lbl_home_stats = make_lbl(Vector2(20, 108), 24, Color.WHITE)
	lbl_home_stats.size = Vector2(590, 48)
	lbl_home_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_box.add_child(lbl_home_stats)

	btn_play = LangUI.make_pill_button("res://assets/ui/pill_emerald.png", ui_font, "", Vector2(85, 520), Vector2(550, 94), 25)
	btn_play.pressed.connect(on_play_pressed)
	home_panel.add_child(btn_play)

	btn_map = LangUI.make_pill_button("res://assets/ui/pill_sapphire.png", ui_font, "", Vector2(85, 642), Vector2(550, 94), 25)
	btn_map.pressed.connect(on_map_pressed)
	home_panel.add_child(btn_map)

	btn_shop = LangUI.make_pill_button("res://assets/ui/pill_royal.png", ui_font, "", Vector2(85, 764), Vector2(550, 94), 25)
	btn_shop.pressed.connect(on_shop_pressed)
	home_panel.add_child(btn_shop)

	btn_reset = LangUI.make_pill_button("res://assets/ui/pill_amber.png", ui_font, "", Vector2(85, 886), Vector2(550, 94), 25)
	btn_reset.pressed.connect(on_reset_pressed)
	home_panel.add_child(btn_reset)

	btn_exit = LangUI.make_pill_button("res://assets/ui/pill_ruby.png", ui_font, "", Vector2(85, 1008), Vector2(550, 94), 25)
	btn_exit.pressed.connect(on_exit_pressed)
	home_panel.add_child(btn_exit)


	share_modal = ColorRect.new()
	share_modal.color = Color(0.0, 0.0, 0.0, 0.78)
	share_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	share_modal.visible = false
	ui_root.add_child(share_modal)

	var sh_card = Panel.new()
	sh_card.position = Vector2(65, 340)
	sh_card.size = Vector2(590, 760)
	share_modal.add_child(sh_card)

	var sh_title = Label.new()
	sh_title.text = "दोस्तों को इनवाइट करें / Invite"
	sh_title.position = Vector2(20, 30)
	sh_title.size = Vector2(550, 55)
	sh_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sh_title.add_theme_font_override("font", ui_font)
	sh_title.add_theme_font_size_override("font_size", 26)
	sh_card.add_child(sh_title)

	var b_wa = LangUI.make_pill_button("res://assets/ui/pill_emerald.png", ui_font, "WhatsApp पर भेजें", Vector2(55, 115), Vector2(480, 84), 24)
	b_wa.pressed.connect(on_share_app.bind(0))
	sh_card.add_child(b_wa)

	var b_tg = LangUI.make_pill_button("res://assets/ui/pill_sapphire.png", ui_font, "Telegram पर भेजें", Vector2(55, 225), Vector2(480, 84), 24)
	b_tg.pressed.connect(on_share_app.bind(1))
	sh_card.add_child(b_tg)

	var b_fb = LangUI.make_pill_button("res://assets/ui/pill_amber.png", ui_font, "Facebook पर शेयर करें", Vector2(55, 335), Vector2(480, 84), 24)
	b_fb.pressed.connect(on_share_app.bind(2))
	sh_card.add_child(b_fb)

	var b_ig = LangUI.make_pill_button("res://assets/ui/pill_violet.png", ui_font, "Instagram / Copy Link", Vector2(55, 445), Vector2(480, 84), 24)
	b_ig.pressed.connect(on_share_app.bind(3))
	sh_card.add_child(b_ig)

	var b_sh_close = LangUI.make_pill_button("res://assets/ui/pill_ruby.png", ui_font, "बंद करें / Close", Vector2(115, 580), Vector2(360, 80), 24)
	b_sh_close.pressed.connect(func(): share_modal.visible = false)
	sh_card.add_child(b_sh_close)

	# Championship Map with Wooden Signboards (No text overlap!)
	map_panel = Control.new()
	map_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(map_panel)

	var map_bg = TextureRect.new()
	map_bg.texture = load("res://assets/ui/map_bg.png")
	map_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	map_panel.add_child(map_bg)

	lbl_map_title = make_lbl(Vector2(210, 42), 30, Color.GOLD)
	map_panel.add_child(lbl_map_title)

	btn_map_back = LangUI.make_pill_button("res://assets/ui/pill_ruby.png", ui_font, "", Vector2(24, 32), Vector2(170, 68), 21)
	btn_map_back.pressed.connect(on_home_pressed)
	map_panel.add_child(btn_map_back)

	map_scroll = ScrollContainer.new()
	map_scroll.position = Vector2(0, 115)
	map_scroll.size = Vector2(720, 1485)
	map_panel.add_child(map_scroll)

	var map_content = Control.new()
	map_content.custom_minimum_size = Vector2(720, 12800)
	map_scroll.add_child(map_content)

	var path_line = Line2D.new()
	path_line.width = 14.0
	path_line.default_color = Color(1.0, 0.84, 0.35, 0.85)
	map_content.add_child(path_line)

	var zone_names = [
		"कोसंबा गाँव का मैदान (Levels 1-5)",
		"कीम नदी का किनारा (Levels 6-10)",
		"आम का शाही बगीचा (Levels 11-15)",
		"गुजरात चैंपियन स्टेडियम (Levels 16-20)",
		"अखिल भारतीय रॉयल कप (Levels 21+)"
	]
	map_orbs.clear()
	for lvl in range(1, 101):
		var row = float(lvl - 1)
		var zone_gap = int((lvl - 1) / 5) * 90.0
		var center = Vector2(360.0 + sin(row * 0.92) * 185.0, 12620.0 - row * 115.0 - zone_gap)
		path_line.add_point(center)



		var orb = TextureButton.new()
		orb.texture_normal = load("res://assets/ui/orb_open.png")
		orb.texture_disabled = load("res://assets/ui/orb_lock.png")
		orb.ignore_texture_size = true
		orb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		orb.size = Vector2(96, 96)
		orb.position = center - Vector2(48, 48)
		orb.pressed.connect(on_lvl_btn.bind(lvl))
		map_content.add_child(orb)

		var num_lbl = make_lbl(Vector2(0, 24), 26, Color.WHITE)
		num_lbl.size = Vector2(96, 46)
		num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		num_lbl.text = str(lvl)
		orb.add_child(num_lbl)
		map_orbs.append(orb)

	shop_panel = Control.new()
	shop_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(shop_panel)
	var shop_bg = ColorRect.new()
	shop_bg.color = Color(0.11, 0.07, 0.24, 0.97)
	shop_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	shop_panel.add_child(shop_bg)
	lbl_shop_title = make_lbl(Vector2(65, 55), 30, Color.GOLD)
	shop_panel.add_child(lbl_shop_title)
	var pills = ["res://assets/ui/pill_amber.png", "res://assets/ui/pill_emerald.png", "res://assets/ui/pill_ruby.png"]
	var prices = [0, 200, 500]
	shop_btns.clear()
	for i in range(3):
		var sbtn = LangUI.make_pill_button(pills[i], ui_font, "", Vector2(55, 220 + i * 210), Vector2(610, 120), 23)
		sbtn.pressed.connect(on_shop_buy.bind(i, prices[i]))
		shop_panel.add_child(sbtn)
		shop_btns.append(sbtn)
	btn_shop_back = LangUI.make_pill_button("res://assets/ui/pill_ruby.png", ui_font, "", Vector2(185, 1320), Vector2(350, 84), 24)
	btn_shop_back.pressed.connect(on_home_pressed)
	shop_panel.add_child(btn_shop_back)

	hud_panel = Control.new()
	hud_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.add_child(hud_panel)

	var top_bar = Panel.new()
	top_bar.position = Vector2(20, 24)
	top_bar.size = Vector2(680, 140)
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_theme_stylebox_override("panel", glass_sb)
	hud_panel.add_child(top_bar)

	lbl_hud_lvl = make_lbl(Vector2(26, 16), 27, Color.GOLD)
	top_bar.add_child(lbl_hud_lvl)
	lbl_hud_target = make_lbl(Vector2(26, 56), 24, Color.WHITE)
	top_bar.add_child(lbl_hud_target)
	lbl_hud_info = make_lbl(Vector2(26, 94), 23, Color.LIGHT_GREEN)
	top_bar.add_child(lbl_hud_info)

	btn_hud_setting = LangUI.make_pill_button("res://assets/ui/pill_amber.png", ui_font, "Setting", Vector2(490, 32), Vector2(170, 74), 24)
	btn_hud_setting.pressed.connect(on_open_setting)
	top_bar.add_child(btn_hud_setting)

	lbl_banner = make_lbl(Vector2(30, 195), 27, Color.YELLOW)
	lbl_banner.size = Vector2(660, 55)
	lbl_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_banner.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl_banner.add_theme_constant_override("outline_size", 6)
	hud_panel.add_child(lbl_banner)

	var p_bg = ColorRect.new()
	p_bg.color = Color(0.1, 0.1, 0.1, 0.80)
	p_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_bg.position = Vector2(160, 265)
	p_bg.size = Vector2(400, 30)
	hud_panel.add_child(p_bg)

	power_bar_fill = ColorRect.new()
	power_bar_fill.color = Color.GREEN
	power_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	power_bar_fill.position = Vector2(164, 269)
	power_bar_fill.size = Vector2(10, 22)
	hud_panel.add_child(power_bar_fill)

	setting_modal = Control.new()
	setting_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	setting_modal.visible = false
	ui_root.add_child(setting_modal)
	var dim_bg = ColorRect.new()
	dim_bg.color = Color(0.0, 0.0, 0.0, 0.65)
	dim_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	setting_modal.add_child(dim_bg)
	var set_card = Panel.new()
	set_card.position = Vector2(65, 260)
	set_card.size = Vector2(590, 860)
	set_card.add_theme_stylebox_override("panel", glass_sb)
	setting_modal.add_child(set_card)
	var s_head = make_lbl(Vector2(215, 30), 38, Color.GOLD)
	s_head.text = "Setting"
	set_card.add_child(s_head)

	btn_set_music = LangUI.make_pill_button("res://assets/ui/pill_emerald.png", ui_font, "", Vector2(55, 120), Vector2(480, 86), 25)
	btn_set_music.pressed.connect(on_toggle_music)
	set_card.add_child(btn_set_music)
	btn_set_sfx = LangUI.make_pill_button("res://assets/ui/pill_sapphire.png", ui_font, "", Vector2(55, 235), Vector2(480, 86), 25)
	btn_set_sfx.pressed.connect(on_toggle_sfx)
	set_card.add_child(btn_set_sfx)
	btn_set_lang = LangUI.make_pill_button("res://assets/ui/pill_royal.png", ui_font, "", Vector2(55, 350), Vector2(480, 86), 25)
	btn_set_lang.pressed.connect(on_cycle_lang)
	set_card.add_child(btn_set_lang)
	btn_set_home = LangUI.make_pill_button("res://assets/ui/pill_amber.png", ui_font, "", Vector2(55, 465), Vector2(480, 86), 25)
	btn_set_home.pressed.connect(on_home_pressed)
	set_card.add_child(btn_set_home)
	btn_set_weather = LangUI.make_pill_button("res://assets/ui/pill_sapphire.png", ui_font, "मौसम: " + weather_names[0], Vector2(55, 580), Vector2(480, 86), 24)
	btn_set_weather.pressed.connect(on_cycle_weather)
	set_card.add_child(btn_set_weather)
	btn_set_resume = LangUI.make_pill_button("res://assets/ui/pill_ruby.png", ui_font, "", Vector2(55, 695), Vector2(480, 86), 25)
	btn_set_resume.pressed.connect(on_close_setting)
	set_card.add_child(btn_set_resume)

	team_card = Panel.new()
	team_card.position = Vector2(55, 420)
	team_card.size = Vector2(610, 420)
	team_card.add_theme_stylebox_override("panel", glass_sb)
	team_card.visible = false
	ui_root.add_child(team_card)
	var tm_head = make_lbl(Vector2(140, 35), 34, Color.GOLD)
	tm_head.text = "टीम चुनें (SELECT TEAM)"
	team_card.add_child(tm_head)
	var b_4v4 = LangUI.make_pill_button("res://assets/ui/pill_emerald.png", ui_font, "4 बनाम 4  (4 VS 4)", Vector2(65, 145), Vector2(480, 92), 25)
	b_4v4.pressed.connect(on_select_team_size.bind(4))
	team_card.add_child(b_4v4)
	var b_6v6 = LangUI.make_pill_button("res://assets/ui/pill_royal.png", ui_font, "6 बनाम 6  (6 VS 6)", Vector2(65, 275), Vector2(480, 92), 25)
	b_6v6.pressed.connect(on_select_team_size.bind(6))
	team_card.add_child(b_6v6)

	toss_card = Panel.new()
	toss_card.position = Vector2(55, 380)
	toss_card.size = Vector2(610, 480)
	toss_card.add_theme_stylebox_override("panel", glass_sb)
	toss_card.visible = false
	ui_root.add_child(toss_card)
	var t_head = make_lbl(Vector2(165, 30), 36, Color.GOLD)
	t_head.text = "मैच टॉस (TOSS)"
	toss_card.add_child(t_head)
	lbl_toss_res = make_lbl(Vector2(55, 115), 26, Color.WHITE)
	lbl_toss_res.size = Vector2(500, 90)
	lbl_toss_res.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toss_card.add_child(lbl_toss_res)
	btn_heads = LangUI.make_pill_button("res://assets/ui/pill_amber.png", ui_font, "हेड (HEADS)", Vector2(45, 240), Vector2(245, 88), 24)
	btn_heads.pressed.connect(on_toss_pick.bind(0))
	toss_card.add_child(btn_heads)
	btn_tails = LangUI.make_pill_button("res://assets/ui/pill_sapphire.png", ui_font, "टेल (TAILS)", Vector2(320, 240), Vector2(245, 88), 24)
	btn_tails.pressed.connect(on_toss_pick.bind(1))
	toss_card.add_child(btn_tails)
	btn_bat_first = LangUI.make_pill_button("res://assets/ui/pill_emerald.png", ui_font, "पहले बैटिंग", Vector2(45, 355), Vector2(245, 88), 23)
	btn_bat_first.pressed.connect(on_choose_innings.bind(true))
	toss_card.add_child(btn_bat_first)
	btn_field_first = LangUI.make_pill_button("res://assets/ui/pill_royal.png", ui_font, "पहले फील्डिंग", Vector2(320, 355), Vector2(245, 88), 23)
	btn_field_first.pressed.connect(on_choose_innings.bind(false))
	toss_card.add_child(btn_field_first)

	innings_card = Panel.new()
	innings_card.position = Vector2(60, 440)
	innings_card.size = Vector2(600, 400)
	innings_card.add_theme_stylebox_override("panel", glass_sb)
	innings_card.visible = false
	ui_root.add_child(innings_card)
	var in_head = make_lbl(Vector2(130, 35), 34, Color.GOLD)
	in_head.text = "पहली पारी समाप्त!"
	innings_card.add_child(in_head)
	lbl_innings_txt = make_lbl(Vector2(65, 125), 26, Color.WHITE)
	innings_card.add_child(lbl_innings_txt)
	var b_chase = LangUI.make_pill_button("res://assets/ui/pill_emerald.png", ui_font, "दूसरी पारी शुरू करें", Vector2(65, 275), Vector2(470, 88), 24)
	b_chase.pressed.connect(on_start_chase_pressed)
	innings_card.add_child(b_chase)

	win_card = Panel.new()
	win_card.position = Vector2(60, 420)
	win_card.size = Vector2(600, 460)
	win_card.add_theme_stylebox_override("panel", glass_sb)
	win_card.visible = false
	ui_root.add_child(win_card)
	lbl_win_title = make_lbl(Vector2(75, 35), 34, Color.GOLD)
	win_card.add_child(lbl_win_title)
	lbl_win_details = make_lbl(Vector2(75, 130), 26, Color.WHITE)
	win_card.add_child(lbl_win_details)
	btn_next_lvl = LangUI.make_pill_button("res://assets/ui/pill_emerald.png", ui_font, "", Vector2(75, 320), Vector2(450, 88), 25)
	btn_next_lvl.pressed.connect(on_next_lvl_pressed)
	win_card.add_child(btn_next_lvl)

	over_card = Panel.new()
	over_card.position = Vector2(60, 460)
	over_card.size = Vector2(600, 380)
	over_card.add_theme_stylebox_override("panel", glass_sb)
	over_card.visible = false
	ui_root.add_child(over_card)
	lbl_over_title = make_lbl(Vector2(175, 55), 36, Color.TOMATO)
	over_card.add_child(lbl_over_title)
	btn_retry = LangUI.make_pill_button("res://assets/ui/pill_amber.png", ui_font, "", Vector2(100, 210), Vector2(400, 88), 25)
	btn_retry.pressed.connect(on_retry_pressed)
	over_card.add_child(btn_retry)

func save_game():
	var cfg = ConfigFile.new()
	cfg.set_value("progress", "coins", coins)
	cfg.set_value("progress", "diamonds", diamonds)
	cfg.set_value("progress", "unlocked_level", unlocked_level)
	cfg.set_value("progress", "best_dandas", best_dandas)
	cfg.set_value("progress", "selected_bat", selected_bat)
	cfg.set_value("progress", "owned_bats", owned_bats)
	cfg.set_value("settings", "lang", lang)
	cfg.set_value("settings", "music_on", music_on)
	cfg.set_value("settings", "sfx_on", sfx_on)
	cfg.save("user://gilli_danda_save.cfg")

func load_game():
	var cfg = ConfigFile.new()
	if cfg.load("user://gilli_danda_save.cfg") == OK:
		coins = cfg.get_value("progress", "coins", 150)
		diamonds = cfg.get_value("progress", "diamonds", 25)
		unlocked_level = cfg.get_value("progress", "unlocked_level", 1)
		best_dandas = cfg.get_value("progress", "best_dandas", 0)
		selected_bat = cfg.get_value("progress", "selected_bat", 0)
		owned_bats = cfg.get_value("progress", "owned_bats", [true, false, false])
		lang = cfg.get_value("settings", "lang", 1)
		music_on = cfg.get_value("settings", "music_on", true)
		sfx_on = cfg.get_value("settings", "sfx_on", true)

func on_cycle_lang():
	lang = (lang + 1) % 3
	play_sfx(snd_tip)
	save_game()
	refresh_ui_texts()

func on_open_setting():
	paused = true
	setting_modal.visible = true
	play_sfx(snd_tip)

func on_share_game():
	play_sfx(snd_tip)
	var msg = "आओ साथ में देसी 3D गिल्ली-डंडा खेलें! (Gilli-Danda 3D Premier League)"
	DisplayServer.clipboard_set(msg)
	if share_modal:
		share_modal.visible = true

func on_share_app(app_id: int):
	play_sfx(snd_tip)
	var msg = "आओ साथ में देसी 3D गिल्ली-डंडा खेलें! (Gilli-Danda 3D Premier League)"
	DisplayServer.clipboard_set(msg)
	if app_id == 0:
		OS.shell_open("https://whatsapp.com!")
	elif app_id == 1:
		OS.shell_open("https://t.me!")
	elif app_id == 2:
		OS.shell_open("https://facebook.com")
	elif app_id == 3:
		OS.shell_open("https://instagram.com")
	if share_modal:
		share_modal.visible = false
	if lbl_home_stats:
		var copied_msgs = ["इनवाइट मैसेज कॉपी हो गया! पेस्ट करके भेजें", "Invite Message Copied! Paste & Send", "ઇનવાઇટ મેસેજ કોપી થઈ ગયો! પેસ્ટ કરીને મોકલો"]
		lbl_home_stats.text = copied_msgs[lang]

func on_cycle_weather():
	weather_idx = (weather_idx + 1) % weather_names.size()
	if btn_set_weather:
		btn_set_weather.text = weather_names_multi[lang][weather_idx]
	if not env_ref or not sky_mat_ref or not sun_ref:
		return
	if sun_disc:
		sun_disc.visible = (weather_idx != 5)
		sun_disc.position = Vector3(45.0, 48.0, 165.0) if (weather_idx == 1 or weather_idx == 2) else Vector3(25.0, 105.0, 165.0)
	if moon_disc:
		moon_disc.visible = (weather_idx == 5)
	if stars_group:
		stars_group.visible = (weather_idx == 5)
	if weather_idx == 0:
		sky_mat_ref.sky_top_color = Color(0.14, 0.38, 0.72)
		sky_mat_ref.sky_horizon_color = Color(0.96, 0.74, 0.50)
		sun_ref.light_color = Color(1.0, 0.93, 0.80)
		sun_ref.light_energy = 1.85
		env_ref.ambient_light_energy = 0.88
		env_ref.fog_light_color = Color(0.88, 0.84, 0.72)
		env_ref.fog_density = 0.0022
	elif weather_idx == 1:
		sky_mat_ref.sky_top_color = Color(0.28, 0.48, 0.78)
		sky_mat_ref.sky_horizon_color = Color(0.98, 0.76, 0.72)
		sun_ref.light_color = Color(1.0, 0.86, 0.78)
		sun_ref.light_energy = 1.25
		env_ref.ambient_light_energy = 0.72
		env_ref.fog_light_color = Color(0.92, 0.82, 0.80)
		env_ref.fog_density = 0.0048
	elif weather_idx == 2:
		sky_mat_ref.sky_top_color = Color(0.22, 0.18, 0.45)
		sky_mat_ref.sky_horizon_color = Color(0.98, 0.45, 0.18)
		sun_ref.light_color = Color(1.0, 0.62, 0.30)
		sun_ref.light_energy = 1.35
		env_ref.ambient_light_energy = 0.65
		env_ref.fog_light_color = Color(0.95, 0.58, 0.35)
		env_ref.fog_density = 0.0038
	elif weather_idx == 3:
		sky_mat_ref.sky_top_color = Color(0.14, 0.18, 0.24)
		sky_mat_ref.sky_horizon_color = Color(0.35, 0.42, 0.50)
		sun_ref.light_color = Color(0.70, 0.80, 0.94)
		sun_ref.light_energy = 0.72
		env_ref.ambient_light_energy = 0.52
		env_ref.fog_light_color = Color(0.42, 0.50, 0.58)
		env_ref.fog_density = 0.0075
	elif weather_idx == 4:
		sky_mat_ref.sky_top_color = Color(0.55, 0.64, 0.74)
		sky_mat_ref.sky_horizon_color = Color(0.82, 0.86, 0.90)
		sun_ref.light_color = Color(0.88, 0.92, 0.98)
		sun_ref.light_energy = 1.25
		env_ref.ambient_light_energy = 0.75
		env_ref.fog_light_color = Color(0.82, 0.86, 0.90)
		env_ref.fog_density = 0.0145
	elif weather_idx == 5:
		sky_mat_ref.sky_top_color = Color(0.02, 0.04, 0.12)
		sky_mat_ref.sky_horizon_color = Color(0.08, 0.14, 0.28)
		sun_ref.light_color = Color(0.70, 0.82, 1.0)
		sun_ref.light_energy = 0.85
		env_ref.ambient_light_energy = 0.48
		env_ref.fog_light_color = Color(0.08, 0.12, 0.22)
		env_ref.fog_density = 0.0032

func on_close_setting():
	paused = false
	setting_modal.visible = false
	play_sfx(snd_tip)

func on_toggle_music():
	music_on = !music_on
	if music_on:
		snd_bg.play()
	else:
		snd_bg.stop()
	save_game()
	refresh_ui_texts()

func on_toggle_sfx():
	sfx_on = !sfx_on
	save_game()
	refresh_ui_texts()

func on_select_team_size(sz: int):
	play_sfx(snd_tip)
	team_size = sz
	team_card.visible = false
	current_level = unlocked_level
	start_level(current_level)

func on_play_pressed():
	play_sfx(snd_tip)
	team_card.visible = true

func on_map_pressed():
	play_sfx(snd_tip)
	switch_screen(Screen.MAP)

func on_shop_pressed():
	play_sfx(snd_tip)
	switch_screen(Screen.SHOP)

func on_reset_pressed():
	unlocked_level = 1
	current_level = 1
	save_game()
	play_sfx(snd_tip)
	team_card.visible = true

func on_exit_pressed():
	get_tree().quit()

func on_home_pressed():
	paused = false
	setting_modal.visible = false
	team_card.visible = false
	toss_card.visible = false
	innings_card.visible = false
	play_sfx(snd_tip)
	switch_screen(Screen.HOME)

func on_lvl_btn(lvl: int):
	if lvl <= unlocked_level:
		play_sfx(snd_tip)
		current_level = lvl
		start_level(lvl)

func on_shop_buy(idx: int, price: int):
	if owned_bats[idx]:
		selected_bat = idx
		play_sfx(snd_tip)
	elif coins >= price:
		coins -= price
		owned_bats[idx] = true
		selected_bat = idx
		play_sfx(snd_win)
	save_game()
	refresh_ui_texts()

func on_next_lvl_pressed():
	current_level += 1
	if current_level > unlocked_level:
		unlocked_level = current_level
	save_game()
	play_sfx(snd_tip)
	start_level(current_level)

func on_retry_pressed():
	play_sfx(snd_tip)
	start_level(current_level)

func on_toss_pick(pick: int):
	play_sfx(snd_tip)
	btn_heads.visible = false
	btn_tails.visible = false
	if pick == (randi() % 2):
		lbl_toss_res.text = "आप टॉस जीत गए!\nपहले क्या चुनेंगे?"
		btn_bat_first.visible = true
		btn_field_first.visible = true
	else:
		play_sfx(snd_win)
		var ai_bat = (randi() % 2 == 0)
		lbl_toss_res.text = "विपक्षी टीम ने टॉस जीता!\n" + ("वे पहले बैटिंग करेंगे।" if ai_bat else "वे पहले फील्डिंग करेंगे।")
		await get_tree().create_timer(1.3).timeout
		on_choose_innings(not ai_bat)

func on_choose_innings(bat_first: bool):
	play_sfx(snd_win)
	player_bats_first = bat_first
	toss_card.visible = false
	innings = 1
	team_score = 0
	opp_score = 0
	lives = team_size
	opp_wickets = team_size
	setup_round_positions()

func on_start_chase_pressed():
	innings = 2
	innings_card.visible = false
	play_sfx(snd_tip)
	setup_round_positions()

func switch_screen(s: Screen):
	screen = s
	paused = false
	home_panel.visible = (s == Screen.HOME)
	map_panel.visible = (s == Screen.MAP)
	shop_panel.visible = (s == Screen.SHOP)
	hud_panel.visible = (s == Screen.PLAY)
	setting_modal.visible = false
	win_card.visible = false
	over_card.visible = false
	refresh_ui_texts()
	if s == Screen.MAP and map_scroll:
		map_scroll.set_deferred("scroll_vertical", 11200)
	if s != Screen.PLAY:
		cam.position = Vector3(2.35, 2.45, -6.4)
		cam.look_at(Vector3(0.35, 1.05, 8.0), Vector3.UP)

func refresh_ui_texts():
	var lang_names = ["भाषा: हिन्दी", "Lang: English", "ભાષા: ગુજરાતી"]
	btn_lang_home.text = lang_names[lang]
	btn_set_lang.text = lang_names[lang]
	var m_txt = LangUI.tr_txt(lang, "music_on" if music_on else "music_off")
	btn_mute_home.text = m_txt
	btn_set_music.text = m_txt
	lbl_title.text = LangUI.tr_txt(lang, "title")
	lbl_home_stats.text = "🪙 " + str(coins) + "   |   💎 " + str(diamonds) + "   |   🏆 " + str(best_dandas)
	btn_play.text = LangUI.tr_txt(lang, "play")
	btn_map.text = LangUI.tr_txt(lang, "map")
	btn_shop.text = LangUI.tr_txt(lang, "shop")
	btn_reset.text = LangUI.tr_txt(lang, "reset")
	btn_exit.text = LangUI.tr_txt(lang, "exit")
	if btn_set_weather:
		btn_set_weather.text = weather_names_multi[lang][weather_idx]
	if false and btn_share_home:
		var sh_lbls = ["दोस्तों को बुलाएं (Share)", "Invite Friends (Share)", "મિત્રોને બોલાવો (Share)"]
		btn_share_home.text = sh_lbls[lang]
	lbl_map_title.text = LangUI.tr_txt(lang, "map_title")
	btn_map_back.text = LangUI.tr_txt(lang, "back")
	for i in range(map_orbs.size()):
		map_orbs[i].disabled = ((i + 1) > unlocked_level)
	lbl_shop_title.text = LangUI.tr_txt(lang, "shop") + " | 🪙" + str(coins)
	btn_shop_back.text = LangUI.tr_txt(lang, "back")
	var bat_keys = ["bat0", "bat1", "bat2"]
	var bat_prices = [0, 200, 500]
	for i in range(3):
		var tag = " [✓]" if selected_bat == i else ("" if owned_bats[i] else " (" + str(bat_prices[i]) + ")")
		shop_btns[i].text = LangUI.tr_txt(lang, bat_keys[i]) + tag
	btn_hud_setting.text = LangUI.tr_txt(lang, "setting")
	btn_set_sfx.text = LangUI.tr_txt(lang, "sfx_on" if sfx_on else "sfx_off")
	btn_set_home.text = LangUI.tr_txt(lang, "home")
	btn_set_resume.text = LangUI.tr_txt(lang, "resume")
	lbl_win_title.text = LangUI.tr_txt(lang, "win_title")
	btn_next_lvl.text = LangUI.tr_txt(lang, "next_lvl")
	lbl_over_title.text = LangUI.tr_txt(lang, "game_over")
	btn_retry.text = LangUI.tr_txt(lang, "retry")

func setup_round_positions():
	input_lock_timer = 0.45
	state = State.READY_TIP
	cam.position = Vector3(2.35, 2.45, -6.4)
	cam.look_at(Vector3(-0.2, 1.1, 8.0), Vector3.UP)
	bounce_count = 0
	gilli_node.position = Vector3(0.0, 0.12, 0.55)
	gilli_node.rotation = Vector3.ZERO
	gilli_vel = Vector3.ZERO
	batsman_root.rotation_degrees = Vector3(0, -15, 0)
	WorldBuilder.play_anim(batsman_root, "Idle")
	danda_pivot.rotation_degrees = Vector3(16, 14, -26)
	var is_bat = (innings == 1 and player_bats_first) or (innings == 2 and not player_bats_first)
	lbl_banner.text = LangUI.tr_txt(lang, "step1_tip") if is_bat else "विपक्षी बैटिंग: शॉट देखने के लिए टैप करें!"

func start_level(lvl: int):
	current_level = lvl
	innings = 1
	team_score = 0
	opp_score = 0
	lives = team_size
	opp_wickets = team_size
	for idx in range(teammates.size()):
		teammates[idx].visible = (idx < team_size - 1)
	for f in fielders:
		f.queue_free()
	fielders.clear()
	for i in range(team_size):
		var f_node = WorldBuilder.create_fielder_3d(self, Color(0.88, 0.22, 0.25))
		var lane = -2.2 if i % 2 == 0 else 2.2
		f_node.position = Vector3(lane, 0.0, 22.0 + i * 16.0)
		fielders.append(f_node)
	switch_screen(Screen.PLAY)
	toss_card.visible = true
	lbl_toss_res.text = "सिक्का उछालें: हेड या टेल चुनें!"
	btn_heads.visible = true
	btn_tails.visible = true
	btn_bat_first.visible = false
	btn_field_first.visible = false

func _input(event):
	if screen != Screen.PLAY or paused or input_lock_timer > 0.0:
		return
	if team_card.visible or toss_card.visible or innings_card.visible or win_card.visible or over_card.visible:
		return

	var is_bat = (innings == 1 and player_bats_first) or (innings == 2 and not player_bats_first)

	# Step 1 (Tap to Tip Gilli into Air) or AI Shot Trigger
	if state == State.READY_TIP:
		var is_tap = (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
		if not is_tap or event.position.y < 180.0:
			return
		if not is_bat:
			play_sfx(snd_hit)
			sparkles.position = gilli_node.position
			sparkles.restart()
			sparkles.emitting = true
			batsman_root.rotation_degrees = Vector3(0, -55, 0)
			danda_pivot.rotation_degrees = Vector3(58, -18, -32)
			var ai_p = 0.65 + randf() * 0.35
			gilli_vel = Vector3((randf() - 0.5) * 16.0, 18.0 * ai_p + 11.0, 52.0 * ai_p + 28.0)
			bounce_count = 0
			lbl_banner.text = "विपक्षी ने शॉट मारा!"
			state = State.FLYING
		else:
			play_sfx(snd_tip)
			sparkles.position = gilli_node.position
			sparkles.restart()
			sparkles.emitting = true
			gilli_vel = Vector3(0.0, 8.6, 0.05)
			danda_pivot.rotation_degrees = Vector3(-18, 12, -22)
			lbl_banner.text = LangUI.tr_txt(lang, "step2_swipe")
			state = State.AIR_SWIPE

	# Step 2 (Swipe Direction: Left / Straight / Right in Green Zone -> 150m to 300m Long Shot!)
	elif state == State.AIR_SWIPE:
		if event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
			if event.pressed:
				swipe_start = event.position
			else:
				var sw = event.position - swipe_start
				if sw.length() < 30.0:
					return
				play_sfx(snd_hit)
				sparkles.position = gilli_node.position
				sparkles.restart()
				sparkles.emitting = true
				shake_timer = 0.28
				var dir_x = clamp(-sw.x / 140.0, -1.0, 1.0) * 6.5
				var green_bonus = 1.45 if power_acc > 0.68 else 1.0
				var bat_mult = (1.0 + selected_bat * 0.25) * green_bonus
				gilli_vel = Vector3(dir_x * 0.6, (8.5 * power_acc + 4.5) * bat_mult, (18.0 * power_acc + 10.0) * bat_mult)
				batsman_root.rotation_degrees = Vector3(0, -65, 0)
				danda_pivot.rotation_degrees = Vector3(58, -18, -32)
				bounce_count = 0
				WorldBuilder.play_anim(batsman_root, "SwordSlash", false)
				lbl_banner.text = "ज़बरदस्त पावर स्वाइप शॉट!"
				if sfx_on:
					snd_whoosh.pitch_scale = clamp(gilli_vel.length() / 42.0, 0.85, 1.35)
					snd_whoosh.play()
				state = State.FLYING

	elif state == State.OUT_PHASE:
		var is_tap2 = (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
		if not is_tap2:
			return
		var cur_w = lives if is_bat else opp_wickets
		if cur_w <= 0:
			if innings == 1:
				var sc = team_score if is_bat else opp_score
				lbl_innings_txt.text = "पहली पारी समाप्त: " + str(sc) + " डंडे!\nअब दूसरी टीम की बारी।"
				lbl_banner.text = ""
				innings_card.visible = true
			else:
				if team_score >= opp_score:
					coins += 50 + current_level * 8
					diamonds += 3
					save_game()
					play_sfx(snd_win)
					lbl_win_details.text = "आपकी टीम जीत गई! (" + str(team_score) + " vs " + str(opp_score) + ")\n🪙 " + str(coins) + "  |  💎 " + str(diamonds)
					lbl_banner.text = ""
							win_card.visible = true
				else:
					lbl_over_title.text = "विपक्षी टीम जीत गई!"
					over_card.visible = true
		else:
			setup_round_positions()

func _process(delta):
	if stars_group and stars_group.visible:
		stars_group.rotate_y(0.004 * delta)
	if screen != Screen.PLAY or paused:
		return
	var dt = minf(delta, 0.05)
	if input_lock_timer > 0.0:
		input_lock_timer -= dt
	if water_plane:
		water_plane.position.x = sin(Time.get_ticks_msec() * 0.002) * 1.5
	for wd in wf_drops:
		wd.position.y = fmod(wd.position.y - 7.5 * dt + 14.0, 13.5) + 0.5
	var t_now = Time.get_ticks_msec() * 0.008
	if batsman_root:
		batsman_root.position.y = abs(sin(t_now * 0.6)) * 0.03
	for f in fielders:
		if is_instance_valid(f) and f != chase_runner:
			f.position.y = abs(sin(t_now + f.position.x)) * 0.08

	# Timing / Power Meter (Green Zone = >0.68)
	if state == State.READY_TIP:
		power_acc = 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.005)
		power_bar_fill.size.x = 392.0 * power_acc
		power_bar_fill.color = Color.GREEN if power_acc > 0.68 else Color.YELLOW
	elif state == State.AIR_SWIPE:
		power_acc = clamp(1.0 - abs(gilli_node.position.y - 2.6) / 2.6, 0.25, 1.0)
		power_bar_fill.size.x = 392.0 * power_acc
		power_bar_fill.color = Color.GREEN if power_acc > 0.68 else (Color.YELLOW if power_acc > 0.45 else Color.RED)
		gilli_vel.y -= 12.5 * dt
		gilli_node.position += gilli_vel * dt
		gilli_node.rotate_x(14.0 * dt)
		if gilli_node.position.y <= 0.12:
			gilli_node.position.y = 0.12
			lives -= 1
			play_sfx(snd_tip)
			play_sfx(snd_wicket)
			lbl_banner.text = "मिस! गिल्ली ज़मीन पर गिर गई (" + str(lives) + " विकेट बाकी)"
			state = State.OUT_PHASE

	elif state == State.FIELDER_CHASE:
		if chase_phase == 0 or not chase_runner or not is_instance_valid(chase_runner):
			lbl_banner.text = "आपकी टीम: +" + str(measured_dandas) + "m! (अगले शॉट के लिए टैप करें)"
			state = State.OUT_PHASE
		elif chase_phase == 1:
			var c_target = Vector3(gilli_node.position.x, 0.0, gilli_node.position.z)
			var c_dist = chase_runner.position.distance_to(c_target)
			if c_dist > 0.05:
				chase_runner.look_at(c_target, Vector3.UP)
			chase_runner.position = chase_runner.position.move_toward(c_target, maxf(16.0, c_dist * 2.1) * dt)
			chase_runner.position.y = abs(sin(Time.get_ticks_msec() * 0.018)) * 0.14
			cam.position = cam.position.lerp(chase_runner.position + Vector3(1.8, 2.5, -5.5), 7.5 * dt)
			cam.look_at(gilli_node.position + Vector3(0.0, 0.6, 0.0), Vector3.UP)
			if c_dist < 1.1:
				chase_phase = 2
				chase_timer = 0.45
				chase_runner.look_at(Vector3(0.0, 0.0, 0.55), Vector3.UP)
				WorldBuilder.play_anim(chase_runner, "SwordSlash", false)
		elif chase_phase == 2:
			chase_timer -= dt
			var hand_y = lerpf(1.35, 0.25, clampf(chase_timer / 0.45, 0.0, 1.0))
			var r_hand = -chase_runner.transform.basis.x * 0.14 - chase_runner.transform.basis.z * 0.11 + Vector3(0.0, clampf(hand_y, 0.22, 0.76), 0.0)
			gilli_node.position = chase_runner.position + r_hand
			cam.position = cam.position.lerp(chase_runner.position + Vector3(1.4, 2.1, -4.5), 8.5 * dt)
			cam.look_at(gilli_node.position, Vector3.UP)
			if chase_timer <= 0.0:
				chase_phase = 3
				var spread_x = 0.0 if randf() < 0.30 else randf_range(-1.4, 1.4)
				var c_pit = Vector3(spread_x, 0.15, 0.55)
				var to_cpit = c_pit - gilli_node.position
				var fl_t = clampf(to_cpit.length() / 34.0, 0.45, 1.30)
				chase_throw_vel = Vector3(to_cpit.x / fl_t, 0.5 * 14.0 * fl_t, to_cpit.z / fl_t)
				WorldBuilder.play_anim(chase_runner, "Idle", true)
		elif chase_phase == 3:
			chase_throw_vel.y -= 14.0 * dt
			gilli_node.position += chase_throw_vel * dt
			gilli_node.rotate_x(18.0 * dt)
			cam.position = cam.position.lerp(gilli_node.position + Vector3(1.8, 2.4, -5.5), 8.5 * dt)
			cam.look_at(gilli_node.position, Vector3.UP)
			if gilli_node.position.z <= 1.1 or gilli_node.position.y <= 0.12:
				var hit_gabbi = abs(gilli_node.position.x) <= 0.48
				gilli_node.position = Vector3(0.0, 0.12, 0.55)
				gilli_node.rotation = Vector3.ZERO
				chase_phase = 0
				var you_bat = (innings == 1 and player_bats_first) or (innings == 2 and not player_bats_first)
				if hit_gabbi:
					play_sfx(snd_hit)
					play_sfx(snd_wicket)
					shake_timer = 0.45
					if you_bat:
						lives = max(0, lives - 1)
						lbl_banner.text = "डायरेक्ट गब्बी हिट! आप आउट! (" + str(lives) + " विकेट बाकी)"
					else:
						opp_wickets = max(0, opp_wickets - 1)
						lbl_banner.text = "डायरेक्ट गब्बी हिट! विपक्षी आउट! (" + str(opp_wickets) + " विकेट बाकी)"
				else:
					if you_bat:
						lbl_banner.text = "आपकी टीम: +" + str(measured_dandas) + "m! (अगले शॉट के लिए टैप करें)"
					else:
						lbl_banner.text = "विपक्षी टीम: +" + str(measured_dandas) + "m! (टैप करें)"
						if innings == 2 and opp_score > team_score:
							lbl_over_title.text = "विपक्षी टीम जीत गई!"
							over_card.visible = true
							state = State.GAMEOVER
							return
				state = State.OUT_PHASE

	elif state == State.FLYING:
		# Nearest fielder runs toward landing spot for a real live catch!
		var best_f: Node3D = null
		var best_d: float = 9999.0
		for f in fielders:
			var fd = f.position.distance_to(Vector3(gilli_node.position.x, 0.0, gilli_node.position.z))
			if fd < best_d:
				best_d = fd
				best_f = f
		if best_f and best_d < 250.0:
			WorldBuilder.play_anim(best_f, "Run", true)
			var run_dir = (Vector3(gilli_node.position.x, 0.0, gilli_node.position.z) - best_f.position).normalized()
			best_f.position += run_dir * 15.5 * dt
			best_f.look_at(Vector3(gilli_node.position.x, 0.0, gilli_node.position.z), Vector3.UP)
			if bounce_count == 0 and gilli_node.position.y > 0.6 and gilli_node.position.y < 2.8 and best_d < 1.85:
				gilli_node.position = best_f.position - best_f.transform.basis.z * 0.36 + best_f.transform.basis.x * 0.22 + Vector3(0.0, 0.78, 0.0)
				WorldBuilder.play_anim(best_f, "Jump", false)
				var is_bat_c = (innings == 1 and player_bats_first) or (innings == 2 and not player_bats_first)
				if is_bat_c:
					lives -= 1
				else:
					opp_wickets -= 1
				play_sfx(snd_wicket)
				sparkles.position = gilli_node.position
				sparkles.restart()
				sparkles.emitting = true
				lbl_banner.text = "★ ACTION REPLAY: शानदार रनिंग कैच! ★"
				replay_timer = 1.6
				state = State.OUT_PHASE
				return

		var time_scale = 0.65 if gilli_node.position.z > 100.0 else 1.0
		var eff_dt = dt * time_scale
		gilli_vel.y -= 13.5 * eff_dt
		gilli_node.position += gilli_vel * eff_dt
		gilli_node.rotate_x(16.0 * eff_dt)
		if gilli_node.position.z >= 400.0 and int(gilli_node.position.z) % 400 < 8:
			sparkles.position = gilli_node.position
			sparkles.emitting = true
			lbl_banner.text = "महा-शॉट! 400m+ झंडा पार! शानदार सेलिब्रेशन!"

		var shake_off = Vector3.ZERO
		if shake_timer > 0.0:
			shake_timer -= dt
			shake_off = Vector3((randf() - 0.5) * 0.35, (randf() - 0.5) * 0.35, 0.0)

		var target_cam = Vector3(2.45, 2.55, -6.5) + shake_off if gilli_node.position.z < 28.0 else Vector3(gilli_node.position.x * 0.92, max(gilli_node.position.y * 0.55 + 2.6, 2.4), gilli_node.position.z - 8.5) + shake_off
		cam.position = cam.position.lerp(target_cam, 7.5 * dt)
		cam.look_at(gilli_node.position + Vector3(0, 0.3, 10.0), Vector3.UP)

		if gilli_node.position.y <= 0.08:
			gilli_node.position.y = 0.08
			gilli_node.rotation = Vector3(0.0, gilli_node.rotation.y, 0.0)
			var imp = abs(gilli_vel.y)
			if imp > 2.4 and gilli_vel.z > 3.0:
				bounce_count += 1
				if sfx_on:
					snd_bounce.pitch_scale = clamp(imp / 10.0, 0.75, 1.25)
					snd_bounce.play()
				sparkles.position = gilli_node.position
				sparkles.restart()
				sparkles.emitting = true
				gilli_vel.y = imp * 0.32
				gilli_vel.z *= 0.55
				gilli_vel.x *= 0.80
				lbl_banner.text = LangUI.tr_txt(lang, "bouncing") + " (" + str(bounce_count) + ")"
			else:
				gilli_node.position.y = 0.06
				gilli_node.rotation = Vector3(0.0, gilli_node.rotation.y, 0.0)
				measured_dandas = maxi(int(gilli_node.position.z), 1)
				var is_bat = (innings == 1 and player_bats_first) or (innings == 2 and not player_bats_first)
				if is_bat:
					# Very low catch chance so player enjoys big shots & wins easily!
					var caught = false
					for f in fielders:
						if bounce_count == 0 and gilli_node.position.distance_to(f.position) < 0.85:
							caught = true
							break
					if caught:
						lives -= 1
						play_sfx(snd_tip)
						play_sfx(snd_wicket)
						lbl_banner.text = LangUI.tr_txt(lang, "caught_out") + " (" + str(lives) + " बाकी)"
						state = State.OUT_PHASE
					else:
						team_score += measured_dandas
						if measured_dandas > best_dandas:
							best_dandas = measured_dandas
						if innings == 2 and team_score > opp_score:
							coins += 50 + current_level * 8
							diamonds += 3
							save_game()
							play_sfx(snd_win)
							lbl_win_details.text = "आपकी टीम जीत गई! (" + str(team_score) + " vs " + str(opp_score) + ")\n🪙 " + str(coins) + "  |  💎 " + str(diamonds)
							lbl_banner.text = ""
							win_card.visible = true
							state = State.WIN
						else:
							play_sfx(snd_win)
							lbl_banner.text = "फील्डर गिल्ली लेने दौड़ रहा है... (+" + str(measured_dandas) + "m)"
							chase_phase = 1
							chase_timer = 0.0
							chase_runner = null
							var best_cd = 99999.0
							for cf in fielders:
								if is_instance_valid(cf):
									WorldBuilder.play_anim(cf, "Idle", true)
									var cd = cf.position.distance_to(gilli_node.position)
									if cd < best_cd:
										best_cd = cd
										chase_runner = cf
							if chase_runner:
								WorldBuilder.play_anim(chase_runner, "Run", true)
							state = State.FIELDER_CHASE
				else:
					# Fair AI Score Balance (Cap AI score in early levels 1-5 to 30-60 runs)
					var ai_cap = 999999
					var ai_gain = measured_dandas
					if (opp_score + ai_gain) >= ai_cap:
						ai_gain = maxi(5, ai_cap - opp_score - 2)
					opp_score += ai_gain
					lbl_banner.text = "विपक्षी ने " + str(ai_gain) + "m मारा! फील्डर दौड़ा..."
					chase_phase = 1
					chase_timer = 0.0
					chase_runner = null
					var best_ai_cd = 99999.0
					for cf in fielders:
						if is_instance_valid(cf):
							WorldBuilder.play_anim(cf, "Idle", true)
							var cd = cf.position.distance_to(gilli_node.position)
							if cd < best_ai_cd:
								best_ai_cd = cd
								chase_runner = cf
					if chase_runner:
						WorldBuilder.play_anim(chase_runner, "Run", true)
					state = State.FIELDER_CHASE

	var cur_m = maxi(int(gilli_node.position.z), 0)
	lbl_hud_lvl.text = "Lvl " + str(current_level) + " | 🪙" + str(coins) + " | 💎" + str(diamonds)
	lbl_hud_target.text = "आपकी टीम: " + str(team_score) + "  VS  विपक्षी: " + str(opp_score)
	lbl_hud_info.text = "विकेट: " + str(lives) + "/" + str(team_size) + "  |  दूरी: " + str(cur_m) + "m"
