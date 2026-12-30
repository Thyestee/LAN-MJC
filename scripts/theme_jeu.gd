## L'apparence de chaque jeu. Warcraft III garde sa pierre sombre et ses cadres dorés, dessinés pixel par pixel ;
## les autres ont un habillage original (couleurs, formes, fond animé), sans logo ni image repris du jeu.
## Les couleurs sont des variables : choisir() les change, puis construire() refait le thème.
extends RefCounted

const APPARENCES = {
	"wc3": {
		"style": "pierre", "fond": "nuit",
		"or": Color("fcd20d"), "clair": Color("fff1a6"), "sombre": Color("a8801c"),
		"texte": Color("ece5d2"), "doux": Color("b9b09a"),
		"metal": [Color("f3dc8f"), Color("c7a04a"), Color("7a5517"), Color("3d2908")],
		"cadre": Color("0d1526"), "carte": Color("1c160e"), "contour": Color("1e1202"),
		"bouton": Color("1d2638"), "principal": Color("4f3810"), "nuit": Color("16224a"),
		"titres": ["Felix Titling", "Trajan Pro", "Palatino Linotype", "Book Antiqua", "Georgia"],
		"polices": ["Palatino Linotype", "Book Antiqua", "Georgia"],
	},
	"rocket": { # arène de nuit : bleu électrique contre orange
		"style": "neon", "fond": "arene",
		"or": Color("ff9a3c"), "clair": Color("ffd9b0"), "sombre": Color("4f9fe8"),
		"texte": Color("eaf3ff"), "doux": Color("a9bfdc"),
		"metal": [Color("8fd0ff"), Color("2f8fe8"), Color("17508f"), Color("0a2547")],
		"cadre": Color("081226"), "carte": Color("0d1d3a"), "contour": Color("061022"),
		"bouton": Color("14335f"), "principal": Color("b9540c"), "nuit": Color("1d5fb8"),
		"titres": ["Bahnschrift", "Segoe UI Black", "Arial Black"], "polices": ["Bahnschrift", "Segoe UI", "Arial"],
	},
	"speed": { # toits au couchant : encre épaisse, jaune taxi et corail
		"style": "bande", "fond": "toits",
		"or": Color("ffd23a"), "clair": Color("fff2b8"), "sombre": Color("ff8a5c"),
		"texte": Color("fff4e8"), "doux": Color("d9bfc8"),
		"metal": [Color("ffd23a"), Color("f2764a"), Color("8a3350"), Color("2a1030")],
		"cadre": Color("24102f"), "carte": Color("351a40"), "contour": Color("1a0a22"),
		"bouton": Color("5a2a5c"), "principal": Color("c2432f"), "nuit": Color("8a3350"),
		"titres": ["Impact", "Arial Black"], "polices": ["Trebuchet MS", "Verdana"],
	},
	"strikers": { # soir de match : pelouse, craie et maillot jaune citron
		"style": "terrain", "fond": "pelouse",
		"or": Color("d8f04a"), "clair": Color("f6ffc4"), "sombre": Color("8fd6a4"),
		"texte": Color("f2fbf3"), "doux": Color("b3d1bb"),
		"metal": [Color("ffffff"), Color("cfe8d6"), Color("5f9a72"), Color("17422a")],
		"cadre": Color("06251a"), "carte": Color("0b3524"), "contour": Color("04170f"),
		"bouton": Color("14533a"), "principal": Color("5d7a10"), "nuit": Color("14533a"),
		"titres": ["Franklin Gothic Demi Cond", "Bahnschrift", "Arial Narrow"], "polices": ["Franklin Gothic Medium", "Segoe UI", "Arial"],
	},
	"bapbap": { # affiche de rue : violet, rose vif et vert acide, contours d'autocollant
		"style": "autocollant", "fond": "rue",
		"or": Color("b9f23c"), "clair": Color("ecffb8"), "sombre": Color("ff8ac6"),
		"texte": Color("fff6ff"), "doux": Color("d9c2ec"),
		"metal": [Color("ff8ac6"), Color("e0439a"), Color("7a2472"), Color("2a0d38")],
		"cadre": Color("2c1048"), "carte": Color("3f1a63"), "contour": Color("16061f"),
		"bouton": Color("6a2f9e"), "principal": Color("cf2f86"), "nuit": Color("cf2f86"),
		"titres": ["Cooper Black", "Segoe UI Black", "Arial Black"], "polices": ["Segoe UI Semibold", "Trebuchet MS", "Verdana"],
	},
	"meccha": { # atelier de peintre : sarcelle, brique, ocre et papier
		"style": "peinture", "fond": "atelier",
		"or": Color("f2b84b"), "clair": Color("ffe9bf"), "sombre": Color("6fd0bf"),
		"texte": Color("fbf5e6"), "doux": Color("bcd0c6"),
		"metal": [Color("f2b84b"), Color("d9644a"), Color("2f8f83"), Color("123f3d")],
		"cadre": Color("0d2f30"), "carte": Color("134344"), "contour": Color("071c1d"),
		"bouton": Color("1f6a66"), "principal": Color("b4452f"), "nuit": Color("2f8f83"),
		"titres": ["Segoe Print", "Ink Free", "Comic Sans MS"], "polices": ["Candara", "Segoe UI", "Verdana"],
	},
}

