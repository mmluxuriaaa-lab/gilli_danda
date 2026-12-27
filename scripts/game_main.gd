extends Node3D

enum Screen { HOME, MAP, SHOP, PLAY }
enum State { GUCCHI_READY, GUCCHI_FLY, THROW_PHASE, DHAR_READY, DHAR_TIPPED, STRIKE_FLY, OUT_PHASE, WIN, GAMEOVER }

var screen: Screen = Screen.HOME
var state: State = State.GUCCHI_READY
var lang: int = 0
var paused: bool = false
var input_lock_timer: float = 0.0
var swipe_start: Vector2 = Vector2.ZERO
var music_on: bool = true
var sfx_on: bool = true

var unlocked_level: int = 1
var current_level: int = 1
var coins: int = 150
var diamonds: int = 25
var swipe_dir_x: float = 0.0
var btn_extra_life: Button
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
var combo_hits: int = 0
var bounce_count: int = 0

var gilli_node: Node3D
var danda_pivot: Node3D
var batsman_node: Node3D
var gilli_vel: Vector3 = Vector3.ZERO
var target_gate: Node3D
var sparkles: CPUParticles3D
var cam: Camera3D
var ui_font: FontVariation
var fielders: Array = []
var teammates: Array = []

var snd_bg: AudioStreamPlayer
var snd_tip: AudioStreamPlayer
var snd_hit: AudioStreamPlayer
var snd_win: AudioStreamPlayer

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
	env_node.environment = env
	add_child(env_node)

	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-34, 28, 0)
	sun.light_color = Color(1.0, 0.93, 0.80)
	sun.light_energy = 1.45
	sun.shadow_enabled = true
	add_child(sun)

	cam = Camera3D.new()
	cam.fov = 52.0
	cam.position = Vector3(1.15, 2.1, -3.8)
	cam.look_at(Vector3(0.0, 1.0, 10.0), Vector3.UP)
	add_child(cam)

func setup_zen_audio():
	snd_bg = AudioStreamPlayer.new()
	var bg_stream: AudioStreamWAV = load("res://assets/audio/bg_sukoon.wav")
	bg_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	bg_stream.loop_end = int(44100 * 16.0)
	snd_bg.stream = bg_stream
	snd_bg.volume_db = -6.0
	add_child(snd_bg)
	snd_bg.play()

	snd_tip = AudioStreamPlayer.new()
	snd_tip.stream = load("res://assets/audio/tip.wav")
	add_child(snd_tip)

	snd_hit = AudioStreamPlayer.new()
	snd_hit.stream = load("res://assets/audio/hit.wav")
	add_child(snd_hit)

	snd_win = AudioStreamPlayer.new()
	snd_win.stream = load("res://assets/audio/win.wav")
	add_child(snd_win)

func play_sfx(p: AudioStreamPlayer):
	if sfx_on:
		p.play()

