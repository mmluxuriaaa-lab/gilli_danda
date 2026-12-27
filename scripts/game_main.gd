extends Node3D

enum Screen { HOME, MAP, SHOP, PLAY }
enum State { READY, TIPPED, FLYING, OUT, WIN, GAMEOVER }

var screen: Screen = Screen.HOME
var state: State = State.READY

var unlocked_level: int = 1
var current_level: int = 1
var coins: int = 150
var owned_bats = [true, false, false]
var selected_bat: int = 0

var lives: int = 3
var score: int = 0
var best_score: int = 0
var target_meters: int = 65
var last_dist: int = 0
var power_acc: float = 0.0

var gilli_node: Node3D
var gilli_vel: Vector3 = Vector3.ZERO
var ring_node: MeshInstance3D
var ring_collected: bool = false
var target_gate: Node3D
var cam: Camera3D
var sun: DirectionalLight3D
var env_node: WorldEnvironment
var hindi_font: FontFile

var batsman: Dictionary
var fielders: Array = []

var snd_maar: AudioStreamPlayer
var snd_wah: AudioStreamPlayer
var snd_win: AudioStreamPlayer
var snd_out: AudioStreamPlayer

var ui_root: Control
var home_panel: Control
var map_panel: Control
var shop_panel: Control
var hud_panel: Control
var win_card: Control
var over_card: Control

var lbl_hud_lvl: Label
var lbl_hud_target: Label
var lbl_hud_info: Label
var lbl_banner: Label
var lbl_home_stats: Label
var lbl_shop_coins: Label
var lbl_win_details: Label
var power_bar_fill: ColorRect

func _ready():
	hindi_font = FontFile.new()
	hindi_font.load_dynamic_font("res://assets/ui/hindi.ttf")
	setup_environment_and_camera()
	setup_audio()
	setup_3d_world()
	build_modern_ui()
	switch_screen(Screen.HOME)

func setup_environment_and_camera():
	env_node = WorldEnvironment.new()
	var env = Environment.new()
	var sky = Sky.new()
	var sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.16, 0.48, 0.88)
	sky_mat.sky_horizon_color = Color(0.68, 0.86, 0.98)
	sky_mat.ground_bottom_color = Color(0.18, 0.38, 0.18)
	sky_mat.ground_horizon_color = Color(0.45, 0.68, 0.45)
	sky.sky_material = sky_mat
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env_node.environment = env
	add_child(env_node)

	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 32, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	add_child(sun)

	cam = Camera3D.new()
	cam.fov = 55.0
	cam.position = Vector3(1.1, 2.5, -4.6)
	cam.look_at(Vector3(0.0, 1.3, 12.0), Vector3.UP)
	add_child(cam)

func setup_audio():
	snd_maar = AudioStreamPlayer.new()
	snd_maar.stream = load("res://assets/audio/v_maar.wav")
	add_child(snd_maar)

	snd_wah = AudioStreamPlayer.new()
	snd_wah.stream = load("res://assets/audio/v_wah.wav")
	add_child(snd_wah)

	snd_win = AudioStreamPlayer.new()
	snd_win.stream = load("res://assets/audio/v_win.wav")
	add_child(snd_win)

	snd_out = AudioStreamPlayer.new()
	snd_out.stream = load("res://assets/audio/v_out.wav")
	add_child(snd_out)