static var actuel := "wc3"
static var STYLE := "pierre"
static var OR := Color("fcd20d")
static var OR_CLAIR := Color("fff1a6")
static var OR_SOMBRE := Color("a8801c")
static var TEXTE := Color("ece5d2")
static var TEXTE_DOUX := Color("b9b09a")
static var CONTOUR := Color("1e1202")
static var NUIT := Color("16224a")
static var METAL: Array = APPARENCES.wc3.metal
const ROUGE := Color("e0453a")
const VERT := Color("6fd65a")

static var police_titre: SystemFont
static var police: SystemFont
static var police_grasse: SystemFont
static var police_italique: SystemFont


static func choisir(jeu: String) -> void:
	actuel = jeu
	var a: Dictionary = APPARENCES[jeu]
	STYLE = a.style
	OR = a["or"]
	OR_CLAIR = a.clair
	OR_SOMBRE = a.sombre
	TEXTE = a.texte
	TEXTE_DOUX = a.doux
	CONTOUR = a.contour
	NUIT = a.nuit
	METAL = a.metal


static func police_du_jeu(jeu: String) -> SystemFont:
	return _police(APPARENCES[jeu].titres, 700)


## Un panneau dans le style des jeux récents (tout sauf la pierre de Warcraft III).
static func plaque(jeu: String, couleur: Color, marge: int, role := "cadre") -> StyleBoxFlat:
	var a: Dictionary = APPARENCES[jeu]
	var s := StyleBoxFlat.new()
	s.bg_color = couleur
	s.set_content_margin_all(marge)
	s.anti_aliasing = true
	var bouton := role == "bouton"
	match a.style:
		"neon":
			s.set_corner_radius_all(3)
			s.corner_radius_top_left = 8 if bouton else 16
			s.corner_radius_bottom_right = 8 if bouton else 16
			s.border_color = a.metal[1]
			s.set_border_width_all(1 if role == "carte" else 2)
			s.shadow_color = Color(a.metal[1], 0.28)
			s.shadow_size = 3 if bouton else 9
			if bouton:
				s.skew = Vector2(0.14, 0)
		"bande":
			s.set_corner_radius_all(2)
			s.border_color = a.contour
			s.set_border_width_all(3)
			s.shadow_color = a["or"] if role == "cadre" else Color(a.contour, 0.9)
			s.shadow_size = 1
			s.shadow_offset = Vector2(5, 5) if role == "cadre" else Vector2(3, 3)
			if bouton:
				s.skew = Vector2(0.22, 0)
		"terrain":
			s.set_corner_radius_all(18 if bouton else 5)
			s.border_color = Color(a.metal[0], 0.55 if role == "carte" else 0.85)
			s.set_border_width_all(1 if role == "carte" else 2)
			s.shadow_color = Color(0, 0, 0, 0.4)
			s.shadow_size = 2 if bouton else 8
		"autocollant":
			s.set_corner_radius_all(14 if bouton else 20)
			s.border_color = a.contour
			s.set_border_width_all(3 if bouton else 4)
			s.shadow_color = Color(a.contour, 0.85) if bouton or role == "carte" else a.metal[1]
			s.shadow_size = 1
			s.shadow_offset = Vector2(0, 4) if bouton else Vector2(5, 6)
		_: # peinture : des bords irréguliers, sans contour
			var k := 0.5 if bouton else 1.0
			s.corner_radius_top_left = int(30 * k)
			s.corner_radius_top_right = int(12 * k)
			s.corner_radius_bottom_right = int(34 * k)
			s.corner_radius_bottom_left = int(16 * k)
			s.border_color = a.metal[1] if role == "cadre" else a.metal[2]
			s.border_width_bottom = 3 if bouton else 6
			s.border_width_left = 0 if bouton else 3
			s.shadow_color = Color(0, 0, 0, 0.35)
			s.shadow_size = 2 if bouton else 7
	return s