func setup_3d_objects():
	var ground = MeshInstance3D.new()
	var gm = BoxMesh.new()
	gm.size = Vector3(180, 0.5, 340)
	ground.mesh = gm
	var g_mat = WorldBuilder.make_mat(Color.WHITE, 0.85)
	g_mat.albedo_texture = load("res://assets/ui/grass_tex.png")
	g_mat.uv1_scale = Vector3(45, 45, 45)
	ground.material_override = g_mat
	ground.position = Vector3(0, -0.25, 140)
	add_child(ground)

	var pitch = MeshInstance3D.new()
	var pm = BoxMesh.new()
	pm.size = Vector3(4.2, 0.52, 340)
	pitch.mesh = pm
	var p_mat = WorldBuilder.make_mat(Color.WHITE, 0.75)
	p_mat.albedo_texture = load("res://assets/ui/dirt_tex.png")
	p_mat.uv1_scale = Vector3(2, 65, 2)
	pitch.material_override = p_mat
	pitch.position = Vector3(0, -0.23, 140)
	add_child(pitch)

	var trunk_mat = WorldBuilder.make_mat(Color(0.38, 0.22, 0.10), 0.8)
	var leaf_mat = WorldBuilder.make_mat(Color(0.16, 0.46, 0.20), 0.65)
	for i in range(26):
		var z = 8.0 + i * 11.0
		for side in [-1.0, 1.0]:
			var x = side * (7.5 + (i % 3) * 2.8)
			var tr = MeshInstance3D.new()
			var cm = CylinderMesh.new()
			cm.top_radius = 0.24
			cm.bottom_radius = 0.36
			cm.height = 2.4
			tr.mesh = cm
			tr.material_override = trunk_mat
			tr.position = Vector3(x, 1.2, z)
			add_child(tr)
			for tier in range(3):
				var lf = MeshInstance3D.new()
				var cone = CylinderMesh.new()
				cone.top_radius = 0.05
				cone.bottom_radius = 1.65 - tier * 0.35
				cone.height = 1.6
				lf.mesh = cone
				lf.material_override = leaf_mat
				lf.position = Vector3(x, 2.5 + tier * 0.95, z)
				add_child(lf)

	var hut_wall = WorldBuilder.make_mat(Color(0.92, 0.85, 0.72), 0.8)
	var hut_roof = WorldBuilder.make_mat(Color(0.78, 0.28, 0.16), 0.7)
	for h_idx in range(8):
		var hz = 28.0 + h_idx * 34.0
		var hx = 13.5 if h_idx % 2 == 0 else -13.5
		var base = MeshInstance3D.new()
		var bm2 = BoxMesh.new()
		bm2.size = Vector3(3.6, 2.4, 3.6)
		base.mesh = bm2
		base.material_override = hut_wall
		base.position = Vector3(hx, 1.2, hz)
		add_child(base)
		var roof = MeshInstance3D.new()
		var rm2 = CylinderMesh.new()
		rm2.top_radius = 0.1
		rm2.bottom_radius = 2.8
		rm2.height = 1.6
		roof.mesh = rm2
		roof.material_override = hut_roof
		roof.position = Vector3(hx, 3.2, hz)
		add_child(roof)

	WorldBuilder.create_gucchi_pit(self)
	batsman_node = WorldBuilder.create_fielder_3d(self, Color(0.98, 0.52, 0.08))
	batsman_node.position = Vector3(-0.62, 0.0, 0.35)
	batsman_node.rotation_degrees = Vector3(0, -18, 0)

	for t_i in range(5):
		var mate = WorldBuilder.create_fielder_3d(self, Color(0.98, 0.52, 0.08))
		mate.position = Vector3(-2.6, 0.0, 1.4 + t_i * 1.2)
		mate.rotation_degrees = Vector3(0, -75, 0)
		teammates.append(mate)

	target_gate = Node3D.new()
	add_child(target_gate)
	danda_pivot = WorldBuilder.create_polished_danda(self)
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
	glass_sb.corner_radius_top_left = 32
	glass_sb.corner_radius_top_right = 32
	glass_sb.corner_radius_bottom_left = 32
	glass_sb.corner_radius_bottom_right = 32
	glass_sb.border_width_bottom = 5
	glass_sb.border_color = Color.GOLD

	home_panel = Control.new()
	home_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(home_panel)

	btn_lang_home = LangUI.make_pill_button("res://assets/ui/pill_amber.png", ui_font, "भाषा: हिन्दी", Vector2(210, 35), Vector2(300, 68), 24)
	btn_lang_home.pressed.connect(on_cycle_lang)
	home_panel.add_child(btn_lang_home)

	var title_box = Panel.new()
	title_box.position = Vector2(45, 130)
	title_box.size = Vector2(630, 190)
	title_box.add_theme_stylebox_override("panel", glass_sb)
	home_panel.add_child(title_box)

	lbl_title = make_lbl(Vector2(65, 28), 44, Color.GOLD)
	title_box.add_child(lbl_title)
	lbl_home_stats = make_lbl(Vector2(115, 115), 28, Color.WHITE)
	title_box.add_child(lbl_home_stats)

	btn_play = LangUI.make_pill_button("res://assets/ui/pill_emerald.png", ui_font, "", Vector2(85, 520), Vector2(550, 96), 30)
	btn_play.pressed.connect(on_play_pressed)
	home_panel.add_child(btn_play)

	btn_map = LangUI.make_pill_button("res://assets/ui/pill_sapphire.png", ui_font, "", Vector2(85, 645), Vector2(550, 96), 30)
	btn_map.pressed.connect(on_map_pressed)
	home_panel.add_child(btn_map)

	btn_shop = LangUI.make_pill_button("res://assets/ui/pill_royal.png", ui_font, "", Vector2(85, 770), Vector2(550, 96), 30)
	btn_shop.pressed.connect(on_shop_pressed)
	home_panel.add_child(btn_shop)

	btn_reset = LangUI.make_pill_button("res://assets/ui/pill_amber.png", ui_font, "", Vector2(85, 895), Vector2(550, 96), 30)
	btn_reset.pressed.connect(on_reset_pressed)
	home_panel.add_child(btn_reset)

	btn_exit = LangUI.make_pill_button("res://assets/ui/pill_ruby.png", ui_font, "", Vector2(85, 1020), Vector2(550, 96), 30)
	btn_exit.pressed.connect(on_exit_pressed)
	home_panel.add_child(btn_exit)

	map_panel = Control.new()
	map_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(map_panel)

	var map_bg = TextureRect.new()
	map_bg.texture = load("res://assets/ui/map_bg.png")
	map_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	map_panel.add_child(map_bg)

	lbl_map_title = make_lbl(Vector2(205, 42), 34, Color.GOLD)
	map_panel.add_child(lbl_map_title)

	btn_map_back = LangUI.make_pill_button("res://assets/ui/pill_ruby.png", ui_font, "", Vector2(24, 32), Vector2(165, 68), 24)
	btn_map_back.pressed.connect(on_home_pressed)
	map_panel.add_child(btn_map_back)

	map_scroll = ScrollContainer.new()
	map_scroll.position = Vector2(0, 115)
	map_scroll.size = Vector2(720, 1485)
	map_panel.add_child(map_scroll)

	var map_content = Control.new()
	map_content.custom_minimum_size = Vector2(720, 10650)
	map_scroll.add_child(map_content)

	var path_line = Line2D.new()
	path_line.width = 16.0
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
		var center = Vector2(360.0 + sin(row * 0.92) * 195.0, 10520.0 - row * 105.0)
		path_line.add_point(center)
		if (lvl - 1) % 5 == 0:
			var z_idx = mini((lvl - 1) / 5, zone_names.size() - 1)
			var z_lbl = make_lbl(Vector2(110, center.y - 82.0), 23, Color.GOLD)
			z_lbl.size = Vector2(500, 36)
			z_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			z_lbl.text = "★ " + zone_names[z_idx] + " ★"
			map_content.add_child(z_lbl)
		var orb = TextureButton.new()
		orb.texture_normal = load("res://assets/ui/orb_open.png")
		orb.texture_disabled = load("res://assets/ui/orb_lock.png")
		orb.ignore_texture_size = true
		orb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		orb.size = Vector2(104, 104)
		orb.position = center - Vector2(52, 52)
		orb.pressed.connect(on_lvl_btn.bind(lvl))
		map_content.add_child(orb)
		var num_lbl = make_lbl(Vector2(0, 22), 28, Color.WHITE)
		num_lbl.size = Vector2(104, 42)
		num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		num_lbl.text = str(lvl)
		orb.add_child(num_lbl)
		var star_lbl = make_lbl(Vector2(0, 56), 18, Color.YELLOW)
		star_lbl.name = "Stars"
		star_lbl.size = Vector2(104, 28)
		star_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		star_lbl.text = "★★★"
		orb.add_child(star_lbl)
		map_orbs.append(orb)

	shop_panel = Control.new()
	shop_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(shop_panel)
	var shop_bg = ColorRect.new()
	shop_bg.color = Color(0.11, 0.07, 0.24, 0.97)
	shop_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	shop_panel.add_child(shop_bg)
	lbl_shop_title = make_lbl(Vector2(75, 55), 34, Color.GOLD)
	shop_panel.add_child(lbl_shop_title)
	var pills = ["res://assets/ui/pill_amber.png", "res://assets/ui/pill_emerald.png", "res://assets/ui/pill_ruby.png"]
	var prices = [0, 200, 500]
	shop_btns.clear()
	for i in range(3):
		var sbtn = LangUI.make_pill_button(pills[i], ui_font, "", Vector2(55, 220 + i * 210), Vector2(610, 130), 26)
		sbtn.pressed.connect(on_shop_buy.bind(i, prices[i]))
		shop_panel.add_child(sbtn)
		shop_btns.append(sbtn)
	btn_shop_back = LangUI.make_pill_button("res://assets/ui/pill_ruby.png", ui_font, "", Vector2(185, 1320), Vector2(350, 86), 28)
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

	lbl_hud_lvl = make_lbl(Vector2(26, 16), 30, Color.GOLD)
	top_bar.add_child(lbl_hud_lvl)
	lbl_hud_target = make_lbl(Vector2(26, 56), 25, Color.WHITE)
	top_bar.add_child(lbl_hud_target)
	lbl_hud_info = make_lbl(Vector2(26, 94), 24, Color.LIGHT_GREEN)
	top_bar.add_child(lbl_hud_info)

	btn_hud_setting = LangUI.make_pill_button("res://assets/ui/pill_amber.png", ui_font, "Setting", Vector2(490, 32), Vector2(170, 74), 26)
	btn_hud_setting.pressed.connect(on_open_setting)
	top_bar.add_child(btn_hud_setting)

	lbl_banner = make_lbl(Vector2(30, 195), 30, Color.YELLOW)
	lbl_banner.size = Vector2(660, 55)
	lbl_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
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
	set_card.position = Vector2(65, 320)
	set_card.size = Vector2(590, 760)
	set_card.add_theme_stylebox_override("panel", glass_sb)
	setting_modal.add_child(set_card)
	var s_head = make_lbl(Vector2(215, 30), 40, Color.GOLD)
	s_head.text = "Setting"
	set_card.add_child(s_head)

	btn_set_music = LangUI.make_pill_button("res://assets/ui/pill_emerald.png", ui_font, "", Vector2(55, 120), Vector2(480, 88), 28)
	btn_set_music.pressed.connect(on_toggle_music)
	set_card.add_child(btn_set_music)
	btn_set_sfx = LangUI.make_pill_button("res://assets/ui/pill_sapphire.png", ui_font, "", Vector2(55, 235), Vector2(480, 88), 28)
	btn_set_sfx.pressed.connect(on_toggle_sfx)
	set_card.add_child(btn_set_sfx)
	btn_set_lang = LangUI.make_pill_button("res://assets/ui/pill_royal.png", ui_font, "", Vector2(55, 350), Vector2(480, 88), 28)
	btn_set_lang.pressed.connect(on_cycle_lang)
	set_card.add_child(btn_set_lang)
	btn_set_home = LangUI.make_pill_button("res://assets/ui/pill_amber.png", ui_font, "", Vector2(55, 465), Vector2(480, 88), 28)
	btn_set_home.pressed.connect(on_home_pressed)
	set_card.add_child(btn_set_home)
	btn_set_resume = LangUI.make_pill_button("res://assets/ui/pill_ruby.png", ui_font, "", Vector2(55, 580), Vector2(480, 88), 28)
	btn_set_resume.pressed.connect(on_close_setting)
	set_card.add_child(btn_set_resume)

	team_card = Panel.new()
	team_card.position = Vector2(55, 420)
	team_card.size = Vector2(610, 420)
	team_card.add_theme_stylebox_override("panel", glass_sb)
	team_card.visible = false
	ui_root.add_child(team_card)
	var tm_head = make_lbl(Vector2(140, 35), 36, Color.GOLD)
	tm_head.text = "टीम चुनें (SELECT TEAM)"
	team_card.add_child(tm_head)
	var b_4v4 = LangUI.make_pill_button("res://assets/ui/pill_emerald.png", ui_font, "4 बनाम 4  (4 VS 4)", Vector2(65, 145), Vector2(480, 96), 28)
	b_4v4.pressed.connect(on_select_team_size.bind(4))
	team_card.add_child(b_4v4)
	var b_6v6 = LangUI.make_pill_button("res://assets/ui/pill_royal.png", ui_font, "6 बनाम 6  (6 VS 6)", Vector2(65, 275), Vector2(480, 96), 28)
	b_6v6.pressed.connect(on_select_team_size.bind(6))
	team_card.add_child(b_6v6)

	toss_card = Panel.new()
	toss_card.position = Vector2(55, 380)
	toss_card.size = Vector2(610, 480)
	toss_card.add_theme_stylebox_override("panel", glass_sb)
	toss_card.visible = false
	ui_root.add_child(toss_card)
	var t_head = make_lbl(Vector2(165, 30), 38, Color.GOLD)
	t_head.text = "मैच टॉस (TOSS)"
	toss_card.add_child(t_head)
	lbl_toss_res = make_lbl(Vector2(55, 115), 28, Color.WHITE)
	lbl_toss_res.size = Vector2(500, 90)
	lbl_toss_res.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toss_card.add_child(lbl_toss_res)
	btn_heads = LangUI.make_pill_button("res://assets/ui/pill_amber.png", ui_font, "हेड (HEADS)", Vector2(45, 240), Vector2(245, 92), 26)
	btn_heads.pressed.connect(on_toss_pick.bind(0))
	toss_card.add_child(btn_heads)
	btn_tails = LangUI.make_pill_button("res://assets/ui/pill_sapphire.png", ui_font, "टेल (TAILS)", Vector2(320, 240), Vector2(245, 92), 26)
	btn_tails.pressed.connect(on_toss_pick.bind(1))
	toss_card.add_child(btn_tails)
	btn_bat_first = LangUI.make_pill_button("res://assets/ui/pill_emerald.png", ui_font, "पहले बैटिंग करें", Vector2(45, 355), Vector2(245, 92), 24)
	btn_bat_first.pressed.connect(on_choose_innings.bind(true))
	toss_card.add_child(btn_bat_first)
	btn_field_first = LangUI.make_pill_button("res://assets/ui/pill_royal.png", ui_font, "पहले फील्डिंग करें", Vector2(320, 355), Vector2(245, 92), 24)
	btn_field_first.pressed.connect(on_choose_innings.bind(false))
	toss_card.add_child(btn_field_first)

	innings_card = Panel.new()
	innings_card.position = Vector2(60, 440)
	innings_card.size = Vector2(600, 400)
	innings_card.add_theme_stylebox_override("panel", glass_sb)
	innings_card.visible = false
	ui_root.add_child(innings_card)
	var in_head = make_lbl(Vector2(130, 35), 36, Color.GOLD)
	in_head.text = "पहली पारी समाप्त!"
	innings_card.add_child(in_head)
	lbl_innings_txt = make_lbl(Vector2(65, 125), 28, Color.WHITE)
	innings_card.add_child(lbl_innings_txt)
	var b_chase = LangUI.make_pill_button("res://assets/ui/pill_emerald.png", ui_font, "दूसरी पारी शुरू करें", Vector2(65, 275), Vector2(470, 90), 26)
	b_chase.pressed.connect(on_start_chase_pressed)
	innings_card.add_child(b_chase)

	win_card = Panel.new()
	win_card.position = Vector2(60, 420)
	win_card.size = Vector2(600, 460)
	win_card.add_theme_stylebox_override("panel", glass_sb)
	win_card.visible = false
	ui_root.add_child(win_card)
	lbl_win_title = make_lbl(Vector2(75, 35), 36, Color.GOLD)
	win_card.add_child(lbl_win_title)
	lbl_win_details = make_lbl(Vector2(75, 130), 28, Color.WHITE)
	win_card.add_child(lbl_win_details)
	btn_next_lvl = LangUI.make_pill_button("res://assets/ui/pill_emerald.png", ui_font, "", Vector2(75, 320), Vector2(450, 92), 28)
	btn_next_lvl.pressed.connect(on_next_lvl_pressed)
	win_card.add_child(btn_next_lvl)

	over_card = Panel.new()
	over_card.position = Vector2(60, 460)
	over_card.size = Vector2(600, 380)
	over_card.add_theme_stylebox_override("panel", glass_sb)
	over_card.visible = false
	ui_root.add_child(over_card)
	lbl_over_title = make_lbl(Vector2(175, 55), 40, Color.TOMATO)
	over_card.add_child(lbl_over_title)
	btn_retry = LangUI.make_pill_button("res://assets/ui/pill_amber.png", ui_font, "", Vector2(100, 210), Vector2(400, 90), 28)
	btn_retry.pressed.connect(on_retry_pressed)
	over_card.add_child(btn_retry)

	btn_extra_life = LangUI.make_pill_button("res://assets/ui/pill_royal.png", ui_font, "एक्स्ट्रा लाइफ लें (5 💎)", Vector2(100, 110), Vector2(400, 82), 24)
	btn_extra_life.pressed.connect(on_buy_extra_life)
	over_card.add_child(btn_extra_life)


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
		lang = cfg.get_value("settings", "lang", 0)
		music_on = cfg.get_value("settings", "music_on", true)
		sfx_on = cfg.get_value("settings", "sfx_on", true)

