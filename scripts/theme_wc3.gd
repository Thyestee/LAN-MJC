## Thème inspiré de l'interface de Warcraft III : pierre sombre, cadres dorés à rivets, textes or.
## Toutes les textures sont dessinées au démarrage, pixel par pixel.
extends RefCounted

const OR := Color("fcd20d")
const OR_CLAIR := Color("fff1a6")
const OR_SOMBRE := Color("a8801c")
const TEXTE := Color("ece5d2")
const TEXTE_DOUX := Color("b9b09a")
const ROUGE := Color("e0453a")
const VERT := Color("6fd65a")

const METAL := [Color("f3dc8f"), Color("c7a04a"), Color("7a5517"), Color("3d2908")]

static var police_titre: SystemFont
static var police: SystemFont
static var police_grasse: SystemFont
static var police_italique: SystemFont


static func construire() -> Theme:
	police_titre = _police(["Felix Titling", "Trajan Pro", "Palatino Linotype", "Book Antiqua", "Georgia"], 700)
	police = _police(["Palatino Linotype", "Book Antiqua", "Georgia"], 400)
	police_grasse = _police(["Palatino Linotype", "Book Antiqua", "Georgia"], 700)
	police_italique = _police(["Palatino Linotype", "Book Antiqua", "Georgia"], 400, true)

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
	t.set_color("font_outline_color", "Titre", Color(0.05, 0.03, 0, 1))
	t.set_constant("outline_size", "Titre", 5)
	t.set_type_variation("Doux", "Label")
	t.set_color("font_color", "Doux", TEXTE_DOUX)
	t.set_font("font", "Doux", police_italique)

	# Cadres
	var cadre := _style_texture(_image_cadre(Color("0d1526"), Color("060a12"), 0.95), 9, 20)
	t.set_stylebox("panel", "PanelContainer", cadre)
	t.set_stylebox("panel", "Panel", cadre)
	t.set_type_variation("Carte", "PanelContainer")
	t.set_stylebox("panel", "Carte", _style_texture(_image_carte(), 6, 16))
	var vide := StyleBoxEmpty.new()
	t.set_type_variation("Nu", "PanelContainer")
	t.set_stylebox("panel", "Nu", vide)

	# Boutons
	_boutons(t, "Button", [Color("3b4a63"), Color("1d2638"), Color("0e1420")])
	t.set_type_variation("BoutonPrincipal", "Button")
	_boutons(t, "BoutonPrincipal", [Color("8a6a24"), Color("4f3810"), Color("2c1e08")])
	t.set_type_variation("BoutonDanger", "Button")
	_boutons(t, "BoutonDanger", [Color("7a2420"), Color("4a1210"), Color("2a0808")])
	t.set_type_variation("BoutonChoisi", "Button")
	_boutons(t, "BoutonChoisi", [Color("2f6a2a"), Color("1b4218"), Color("0c240b")])
	for type in ["Button", "BoutonPrincipal", "BoutonDanger", "BoutonChoisi"]:
		t.set_font("font", type, police_titre)
		t.set_font_size("font_size", type, 16)
		t.set_color("font_color", type, OR)
		t.set_color("font_hover_color", type, OR_CLAIR)
		t.set_color("font_pressed_color", type, OR_CLAIR)
		t.set_color("font_focus_color", type, OR)
		t.set_color("font_hover_pressed_color", type, OR_CLAIR)
		t.set_color("font_disabled_color", type, Color("7a7364"))
		t.set_color("font_outline_color", type, Color(0, 0, 0, 1))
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
	t.set_color("font_placeholder_color", "LineEdit", Color(0.6, 0.56, 0.48, 0.6))
	t.set_color("caret_color", "LineEdit", OR)
	t.set_color("selection_color", "LineEdit", Color(0.66, 0.5, 0.1, 0.5))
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
		var s := _style_texture(_image_bouton(etats[e][0], etats[e][1], etats[e][2]), 6, 0)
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