static func construire() -> Theme:
	var a: Dictionary = APPARENCES[actuel]
	var pierre := STYLE == "pierre"
	police_titre = _police(a.titres, 700)
	police = _police(a.polices, 400)
	police_grasse = _police(a.polices, 700)
	police_italique = _police(a.polices, 400, true)

	var t := Theme.new()
	t.default_font = police
	t.default_font_size = 17

	t.set_color("font_color", "Label", TEXTE)
	t.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0.8))
	t.set_constant("shadow_offset_x", "Label", 1)
	t.set_constant("shadow_offset_y", "Label", 1)

	t.set_color("default_color", "RichTextLabel", TEXTE)
	t.set_font("normal_font", "RichTextLabel", police)
	t.set_font("bold_font", "RichTextLabel", police_grasse)
	t.set_font("italics_font", "RichTextLabel", police_italique)
	t.set_font_size("normal_font_size", "RichTextLabel", 17)
	t.set_font_size("bold_font_size", "RichTextLabel", 17)
	t.set_font_size("italics_font_size", "RichTextLabel", 17)
	t.set_color("font_shadow_color", "RichTextLabel", Color(0, 0, 0, 0.7))
	t.set_constant("shadow_offset_x", "RichTextLabel", 1)
	t.set_constant("shadow_offset_y", "RichTextLabel", 1)

	# Titres
	t.add_type("Titre")
	t.set_type_variation("Titre", "Label")
	t.set_font("font", "Titre", police_titre)
	t.set_font_size("font_size", "Titre", 24)
	t.set_color("font_color", "Titre", OR)
	t.set_color("font_outline_color", "Titre", CONTOUR.darkened(0.3))
	t.set_constant("outline_size", "Titre", 5)
	t.set_type_variation("Doux", "Label")
	t.set_color("font_color", "Doux", TEXTE_DOUX)
	t.set_font("font", "Doux", police_italique)

	# Cadres
	var cadre: StyleBox = _style_texture(_image_cadre(Color("0d1526"), Color("060a12"), 0.95), 9, 20) if pierre else plaque(actuel, Color(a.cadre, 0.95), 20)
	t.set_stylebox("panel", "PanelContainer", cadre)
	t.set_stylebox("panel", "Panel", cadre)
	t.set_type_variation("Carte", "PanelContainer")
	t.set_stylebox("panel", "Carte", _style_texture(_image_carte(), 6, 16) if pierre else plaque(actuel, Color(a.carte, 0.97), 16, "carte"))
	var vide := StyleBoxEmpty.new()
	t.set_type_variation("Nu", "PanelContainer")
	t.set_stylebox("panel", "Nu", vide)

	# Boutons
	_boutons(t, "Button", [Color("3b4a63"), Color("1d2638"), Color("0e1420")] if pierre else [a.bouton])
	t.set_type_variation("BoutonPrincipal", "Button")
	_boutons(t, "BoutonPrincipal", [Color("8a6a24"), Color("4f3810"), Color("2c1e08")] if pierre else [a.principal])
	t.set_type_variation("BoutonDanger", "Button")
	_boutons(t, "BoutonDanger", [Color("7a2420"), Color("4a1210"), Color("2a0808")] if pierre else [Color("8a1f24")])
	t.set_type_variation("BoutonChoisi", "Button")
	_boutons(t, "BoutonChoisi", [Color("2f6a2a"), Color("1b4218"), Color("0c240b")] if pierre else [Color("2b7a35")])
	for type in ["Button", "BoutonPrincipal", "BoutonDanger", "BoutonChoisi"]:
		t.set_font("font", type, police_titre)
		t.set_font_size("font_size", type, 16)
		t.set_color("font_color", type, OR if pierre else Color.WHITE)
		t.set_color("font_hover_color", type, OR_CLAIR)
		t.set_color("font_pressed_color", type, OR_CLAIR)
		t.set_color("font_focus_color", type, OR if pierre else Color.WHITE)
		t.set_color("font_hover_pressed_color", type, OR_CLAIR)
		t.set_color("font_disabled_color", type, Color("7a7364"))
		t.set_color("font_outline_color", type, Color(0, 0, 0, 1) if pierre else CONTOUR)
		t.set_constant("outline_size", type, 4)
		t.set_constant("h_separation", type, 8)

	# Champs de saisie
	var champ := StyleBoxFlat.new()
	champ.bg_color = Color(0, 0, 0, 0.6)
	champ.border_color = OR_SOMBRE.darkened(0.3)
	champ.set_border_width_all(1)
	champ.set_content_margin_all(8)
	champ.shadow_color = Color(0, 0, 0, 0.5)
	champ.shadow_size = 2
	var champ_focus := champ.duplicate()
	champ_focus.border_color = OR
	t.set_stylebox("normal", "LineEdit", champ)
	t.set_stylebox("focus", "LineEdit", champ_focus)
	t.set_stylebox("read_only", "LineEdit", champ)
	t.set_color("font_color", "LineEdit", TEXTE)
	t.set_color("font_placeholder_color", "LineEdit", Color(TEXTE_DOUX, 0.6))
	t.set_color("caret_color", "LineEdit", OR)
	t.set_color("selection_color", "LineEdit", Color(OR_SOMBRE, 0.5))
	t.set_font_size("font_size", "LineEdit", 18)

	# Cases à cocher
	t.set_icon("checked", "CheckBox", _image_case(true))
	t.set_icon("unchecked", "CheckBox", _image_case(false))
	t.set_icon("checked_disabled", "CheckBox", _image_case(true))
	t.set_icon("unchecked_disabled", "CheckBox", _image_case(false))
	for e in ["normal", "pressed", "hover", "hover_pressed", "focus", "disabled"]:
		t.set_stylebox(e, "CheckBox", vide)
	t.set_color("font_color", "CheckBox", TEXTE)
	t.set_color("font_hover_color", "CheckBox", OR_CLAIR)
	t.set_color("font_pressed_color", "CheckBox", TEXTE)
	t.set_color("font_hover_pressed_color", "CheckBox", OR_CLAIR)
	t.set_color("font_disabled_color", "CheckBox", TEXTE_DOUX)
	t.set_constant("h_separation", "CheckBox", 10)

	# Barres de défilement, séparateurs, bulles d'aide
	var piste := StyleBoxFlat.new()
	piste.bg_color = Color(0, 0, 0, 0.45)
	piste.set_content_margin_all(4)
	var poignee := StyleBoxFlat.new()
	poignee.bg_color = OR_SOMBRE.darkened(0.2)
	poignee.border_color = METAL[0].darkened(0.2)
	poignee.set_border_width_all(1)
	poignee.set_corner_radius_all(2)
	var poignee_survol := poignee.duplicate()
	poignee_survol.bg_color = OR_SOMBRE
	for barre in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", barre, piste)
		t.set_stylebox("grabber", barre, poignee)
		t.set_stylebox("grabber_highlight", barre, poignee_survol)
		t.set_stylebox("grabber_pressed", barre, poignee_survol)
	var filet := StyleBoxLine.new()
	filet.color = OR_SOMBRE
	filet.thickness = 2
	t.set_stylebox("separator", "HSeparator", filet)
	t.set_constant("separation", "HSeparator", 14)
	var bulle := StyleBoxFlat.new()
	bulle.bg_color = Color(0, 0, 0, 0.92)
	bulle.border_color = OR_SOMBRE
	bulle.set_border_width_all(1)
	bulle.set_content_margin_all(8)
	t.set_stylebox("panel", "TooltipPanel", bulle)
	t.set_color("font_color", "TooltipLabel", TEXTE)
	return t