func on_cycle_lang():
	lang = (lang + 1) % 3
	play_sfx(snd_tip)
	refresh_ui_texts()

func on_open_setting():
	paused = true
	setting_modal.visible = true
	play_sfx(snd_tip)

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
	refresh_ui_texts()

func on_toggle_sfx():
	sfx_on = !sfx_on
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
	refresh_ui_texts()

func on_next_lvl_pressed():
	current_level += 1
	if current_level > unlocked_level:
		unlocked_level = current_level
	play_sfx(snd_tip)
	start_level(current_level)


func on_buy_extra_life():
	if diamonds >= 5:
		diamonds -= 5
		lives = 1
		over_card.visible = false
		save_game()
		play_sfx(snd_win)
		setup_round_positions()
	else:
		btn_extra_life.text = "डायमंड कम हैं! (Need 5 💎)"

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
		await get_tree().create_timer(1.4).timeout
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
	save_game()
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
		map_scroll.set_deferred("scroll_vertical", 9500)
	if s != Screen.PLAY:
		cam.position = Vector3(1.15, 2.1, -3.8)
		cam.look_at(Vector3(0.0, 1.0, 10.0), Vector3.UP)

func refresh_ui_texts():
	var lang_names = ["भाषा: हिन्दी", "Lang: English", "ભાષા: ગુજરાતી"]
	btn_lang_home.text = lang_names[lang]
	btn_set_lang.text = lang_names[lang]
	lbl_title.text = LangUI.tr_txt(lang, "title")
	lbl_home_stats.text = "🪙 " + str(coins) + "   |   💎 " + str(diamonds) + "   |   🏆 " + str(best_dandas)
	btn_play.text = LangUI.tr_txt(lang, "play")
	btn_map.text = LangUI.tr_txt(lang, "map")
	btn_shop.text = LangUI.tr_txt(lang, "shop")
	btn_reset.text = LangUI.tr_txt(lang, "reset")
	btn_exit.text = LangUI.tr_txt(lang, "exit")
	lbl_map_title.text = LangUI.tr_txt(lang, "map_title")
	btn_map_back.text = LangUI.tr_txt(lang, "back")
	for i in range(map_orbs.size()):
		map_orbs[i].disabled = ((i + 1) > unlocked_level)
		var st = map_orbs[i].get_node_or_null("Stars")
		if st:
			st.visible = ((i + 1) < unlocked_level)
	lbl_shop_title.text = LangUI.tr_txt(lang, "shop") + "  |  " + LangUI.tr_txt(lang, "coins") + ": " + str(coins)
	btn_shop_back.text = LangUI.tr_txt(lang, "back")
	var bat_keys = ["bat0", "bat1", "bat2"]
	var bat_prices = [0, 200, 500]
	for i in range(3):
		var tag = " [✓]" if selected_bat == i else ("" if owned_bats[i] else " (" + str(bat_prices[i]) + ")")
		shop_btns[i].text = LangUI.tr_txt(lang, bat_keys[i]) + tag
	btn_hud_setting.text = LangUI.tr_txt(lang, "setting")
	btn_set_music.text = LangUI.tr_txt(lang, "music_on" if music_on else "music_off")
	btn_set_sfx.text = LangUI.tr_txt(lang, "sfx_on" if sfx_on else "sfx_off")
	btn_set_home.text = LangUI.tr_txt(lang, "home")
	btn_set_resume.text = LangUI.tr_txt(lang, "resume")
	lbl_win_title.text = LangUI.tr_txt(lang, "win_title")
	btn_next_lvl.text = LangUI.tr_txt(lang, "next_lvl")
	lbl_over_title.text = LangUI.tr_txt(lang, "game_over")
	btn_retry.text = LangUI.tr_txt(lang, "retry")

