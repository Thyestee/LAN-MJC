## Fenêtre principale : fond, en-tête « LAN MJC », écran courant, fenêtres modales et annonces.
extends Control

const T := preload("res://scripts/theme_jeu.gd")
const W := preload("res://scripts/widgets.gd")
const Menus := preload("res://scripts/ecrans_menu.gd")
const Salon := preload("res://scripts/ecran_salon.gd")
const Partie := preload("res://scripts/ecran_partie.gd")
const Jugement := preload("res://scripts/ecran_jugement.gd")
const Fenetres := preload("res://scripts/fenetres.gd")
const Animateur := preload("res://scripts/ecran_animateur.gd")
const Donnees := preload("res://scripts/donnees.gd")

var vue_locale := "jeux" # hors ligne : jeux, accueil, rejoindre ou connexion
var a_jour: Array[Callable] = [] # appelées à chaque image (chrono, comptes à rebours)
var contenu: VBoxContainer
var defilement: ScrollContainer
var couche: Control
var messages: VBoxContainer
var _fond: ColorRect
var _cadre_entete: MarginContainer
var _jeu_affiche := ""
var _statut: Label
var _outils: HFlowContainer
var _reconstruire := false
var _ecran := ""
var _avait_quetes := false
var _phase_vue := ""


func _ready() -> void:
	_jeu_affiche = Reseau.jeu()
	T.choisir(_jeu_affiche)
	theme = T.construire()
	DisplayServer.window_set_min_size(Vector2i(1024, 640))
	DisplayServer.window_set_title("LAN MJC — Quêtes secrètes")
	_structure()
	Reseau.etat_change.connect(func():
		_reconstruire = true
		_appels())
	Suivi.change.connect(func(): _reconstruire = true)
	Reseau.salons_maj.connect(func(): _reconstruire = true)
	Reseau.evenement.connect(_sur_evenement)
	Reseau.ordre_secret.connect(_sur_ordre)
	Reseau.quitte.connect(_sur_quitte)
	Reseau.info.connect(message)
	Reseau.ordre_animateur.connect(func(c, texte):
		Notif.jouer("ordre")
		Animateur.annoncer_ordre(self, c, texte))
	if Reseau.numero_test > 0:
		DisplayServer.window_set_title("LAN MJC — Client de test %d" % Reseau.numero_test)
		Reseau.profil.pseudo = "Testeur %d" % Reseau.numero_test
	if Reseau.auto_rejoindre != "" and Reseau.rejoindre(Reseau.auto_rejoindre) == "":
		vue_locale = "connexion"
	rendre()
	if Array(OS.get_cmdline_user_args()).any(func(a): return a.begins_with("--auto")) and ResourceLoader.exists("res://tests/auto.gd"):
		add_child(load("res://tests/auto.gd").new())


func _process(_delta: float) -> void:
	if _reconstruire:
		_reconstruire = false
		rendre()
	for f in a_jour:
		f.call()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		var plein := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if plein else DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	if event.is_action_pressed("ui_cancel") and couche.get_child_count() > 0:
		var m := couche.get_child(couche.get_child_count() - 1)
		if m.get_meta("fermable", true):
			m.queue_free()
			get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		Reseau.quitter()


# ---------------------------------------------------------------- structure