static func _police(noms: Array, poids: int, italique := false) -> SystemFont:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(noms)
	f.font_weight = poids
	f.font_italic = italique
	f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	return f


static func _style_texture(img: Image, marge: int, contenu: int) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = ImageTexture.create_from_image(img)
	s.set_texture_margin_all(marge)
	s.set_content_margin_all(contenu)
	return s


static func _boutons(t: Theme, type: String, pierre: Array) -> void:
	var etats := {
		"normal": [pierre, false, 1.0],
		"hover": [pierre, false, 1.25],
		"pressed": [pierre, true, 0.85],
		"hover_pressed": [pierre, true, 1.1],
		"disabled": [[Color("2a2a2e"), Color("1a1a1d"), Color("101012")], false, 0.8],
		"focus": null,
	}
	for e in etats:
		if etats[e] == null:
			t.set_stylebox(e, type, StyleBoxEmpty.new())
			continue
		var s: StyleBox
		if STYLE == "pierre":
			s = _style_texture(_image_bouton(etats[e][0], etats[e][1], etats[e][2]), 6, 0)
		else:
			var c: Color = Color("3a3d44") if e == "disabled" else pierre[0]
			c = c.lightened(0.16) if e.begins_with("hover") else (c.darkened(0.2) if e == "pressed" else c)
			s = plaque(actuel, Color(c, 0.6) if e == "disabled" else c, 0, "bouton")
			if etats[e][1] and s.shadow_offset != Vector2.ZERO:
				s.shadow_offset = Vector2(1, 1)
		s.content_margin_left = 18
		s.content_margin_right = 18
		s.content_margin_top = 8
		s.content_margin_bottom = 8
		t.set_stylebox(e, type, s)


