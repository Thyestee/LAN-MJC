## Le salon : chacun choisit sa couleur et son pseudo ; l'hôte règle la partie et distribue les quêtes.
extends RefCounted

const T := preload("res://scripts/theme_jeu.gd")
const W := preload("res://scripts/widgets.gd")
const Donnees := preload("res://scripts/donnees.gd")
const Fenetres := preload("res://scripts/fenetres.gd")

const DESTINS := [["aucun", "Aucun"], ["rare", "Rares"], ["normal", "Normaux"], ["frequent", "Fréquents"]]


static func construire(m) -> Control:
	var s: Dictionary = Reseau.salon
	var h := W.hbox(18)
	var gauche := W.vbox(16)
	gauche.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gauche.add_child(_joueurs(m, s))
	h.add_child(gauche)
	var droite := W.vbox(16)
	droite.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if Reseau.moi.has("c"):
		droite.add_child(_banniere(s))
	if Reseau.est_hote():
		droite.add_child(reglages(m, s))
	else:
		droite.add_child(_reglages_client(m, s))
	h.add_child(droite)
	return h


static func _joueurs(m, s: Dictionary) -> Control:
	var v := W.vbox(8)
	var liste: Array = s.get("joueurs", [])
	v.add_child(W.titre("Le salon  ·  %d / %d" % [liste.size(), Reseau.max_joueurs()], 24))
	var sous := W.label("« %s »" % s.get("nom", ""), "Doux", 16)
	sous.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sous)
	v.add_child(W.separateur())
	if liste.is_empty():
		v.add_child(W.paragraphe("Personne pour l’instant. Les joueurs apparaîtront ici en rejoignant le salon.", "Doux"))
	for j in liste:
		var ligne := W.hbox(10)
		ligne.add_child(W.pastille(j.c, 18))
		if j.hote:
			var tag := W.label("hôte", "Doux", 14)
			tag.add_theme_color_override("font_color", T.OR_SOMBRE)
			ligne.add_child(tag)
		if Reseau.moi.get("c", -1) == j.c:
			var moi := W.label("toi", "Doux", 14)
			moi.add_theme_color_override("font_color", T.OR)
			ligne.add_child(moi)
		ligne.add_child(W.espace(0, 0, true))
		var niveau := W.label(Donnees.niveau(j.niveau), "Doux", 14)
		niveau.tooltip_text = "Le niveau règle la difficulté des quêtes de ce joueur."
		niveau.mouse_filter = Control.MOUSE_FILTER_STOP
		ligne.add_child(niveau)
		if Reseau.est_hote() and not j.hote:
			var c: int = j.c
			ligne.add_child(W.bouton("Retirer", func():
				m.confirmer("Retirer ce joueur ?", "%s sera renvoyé du salon." % W.pseudo_de(c), "Retirer", func(): Reseau.hote("exclure", c), true), "", 13))
		v.add_child(ligne)
	if liste.size() < 2:
		v.add_child(W.espace(0, 6))
		v.add_child(W.paragraphe(Reseau.infos_jeu().joueurs, "Doux", 15))
	return W.cadre(v)


