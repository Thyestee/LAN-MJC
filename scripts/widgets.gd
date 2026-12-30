## Petits éléments d'interface réutilisés partout : textes, boutons, pastilles de joueur, cartes de quête.
extends RefCounted

const T := preload("res://scripts/theme_jeu.gd")
const Donnees := preload("res://scripts/donnees.gd")

const TEINTES := {
	"trahison": Color("8e1c1c"), "alliance": Color("1f4f99"), "chasse": Color("a8501a"),
	"manigance": Color("5e2a8e"), "pacte": Color("7a0e2a"), "defi": Color("2f7a2a"),
}

const ICONES := {
	"dague": "<g transform='rotate(40 12 12)'><path d='M12 1.5l1.6 2.4V15h-3.2V3.9z'/><path d='M7.2 15h9.6v1.9H7.2z'/><path d='M11.1 16.9h1.8v3.6h-1.8z'/><circle cx='12' cy='21.6' r='1.4'/></g>",
	"epees": "<g transform='rotate(-42 12 12)'><path d='M12 1.5l1.6 2.4V15h-3.2V3.9z'/><path d='M7.2 15h9.6v1.9H7.2z'/><path d='M11.1 16.9h1.8v3.6h-1.8z'/><circle cx='12' cy='21.6' r='1.4'/></g><g transform='rotate(42 12 12)'><path d='M12 1.5l1.6 2.4V15h-3.2V3.9z'/><path d='M7.2 15h9.6v1.9H7.2z'/><path d='M11.1 16.9h1.8v3.6h-1.8z'/><circle cx='12' cy='21.6' r='1.4'/></g>",
	"anneaux": "<g fill='none' stroke='COUL' stroke-width='2.3'><circle cx='9' cy='14' r='5.6'/><circle cx='15' cy='12' r='5.6'/></g><path d='M15 2.2l1.8 2.3L15 6.4l-1.8-1.9z'/>",
	"oeil": "<path d='M1.5 12C5.5 5 18.5 5 22.5 12 18.5 19 5.5 19 1.5 12z' fill='none' stroke='COUL' stroke-width='2'/><circle cx='12' cy='12' r='4'/><circle cx='12' cy='12' r='1.6' fill='#000'/>",
	"goutte": "<path d='M12 1.8S4.5 10.4 4.5 15.4a7.5 7.5 0 0015 0C19.5 10.4 12 1.8 12 1.8z'/><path d='M8.6 15.2a3.6 3.6 0 002.6 3.9' fill='none' stroke='#fff' stroke-opacity='.45' stroke-width='1.3' stroke-linecap='round'/>",
	"etoile": "<path d='M12 1.8l3 6.7 7.2.7-5.4 4.8 1.6 7.1L12 17.4l-6.4 3.7 1.6-7.1L1.8 9.2 9 8.5z'/>",
	"couronne": "<path d='M2.5 18.5L4.2 7.5l4.6 4.2L12 4.5l3.2 7.2 4.6-4.2 1.7 11z'/><path d='M2.5 19.8h19v2.2h-19z'/>",
	"crane": "<path d='M12 2.5a8.5 8.5 0 00-8.5 8.5c0 3 1.5 5.2 3.5 6.3V21h10v-3.7c2-1.1 3.5-3.3 3.5-6.3A8.5 8.5 0 0012 2.5z'/><circle cx='8.6' cy='11.6' r='2.2' fill='#000'/><circle cx='15.4' cy='11.6' r='2.2' fill='#000'/>",
	"sablier": "<path d='M5.5 2h13v2.2c0 4-4.3 5.8-4.3 7.8s4.3 3.8 4.3 7.8V22h-13v-2.2c0-4 4.3-5.8 4.3-7.8S5.5 8.2 5.5 4.2z'/>",
	"sceau": "<circle cx='12' cy='12' r='9.5'/><path d='M12 5.5l1.9 4.1 4.4.4-3.3 3 1 4.4L12 15.1l-4 2.3 1-4.4-3.3-3 4.4-.4z' fill='#000' fill-opacity='.35'/>",
	"roue": "<circle cx='12' cy='12' r='8.4' fill='none' stroke='COUL' stroke-width='4'/><circle cx='12' cy='12' r='2.4'/><path d='M12 5v14M5 12h14M7 7l10 10M17 7L7 17' stroke='COUL' stroke-width='1.3'/>",
	"eclair": "<path d='M14.5 1.5L4.5 13.6h5.8L8 22.5 19.5 9.4h-6.4z'/>",
	"ballon": "<circle cx='12' cy='12' r='9' fill='none' stroke='COUL' stroke-width='2'/><path d='M12 7.8l4 2.9-1.5 4.7h-5L8 10.7z'/><path d='M12 3v5M20.4 9.6L16 10.8M17.2 19.4l-2.7-4M6.8 19.4l2.7-4M3.6 9.6L8 10.8' stroke='COUL' stroke-width='1.6'/>",
	"poing": "<rect x='4' y='6' width='4' height='8' rx='1.8'/><rect x='8.4' y='4.6' width='4' height='9' rx='1.8'/><rect x='12.8' y='5' width='4' height='9' rx='1.8'/><rect x='17.2' y='6.6' width='3.6' height='7.6' rx='1.7'/><path d='M4 14.6h16.8c0 4-2.6 6.9-7 6.9H11c-4.200 0-7-2.700-7-6.900z'/>",
	"pinceau": "<path d='M20.800 2.200c1.100.8.8 2-.2 3.400l-6.900 8.500-3.300-2.900 7.600-8c1-1 2-1.600 2.800-1z'/><path d='M9.200 12.500l3.300 2.900c.4 4-3 6.600-9.500 5.900 2.300-1 2-2.700 2.400-4.700.4-2.200 1.700-3.700 3.800-4.100z'/>",
	"coche": "<path d='M3.5 12.5l5.2 5.2L20.5 6' fill='none' stroke='COUL' stroke-width='3.2' stroke-linecap='round' stroke-linejoin='round'/>",
}