func setup_3d_world():
	var ground = MeshInstance3D.new()
	var gm = BoxMesh.new()
	gm.size = Vector3(160, 0.5, 320)
	ground.mesh = gm
	ground.material_override = WorldBuilder.make_mat(Color(0.20, 0.56, 0.22), 0.85)
	ground.position = Vector3(0, -0.25, 130)
	add_child(ground)

	var pitch = MeshInstance3D.new()
	var pm = BoxMesh.new()
	pm.size = Vector3(4.6, 0.52, 320)
	pitch.mesh = pm
	pitch.material_override = WorldBuilder.make_mat(Color(0.76, 0.60, 0.40), 0.75)
	pitch.position = Vector3(0, -0.23, 130)
	add_child(pitch)

	var trunk_mat = WorldBuilder.make_mat(Color(0.38, 0.22, 0.10), 0.8)
	var leaf_mat = WorldBuilder.make_mat(Color(0.12, 0.42, 0.15), 0.7)
	for i in range(24):
		var z = 10.0 + i * 11.0
		for side in [-1.0, 1.0]:
			var x = side * (8.5 + (i % 3) * 3.0)
			var tr = MeshInstance3D.new()
			var cm = CylinderMesh.new()
			cm.top_radius = 0.28
			cm.bottom_radius = 0.40
			cm.height = 2.5
			tr.mesh = cm
			tr.material_override = trunk_mat
			tr.position = Vector3(x, 1.25, z)
			tr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			add_child(tr)

			var lf = MeshInstance3D.new()
			var sm = SphereMesh.new()
			sm.radius = 1.75
			lf.mesh = sm
			lf.material_override = leaf_mat
			lf.position = Vector3(x, 3.2, z)
			lf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			add_child(lf)

	target_gate = Node3D.new()
	add_child(target_gate)
	var flag_mat = WorldBuilder.make_mat(Color(0.92, 0.15, 0.15), 0.4, 0.1, Color(0.4, 0.0, 0.0))
	for sx in [-2.3, 2.3]:
		var pole = MeshInstance3D.new()
		var plm = CylinderMesh.new()
		plm.top_radius = 0.08
		plm.bottom_radius = 0.08
		plm.height = 3.8
		pole.mesh = plm
		pole.material_override = WorldBuilder.make_mat(Color.WHITE, 0.3)
		pole.position = Vector3(sx, 1.9, 0)
		target_gate.add_child(pole)
	var banner = MeshInstance3D.new()
	var bm = BoxMesh.new()
	bm.size = Vector3(4.8, 0.55, 0.12)
	banner.mesh = bm
	banner.material_override = flag_mat
	banner.position = Vector3(0, 3.6, 0)
	target_gate.add_child(banner)

	batsman = WorldBuilder.create_human_character(self, Color(0.98, 0.52, 0.08), Color.WHITE, Color(0.88, 0.12, 0.18), true)
	batsman["root"].position = Vector3(-0.65, 0.0, 0.0)

	gilli_node = Node3D.new()
	add_child(gilli_node)
	var g_body = MeshInstance3D.new()
	var gbm = CapsuleMesh.new()
	gbm.radius = 0.065
	gbm.height = 0.52
	g_body.mesh = gbm
	g_body.material_override = WorldBuilder.make_mat(Color(0.96, 0.72, 0.12), 0.3, 0.2)
	g_body.rotation_degrees = Vector3(90, 0, 0)
	g_body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	gilli_node.add_child(g_body)

	ring_node = MeshInstance3D.new()
	var rm = TorusMesh.new()
	rm.inner_radius = 0.85
	rm.outer_radius = 1.15
	ring_node.mesh = rm
	ring_node.material_override = WorldBuilder.make_mat(Color(1.0, 0.84, 0.0), 0.2, 0.8, Color(0.6, 0.45, 0.0))
	ring_node.rotation_degrees = Vector3(90, 0, 0)
	add_child(ring_node)

func make_modern_btn(txt: String, col: Color, pos: Vector2, sz: Vector2) -> Button:
	var btn = Button.new()
	btn.text = txt
	btn.position = pos
	btn.size = sz
	btn.add_theme_font_override("font", hindi_font)
	btn.add_theme_font_size_override("font_size", 28)
	var sb = StyleBoxFlat.new()
	sb.bg_color = col
	sb.corner_radius_top_left = 24
	sb.corner_radius_top_right = 24
	sb.corner_radius_bottom_left = 24
	sb.corner_radius_bottom_right = 24
	sb.border_width_bottom = 5
	sb.border_color = Color(1.0, 0.92, 0.65)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb)
	btn.add_theme_stylebox_override("pressed", sb)
	return btn

func make_hindi_lbl(txt: String, pos: Vector2, sz: int, col: Color = Color.WHITE) -> Label:
	var l = Label.new()
	l.text = txt
	l.position = pos
	l.add_theme_font_override("font", hindi_font)
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	return l