static func _banniere(s: Dictionary) -> Control:
	var v := W.vbox(10)
	v.add_child(W.titre("Ta bannière", 22))
	v.add_child(W.label(Reseau.infos_jeu().couleur, "", 16))
	var prises := {}
	for j in s.get("joueurs", []):
		prises[int(j.c)] = j.pseudo
	var grille := GridContainer.new()
	grille.columns = 8
	grille.add_theme_constant_override("h_separation", 6)
	grille.add_theme_constant_override("v_separation", 6)
	var mienne: int = Reseau.moi.get("c", -1)
	for coul in Donnees.COULEURS:
		var c: int = coul.id
		var b := Button.new()
		b.custom_minimum_size = Vector2(46, 38)
		b.focus_mode = Control.FOCUS_NONE
		var st := StyleBoxFlat.new()
		st.bg_color = Color(coul.hex)
		st.border_color = T.OR if c == mienne else Color(0, 0, 0)
		st.set_border_width_all(3 if c == mienne else 1)
		st.shadow_color = Color(T.OR, 0.6) if c == mienne else Color(0, 0, 0, 0.6)
		st.shadow_size = 6 if c == mienne else 2
		var survol := st.duplicate()
		survol.border_color = T.OR_CLAIR
		survol.set_border_width_all(3)
		for e in ["normal", "pressed", "focus"]:
			b.add_theme_stylebox_override(e, st)
		b.add_theme_stylebox_override("hover", survol)
		var grise := st.duplicate()
		grise.bg_color = Color(coul.hex).darkened(0.65)
		b.add_theme_stylebox_override("disabled", grise)
		if prises.has(c) and c != mienne:
			b.disabled = true
			b.text = "✕"
			b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.5))
			b.tooltip_text = "%s : déjà pris par %s" % [coul.nom, prises[c]]
		else:
			b.tooltip_text = coul.nom
			b.pressed.connect(func():
				Reseau.demander("s_couleur", [c]))
		grille.add_child(b)
	v.add_child(grille)
	if mienne >= 0:
		var l := W.riche("Ta couleur : " + W.bb_joueur(mienne), 17)
		v.add_child(l)
	v.add_child(W.label("Ton pseudo :", "", 16))
	var e := LineEdit.new()
	e.name = "pseudo_salon"
	e.max_length = 16
	e.text = Reseau.moi.get("pseudo", "")
	var envoyer := func():
		var t := e.text.strip_edges()
		if t != "" and t != Reseau.moi.get("pseudo", ""):
			Reseau.demander("s_pseudo", [t])
	e.text_submitted.connect(func(_t): envoyer.call())
	e.focus_exited.connect(envoyer)
	v.add_child(e)
	v.add_child(W.label("Ton niveau à %s :" % Reseau.infos_jeu().nom, "", 16))
	var niveau: int = Donnees.NIVEAU_DEFAUT
	for j in s.get("joueurs", []):
		if j.c == mienne:
			niveau = j.niveau
	v.add_child(W.choix_niveau(niveau, func(n): Reseau.choisir_niveau(n)))
	v.add_child(W.paragraphe("Les objectifs de tes quêtes seront plus simples ou plus corsés, pour autant de points. Tout le monde a ainsi sa chance.", "Doux", 14))
	return W.cadre(v)


static func reglages(m, s: Dictionary, animateur := false) -> Control:
	var o: Dictionary = s.get("options", {})
	var v := W.vbox(10)
	v.add_child(W.titre("Règles de la partie", 22))
	var jeu := W.bouton("Jeu : %s  ·  changer" % Reseau.infos_jeu().nom, func(): m.fenetre_jeux())
	jeu.icon = W.icone(Reseau.infos_jeu().icone, 22)
	v.add_child(jeu)
	for opt in [["secondaire", "Quête secondaire", "Un défi amusant en plus de la quête principale."],
			["pactes", "Pactes secrets", "Deux joueurs peuvent recevoir la même quête, liés l’un à l’autre (dès 4 joueurs)."]]:
		var cle: String = opt[0]
		var c := CheckBox.new()
		c.text = opt[1]
		c.button_pressed = o.get(cle, true)
		c.tooltip_text = opt[2]
		c.toggled.connect(func(oui):
			Reseau.hote("options", {cle: oui}))
		v.add_child(c)
		var aide := W.paragraphe(opt[2], "Doux", 14)
		v.add_child(aide)
	v.add_child(W.label("Changements de quête par joueur :", "", 16))
	v.add_child(choix_changements(_nb_changements(o)))
	v.add_child(W.paragraphe("Avant la partie, chacun peut écarter une de ses quêtes et en tirer une autre, autant de fois que ce nombre. Une quête de pacte ne se change pas.", "Doux", 14))
	v.add_child(W.label("Coups du destin pendant la partie :", "", 16))
	v.add_child(choix_destin(o.get("destin", "normal")))
	v.add_child(W.separateur())
	var grim := W.bouton("Grimoire : %d / %d quêtes actives" % [s.get("actives", 0), s.get("total_quetes", 0)], func(): Fenetres.grimoire(m))
	v.add_child(grim)
	if not animateur:
		var joue := CheckBox.new()
		joue.text = "Je joue aussi (je reçois une quête)"
		joue.button_pressed = Reseau.moi.has("c")
		joue.toggled.connect(func(oui):
			if oui and Reseau.profil.pseudo.strip_edges() == "":
				Reseau.profil.pseudo = "Hôte"
			Reseau.hote("participer", oui))
		v.add_child(joue)
	if not Reseau.clients_test.is_empty():
		var ajout := W.bouton("Ouvrir un client de test de plus (%d ouverts)" % Reseau.clients_test.size(), func():
			Reseau.ajouter_client_test()
			m.rendre())
		ajout.disabled = s.get("joueurs", []).size() >= Reseau.max_joueurs()
		v.add_child(ajout)
	v.add_child(W.espace(0, 6))
	var nb: int = s.get("joueurs", []).size()
	var dist := W.bouton("Distribuer les quêtes", func():
		Reseau.hote("distribuer"), "BoutonPrincipal", 20)
	dist.disabled = nb < 2
	v.add_child(dist)
	var quitter := "Quitter le mode animateur" if animateur else ("Fermer le salon de test" if not Reseau.clients_test.is_empty() else "Fermer le salon")
	var detail := "La liste des joueurs et le Panthéon restent enregistrés sur ce PC pour la prochaine fois." if animateur else "Tous les joueurs seront déconnectés (les clients de test seront fermés)."
	v.add_child(W.bouton(quitter, func():
		m.confirmer(quitter + " ?", detail, "Quitter", func():
			Reseau.quitter()
			m.aller("accueil"), true), "BoutonDanger"))
	return W.cadre(v)