static var _cache := {}


static func icone(nom: String, taille := 32, couleur := "") -> Texture2D:
	if couleur == "":
		couleur = "#" + T.OR.to_html(false)
	var cle := "%s/%d/%s" % [nom, taille, couleur]
	if _cache.has(cle):
		return _cache[cle]
	var svg := "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' width='24' height='24' fill='%s'>%s</svg>" % [
		couleur, ICONES.get(nom, "").replace("COUL", couleur)]
	var img := Image.new()
	img.load_svg_from_string(svg, taille / 24.0)
	var tex := ImageTexture.create_from_image(img)
	_cache[cle] = tex
	return tex


# ---------------------------------------------------------------- joueurs

static func couleur(c: int) -> Color:
	return Color(Donnees.COULEURS[c].hex) if c >= 0 and c < Donnees.COULEURS.size() else Color.GRAY


static func nom_couleur(c: int) -> String:
	return Donnees.COULEURS[c].nom if c >= 0 and c < Donnees.COULEURS.size() else "?"


static func pseudo_de(c: int) -> String:
	for j in Reseau.salon.get("joueurs", []):
		if j.c == c:
			return j.pseudo
	return ""


static func echappe(s: String) -> String:
	return s.replace("[", "[lb]")


static func bb_joueur(c: int) -> String:
	var p := pseudo_de(c)
	var s := "[color=%s]■[/color] [b]%s[/b]" % [couleur(c).to_html(false), nom_couleur(c)]
	if p != "":
		s += " [color=@doux](%s)[/color]" % echappe(p)
	return s


static var _regex_jeton: RegEx


static func _jetons() -> RegEx:
	if _regex_jeton == null:
		_regex_jeton = RegEx.create_from_string("\\{c:(\\d+)\\}")
	return _regex_jeton


## Texte du serveur → BBCode : chaque {c:N} devient le nom coloré du joueur.
static func bb(t: String) -> String:
	var res := ""
	var debut := 0
	for m in _jetons().search_all(t):
		res += echappe(_typo(t.substr(debut, m.get_start() - debut))) + bb_joueur(int(m.get_string(1)))
		debut = m.get_end()
	return res + echappe(_typo(t.substr(debut)))