func build_modern_ui():
	var layer = CanvasLayer.new()
	add_child(layer)
	ui_root = Control.new()
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui_root)

	home_panel = Control.new()
	home_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(home_panel)

	var title_box = Panel.new()
	title_box.position = Vector2(45, 90)
	title_box.size = Vector2(630, 190)
	var tsb = StyleBoxFlat.new()
	tsb.bg_color = Color(0.06, 0.12, 0.28, 0.88)
	tsb.corner_radius_top_left = 30
	tsb.corner_radius_top_right = 30
	tsb.corner_radius_bottom_left = 30
	tsb.corner_radius_bottom_right = 30
	tsb.border_color = Color.GOLD
	title_box.add_theme_stylebox_override("panel", tsb)
	home_panel.add_child(title_box)

	title_box.add_child(make_hindi_lbl("गिल्ली-डंडा 3D रॉयल", Vector2(95, 25), 46, Color.GOLD))
	lbl_home_stats = make_hindi_lbl("सिक्के: 150  |  बेस्ट: 0", Vector2(140, 110), 28, Color.WHITE)
	title_box.add_child(lbl_home_stats)

	var b_play = make_modern_btn("खेल शुरू करें", Color(0.16, 0.72, 0.35), Vector2(85, 520), Vector2(550, 92))
	b_play.pressed.connect(on_play_pressed)
	home_panel.add_child(b_play)

	var b_map = make_modern_btn("लेवल मैप", Color(0.15, 0.52, 0.88), Vector2(85, 645), Vector2(550, 92))
	b_map.pressed.connect(on_map_pressed)
	home_panel.add_child(b_map)

	var b_shop = make_modern_btn("शाही डंडा दुकान", Color(0.55, 0.25, 0.82), Vector2(85, 770), Vector2(550, 92))
	b_shop.pressed.connect(on_shop_pressed)
	home_panel.add_child(b_shop)

	var b_reset = make_modern_btn("फिर से शुरू करें", Color(0.90, 0.52, 0.10), Vector2(85, 895), Vector2(550, 92))
	b_reset.pressed.connect(on_reset_pressed)
	home_panel.add_child(b_reset)

	var b_exit = make_modern_btn("बाहर निकलें", Color(0.85, 0.20, 0.22), Vector2(85, 1020), Vector2(550, 92))
	b_exit.pressed.connect(on_exit_pressed)
	home_panel.add_child(b_exit)

	map_panel = Control.new()
	map_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(map_panel)

	var map_bg = ColorRect.new()
	map_bg.color = Color(0.10, 0.34, 0.26, 0.96)
	map_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	map_panel.add_child(map_bg)

	map_panel.add_child(make_hindi_lbl("एडवेंचर लेवल मैप", Vector2(185, 45), 40, Color.GOLD))

	var b_map_home = make_modern_btn("होम", Color(0.85, 0.22, 0.22), Vector2(30, 35), Vector2(130, 62))
	b_map_home.pressed.connect(on_home_pressed)
	map_panel.add_child(b_map_home)

	for lvl in range(1, 13):
		var row = float(lvl - 1)
		var nx = 310.0 + sin(row * 0.95) * 190.0
		var ny = 1360.0 - row * 102.0
		var lbtn = make_modern_btn("लेवल " + str(lvl), Color(0.18, 0.72, 0.36), Vector2(nx - 65, ny), Vector2(160, 72))
		lbtn.name = "LvlBtn_" + str(lvl)
		lbtn.pressed.connect(on_lvl_btn.bind(lvl))
		map_panel.add_child(lbtn)

	shop_panel = Control.new()
	shop_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(shop_panel)

	var shop_bg = ColorRect.new()
	shop_bg.color = Color(0.12, 0.08, 0.26, 0.96)
	shop_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	shop_panel.add_child(shop_bg)

	lbl_shop_coins = make_hindi_lbl("शाही डंडा दुकान  |  सिक्के: 150", Vector2(95, 55), 34, Color.GOLD)
	shop_panel.add_child(lbl_shop_coins)

	var shop_items = [
		["शीशम का क्लासिक डंडा (सामान्य पावर)", 0, Color(0.45, 0.24, 0.10)],
		["चंदन का शाही डंडा (+20% सुपर पावर)", 200, Color(0.95, 0.75, 0.15)],
		["अग्नि-बाण डंडा (+40% महा-शक्ति)", 500, Color(0.95, 0.22, 0.15)]
	]
	for i in range(3):
		var sbtn = make_modern_btn(shop_items[i][0], shop_items[i][2], Vector2(55, 220 + i * 210), Vector2(610, 140))
		sbtn.pressed.connect(on_shop_buy.bind(i, shop_items[i][1]))
		shop_panel.add_child(sbtn)

	var b_shop_home = make_modern_btn("वापस होम", Color(0.85, 0.22, 0.22), Vector2(185, 1320), Vector2(350, 82))
	b_shop_home.pressed.connect(on_home_pressed)
	shop_panel.add_child(b_shop_home)

	hud_panel = Control.new()
	hud_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.add_child(hud_panel)

	var top_bar = Panel.new()
	top_bar.position = Vector2(20, 25)
	top_bar.size = Vector2(680, 145)
	var hsb = StyleBoxFlat.new()
	hsb.bg_color = Color(0.06, 0.12, 0.28, 0.86)
	hsb.corner_radius_top_left = 22
	hsb.corner_radius_top_right = 22
	hsb.corner_radius_bottom_left = 22
	hsb.corner_radius_bottom_right = 22
	top_bar.add_theme_stylebox_override("panel", hsb)
	hud_panel.add_child(top_bar)

	lbl_hud_lvl = make_hindi_lbl("लेवल: 1", Vector2(25, 16), 32, Color.GOLD)
	top_bar.add_child(lbl_hud_lvl)

	lbl_hud_target = make_hindi_lbl("लक्ष्य: 65m", Vector2(25, 58), 26, Color.WHITE)
	top_bar.add_child(lbl_hud_target)

	lbl_hud_info = make_hindi_lbl("लाइफ: 3", Vector2(25, 96), 24, Color.LIGHT_GREEN)
	top_bar.add_child(lbl_hud_info)

	var b_hud_home = make_modern_btn("होम", Color(0.85, 0.22, 0.22), Vector2(530, 32), Vector2(130, 68))
	b_hud_home.pressed.connect(on_home_pressed)
	top_bar.add_child(b_hud_home)

	lbl_banner = make_hindi_lbl("चलो भाई, गिल्ली मारो!", Vector2(45, 200), 32, Color.YELLOW)
	hud_panel.add_child(lbl_banner)

	var p_bg = ColorRect.new()
	p_bg.color = Color(0.1, 0.1, 0.1, 0.85)
	p_bg.position = Vector2(160, 270)
	p_bg.size = Vector2(400, 32)
	hud_panel.add_child(p_bg)

	power_bar_fill = ColorRect.new()
	power_bar_fill.color = Color.GREEN
	power_bar_fill.position = Vector2(164, 274)
	power_bar_fill.size = Vector2(10, 24)
	hud_panel.add_child(power_bar_fill)

	var card_sb = StyleBoxFlat.new()
	card_sb.bg_color = Color(0.06, 0.12, 0.28, 0.94)
	card_sb.corner_radius_top_left = 30
	card_sb.corner_radius_top_right = 30
	card_sb.corner_radius_bottom_left = 30
	card_sb.corner_radius_bottom_right = 30
	card_sb.border_width_bottom = 5
	card_sb.border_color = Color.GOLD

	win_card = Panel.new()
	win_card.position = Vector2(60, 420)
	win_card.size = Vector2(600, 460)
	win_card.add_theme_stylebox_override("panel", card_sb)
	win_card.visible = false
	ui_root.add_child(win_card)

	win_card.add_child(make_hindi_lbl("शाबाश! लेवल जीत लिया!", Vector2(95, 35), 38, Color.GOLD))
	lbl_win_details = make_hindi_lbl("", Vector2(85, 130), 30, Color.WHITE)
	win_card.add_child(lbl_win_details)

	var b_next = make_modern_btn("अगला लेवल खेलें", Color(0.16, 0.75, 0.35), Vector2(75, 320), Vector2(450, 92))
	b_next.pressed.connect(on_next_lvl_pressed)
	win_card.add_child(b_next)

	over_card = Panel.new()
	over_card.position = Vector2(60, 460)
	over_card.size = Vector2(600, 380)
	over_card.add_theme_stylebox_override("panel", card_sb)
	over_card.visible = false
	ui_root.add_child(over_card)

	over_card.add_child(make_hindi_lbl("गेम ओवर! फिर से कोशिश करें", Vector2(75, 55), 34, Color.TOMATO))
	var b_retry = make_modern_btn("फिर से खेलें", Color(0.92, 0.45, 0.12), Vector2(100, 210), Vector2(400, 90))
	b_retry.pressed.connect(on_retry_pressed)
	over_card.add_child(b_retry)