func _structure() -> void:
	_fond = ColorRect.new()
	_fond.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fond.material = T.fond(_jeu_affiche)
	add_child(_fond)

	var marge := MarginContainer.new()
	marge.set_anchors_preset(Control.PRESET_FULL_RECT)
	for cote in ["left", "right"]:
		marge.add_theme_constant_override("margin_" + cote, 22)
	marge.add_theme_constant_override("margin_top", 10)
	marge.add_theme_constant_override("margin_bottom", 14)
	add_child(marge)
	var v := W.vbox(10)
	marge.add_child(v)
	_cadre_entete = MarginContainer.new()
	_cadre_entete.add_child(_entete())
	v.add_child(_cadre_entete)

	defilement = ScrollContainer.new()
	defilement.size_flags_vertical = Control.SIZE_EXPAND_FILL
	defilement.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(defilement)
	var interieur := MarginContainer.new()
	interieur.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	interieur.add_theme_constant_override("margin_left", 8)
	interieur.add_theme_constant_override("margin_right", 14)
	interieur.add_theme_constant_override("margin_bottom", 8)
	defilement.add_child(interieur)
	contenu = W.vbox(16)
	contenu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	interieur.add_child(contenu)

	couche = Control.new()
	couche.set_anchors_preset(Control.PRESET_FULL_RECT)
	couche.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(couche)

	messages = W.vbox(8)
	messages.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	messages.grow_horizontal = Control.GROW_DIRECTION_BOTH
	messages.grow_vertical = Control.GROW_DIRECTION_BEGIN
	messages.position.y -= 30
	messages.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(messages)


# Le jeu a changé (choisi ici, ou par l'hôte du salon) : tout l'habillage suit.
func _appliquer_jeu() -> void:
	var id := Reseau.jeu()
	if id == _jeu_affiche:
		return
	_jeu_affiche = id
	T.choisir(id)
	theme = T.construire()
	_fond.material = T.fond(id)
	for c in _cadre_entete.get_children():
		_cadre_entete.remove_child(c)
		c.queue_free()
	_cadre_entete.add_child(_entete())


## Hors ligne : le jeu choisi dans le menu devient celui de ce PC.
func choisir_jeu(id: String) -> void:
	Reseau.profil.jeu = id
	Reseau.sauver_profil()
	aller("accueil")


## Au salon : l'hôte change de jeu, tous les écrans suivent.
func fenetre_jeux() -> void:
	var f: Control
	var grille := W.menu_jeux(Reseau.jeu(), func(id):
		f.queue_free()
		Reseau.hote("jeu", id))
	f = modale("À quoi joue-t-on ?", grille, 1000)
	f.set_meta("menu_jeux", true)
	bouton_modale(f, "Annuler")


func _entete() -> Control:
	var h := W.hbox(16)
	var gauche := W.vbox(2)
	gauche.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gauche.size_flags_stretch_ratio = 1.0
	_statut = W.label("", "Doux", 15)
	_statut.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gauche.add_child(_statut)
	h.add_child(gauche)

	var centre := W.vbox(0)
	var rangee := W.hbox(18)
	rangee.alignment = BoxContainer.ALIGNMENT_CENTER
	rangee.add_child(_ornement(false))
	var logo := W.label("LAN MJC", "", 62)
	logo.add_theme_font_override("font", T.police_titre)
	logo.add_theme_color_override("font_color", Color.WHITE)
	logo.add_theme_color_override("font_outline_color", T.CONTOUR)
	logo.add_theme_constant_override("outline_size", 9)
	logo.add_theme_color_override("font_shadow_color", Color(T.OR, 0.25))
	logo.add_theme_constant_override("shadow_offset_y", 0)
	logo.add_theme_constant_override("shadow_outline_size", 22)
	var mat := T.logo()
	var taille := 62
	var asc := T.police_titre.get_ascent(taille)
	mat.set_shader_parameter("hauteur", taille * 0.74)
	mat.set_shader_parameter("debut", asc - taille * 0.74)
	logo.material = mat
	rangee.add_child(logo)
	rangee.add_child(_ornement(true))
	centre.add_child(rangee)
	var sous := W.label("Quêtes secrètes  ·  %s  ·  %s" % [Reseau.infos_jeu().nom, Reseau.infos_jeu().devise], "", 16)
	sous.add_theme_font_override("font", T.police_titre)
	sous.add_theme_color_override("font_color", T.OR_SOMBRE.lightened(0.2))
	sous.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	centre.add_child(sous)
	h.add_child(centre)

	_outils = HFlowContainer.new()
	_outils.add_theme_constant_override("h_separation", 6)
	_outils.add_theme_constant_override("v_separation", 6)
	_outils.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_outils.alignment = FlowContainer.ALIGNMENT_END
	_outils.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(_outils)
	return h