func setup_round_positions():
	input_lock_timer = 0.45
	state = State.GUCCHI_READY
	combo_hits = 0
	bounce_count = 0
	gilli_node.position = Vector3(0.0, 0.08, 0.45)
	gilli_node.rotation = Vector3.ZERO
	gilli_vel = Vector3.ZERO
	danda_pivot.position = Vector3(0.0, 0.06, 0.35)
	danda_pivot.rotation_degrees = Vector3(72, 0, 0)
	batsman_node.rotation_degrees = Vector3(0, -18, 0)
	var is_bat = (innings == 1 and player_bats_first) or (innings == 2 and not player_bats_first)
	lbl_banner.text = LangUI.tr_txt(lang, "step1_gucchi") if is_bat else "विपक्षी बैटिंग: शॉट के लिए टैप करें!"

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
		var lane = -1.35 if i % 2 == 0 else 1.35
		f_node.position = Vector3(lane, 0.0, 10.0 + i * 5.8)
		fielders.append(f_node)
	switch_screen(Screen.PLAY)
	toss_card.visible = true
	lbl_toss_res.text = "सिक्का उछालें: हेड या टेल चुनें!"
	btn_heads.visible = true
	btn_tails.visible = true
	btn_bat_first.visible = false
	btn_field_first.visible = false