func on_play_pressed():
	snd_maar.play()
	start_level(current_level)

func on_map_pressed():
	switch_screen(Screen.MAP)

func on_shop_pressed():
	switch_screen(Screen.SHOP)

func on_reset_pressed():
	unlocked_level = 1
	current_level = 1
	score = 0
	lives = 3
	snd_maar.play()
	start_level(1)

func on_exit_pressed():
	get_tree().quit()

func on_home_pressed():
	switch_screen(Screen.HOME)

func on_lvl_btn(lvl: int):
	if lvl <= unlocked_level:
		snd_maar.play()
		start_level(lvl)

func on_shop_buy(idx: int, price: int):
	if owned_bats[idx]:
		selected_bat = idx
		apply_bat_style()
	elif coins >= price:
		coins -= price
		owned_bats[idx] = true
		selected_bat = idx
		apply_bat_style()
		snd_win.play()
	refresh_ui_texts()

func on_next_lvl_pressed():
	current_level += 1
	if current_level > unlocked_level:
		unlocked_level = current_level
	snd_maar.play()
	start_level(current_level)

func on_retry_pressed():
	lives = 3
	score = 0
	snd_maar.play()
	start_level(current_level)

func apply_bat_style():
	var danda: MeshInstance3D = batsman["danda"]
	if selected_bat == 1:
		danda.material_override = WorldBuilder.make_mat(Color(1.0, 0.82, 0.15), 0.25, 0.7)
	elif selected_bat == 2:
		danda.material_override = WorldBuilder.make_mat(Color(0.95, 0.20, 0.10), 0.2, 0.2, Color(0.8, 0.15, 0.0))
	else:
		danda.material_override = WorldBuilder.make_mat(Color(0.45, 0.24, 0.10), 0.35, 0.1)