# Dégradé du métal doré : clair en haut à gauche, sombre en bas à droite.
static func _metal(i: int, n: int, clair: bool) -> Color:
	var k := float(i) / maxf(n - 1, 1)
	return METAL[0].lerp(METAL[1], k) if clair else METAL[2].lerp(METAL[3], k)


static func _image_cadre(haut: Color, bas: Color, opacite: float) -> Image:
	var w := 48
	var img := Image.create(w, w, false, Image.FORMAT_RGBA8)
	for y in w:
		for x in w:
			var d := mini(mini(x, y), mini(w - 1 - x, w - 1 - y))
			var c: Color
			if d == 0 or d == 5:
				c = Color(0, 0, 0, 1)
			elif d <= 4:
				c = _metal(d - 1, 4, x + y < w)
			else:
				c = haut.lerp(bas, float(y) / w)
				c.a = opacite
				if d == 6:
					c = c.lerp(METAL[1], 0.18)
			img.set_pixel(x, y, c)
	# Rivets dans les coins
	for coin in [Vector2(4, 4), Vector2(w - 5, 4), Vector2(4, w - 5), Vector2(w - 5, w - 5)]:
		for y in range(int(coin.y) - 4, int(coin.y) + 5):
			for x in range(int(coin.x) - 4, int(coin.x) + 5):
				var r := Vector2(x, y).distance_to(coin)
				if r <= 3.6:
					var lum := clampf(1.0 - Vector2(x - coin.x + 1.2, y - coin.y + 1.2).length() / 4.0, 0.0, 1.0)
					img.set_pixel(x, y, METAL[3].lerp(OR_CLAIR, lum))
				elif r <= 4.4:
					img.set_pixel(x, y, Color(0, 0, 0, 1))
	return img


static func _image_carte() -> Image:
	var w := 24
	var img := Image.create(w, w, false, Image.FORMAT_RGBA8)
	for y in w:
		for x in w:
			var d := mini(mini(x, y), mini(w - 1 - x, w - 1 - y))
			var c: Color
			if d == 0:
				c = Color(0, 0, 0, 1)
			elif d <= 2:
				c = _metal(d + 1, 4, x + y < w).darkened(0.15)
			elif d == 3:
				c = Color(0, 0, 0, 1)
			else:
				c = Color("1c160e").lerp(Color("0a0705"), float(y) / w)
				c.a = 0.97
			img.set_pixel(x, y, c)
	return img