func _input(event):
	if screen != Screen.PLAY or paused:
		return
	if input_lock_timer > 0.0 or team_card.visible or toss_card.visible or innings_card.visible or win_card.visible or over_card.visible:
		return
	if event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		if event.pressed:
			swipe_start = event.position
			return
		else:
			if swipe_start.y < 180.0:
				return
			var delta_swipe = event.position - swipe_start
			if delta_swipe.length() < 35.0 and state != State.OUT_PHASE:
				lbl_banner.text = "उंगली जिस दिशा में स्वाइप करेंगे, उधर शॉट जाएगा!"
				return
			swipe_dir_x = clamp(-delta_swipe.x / 180.0, -1.0, 1.0) * 3.8
	else:
		return

	var is_bat = (innings == 1 and player_bats_first) or (innings == 2 and not player_bats_first)
	if state == State.GUCCHI_READY and not is_bat:
		play_sfx(snd_hit)
		sparkles.position = gilli_node.position
		sparkles.restart()
		sparkles.emitting = true
		danda_pivot.rotation_degrees = Vector3(-45, 0, 0)
		batsman_node.rotation_degrees = Vector3(8, -25, 0)
		gilli_vel = Vector3((randf() - 0.5) * 2.2, 6.2, 14.0 + randf() * 5.0)
		lbl_banner.text = "विपक्षी ने गुच्ची से गिल्ली उछाली!"
		state = State.GUCCHI_FLY
		return

	if state == State.GUCCHI_READY:
		play_sfx(snd_hit)
		sparkles.position = gilli_node.position
		sparkles.restart()
		sparkles.emitting = true
		danda_pivot.rotation_degrees = Vector3(-45, 0, 0)
		batsman_node.rotation_degrees = Vector3(8, -25, 0)
		var aim_x = clamp((event.position.x - 360.0) / 360.0, -0.6, 0.6) * 2.5
		gilli_vel = Vector3(aim_x, 6.2, 13.5 + power_acc * 6.0)
		state = State.GUCCHI_FLY
	elif state == State.DHAR_READY:
		play_sfx(snd_tip)
		sparkles.position = gilli_node.position
		sparkles.restart()
		sparkles.emitting = true
		gilli_vel = Vector3(0.0, 7.8, 0.05)
		danda_pivot.rotation_degrees = Vector3(-60, 0, -10)
		lbl_banner.text = LangUI.tr_txt(lang, "step3_hit")
		state = State.DHAR_TIPPED
	elif state == State.DHAR_TIPPED:
		play_sfx(snd_hit)
		sparkles.position = gilli_node.position
		sparkles.restart()
		sparkles.emitting = true
		if combo_hits < 2 and event.position.x < 360.0:
			combo_hits += 1
			gilli_vel = Vector3(0.0, 7.0, 0.05)
			danda_pivot.rotation_degrees = Vector3(-50, 15, -10)
			lbl_banner.text = str(combo_hits + 1) + "X TAPPA!"
		else:
			var combo_mult = 1.0 + (combo_hits * 0.25)
			var bat_mult = (1.0 + selected_bat * 0.25) * combo_mult
			gilli_vel = Vector3(swipe_dir_x, (10.5 * power_acc + 5.5) * bat_mult, (28.0 * power_acc + 15.0) * bat_mult)
			danda_pivot.rotation_degrees = Vector3(65, 25, 15)
			batsman_node.rotation_degrees = Vector3(0, -55, 0)
			bounce_count = 0
			lbl_banner.text = str(combo_hits + 1) + "X " + LangUI.tr_txt(lang, "step3_hit")
			state = State.STRIKE_FLY
	elif state == State.OUT_PHASE:
		var cur_wickets = lives if is_bat else opp_wickets
		if cur_wickets <= 0:
			if innings == 1:
				var done_sc = team_score if is_bat else opp_score
				lbl_innings_txt.text = "पहली पारी समाप्त: " + str(done_sc) + " डंडे!\nअब दूसरी टीम की बारी।"
				innings_card.visible = true
			else:
				if team_score >= opp_score:
					coins += 50 + current_level * 8
					diamonds += 3
					play_sfx(snd_win)
					lbl_win_details.text = "आपकी टीम जीत गई! (" + str(team_score) + " vs " + str(opp_score) + ")\n" + LangUI.tr_txt(lang, "coins") + ": " + str(coins)
					win_card.visible = true
				else:
					lbl_over_title.text = "विपक्षी टीम जीत गई!"
					over_card.visible = true
		else:
			setup_round_positions()

