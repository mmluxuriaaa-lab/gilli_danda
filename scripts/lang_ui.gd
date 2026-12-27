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
		"title": ["गिल्ली-डंडा 3D रॉयल", "GILLI DANDA 3D ROYAL", "ગિલ્લી-દંડા 3D રોયલ"],
		"play": ["खेल शुरू करें", "PLAY GAME", "રમત શરૂ કરો"],
		"map": ["लेवल मैप", "LEVEL MAP", "લેવલ મેપ"],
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
		"map_title": ["एडवेंचर लेवल मैप", "ADVENTURE LEVEL MAP", "એડવેન્ચર લેવલ મેપ"],
		"coins": ["सिक्के", "Coins", "સિક્કા"],
		"best": ["बेस्ट", "Best", "બેસ્ટ"],
		"level": ["लेवल", "Level", "લેવલ"],
		"target": ["लक्ष्य", "Target", "લક્ષ્ય"],
		"lives": ["लाइफ", "Lives", "લાઇફ"],
		"dist": ["दूरी", "Dist", "અંતર"],
		"tap_tip": ["टैप करें: गिल्ली उछालें!", "Tap: Flip the Gilli!", "ટેપ કરો: ગિલ્લી ઉછાળો!"],
		"tap_hit": ["अब ज़ोर से डंडा मारें!", "Now Strike Hard!", "હવે જોરથી દંડો મારો!"],
		"great_shot": ["शानदार शॉट!", "Super Shot!", "શાનદાર શોટ!"],
		"ring_bonus": ["सोने की रिंग! +50 सिक्के!", "Golden Ring! +50 Coins!", "સોનાની રિંગ! +50 સિક્કા!"],
		"short_shot": ["थोड़ा छोटा रह गया! टैप करें", "Too Short! Tap Again", "થોડું ટૂંકું રહ્યું! ટેપ કરો"],
		"missed": ["गिल्ली छूट गई! टैप करें", "Missed! Tap Again", "ગિલ્લી ચૂકી ગયા! ટેપ કરો"],
		"win_title": ["शाबाश! लेवल जीत लिया!", "LEVEL COMPLETE!", "શાબાશ! લેવલ જીતી લીધું!"],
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

static func make_pill_button(tex_path: String, font: Font, txt: String, pos: Vector2, sz: Vector2, fsize: int = 28) -> Button:
	var btn = Button.new()
	btn.text = txt
	btn.position = pos
	btn.size = sz
	btn.add_theme_font_override("font", font)
	btn.add_theme_font_size_override("font_size", fsize)
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_outline_color", Color(0.05, 0.08, 0.15, 0.85))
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
