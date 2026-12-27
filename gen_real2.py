code = """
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
    glass_sb.bg_color = Color(0.05, 0.11, 0.24, 0.90)
    glass_sb.corner_radius_top_left = 32
    glass_sb.corner_radius_top_right = 32
    glass_sb.corner_radius_bottom_left = 32
    glass_sb.corner_radius_bottom_right = 32
    glass_sb.border_width_left = 2
    glass_sb.border_width_top = 2
    glass_sb.border_width_right = 2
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
    path_line.begin_cap_mode = Line2D.LINE_CAP_ROUND
    path_line.end_cap_mode = Line2D.LINE_CAP_ROUND
    map_content.add_child(path_line)

    map_orbs.clear()
    for lvl in range(1, 101):
        var row = float(lvl - 1)
        var center = Vector2(360.0 + sin(row * 0.92) * 195.0, 10520.0 - row * 105.0)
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

        var num_lbl = make_lbl(Vector2(0, 24), 28, Color.WHITE)
        num_lbl.size = Vector2(96, 50)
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

    lbl_banner = make_lbl(Vector2(45, 195), 32, Color.YELLOW)
    lbl_banner.size = Vector2(630, 55)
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

    win_card = Panel.new()
    win_card.position = Vector2(60, 420)
    win_card.size = Vector2(600, 460)
    win_card.add_theme_stylebox_override("panel", glass_sb)
    win_card.visible = false
    ui_root.add_child(win_card)

    lbl_win_title = make_lbl(Vector2(75, 35), 36, Color.GOLD)
    win_card.add_child(lbl_win_title)
    lbl_win_details = make_lbl(Vector2(75, 130), 28, Color.WHITE)
cd ~/gilli_danda
rm -f gen_real2.py
python -c '
p="scripts/game_main.gd"
t=open(p).read()
if "func build_luxury_ui():" in t and "over_card.add_child(btn_retry)" not in t:
    t = t[:t.find("func make_lbl(")]
    open(p,"w").write(t)
'
cat << 'EOF' > gen_real2_fix.py
code = """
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
    glass_sb.bg_color = Color(0.05, 0.11, 0.24, 0.90)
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

    map_orbs.clear()
    for lvl in range(1, 101):
        var row = float(lvl - 1)
        var center = Vector2(360.0 + sin(row * 0.92) * 195.0, 10520.0 - row * 105.0)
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
        var num_lbl = make_lbl(Vector2(0, 24), 28, Color.WHITE)
        num_lbl.size = Vector2(96, 50)
        num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        num_lbl.text = str(lvl)
        orb.add_child(num_lbl)
        map_orbs.append(orb)
"""
with open("scripts/game_main.gd", "a") as f:
    f.write(code.replace("    ", "\t"))
print("REAL2A_OK")