func _process(delta):
	if screen != Screen.PLAY or paused:
		return
	var dt = minf(delta, 0.05)
	if input_lock_timer > 0.0:
		input_lock_timer -= dt

	if state == State.GUCCHI_READY or state == State.DHAR_READY:
		power_acc = 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.005)
		power_bar_fill.size.x = 392.0 * power_acc
		power_bar_fill.color = Color.GREEN if power_acc > 0.72 else (Color.YELLOW if power_acc > 0.45 else Color.RED)
	elif state == State.DHAR_TIPPED:
		power_acc = clamp(1.0 - abs(gilli_node.position.y - 2.3) / 2.3, 0.25, 1.0)
		power_bar_fill.size.x = 392.0 * power_acc
		power_bar_fill.color = Color.GREEN if power_acc > 0.72 else (Color.YELLOW if power_acc > 0.45 else Color.RED)

	if state == State.GUCCHI_FLY:
		gilli_vel.y -= 13.5 * dt
		gilli_node.position += gilli_vel * dt
		gilli_node.rotate_x(12.0 * dt)
		cam.position = cam.position.lerp(Vector3(0.8, 2.4, gilli_node.position.z - 5.5), 7.0 * dt)
		cam.look_at(gilli_node.position + Vector3(0, 0.4, 6.0), Vector3.UP)
		for f in fielders:
			if gilli_node.position.distance_to(f.position + Vector3(0, 1.3, 0)) < 0.72:
				var b_turn = (innings == 1 and player_bats_first) or (innings == 2 and not player_bats_first)
				if b_turn:
					lives -= 1
				else:
					opp_wickets -= 1
				play_sfx(snd_tip)
				lbl_banner.text = LangUI.tr_txt(lang, "caught_out")
				state = State.OUT_PHASE
				return
		if gilli_node.position.y <= 0.10:
			gilli_node.position.y = 0.10
			danda_pivot.position = Vector3(0.0, 0.06, 0.05)
			danda_pivot.rotation_degrees = Vector3(0, 0, 90)
			var throw_speed = 16.0 + current_level * 0.5
			var dir_to_pit = (Vector3(0.0, 0.25, 0.05) - gilli_node.position).normalized()
			var miss_offset = 0.0 if (randi() % 100) < mini(22 + current_level * 2, 45) else (0.55 if randi() % 2 == 0 else -0.55)
			gilli_vel = Vector3(dir_to_pit.x * throw_speed + miss_offset, 3.8, dir_to_pit.z * throw_speed)
			lbl_banner.text = LangUI.tr_txt(lang, "step2_throw")
			state = State.THROW_PHASE

	elif state == State.THROW_PHASE:
		gilli_vel.y -= 9.8 * dt
		gilli_node.position += gilli_vel * dt
		gilli_node.rotate_y(16.0 * dt)
		cam.position = cam.position.lerp(Vector3(1.1, 2.2, -3.6), 8.0 * dt)
		cam.look_at(Vector3(0.0, 0.5, 1.5), Vector3.UP)
		if gilli_node.position.z <= 0.25:
			if abs(gilli_node.position.x) < 0.22:
				var b_turn2 = (innings == 1 and player_bats_first) or (innings == 2 and not player_bats_first)
				if b_turn2:
					lives -= 1
				else:
					opp_wickets -= 1
				play_sfx(snd_hit)
				lbl_banner.text = LangUI.tr_txt(lang, "throw_out")
				state = State.OUT_PHASE
			else:
				play_sfx(snd_win)
				gilli_node.position = Vector3(0.0, 0.10, 0.85)
				gilli_node.rotation = Vector3.ZERO
				danda_pivot.position = Vector3(-0.35, 0.15, 0.65)
				danda_pivot.rotation_degrees = Vector3(-25, 0, -18)
				lbl_banner.text = LangUI.tr_txt(lang, "throw_missed")
				var bat_turn = (innings == 1 and player_bats_first) or (innings == 2 and not player_bats_first)
				if bat_turn:
					state = State.DHAR_READY
				else:
					play_sfx(snd_hit)
					var ai_p = 0.55 + randf() * 0.45
					gilli_vel = Vector3((randf() - 0.5) * 2.6, 9.5 * ai_p + 5.0, 24.0 * ai_p + 13.0)
					danda_pivot.rotation_degrees = Vector3(65, 25, 15)
					batsman_node.rotation_degrees = Vector3(0, -55, 0)
					bounce_count = 0
					lbl_banner.text = "विपक्षी ने धार पर मारकर शॉट खेला!"
					state = State.STRIKE_FLY

	elif state == State.DHAR_TIPPED:
		gilli_vel.y -= 13.5 * dt
		gilli_node.position += gilli_vel * dt
		gilli_node.rotate_x(14.0 * dt)
		if gilli_node.position.y <= 0.10:
			gilli_node.position.y = 0.10
			lives -= 1
			play_sfx(snd_tip)
			lbl_banner.text = LangUI.tr_txt(lang, "missed")
			state = State.OUT_PHASE

	elif state == State.STRIKE_FLY:
		gilli_vel.y -= 13.5 * dt
		gilli_node.position += gilli_vel * dt
		gilli_node.rotate_x(15.0 * dt)
		var target_cam = Vector3(gilli_node.position.x * 0.35, max(gilli_node.position.y * 0.55 + 2.2, 2.0), gilli_node.position.z - 6.5)
		cam.position = cam.position.lerp(target_cam, 7.0 * dt)
		cam.look_at(gilli_node.position + Vector3(0, 0.3, 8.0), Vector3.UP)

		if gilli_node.position.y <= 0.08:
			gilli_node.position.y = 0.08
			gilli_node.rotation = Vector3(0.0, gilli_node.rotation.y, 0.0)
			var impact_speed = abs(gilli_vel.y)
			if impact_speed > 2.2 and gilli_vel.z > 2.4:
				bounce_count += 1
				play_sfx(snd_tip)
				sparkles.position = gilli_node.position
				sparkles.restart()
				sparkles.emitting = true
				gilli_vel.y = impact_speed * 0.56
				gilli_vel.z *= 0.72
				gilli_vel.x *= 0.75
				lbl_banner.text = LangUI.tr_txt(lang, "bouncing") + " (" + str(bounce_count) + ")"
			else:
				gilli_node.position.y = 0.06
				gilli_node.rotation = Vector3(0.0, gilli_node.rotation.y, 0.0)
				measured_dandas = maxi(int(gilli_node.position.z / 1.15), 1)
				var is_bat = (innings == 1 and player_bats_first) or (innings == 2 and not player_bats_first)
				if is_bat:
					team_score += measured_dandas
					if measured_dandas > best_dandas:
						best_dandas = measured_dandas
					if innings == 2 and team_score > opp_score:
						coins += 50 + current_level * 8
					diamonds += 3
						play_sfx(snd_win)
						lbl_win_details.text = "आपकी टीम जीत गई! (" + str(team_score) + " vs " + str(opp_score) + ")\n" + LangUI.tr_txt(lang, "coins") + ": " + str(coins)
						win_card.visible = true
						state = State.WIN
					else:
						play_sfx(snd_win)
						lbl_banner.text = "आपकी टीम: +" + str(measured_dandas) + " डंडे! (टैप करें)"
						state = State.OUT_PHASE
				else:
					var caught = false
					for f in fielders:
						if gilli_node.position.distance_to(f.position) < 2.2:
							caught = true
							break
					if caught:
						opp_wickets -= 1
						play_sfx(snd_win)
						lbl_banner.text = "कैच आउट! विपक्षी खिलाड़ी आउट! (" + str(opp_wickets) + " बाकी)"
					else:
						opp_score += measured_dandas
						lbl_banner.text = "विपक्षी टीम: +" + str(measured_dandas) + " डंडे! (टैप करें)"
					if innings == 2 and opp_score > team_score:
						lbl_over_title.text = "विपक्षी टीम जीत गई!"
						over_card.visible = true
						state = State.GAMEOVER
					else:
						state = State.OUT_PHASE

	var cur_dandas = maxi(int(gilli_node.position.z / 1.15), 0)
	lbl_hud_lvl.text = "Lvl " + str(current_level) + "  |  🪙" + str(coins) + "  💎" + str(diamonds)
	lbl_hud_target.text = "आपकी टीम: " + str(team_score) + "  VS  विपक्षी: " + str(opp_score)
	lbl_hud_info.text = "विकेट: " + str(lives) + "/" + str(team_size) + "  |  शॉट: " + str(cur_dandas) + " " + LangUI.tr_txt(lang, "danda_unit")