static func _image_bouton(pierre: Array, enfonce: bool, lumiere: float) -> Image:
	var w := 32
	var img := Image.create(w, w, false, Image.FORMAT_RGBA8)
	for y in w:
		for x in w:
			var d := mini(mini(x, y), mini(w - 1 - x, w - 1 - y))
			var c: Color
			if d == 0:
				c = Color(0, 0, 0, 1)
			elif d <= 2:
				var clair := (x + y < w) != enfonce
				c = _metal(d - 1, 2, clair) if clair else _metal(d, 3, false)
			else:
				var k := float(y) / w
				c = pierre[0].lerp(pierre[1], k / 0.5) if k < 0.5 else pierre[2].lerp(pierre[1], (k - 0.5) / 0.5)
				if enfonce:
					c = c.darkened(0.25)
				if d == 3:
					c = c.lightened(0.18) if (y < w / 2) != enfonce else c.darkened(0.3)
			c = Color(c.r * lumiere, c.g * lumiere, c.b * lumiere, c.a) if d > 2 else c
			img.set_pixel(x, y, c)
	return img


static func _image_case(cochee: bool) -> ImageTexture:
	var w := 24
	var img := Image.create(w, w, false, Image.FORMAT_RGBA8)
	for y in w:
		for x in w:
			var d := mini(mini(x, y), mini(w - 1 - x, w - 1 - y))
			var c := Color(0, 0, 0, 0)
			if d == 0:
				c = Color(0, 0, 0, 1)
			elif d <= 2:
				c = _metal(d - 1, 3, x + y < w)
			else:
				c = Color(0.02, 0.03, 0.05, 1)
			img.set_pixel(x, y, c)
	if cochee:
		# Coche dorée épaisse
		var points := [Vector2(6, 12), Vector2(10, 16.5), Vector2(18, 7)]
		for y in w:
			for x in w:
				var p := Vector2(x, y)
				var dist := minf(_dist_segment(p, points[0], points[1]), _dist_segment(p, points[1], points[2]))
				if dist < 2.2:
					img.set_pixel(x, y, OR.lerp(OR_CLAIR, clampf(1.0 - y / 24.0, 0.0, 1.0)))
	return ImageTexture.create_from_image(img)