## Même texte en clair, sans mise en forme (les couleurs deviennent « Rouge (pseudo) »).
static func voix(t: String) -> String:
	var res := ""
	var debut := 0
	for m in _jetons().search_all(t):
		var c := int(m.get_string(1))
		var p := pseudo_de(c)
		res += t.substr(debut, m.get_start() - debut) + nom_couleur(c) + ((" (" + p + ")") if p != "" else "")
		debut = m.get_end()
	return res + t.substr(debut)


# Espace fine insécable avant ! ? ; : » pour éviter les retours à la ligne disgracieux.
static func _typo(s: String) -> String:
	for signe in ["!", "?", ";", ":", "»"]:
		s = s.replace(" " + signe, "\u202F" + signe)
	return s.replace("« ", "«\u202F")


static func pastille(c: int, taille := 17, avec_pseudo := true) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	var carre := Panel.new()
	var s := StyleBoxFlat.new()
	s.bg_color = couleur(c)
	s.border_color = Color(0, 0, 0)
	s.set_border_width_all(1)
	s.shadow_color = Color(couleur(c), 0.6)
	s.shadow_size = 3
	carre.add_theme_stylebox_override("panel", s)
	carre.custom_minimum_size = Vector2(taille * 0.9, taille * 0.9)
	carre.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(carre)
	var nom := label(nom_couleur(c), "", taille)
	nom.add_theme_font_override("font", T.police_grasse)
	h.add_child(nom)
	var p := pseudo_de(c)
	if avec_pseudo and p != "":
		h.add_child(label(p, "Doux", taille))
	return h


# ---------------------------------------------------------------- éléments

static func label(texte: String, variante := "", taille := 0) -> Label:
	var l := Label.new()
	l.text = texte
	if variante != "":
		l.theme_type_variation = variante
	if taille > 0:
		l.add_theme_font_size_override("font_size", taille)
	return l


static func titre(texte: String, taille := 24) -> Label:
	var l := label(texte, "Titre", taille)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


static func paragraphe(texte: String, variante := "", taille := 0) -> Label:
	var l := label(texte, variante, taille)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 120
	return l


static func riche(bbcode: String, taille := 17) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.custom_minimum_size.x = 120
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.mouse_filter = Control.MOUSE_FILTER_PASS
	if taille != 17:
		for k in ["normal_font_size", "bold_font_size", "italics_font_size"]:
			r.add_theme_font_size_override(k, taille)
	r.text = teinter(bbcode)
	return r


## Les textes désignent les couleurs du jeu en cours par @or, @sombre et @doux.
static func teinter(bbcode: String) -> String:
	return bbcode.replace("[color=@or]", "[color=#%s]" % T.OR.to_html(false)) \
		.replace("[color=@sombre]", "[color=#%s]" % T.OR_SOMBRE.to_html(false)) \
		.replace("[color=@doux]", "[color=#%s]" % T.TEXTE_DOUX.to_html(false))


static func bouton(texte: String, action: Callable, variante := "", taille := 0) -> Button:
	var b := Button.new()
	b.text = texte
	if variante != "":
		b.theme_type_variation = variante
	if taille > 0:
		b.add_theme_font_size_override("font_size", taille)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func():
		action.call())
	return b


static func cadre(enfant: Control, variante := "") -> PanelContainer:
	var p := PanelContainer.new()
	if variante != "":
		p.theme_type_variation = variante
	p.add_child(enfant)
	return p


static func vbox(sep := 10) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v


static func hbox(sep := 10) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h


static func espace(largeur := 0, hauteur := 0, extensible := false) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(largeur, hauteur)
	if extensible:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c


static func separateur() -> HSeparator:
	return HSeparator.new()