func _ornement(droite: bool) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(70, 20)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.draw.connect(func():
		var y := c.size.y / 2.0
		var w := c.size.x
		var degrade := PackedColorArray([Color(T.OR_SOMBRE, 0.0), T.OR, T.OR_CLAIR])
		if droite:
			degrade.reverse()
		var pts := PackedVector2Array([Vector2(0, y), Vector2(w * 0.55, y), Vector2(w - 12, y)] if not droite else [Vector2(12, y), Vector2(w * 0.45, y), Vector2(w, y)])
		c.draw_polyline_colors(pts, degrade, 2.0, true)
		var d := Vector2(w - 6, y) if not droite else Vector2(6, y)
		c.draw_colored_polygon(PackedVector2Array([d + Vector2(0, -6), d + Vector2(6, 0), d + Vector2(0, 6), d + Vector2(-6, 0)]), T.OR)
		c.draw_polyline(PackedVector2Array([d + Vector2(0, -6), d + Vector2(6, 0), d + Vector2(0, 6), d + Vector2(-6, 0), d + Vector2(0, -6)]), Color.BLACK, 1.0, true))
	return c


func _maj_entete() -> void:
	for b in _outils.get_children():
		b.queue_free()
	if not Reseau.en_ligne and ecran_courant() == "accueil":
		_outils.add_child(_outil("Changer de jeu", func(): aller("jeux")))
	_outils.add_child(_outil("Panthéon", func(): Fenetres.pantheon(self)))
	_outils.add_child(_outil("Règles", func(): Fenetres.regles(self)))
	var plein := _outil("Plein écran", func():
		var actif := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if actif else DisplayServer.WINDOW_MODE_FULLSCREEN)
		_maj_entete.call_deferred())
	plein.tooltip_text = "F11"
	_outils.add_child(plein)
	var son := _outil("Son : %d %%" % Notif.volume if Notif.volume > 0 else "Son coupé", _fenetre_son)
	son.tooltip_text = "Volume des notifications sonores"
	_outils.add_child(son)
	if Reseau.animateur:
		_statut.text = "Mode animateur, hors ligne\nTu vois les quêtes de tous les joueurs"
	elif not Reseau.clients_test.is_empty():
		_statut.text = "Mode test : salon réservé à ce PC\n%d client(s) de test ouverts" % Reseau.clients_test.size()
	elif Reseau.numero_test > 0:
		_statut.text = "Client de test %d" % Reseau.numero_test
	elif Reseau.est_hote():
		var ips := Reseau.adresses_locales()
		_statut.text = "Tu héberges « %s »\nAdresse de ce PC : %s" % [Reseau.salon.get("nom", ""), ", ".join(ips) if ips else "inconnue"]
	elif Reseau.en_ligne:
		_statut.text = "Connecté au salon « %s »" % Reseau.salon.get("nom", "…")
	else:
		_statut.text = "Version %s" % Reseau.VERSION


# ---------------------------------------------------------------- écrans

func ecran_courant() -> String:
	if not Reseau.en_ligne:
		return {"rejoindre": "rejoindre", "connexion": "attente", "jeux": "jeux"}.get(vue_locale, "accueil")
	if Reseau.salon.is_empty():
		return "attente"
	return Reseau.salon.phase


