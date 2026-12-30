## Mode animateur (hors ligne) : un seul PC, des joueurs sans ordinateur, et un animateur qui voit toutes les quêtes.
## Ici, l'interface lit directement le serveur : c'est le principe même de ce mode.
extends RefCounted

const T := preload("res://scripts/theme_jeu.gd")
const W := preload("res://scripts/widgets.gd")
const Donnees := preload("res://scripts/donnees.gd")
const Salon := preload("res://scripts/ecran_salon.gd")

static var tout_voir := false # révélation : afficher toutes les quêtes à la fois


static func _joueurs() -> Array:
	return Reseau.salon.get("joueurs", [])


# ---------------------------------------------------------------- salon

static func salon(m) -> Control:
	var h := W.hbox(18)
	var gauche := W.vbox(8)
	gauche.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var liste := _joueurs()
	gauche.add_child(W.titre("Les joueurs  ·  %d / %d" % [liste.size(), Reseau.max_joueurs()], 24))
	var aide := W.paragraphe("Mode animateur : les joueurs n’ont pas besoin de PC. Ajoute-les ici avec leur couleur et leur niveau ; tu leur montreras leurs quêtes un par un.", "Doux", 15)
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gauche.add_child(aide)
	gauche.add_child(W.separateur())
	for j in liste:
		var c: int = j.c
		var ligne := W.hbox(10)
		var pastille := Button.new()
		pastille.custom_minimum_size = Vector2(44, 34)
		pastille.focus_mode = Control.FOCUS_NONE
		pastille.tooltip_text = "%s : cliquer pour changer de couleur" % W.nom_couleur(c)
		var st := StyleBoxFlat.new()
		st.bg_color = W.couleur(c)
		st.border_color = Color.BLACK
		st.set_border_width_all(1)
		for e in ["normal", "pressed", "focus"]:
			pastille.add_theme_stylebox_override(e, st)
		var survol := st.duplicate()
		survol.border_color = T.OR_CLAIR
		survol.set_border_width_all(3)
		pastille.add_theme_stylebox_override("hover", survol)
		pastille.pressed.connect(func(): _choisir_couleur(m, c))
		ligne.add_child(pastille)
		var nom := W.label(W.nom_couleur(c), "", 16)
		nom.custom_minimum_size.x = 104
		ligne.add_child(nom)
		var e := LineEdit.new()
		e.name = "pseudo_%d" % c
		e.max_length = 16
		e.text = j.pseudo
		e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var valider := func():
			var f = Reseau.serveur.fiche_de(c)
			if f and e.text.strip_edges() != "" and e.text.strip_edges() != f.pseudo:
				Reseau.serveur.changer_pseudo(f.peer, e.text.strip_edges())
		e.text_submitted.connect(func(_t): valider.call())
		e.focus_exited.connect(valider)
		ligne.add_child(e)
		var niveau: int = j.niveau
		var bn := W.bouton(Donnees.niveau(niveau), func():
			var f = Reseau.serveur.fiche_de(c)
			if f:
				Reseau.serveur.changer_niveau(f.peer, (niveau + 1) % Donnees.NIVEAUX.size()), "", 13)
		bn.custom_minimum_size.x = 112
		bn.tooltip_text = "Niveau de ce joueur : cliquer pour changer. Il règle la difficulté de ses quêtes, pas leurs points."
		ligne.add_child(bn)
		ligne.add_child(W.bouton("Retirer", func(): Reseau.hote("exclure", c), "", 13))
		gauche.add_child(ligne)
	var ajout := W.bouton("Ajouter un joueur", func():
		Reseau.serveur.ajouter_virtuel("Joueur %d" % (_joueurs().size() + 1)), "BoutonPrincipal")
	ajout.disabled = liste.size() >= Reseau.max_joueurs()
	var hb := W.hbox()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_child(ajout)
	gauche.add_child(W.espace(0, 4))
	gauche.add_child(hb)
	h.add_child(W.cadre(gauche))

	var droite := W.vbox(16)
	droite.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	droite.add_child(Salon.reglages(m, Reseau.salon, true))
	h.add_child(droite)
	return h