static func cadre_icone(nom: String, teinte: Color, taille := 52) -> PanelContainer:
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = teinte.darkened(0.55)
	s.border_color = T.METAL[1]
	s.set_border_width_all(2)
	s.border_blend = true
	s.shadow_color = Color(0, 0, 0, 0.8)
	s.shadow_size = 3
	s.set_content_margin_all(6)
	p.add_theme_stylebox_override("panel", s)
	var tr := TextureRect.new()
	tr.texture = icone(nom, taille - 12)
	tr.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	tr.custom_minimum_size = Vector2(taille - 12, taille - 12)
	p.add_child(tr)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return p


## Carte d'une quête, façon journal de quêtes.
static func carte_quete(q: Dictionary, pied: Control = null) -> PanelContainer:
	var v := vbox(8)
	var tete := hbox(14)
	tete.add_child(cadre_icone(q.get("icone", "etoile"), TEINTES.get(q.get("cat", ""), Color("333333"))))
	var titres := vbox(0)
	titres.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var type := "Quête secondaire" if q.get("type", "") == "secondaire" else "Quête principale"
	var infos := "%s · %s" % [type, q.get("cat_nom", "")]
	if q.has("niveau"):
		infos += " · " + Donnees.niveau(q.niveau)
	var sous := label(infos, "", 14)
	sous.add_theme_color_override("font_color", T.OR_SOMBRE.lightened(0.15))
	titres.add_child(sous)
	var t := label(q.get("titre", ""), "Titre", 22)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	titres.add_child(t)
	tete.add_child(titres)
	var pts := vbox(0)
	pts.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var n := label(str(q.get("points", 0)), "Titre", 30)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.add_theme_color_override("font_color", T.OR_CLAIR)
	pts.add_child(n)
	var unite := label("point" + ("s" if q.get("points", 0) > 1 else ""), "Doux", 13)
	unite.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pts.add_child(unite)
	tete.add_child(pts)
	v.add_child(tete)
	if q.get("recit", "") != "":
		v.add_child(riche("[i][color=@doux]« %s »[/color][/i]" % echappe(_typo(q.recit)), 16))
	for o in q.get("objectifs", []):
		v.add_child(riche("[color=@or]◆[/color]  " + bb(o)))
	if pied:
		v.add_child(pied)
	return cadre(v, "Carte")


# ---------------------------------------------------------------- horloge jour/nuit

## L'orbe du temps : un anneau jour/nuit qui tourne (un cycle toutes les 8 minutes) autour du chrono.
class Orbe extends Control:
	var temps_ms := 0

	func _init() -> void:
		custom_minimum_size = Vector2(190, 190)

	func _draw() -> void:
		var centre := size / 2.0
		var r := minf(size.x, size.y) / 2.0 - 6.0
		draw_circle(centre, r + 5.0, Color(0, 0, 0))
		draw_circle(centre, r + 3.0, T.METAL[2])
		draw_arc(centre, r + 2.0, PI * 0.75, PI * 1.75, 48, T.METAL[0], 2.0, true)
		var angle := float(temps_ms % 480000) / 480000.0 * TAU - PI / 2.0
		_demi(centre, r, angle, T.OR if T.STYLE != "pierre" else Color("e8b84a"))
		_demi(centre, r, angle + PI, T.NUIT)
		draw_circle(centre + Vector2(cos(angle + PI / 2.0), sin(angle + PI / 2.0)) * r * 0.86, r * 0.1, Color("fff1a6"))
		draw_circle(centre + Vector2(cos(angle - PI / 2.0), sin(angle - PI / 2.0)) * r * 0.86, r * 0.08, Color("c9d6ff"))
		draw_circle(centre, r * 0.72, Color(0, 0, 0))
		draw_circle(centre, r * 0.69, Color("070a12") if T.STYLE == "pierre" else T.CONTOUR)
		draw_arc(centre, r * 0.7, 0, TAU, 64, T.METAL[1], 2.0, true)
		var police := T.police_titre
		var texte := _format(temps_ms)
		var taille := int(r * 0.36)
		var pos := Vector2(centre.x - r * 0.7, centre.y + taille * 0.35)
		draw_string_outline(police, pos, texte, HORIZONTAL_ALIGNMENT_CENTER, r * 1.4, taille, 6, Color(0, 0, 0))
		draw_string(police, pos, texte, HORIZONTAL_ALIGNMENT_CENTER, r * 1.4, taille, T.OR)

	func _demi(centre: Vector2, r: float, debut: float, c: Color) -> void:
		var pts := PackedVector2Array([centre])
		for i in 33:
			var a := debut + PI * i / 32.0
			pts.append(centre + Vector2(cos(a), sin(a)) * r)
		draw_colored_polygon(pts, c)

	static func _format(ms: int) -> String:
		var s := maxi(0, ms / 1000)
		if s >= 3600:
			return "%d:%02d:%02d" % [s / 3600, (s / 60) % 60, s % 60]
		return "%02d:%02d" % [s / 60, s % 60]