func rendre() -> void:
	_appliquer_jeu()
	var focus := get_viewport().gui_get_focus_owner()
	var focus_nom := ""
	var caret := 0
	if focus is LineEdit and contenu.is_ancestor_of(focus):
		focus_nom = focus.name
		caret = focus.caret_column
	var defil := defilement.scroll_vertical
	a_jour.clear()
	for c in contenu.get_children():
		contenu.remove_child(c)
		c.queue_free()
	var nom := ecran_courant()
	var ecran: Control
	match nom:
		"jeux":
			ecran = Menus.jeux(self)
		"rejoindre":
			ecran = Menus.rejoindre(self)
		"attente":
			ecran = Menus.attente(self)
		"salon":
			ecran = Animateur.salon(self) if Reseau.animateur else Salon.construire(self)
		"revelation":
			ecran = Animateur.revelation(self) if Reseau.animateur else Partie.revelation(self)
		"jeu":
			ecran = Partie.jeu(self)
		"jugement":
			ecran = Jugement.construire(self)
		"resultats":
			ecran = Jugement.resultats(self)
		_:
			ecran = Menus.accueil(self)
	contenu.add_child(ecran)
	if nom == _ecran:
		(func(): defilement.scroll_vertical = defil).call_deferred()
	else:
		_ecran = nom
		defilement.scroll_vertical = 0
	if focus_nom != "":
		var n := contenu.find_child(focus_nom, true, false)
		if n is LineEdit:
			n.grab_focus()
			n.caret_column = caret
	_maj_entete()


func aller(vue: String) -> void:
	vue_locale = vue
	Reseau.chercher(vue == "rejoindre")
	rendre()


# ---------------------------------------------------------------- fenêtres modales

func modale(titre: String, corps: Control, largeur := 640, fermable := true) -> Control:
	var voile := ColorRect.new()
	voile.color = Color(0, 0, 0, 0.74)
	voile.set_anchors_preset(Control.PRESET_FULL_RECT)
	voile.mouse_filter = Control.MOUSE_FILTER_STOP
	voile.set_meta("fermable", fermable)
	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	voile.add_child(centre)
	var v := W.vbox(14)
	if titre != "":
		v.add_child(W.titre(titre, 28))
	var defil := ScrollContainer.new()
	defil.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	corps.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	defil.add_child(corps)
	v.add_child(defil)
	var barre := W.hbox(12)
	barre.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(barre)
	var p := W.cadre(v)
	p.custom_minimum_size.x = largeur
	centre.add_child(p)
	voile.set_meta("barre", barre)
	couche.add_child(voile)
	(func():
		var haut := minf(corps.get_combined_minimum_size().y, get_viewport_rect().size.y * 0.66)
		defil.custom_minimum_size.y = haut).call_deferred()
	return voile


func bouton_modale(m: Control, texte: String, action: Callable = Callable(), variante := "") -> Button:
	var b := W.bouton(texte, func():
		m.queue_free()
		if action.is_valid():
			action.call(), variante)
	m.get_meta("barre").add_child(b)
	return b


func confirmer(titre: String, texte: String, oui: String, action: Callable, danger := false) -> void:
	var m := modale(titre, W.paragraphe(texte), 520)
	bouton_modale(m, "Annuler")
	bouton_modale(m, oui, action, "BoutonDanger" if danger else "BoutonPrincipal")


func message(texte: String) -> void:
	var l := W.paragraphe(texte, "", 16)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var p := W.cadre(l)
	p.custom_minimum_size.x = 520
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	messages.add_child(p)
	var tw := create_tween()
	tw.tween_interval(3.5)
	tw.tween_property(p, "modulate:a", 0.0, 0.6)
	tw.tween_callback(p.queue_free)


# ---------------------------------------------------------------- annonces

func _sur_evenement(ev: Dictionary) -> void:
	DisplayServer.window_request_attention()
	Notif.jouer("destin" if ev.type == "debut" else "appel")
	var corps := W.vbox(12)
	if ev.type == "debut":
		var haut := W.label("COUP DU DESTIN", "Titre", 16)
		haut.add_theme_color_override("font_color", T.ROUGE)
		haut.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		corps.add_child(haut)
		corps.add_child(W.titre(ev.titre, 38))
		var texte := W.riche("[center]%s[/center]" % W.bb(ev.texte), 21)
		corps.add_child(texte)
		if ev.duree > 0:
			var d := W.label("Durée : %d minute%s" % [ev.duree, "s" if ev.duree > 1 else ""], "Doux", 16)
			d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			corps.add_child(d)
		var m := modale("", corps, 720)
		bouton_modale(m, "Compris", Callable(), "BoutonPrincipal")
	else:
		corps.add_child(W.riche("[center]%s[/center]" % W.bb(ev.texte), 20))
		var m := modale("Fin : " + ev.titre, corps, 620)
		bouton_modale(m, "Compris", Callable(), "BoutonPrincipal")