static func _choisir_couleur(m, actuelle: int) -> void:
	var prises := {}
	for j in _joueurs():
		prises[int(j.c)] = j.pseudo
	var grille := GridContainer.new()
	grille.columns = 6
	grille.add_theme_constant_override("h_separation", 8)
	grille.add_theme_constant_override("v_separation", 8)
	var f: Control = m.modale("Couleur de %s" % W.pseudo_de(actuelle), grille, 520)
	for coul in Donnees.COULEURS:
		var c: int = coul.id
		var b := W.bouton("", func():
			var fiche = Reseau.serveur.fiche_de(actuelle)
			if fiche:
				Reseau.serveur.changer_couleur(fiche.peer, c)
			f.queue_free())
		b.custom_minimum_size = Vector2(70, 44)
		b.tooltip_text = coul.nom if not prises.has(c) else "%s : %s" % [coul.nom, prises[c]]
		var st := StyleBoxFlat.new()
		st.bg_color = Color(coul.hex) if not prises.has(c) or c == actuelle else Color(coul.hex).darkened(0.65)
		st.border_color = T.OR if c == actuelle else Color.BLACK
		st.set_border_width_all(3 if c == actuelle else 1)
		for e in ["normal", "pressed", "focus", "disabled"]:
			b.add_theme_stylebox_override(e, st)
		var survol := st.duplicate()
		survol.border_color = T.OR_CLAIR
		survol.set_border_width_all(3)
		b.add_theme_stylebox_override("hover", survol)
		b.disabled = prises.has(c) and c != actuelle
		grille.add_child(b)
	m.bouton_modale(f, "Annuler")


# ---------------------------------------------------------------- révélation : le tour de table

static func revelation(m) -> Control:
	var v := W.vbox(16)
	v.add_child(W.titre("Le tour de table", 30))
	var aide := W.paragraphe("Appelle chaque joueur à son tour et montre-lui ses quêtes, sans que les autres voient l’écran. Il peut changer ses quêtes autant de fois que la règle le permet.", "Doux")
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(aide)

	var grille := HFlowContainer.new()
	grille.alignment = FlowContainer.ALIGNMENT_CENTER
	grille.add_theme_constant_override("h_separation", 12)
	grille.add_theme_constant_override("v_separation", 12)
	var lus := 0
	for j in _joueurs():
		var c: int = j.c
		lus += int(j.lu)
		var b := W.bouton(("✓  " if j.lu else "") + j.pseudo, func(): montrer(m, c), "BoutonChoisi" if j.lu else "BoutonPrincipal", 17)
		b.icon = W.icone("sceau", 22, "#" + W.couleur(c).to_html(false))
		b.custom_minimum_size.x = 200
		b.tooltip_text = "Montrer ses quêtes à %s (%s)" % [j.pseudo, W.nom_couleur(c)]
		grille.add_child(b)
	v.add_child(W.cadre(grille))
	var p := W.label("%d / %d joueurs ont vu leurs quêtes" % [lus, _joueurs().size()], "Doux", 16)
	p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(p)

	var bas := W.hbox(12)
	bas.alignment = BoxContainer.ALIGNMENT_CENTER
	bas.add_child(W.bouton("Masquer toutes les quêtes" if tout_voir else "Vue animateur : tout afficher", func():
		tout_voir = not tout_voir
		m.rendre()))
	bas.add_child(W.bouton("Redistribuer", func():
		m.confirmer("Redistribuer ?", "Chaque joueur recevra de nouvelles quêtes.", "Redistribuer", func(): Reseau.hote("distribuer"))))
	bas.add_child(W.bouton("Annuler la partie", func():
		m.confirmer("Annuler la partie ?", "Les quêtes distribuées seront perdues.", "Annuler la partie", func(): Reseau.hote("annuler"), true), "BoutonDanger"))
	bas.add_child(W.bouton("Lancer la partie", func():
		if lus < _joueurs().size():
			m.confirmer("Lancer la partie ?", "Tous les joueurs n’ont pas encore vu leurs quêtes.", "Lancer quand même", func(): Reseau.hote("commencer"))
		else:
			Reseau.hote("commencer"), "BoutonPrincipal", 18))
	v.add_child(bas)
	if tout_voir:
		v.add_child(toutes_quetes(m, false))
	return v