func switch_screen(s: Screen):
	screen = s
	home_panel.visible = (s == Screen.HOME)
	map_panel.visible = (s == Screen.MAP)
	shop_panel.visible = (s == Screen.SHOP)
	hud_panel.visible = (s == Screen.PLAY)
	win_card.visible = false
	over_card.visible = false
	refresh_ui_texts()
	if s != Screen.PLAY:
		cam.position = Vector3(1.1, 2.5, -4.6)
		cam.look_at(Vector3(0.0, 1.3, 12.0), Vector3.UP)

func refresh_ui_texts():
	lbl_home_stats.text = "सिक्के: " + str(coins) + "  |  बेस्ट: " + str(best_score)
	lbl_shop_coins.text = "शाही डंडा दुकान  |  सिक्के: " + str(coins)
	for lvl in range(1, 13):
		var btn = map_panel.get_node_or_null("LvlBtn_" + str(lvl))
		if btn:
			btn.disabled = (lvl > unlocked_level)
			btn.modulate = Color.WHITE if lvl <= unlocked_level else Color(0.5, 0.5, 0.5, 0.8)

func start_level(lvl: int):
	current_level = lvl
	state = State.READY
	target_meters = 55 + current_level * 12
	target_gate.position = Vector3(0, 0, float(target_meters))

	gilli_node.position = Vector3(0.0, 0.12, 0.75)
	gilli_node.rotation = Vector3.ZERO
	gilli_vel = Vector3.ZERO

	ring_collected = false
	ring_node.visible = true
	ring_node.position = Vector3(0.0, 3.2, float(target_meters) * 0.55)

	for f in fielders:
		f["root"].queue_free()
	fielders.clear()

	var f_count = mini(1 + current_level / 3, 4)
	for i in range(f_count):
		var f_dict = WorldBuilder.create_human_character(self, Color(0.15, 0.55, 0.88), Color.WHITE, Color.YELLOW, false)
		var lane = -1.1 if i % 2 == 0 else 1.1
		var fz = 24.0 + i * 22.0
		f_dict["root"].position = Vector3(lane, 0.0, fz)
		fielders.append(f_dict)

	batsman["torso"].rotation_degrees = Vector3.ZERO
	batsman["arms"].rotation_degrees = Vector3.ZERO
	lbl_banner.text = "चलो भाई, गिल्ली मारो!"
	switch_screen(Screen.PLAY)