# ---------------------------------------------------------------- jeux et niveaux

## Une grande carte cliquable aux couleurs d'un jeu.
static func carte_jeu(id: String, choisi: bool, action: Callable) -> Button:
	var infos := Donnees.jeu(id)
	var a: Dictionary = T.APPARENCES[id]
	var b := Button.new()
	b.name = "jeu_" + id
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(300, 236)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_contents = true
	b.tooltip_text = infos.joueurs
	for e in ["normal", "pressed", "focus"]:
		b.add_theme_stylebox_override(e, StyleBoxEmpty.new())
	b.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	var fond := ColorRect.new()
	fond.set_anchors_preset(Control.PRESET_FULL_RECT)
	fond.material = T.fond(id)
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(fond)
	var bord := Panel.new()
	bord.set_anchors_preset(Control.PRESET_FULL_RECT)
	bord.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := StyleBoxFlat.new()
	s.draw_center = false
	s.border_color = a["or"] if choisi else a.metal[2]
	s.set_border_width_all(4 if choisi else 2)
	bord.add_theme_stylebox_override("panel", s)
	b.add_child(bord)
	b.mouse_entered.connect(func():
		s.border_color = a.clair
		s.set_border_width_all(4))
	b.mouse_exited.connect(func():
		s.border_color = a["or"] if choisi else a.metal[2]
		s.set_border_width_all(4 if choisi else 2))
	var marge := MarginContainer.new()
	marge.set_anchors_preset(Control.PRESET_FULL_RECT)
	marge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for cote in ["left", "right", "top", "bottom"]:
		marge.add_theme_constant_override("margin_" + cote, 16)
	b.add_child(marge)
	var v := vbox(6)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	marge.add_child(v)
	var tr := TextureRect.new()
	tr.texture = icone(infos.icone, 64, "#" + a["or"].to_html(false))
	tr.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	v.add_child(tr)
	var nom := titre(infos.nom, 27)
	nom.add_theme_font_override("font", T.police_du_jeu(id))
	nom.add_theme_color_override("font_color", a["or"])
	nom.add_theme_color_override("font_outline_color", a.contour)
	nom.add_theme_constant_override("outline_size", 8)
	v.add_child(nom)
	var accroche := paragraphe(infos.accroche, "", 15)
	accroche.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	accroche.add_theme_color_override("font_color", a.texte)
	accroche.add_theme_color_override("font_outline_color", a.contour)
	accroche.add_theme_constant_override("outline_size", 5)
	v.add_child(accroche)
	for x in v.get_children():
		x.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.pressed.connect(func(): action.call(id))
	return b


static func menu_jeux(actuel: String, action: Callable) -> GridContainer:
	var g := GridContainer.new()
	g.columns = 3
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_theme_constant_override("h_separation", 16)
	g.add_theme_constant_override("v_separation", 16)
	for id in Donnees.JEUX:
		g.add_child(carte_jeu(id, id == actuel, action))
	return g


## Débutant, Confirmé, Expert.
static func choix_niveau(actuel: int, action: Callable) -> Control:
	var h := hbox(6)
	for n in Donnees.NIVEAUX.size():
		var niveau := n
		var b := bouton(Donnees.NIVEAUX[n], func(): action.call(niveau), "BoutonChoisi" if n == actuel else "", 14)
		b.name = "niveau_%d" % n
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(b)
	return h