static func _dist_segment(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var k := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	return p.distance_to(a + ab * k)


# ---------------------------------------------------------------- shaders

## Lettres du titre « LAN MJC » hors Warcraft III : deux aplats de la couleur du jeu, avec un reflet qui passe.
const SHADER_LOGO_APLAT := """
shader_type canvas_item;
uniform float debut = 0.0;
uniform float hauteur = 60.0;
uniform vec4 haut : source_color;
uniform vec4 bas : source_color;
varying vec2 pos;
void vertex() { pos = VERTEX; }
void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	if (COLOR.r + COLOR.g + COLOR.b > 2.5) {
		float k = clamp((pos.y - debut) / hauteur, 0.0, 1.0);
		c.rgb = mix(haut.rgb, bas.rgb, smoothstep(0.50, 0.54, k + pos.x * 0.0008));
		c.rgb += 0.35 * smoothstep(14.0, 0.0, abs(pos.x + pos.y * 0.5 - mod(TIME * 90.0, 900.0)));
	}
	COLOR = c;
}
"""


static func logo() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = SHADER_LOGO if STYLE == "pierre" else SHADER_LOGO_APLAT
	if STYLE != "pierre":
		mat.set_shader_parameter("haut", OR_CLAIR)
		mat.set_shader_parameter("bas", OR)
	return mat


## Lettres en or martelé pour le titre « LAN MJC ».
const SHADER_LOGO := """
shader_type canvas_item;
uniform float debut = 0.0;
uniform float hauteur = 60.0;
varying float y;
void vertex() { y = VERTEX.y; }
vec3 or_martele(float k) {
	vec3 c = mix(vec3(1.0, 0.98, 0.88), vec3(1.0, 0.9, 0.54), smoothstep(0.0, 0.22, k));
	c = mix(c, vec3(0.88, 0.65, 0.18), smoothstep(0.22, 0.46, k));
	c = mix(c, vec3(0.49, 0.30, 0.05), smoothstep(0.46, 0.5, k));
	c = mix(c, vec3(0.78, 0.55, 0.13), smoothstep(0.5, 0.56, k));
	c = mix(c, vec3(1.0, 0.83, 0.35), smoothstep(0.56, 0.78, k));
	return mix(c, vec3(1.0, 0.95, 0.72), smoothstep(0.78, 1.0, k));
}
void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	if (COLOR.r + COLOR.g + COLOR.b > 1.2) {
		c.rgb = or_martele(clamp((y - debut) / hauteur, 0.0, 1.0));
	}
	COLOR = c;
}
"""

## Fond : nuit bleutée, brume lente, vignette.
const SHADER_FOND := """
shader_type canvas_item;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float bruit(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}
float fbm(vec2 p) {
	float v = 0.0; float a = 0.5;
	for (int i = 0; i < 5; i++) { v += a * bruit(p); p *= 2.03; a *= 0.5; }
	return v;
}
void fragment() {
	vec2 uv = UV;
	vec3 c = mix(vec3(0.07, 0.10, 0.17), vec3(0.012, 0.016, 0.03), uv.y);
	float brume = fbm(uv * vec2(3.0, 2.0) + vec2(TIME * 0.012, TIME * 0.005));
	c += vec3(0.10, 0.15, 0.27) * brume * 0.45 * (1.0 - uv.y * 0.5);
	c += (hash(floor(FRAGCOORD.xy)) - 0.5) * 0.03;
	float vignette = smoothstep(1.2, 0.3, length((uv - vec2(0.5, 0.42)) * vec2(1.25, 1.0)));
	COLOR = vec4(c * mix(0.3, 1.0, vignette), 1.0);
}
"""

const _BRUIT := """
shader_type canvas_item;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float bruit(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}
"""

## Fond « arène » : une piste quadrillée en perspective, éclairée en bleu d'un côté et en orange de l'autre.
const SHADER_ARENE := _BRUIT + """
void fragment() {
	vec2 uv = UV;
	vec3 lueur = mix(vec3(0.05, 0.32, 0.85), vec3(0.95, 0.42, 0.06), smoothstep(0.25, 0.75, uv.x));
	float horizon = 0.46;
	vec3 c = vec3(0.012, 0.02, 0.05) + lueur * 0.30 * exp(-abs(uv.y - horizon) * 7.0);
	if (uv.y > horizon) {
		float p = 0.35 / (uv.y - horizon + 0.02);
		vec2 sol = vec2((uv.x - 0.5) * p * 2.2, p + TIME * 0.12);
		vec2 g = abs(fract(sol * 2.0) - 0.5);
		float ligne = smoothstep(0.44, 0.5, max(g.x, g.y));
		c += lueur * ligne * 0.35 * smoothstep(horizon, 1.0, uv.y);
	} else {
		float faisceau = pow(max(0.0, sin(uv.x * 22.0 + sin(TIME * 0.15) * 2.0)), 18.0);
		c += lueur * faisceau * 0.10 * (1.0 - uv.y / horizon);
	}
	COLOR = vec4(c, 1.0);
}
"""

## Fond « toits » : une ville au couchant qui défile, avec des traits de vitesse.
const SHADER_TOITS := _BRUIT + """
float immeubles(float x, float echelle, float base, float haut) {
	return base - haut * hash(vec2(floor(x * echelle), echelle));
}
void fragment() {
	vec2 uv = UV;
	vec3 c = mix(vec3(0.10, 0.05, 0.22), vec3(0.62, 0.20, 0.22), smoothstep(0.0, 0.75, uv.y));
	c = mix(c, vec3(0.80, 0.42, 0.16), smoothstep(0.55, 0.85, uv.y) * 0.6);
	if (uv.y > immeubles(uv.x + TIME * 0.006, 14.0, 0.72, 0.26)) { c = vec3(0.17, 0.07, 0.22); }
	float x2 = uv.x + TIME * 0.016 + 3.0;
	if (uv.y > immeubles(x2, 8.0, 0.92, 0.28)) {
		c = vec3(0.07, 0.035, 0.12);
		vec2 f = vec2(x2 * 64.0, uv.y * 42.0);
		if (hash(floor(f)) > 0.86 && fract(f.x) > 0.3 && fract(f.y) > 0.4) { c = vec3(0.75, 0.55, 0.18); }
	}
	float bande = floor(uv.y * 70.0);
	float trait = smoothstep(0.985, 1.0, fract(uv.x * 0.4 + TIME * (0.25 + hash(vec2(bande, 2.0)) * 0.3) + hash(vec2(bande, 9.0))));
	c += vec3(1.0, 0.85, 0.4) * trait * step(0.8, hash(vec2(bande, 5.0))) * 0.35;
	COLOR = vec4(c * 0.62, 1.0);
}
"""

## Fond « pelouse » : bandes tondues, lignes blanches et projecteurs.
const SHADER_PELOUSE := _BRUIT + """
void fragment() {
	vec2 uv = UV;
	vec2 p = (uv - 0.5) * vec2(1.6, 1.0);
	float tonte = step(0.5, fract(uv.x * 7.0));
	vec3 c = mix(vec3(0.035, 0.20, 0.09), vec3(0.05, 0.26, 0.115), tonte);
	c *= 0.86 + 0.28 * bruit(uv * vec2(420.0, 260.0));
	float l = smoothstep(0.004, 0.002, abs(length(p) - 0.27));
	l = max(l, smoothstep(0.003, 0.0015, abs(p.x)));
	l = max(l, smoothstep(0.009, 0.007, length(p)));
	c = mix(c, vec3(0.85, 0.95, 0.88), l * 0.35);
	float proj = exp(-length((uv - vec2(0.08, -0.05)) * vec2(1.6, 1.0)) * 2.2) + exp(-length((uv - vec2(0.92, -0.05)) * vec2(1.6, 1.0)) * 2.2);
	c = c * (0.45 + proj * 0.9) + vec3(0.9, 1.0, 0.85) * proj * 0.10;
	COLOR = vec4(c, 1.0);
}
"""

## Fond « rue » : rayons qui tournent et trame de points, façon affiche collée au mur.
const SHADER_RUE := _BRUIT + """
void fragment() {
	vec2 p = (UV - vec2(0.5, 0.42)) * vec2(1.6, 1.0);
	float a = atan(p.y, p.x) + TIME * 0.025;
	float rayon = step(0.5, fract(a * 14.0 / 6.28318));
	vec3 c = mix(vec3(0.20, 0.07, 0.36), vec3(0.26, 0.09, 0.44), rayon);
	vec2 g = mat2(vec2(0.707, 0.707), vec2(-0.707, 0.707)) * p * 46.0;
	float rayon_point = 0.48 * smoothstep(0.15, 1.0, length(p));
	float point = smoothstep(rayon_point + 0.06, rayon_point - 0.02, length(fract(g) - 0.5));
	c = mix(c, vec3(0.62, 0.12, 0.42), point * 0.55);
	COLOR = vec4(c * mix(1.0, 0.55, smoothstep(0.4, 1.1, length(p))), 1.0);
}
"""

## Fond « atelier » : de grandes taches de peinture qui changent lentement de forme.
const SHADER_ATELIER := _BRUIT + """
void fragment() {
	vec2 p = UV * vec2(1.6, 1.0) * 3.2;
	vec2 d = vec2(bruit(p + TIME * 0.05), bruit(p + 7.3 - TIME * 0.04));
	float v = bruit(p * 0.9 + d * 1.6 + TIME * 0.02) * 0.65 + bruit(p * 2.1 + d) * 0.35;
	vec3 c = vec3(0.05, 0.20, 0.21);
	c = mix(c, vec3(0.09, 0.33, 0.30), smoothstep(0.36, 0.37, v));
	c = mix(c, vec3(0.52, 0.30, 0.13), smoothstep(0.50, 0.51, v));
	c = mix(c, vec3(0.50, 0.14, 0.20), smoothstep(0.60, 0.61, v));
	c = mix(c, vec3(0.60, 0.50, 0.18), smoothstep(0.70, 0.71, v));
	c *= 0.9 + 0.2 * bruit(UV * vec2(500.0, 90.0));
	COLOR = vec4(c * 0.62, 1.0);
}
"""

const _FONDS = {
	"nuit": SHADER_FOND, "arene": SHADER_ARENE, "toits": SHADER_TOITS, "pelouse": SHADER_PELOUSE,
	"rue": SHADER_RUE, "atelier": SHADER_ATELIER,
}


static func fond(jeu: String) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = _FONDS[APPARENCES[jeu].fond]
	return mat