func _sur_ordre(texte: String) -> void:
	DisplayServer.window_request_attention()
	Notif.jouer("ordre")
	var corps := W.vbox(12)
	var avert := W.paragraphe("Toi seul vois cet ordre. Ne le montre à personne… et n’oublie pas d’en réclamer la récompense au Jugement.", "Doux", 16)
	avert.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	corps.add_child(avert)
	corps.add_child(W.riche("[center][b]%s[/b][/center]" % W.bb(texte), 22))
	var m := modale("Ordre secret", corps, 640)
	bouton_modale(m, "J’ai compris", Callable(), "BoutonPrincipal")


# Sonne quand mes quêtes arrivent et quand le Jugement s’ouvre.
func _appels() -> void:
	var a_quetes := not Reseau.mes_quetes.is_empty()
	if a_quetes and not _avait_quetes:
		Notif.jouer("appel")
	_avait_quetes = a_quetes
	var phase: String = Reseau.salon.get("phase", "")
	if phase == "jugement" and _phase_vue != "jugement":
		Notif.jouer("appel")
	_phase_vue = phase


func _fenetre_son() -> void:
	var v := W.vbox(14)
	v.add_child(W.paragraphe("Une notification sonore retentit pour les coups du destin, les ordres secrets, l’arrivée de tes quêtes et l’ouverture du Jugement.", "Doux", 16))
	var h := W.hbox(12)
	var curseur := HSlider.new()
	curseur.name = "volume"
	curseur.min_value = 0
	curseur.max_value = 100
	curseur.step = 5
	curseur.value = Notif.volume
	curseur.custom_minimum_size = Vector2(320, 28)
	curseur.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	curseur.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var valeur := W.label("", "Titre", 20)
	valeur.custom_minimum_size.x = 90
	var afficher := func(x: float):
		valeur.text = "%d %%" % int(x) if x > 0 else "Coupé"
	afficher.call(curseur.value)
	curseur.value_changed.connect(func(x):
		afficher.call(x)
		Notif.regler(int(x))
		_maj_entete())
	curseur.drag_ended.connect(func(_c): Notif.jouer("appel"))
	h.add_child(W.label("Volume", "", 17))
	h.add_child(curseur)
	h.add_child(valeur)
	v.add_child(h)
	var boutons := W.hbox(10)
	boutons.alignment = BoxContainer.ALIGNMENT_CENTER
	for n in [0, 25, 50, 75, 100]:
		var niveau: int = n
		boutons.add_child(W.bouton("Couper" if n == 0 else "%d %%" % n, func(): curseur.value = niveau, "", 14))
	v.add_child(boutons)
	var essais := W.hbox(10)
	essais.alignment = BoxContainer.ALIGNMENT_CENTER
	essais.add_child(W.bouton("Écouter : coup du destin", func(): Notif.jouer("destin"), "", 14))
	essais.add_child(W.bouton("Écouter : ordre secret", func(): Notif.jouer("ordre"), "", 14))
	v.add_child(essais)
	var m := modale("Son", v, 600)
	bouton_modale(m, "Fermer", Callable(), "BoutonPrincipal")


func _sur_quitte(raison: String) -> void:
	for m in couche.get_children():
		m.queue_free()
	vue_locale = "accueil"
	rendre()
	var m := modale("Déconnecté", W.paragraphe(raison), 520)
	bouton_modale(m, "Retour", Callable(), "BoutonPrincipal")


func _outil(texte: String, action: Callable, allume = null) -> Button:
	var b := W.bouton(texte, action, "BoutonChoisi" if allume == true else "", 13)
	if allume == false:
		b.modulate = Color(1, 1, 1, 0.6)
	return b