func _unhandled_input(event):
	if screen != Screen.PLAY:
		return
	if (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or (event is InputEventScreenTouch and event.pressed):
		if state == State.READY:
			snd_maar.play()
			gilli_vel = Vector3(0.0, 7.6, 0.15)
			batsman["arms"].rotation_degrees = Vector3(-45, 0, 0)
			lbl_banner.text = "अब ज़ोर से डंडा मारो!"
			state = State.TIPPED
		elif state == State.TIPPED:
			snd_wah.play()
			var bat_mult = 1.0 + selected_bat * 0.25
			var aim_x = clamp((event.position.x - 360.0) / 360.0, -0.6, 0.6) * 2.8
			gilli_vel = Vector3(aim_x, (9.8 * power_acc + 4.5) * bat_mult, (25.0 * power_acc + 12.0) * bat_mult)
			batsman["torso"].rotation_degrees = Vector3(0, -35, 0)
			batsman["arms"].rotation_degrees = Vector3(55, 0, 0)
			lbl_banner.text = "वाह भाई वाह! क्या ज़बरदस्त शॉट है!"
			state = State.FLYING
		elif state == State.OUT:
			if lives <= 0:
				state = State.GAMEOVER
				over_card.visible = true
			else:
				start_level(current_level)

func _process(delta):
	if screen != Screen.PLAY:
		return
	var dt = minf(delta, 0.05)
	ring_node.rotate_y(2.5 * dt)

	if state == State.TIPPED:
		power_acc = clamp(1.0 - abs(gilli_node.position.y - 2.3) / 2.3, 0.25, 1.0)
		power_bar_fill.size.x = 392.0 * power_acc
		power_bar_fill.color = Color.GREEN if power_acc > 0.72 else (Color.YELLOW if power_acc > 0.45 else Color.RED)

	if state == State.TIPPED or state == State.FLYING:
		gilli_vel.y -= 13.5 * dt
		gilli_node.position += gilli_vel * dt
		gilli_node.rotate_x(14.0 * dt)

		if state == State.FLYING:
			var target_cam = Vector3(gilli_node.position.x * 0.4, max(gilli_node.position.y * 0.55 + 2.4, 2.2), gilli_node.position.z - 6.8)
			cam.position = cam.position.lerp(target_cam, 7.0 * dt)
			cam.look_at(gilli_node.position + Vector3(0, 0.4, 8.0), Vector3.UP)

			if not ring_collected and gilli_node.position.distance_to(ring_node.position) < 1.8:
				ring_collected = true
				ring_node.visible = false
				coins += 50
				score += 100
				lbl_banner.text = "सोने की रिंग! +50 सिक्के!"

			for f in fielders:
				var f_root: Node3D = f["root"]
				var dist = gilli_node.position.distance_to(f_root.position + Vector3(0, 1.4, 0))
				if dist < 4.5 and gilli_node.position.y < 3.0:
					f_root.position.y = lerpf(f_root.position.y, 0.85, 8.0 * dt)
				else:
					f_root.position.y = lerpf(f_root.position.y, 0.0, 8.0 * dt)
				if dist < 1.1:
					lives -= 1
					snd_out.play()
					lbl_banner.text = "अरे रे! कैच आउट हो गए!"
					state = State.OUT
					break

		if state != State.OUT and gilli_node.position.y <= 0.14:
			gilli_node.position.y = 0.14
			if state == State.FLYING:
				last_dist = maxi(int(gilli_node.position.z), 1)
				if last_dist >= target_meters:
					var bonus = 100 if ring_collected else 0
					score += last_dist + current_level * 25 + bonus
					coins += 40 + current_level * 5
					if score > best_score:
						best_score = score
					snd_win.play()
					lbl_win_details.text = "दूरी: " + str(last_dist) + "m   |   सिक्के: " + str(coins) + "\nकुल स्कोर: " + str(score)
					win_card.visible = true
					state = State.WIN
				else:
					lives -= 1
					snd_out.play()
					lbl_banner.text = "थोड़ा छोटा रह गया! टैप करें"
					state = State.OUT
			else:
				lives -= 1
				snd_out.play()
				lbl_banner.text = "गिल्ली छूट गई! टैप करें"
				state = State.OUT

	lbl_hud_lvl.text = "लेवल: " + str(current_level) + "   |   सिक्के: " + str(coins)
	lbl_hud_target.text = "लक्ष्य: " + str(target_meters) + "m"
	lbl_hud_info.text = "लाइफ: " + str(lives) + "   |   दूरी: " + str(maxi(int(gilli_node.position.z), 0)) + "m"
