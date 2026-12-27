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
	# 0 = Hindi, 1 = English, 2 = Gujarati
	var data = {
		"title": ["असली गिल्ली-डंडा 3D", "REAL GILLI-DANDA 3D", "અસલી ગિલ્લી-દંડા 3D"],
		"play": ["खेल शुरू करें", "PLAY MATCH", "રમત શરૂ કરો"],
		"map": ["एडवेंचर मैप", "LEVEL MAP", "લેવલ મેપ"],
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
		"map_title": ["गाँव का चैंपियनशिप मैप", "VILLAGE CHAMPIONSHIP MAP", "ગામનો ચેમ્પિયનશિપ મેપ"],
		"coins": ["सिक्के", "Coins", "સિક્કા"],
		"best": ["बेस्ट डंडे", "Best Dandas", "બેસ્ટ દંડા"],
		"level": ["लेवल", "Level", "લેવલ"],
		"target": ["लक्ष्य", "Target", "લક્ષ્ય"],
		"lives": ["लाइफ", "Lives", "લાઇફ"],
		"danda_unit": ["डंडे", "Dandas", "દંડા"],
		"step1_gucchi": ["चरण 1: गुच्ची से गिल्ली उछालें!", "Step 1: Flip Gilli from Pit!", "તબક્કો 1: ખાડામાંથી ગિલ્લી ઉછાળો!"],
		"step2_throw": ["फील्डर डंडे पर थ्रो मार रहा है!", "Fielder Throwing at Danda!", "ફિલ્ડર દંડા પર થ્રો મારે છે!"],
		"throw_missed": ["थ्रो चूक गया! अब धार पर मारो!", "Throw Missed! Strike the Tip!", "થ્રો ચૂકી ગયો! હવે ધાર પર મારો!"],
		"step3_tip": ["चरण 2: गिल्ली की धार पर मारें!", "Step 2: Hit Gilli Sharp Tip!", "તબક્કો 2: ગિલ્લીની ધાર પર મારો!"],
		"step3_hit": ["अब हवा में ज़ोरदार शॉट मारें!", "Now Smash It Far!", "હવે હવામાં જોરદાર શોટ મારો!"],
		"caught_out": ["कैच आउट! विपक्षी टीम ने पकड़ लिया!", "CAUGHT OUT! Fielder Caught It!", "કેચ આઉટ! સામેની ટીમે પકડી લીધી!"],
		"throw_out": ["डंडे पर थ्रो लग गया! आउट!", "HIT THE DANDA! You're Out!", "દંડા પર થ્રો વાગી ગયો! આઉટ!"],
		"bouncing": ["गिल्ली ज़मीन पर टप्पे खा रही है...", "Gilli Bouncing on Ground...", "ગિલ્લી જમીન પર ટપ્પા ખાય છે..."],
		"win_title": ["शाबाश! बाज़ी जीत ली!", "MATCH WON!", "શાબાશ! બાજી જીતી લીધી!"],
		"next_lvl": ["अगला लेवल खेलें", "NEXT LEVEL", "આગળનું લેવલ રમો"],
		"game_over": ["गेम ओवर!", "GAME OVER!", "ગેમ ઓવર!"],
		"retry": ["फिर से खेलें", "PLAY AGAIN", "ફરીથી રમો"],
		"bat0": ["शीशम का क्लासिक डंडा", "Sheesham Classic Bat", "શીશમનો ક્લાસિક દંડો"],
		"bat1": ["चंदन का शाही डंडा (+20%)", "Chandan Royal Bat (+20%)", "ચંદનનો શાહી દંડો (+20%)"],
		"bat2": ["अग्नि-बाण डंडा (+40%)", "Agni-Baan Fire Bat (+40%)", "અગ્નિ-બાણ દંડો (+40%)"]
	}
	if data.has(key):
		return data[key][lang]
	return key

static func make_pill_button(tex_path: String, font: Font, txt: String, pos: Vector2, sz: Vector2, fsize: int = 26) -> Button:
	var btn = Button.new()
	btn.text = txt
	btn.position = pos
	btn.size = sz
	btn.add_theme_font_override("font", font)
	btn.add_theme_font_size_override("font_size", fsize)
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_outline_color", Color(0.04, 0.06, 0.12, 0.90))
	btn.add_theme_constant_override("outline_size", 4)

	var sb = StyleBoxTexture.new()
	sb.texture = load(tex_path)
	sb.texture_margin_left = 40
	sb.texture_margin_right = 40
	sb.texture_margin_top = 20
	sb.texture_margin_bottom = 20

	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.add_theme_stylebox_override("focus", sb)
	return btn
