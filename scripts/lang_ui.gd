extends Node
class_name LangUI

static func build_multilang_font() -> FontVariation:
	var f_hi = FontFile.new()
	f_hi.load_dynamic_font("res://assets/ui/hindi.ttf")
	var f_gu = FontFile.new()
	f_gu.load_dynamic_font("res://assets/ui/gujarati.ttf")
	f_hi.fallbacks = [f_gu]
	var fv = FontVariation.new()
	fv.base_font = f_hi
	return fv

static func tr_txt(lang: int, key: String) -> String:
	var data = {
		"title": ["गिल्ली-डंडा प्रीमियर लीग", "GILLI DANDA PREMIER LEAGUE", "ગિલ્લી-દંડા પ્રીમિયર લીગ"],
		"play": ["खेल शुरू करें", "PLAY MATCH", "રમત શરૂ કરો"],
		"map": ["चैंपियनशिप मैप", "CHAMPIONSHIP MAP", "ચેમ્પિયનશિપ મેપ"],
		"shop": ["शाही डंडा दुकान", "ROYAL BAT SHOP", "શાહી દંડા દુકાન"],
		"reset": ["फिर से शुरू करें", "START OVER", "ફરીથી શરૂ કરો"],
		"exit": ["बाहर निकलें", "EXIT GAME", "બહાર નીકળો"],
		"setting": ["Setting", "Setting", "Setting"],
		"music_on": ["संगीत: चालू", "Music: ON", "સંગીત: ચાલુ"],
		"music_off": ["संगीत: बंद", "Music: OFF", "સંગીત: બંધ"],
		"sfx_on": ["आवाज़: चालू", "Sound: ON", "અવાજ: ચાલુ"],
		"sfx_off": ["आवाज़: बंद", "Sound: OFF", "અવાજ: બંધ"],
		"home": ["होम पर जाएं", "Go Home", "હોમ પર જાઓ"],
		"resume": ["जारी रखें", "Resume", "ચાલુ રાખો"],
		"back": ["वापस जाएं", "Back", "પાછા જાઓ"],
		"map_title": ["चैंपियनशिप मैप", "CHAMPIONSHIP MAP", "ચેમ્પિયનશિપ મેપ"],
		"coins": ["सिक्के", "Coins", "સિક્કા"],
		"best": ["बेस्ट", "Best", "બેસ્ટ"],
		"level": ["लेवल", "Level", "લેવલ"],
		"danda_unit": ["डंडे", "Dandas", "દંડા"],
		"step1_tip": ["चरण 1: गुच्ची से गिल्ली उछालें (Tap)", "Step 1: Tap to Tip Gilli!", "તબક્કો 1: ગિલ્લી ઉછાળો (Tap)"],
		"step2_swipe": ["चरण 2: ग्रीन ज़ोन में उंगली स्वाइप (Swipe) करें!", "Step 2: Swipe in Green Zone!", "તબક્કો 2: ગ્રીન ઝોનમાં સ્વાઇપ કરો!"],
		"caught_out": ["कैच आउट! फील्डर ने पकड़ लिया", "CAUGHT OUT!", "કેચ આઉટ!"],
		"throw_out": ["डंडे पर थ्रो लग गया! आउट", "HIT DANDA! Out!", "દંડા પર થ્રો વાગ્યો! આઉટ"],
		"bouncing": ["ज़मीन पर टप्पे खा रही है...", "Bouncing on Ground...", "જમીન પર ટપ્પા ખાય છે..."],
		"win_title": ["शाबाश! मैच जीत लिया!", "MATCH WON!", "શાબાશ! મેચ જીતી લીધી!"],
		"next_lvl": ["अगला लेवल खेलें", "NEXT LEVEL", "આગળનું લેવલ રમો"],
		"game_over": ["मैच हार गए!", "MATCH LOST!", "મેચ હારી ગયા!"],
		"retry": ["फिर से खेलें", "PLAY AGAIN", "ફરીથી રમો"],
		"bat0": ["शीशम क्लासिक डंडा", "Sheesham Classic Bat", "શીશમ ક્લાસિક દંડો"],
		"bat1": ["चंदन शाही डंडा (+20%)", "Chandan Royal Bat (+20%)", "ચંદન શાહી દંડો (+20%)"],
		"bat2": ["अग्नि-बाण डंडा (+40%)", "Agni-Baan Fire Bat (+40%)", "અગ્નિ-બાણ દંડો (+40%)"]
	}
	if data.has(key):
		return data[key][lang]
	return key

static func make_pill_button(tex_path: String, font: Font, txt: String, pos: Vector2, sz: Vector2, fsize: int = 23) -> Button:
	var btn = Button.new()
	btn.text = txt
	btn.position = pos
	btn.size = sz
	btn.clip_text = true
	btn.add_theme_font_override("font", font)
	btn.add_theme_font_size_override("font_size", fsize)
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_outline_color", Color(0.04, 0.06, 0.12, 0.90))
	btn.add_theme_constant_override("outline_size", 3)

	var sb = StyleBoxTexture.new()
	sb.texture = load(tex_path)
	sb.texture_margin_left = 42
	sb.texture_margin_right = 42
	sb.texture_margin_top = 22
	sb.texture_margin_bottom = 22
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 10
	sb.content_margin_bottom = 12

	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.add_theme_stylebox_override("focus", sb)
	return btn