static func libelle_changer(q: Dictionary) -> String:
	var n: int = q.get("changes_restants", 1)
	return "Changer cette quête (%s)" % ("dernier changement" if n <= 1 else "%d changements restants" % n)


static func _nb_changements(o: Dictionary) -> int:
	var n = o.get("changement", 1)
	if n is bool:
		n = 1 if n else 0
	return int(n)


static func choix_changements(actuel: int) -> Control:
	var h := W.hbox(6)
	for n in range(0, 6):
		var nb := n
		var b := W.bouton("Aucun" if n == 0 else str(n), func(): Reseau.hote("options", {"changement": nb}), "BoutonChoisi" if n == actuel else "", 14)
		b.name = "changements_%d" % n
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(b)
	return h


static func choix_destin(actuel: String) -> Control:
	var h := W.hbox(6)
	for d in DESTINS:
		var cle: String = d[0]
		var b := W.bouton(d[1], func(): Reseau.hote("frequence", cle), "BoutonChoisi" if cle == actuel else "", 14)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(b)
	h.tooltip_text = "Rares : toutes les 12 à 16 min · Normaux : 8 à 12 min · Fréquents : 5 à 8 min"
	return h


static func _reglages_client(m, s: Dictionary) -> Control:
	var o: Dictionary = s.get("options", {})
	var v := W.vbox(10)
	v.add_child(W.titre("Règles de la partie", 22))
	var oui_non := func(k): return "oui" if o.get(k, true) else "non"
	var nb := _nb_changements(o)
	var changements := "aucun" if nb == 0 else ("%d par joueur" % nb)
	var destin: String = {"aucun": "aucun", "rare": "rares", "normal": "normaux", "frequent": "fréquents"}.get(o.get("destin", "normal"), "normaux")
	v.add_child(W.riche("Quête secondaire : [b]%s[/b]\nPactes secrets : [b]%s[/b]\nChangements de quête : [b]%s[/b]\nCoups du destin : [b]%s[/b]" % [
		oui_non.call("secondaire"), oui_non.call("pactes"), changements, destin]))
	v.add_child(W.separateur())
	var att := W.paragraphe("En attente de l’hôte… Il distribuera les quêtes quand tout le monde sera là.", "Doux")
	att.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(att)
	v.add_child(W.bouton("Quitter le salon", func():
		Reseau.quitter()
		m.aller("accueil"), "BoutonDanger"))
	return W.cadre(v)