## Montre les quêtes d'un seul joueur, en grand, pour qu'il les lise.
static func montrer(m, c: int) -> void:
	var corps := W.vbox(12)
	var avert := W.riche("[center]Écran réservé à %s. Les autres, détournez les yeux ![/center]" % W.bb_joueur(c), 18)
	corps.add_child(avert)
	var phase: String = Reseau.salon.get("phase", "")
	var quetes: Array = Reseau.serveur.quetes_de(c)
	for i in quetes.size():
		var pied: Control = null
		if phase == "revelation" and quetes[i].get("peut_changer", false):
			var h := W.hbox()
			h.alignment = BoxContainer.ALIGNMENT_END
			var index := i
			h.add_child(W.bouton(Salon.libelle_changer(quetes[i]), func():
				var f = Reseau.serveur.fiche_de(c)
				if f:
					Reseau.serveur.changer_quete(f.peer, index)
				_rafraichir_montre(m, c), "", 14))
			pied = h
		corps.add_child(W.carte_quete(quetes[i], pied))
	for o in Reseau.serveur.ordres_de(c):
		corps.add_child(_carte_ordre(o.texte))
	corps.custom_minimum_size.x = 760
	var f: Control = m.modale("Les quêtes de %s" % W.pseudo_de(c), corps, 820)
	f.set_meta("montre", c)
	m.bouton_modale(f, "C’est lu, cacher l’écran", func():
		var fiche = Reseau.serveur.fiche_de(c)
		if fiche and phase == "revelation":
			Reseau.serveur.marquer_lu(fiche.peer), "BoutonPrincipal")


static func _rafraichir_montre(m, c: int) -> void:
	for x in m.couche.get_children():
		if x.get_meta("montre", -1) == c:
			x.queue_free()
	montrer.call_deferred(m, c)


static func _carte_ordre(texte: String) -> Control:
	var ordre := W.vbox(4)
	var t := W.label("Ordre secret du destin", "Titre", 16)
	t.add_theme_color_override("font_color", T.ROUGE.lightened(0.2))
	ordre.add_child(t)
	ordre.add_child(W.riche(W.bb(texte)))
	return W.cadre(ordre, "Carte")


## Toutes les quêtes de tous les joueurs (vue animateur), une rangée par joueur.
static func toutes_quetes(m, compact := true) -> Control:
	var v := W.vbox(12)
	for j in _joueurs():
		var c: int = j.c
		var bloc := W.vbox(6)
		var tete := W.hbox(10)
		tete.add_child(W.pastille(c, 18))
		if j.elimine:
			tete.add_child(W.label(Reseau.infos_jeu().sorti, "Doux", 14))
		tete.add_child(W.espace(0, 0, true))
		var montre := W.bouton("Montrer", func(): montrer(m, c), "", 13)
		montre.tooltip_text = "Afficher en grand les quêtes de %s, pour lui seul" % j.pseudo
		tete.add_child(montre)
		bloc.add_child(tete)
		for q in Reseau.serveur.quetes_de(c):
			if compact:
				var texte := "[color=@sombre]%s · %s · %d pt%s[/color]  [b]%s[/b]\n" % ["Principale" if q.type == "principale" else "Secondaire",
					q.cat_nom, q.points, "s" if q.points > 1 else "", W.echappe(q.titre)]
				for o in q.objectifs:
					texte += "• " + W.bb(o) + "\n"
				bloc.add_child(W.riche(texte.strip_edges(), 15))
			else:
				bloc.add_child(W.carte_quete(q))
		for o in Reseau.serveur.ordres_de(c):
			bloc.add_child(W.riche("[color=#e0453a]Ordre secret :[/color] " + W.bb(o.texte), 15))
		v.add_child(W.cadre(bloc, "Carte"))
	return v


## Un ordre secret du destin vient de tomber : l'animateur le transmet discrètement.
static func annoncer_ordre(m, c: int, texte: String) -> void:
	var corps := W.vbox(12)
	corps.add_child(W.riche("[center]Ordre secret pour %s. Montre-le-lui discrètement.[/center]" % W.bb_joueur(c), 18))
	corps.add_child(W.riche("[center][b]%s[/b][/center]" % W.bb(texte), 22))
	var f: Control = m.modale("Ordre secret", corps, 640)
	m.bouton_modale(f, "Transmis", Callable(), "BoutonPrincipal")
