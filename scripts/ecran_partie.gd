## Pendant la partie : révélation des quêtes (chacun sur son écran), puis le jeu avec l'horloge et le destin.
extends RefCounted

const T := preload("res://scripts/theme_jeu.gd")
const W := preload("res://scripts/widgets.gd")
const Salon := preload("res://scripts/ecran_salon.gd")
const Animateur := preload("res://scripts/ecran_animateur.gd")


static func _mes_quetes(avec_changement: bool) -> Control:
	var v := W.vbox(12)
	if not Reseau.moi.has("c"):
		var l := W.paragraphe("Tu arbitres cette partie sans jouer : tu ne connais aucune quête. Le secret est bien gardé, même de toi.", "Doux")
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(W.cadre(l, "Carte"))
		return v
	for i in Reseau.mes_quetes.size():
		var q: Dictionary = Reseau.mes_quetes[i]
		var pied: Control = null
		if avec_changement and q.get("peut_changer", false):
			var h := W.hbox()
			h.alignment = BoxContainer.ALIGNMENT_END
			var index := i
			h.add_child(W.bouton(Salon.libelle_changer(q), func():
				Reseau.demander("s_changer", [index]), "", 14))
			pied = h
		elif not avec_changement and not q.get("regle", {}).is_empty():
			pied = _avancement(q, i)
		v.add_child(W.carte_quete(q, pied))
	for o in Reseau.mes_ordres:
		var ordre := W.vbox(4)
		var t := W.label("Ordre secret du destin", "Titre", 16)
		t.add_theme_color_override("font_color", T.ROUGE.lightened(0.2))
		ordre.add_child(t)
		ordre.add_child(W.riche(W.bb(o.texte)))
		v.add_child(W.cadre(ordre, "Carte"))
	return v


static func revelation(m) -> Control:
	var s: Dictionary = Reseau.salon
	var joueurs: Array = s.get("joueurs", [])
	var lus := joueurs.filter(func(j): return j.lu).size()
	var v := W.vbox(16)
	var tete := W.vbox(4)
	tete.add_child(W.titre("Tes quêtes secrètes", 30))
	var aide := W.paragraphe("Lis-les sans les montrer à personne. Tu pourras les relire ici pendant toute la partie.", "Doux")
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tete.add_child(aide)
	v.add_child(tete)
	var centre := CenterContainer.new()
	var quetes := _mes_quetes(true)
	quetes.custom_minimum_size.x = 760
	centre.add_child(quetes)
	v.add_child(centre)

	var bas := W.vbox(10)
	var moi_lu := false
	for j in joueurs:
		if j.c == Reseau.moi.get("c", -1):
			moi_lu = j.lu
	if Reseau.moi.has("c"):
		var b := W.bouton("J’ai lu mes quêtes" if not moi_lu else "Quêtes lues ✓", func():
			Reseau.demander("s_lu"), "BoutonPrincipal", 18)
		b.disabled = moi_lu
		var hb := W.hbox()
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.add_child(b)
		bas.add_child(hb)
	var p := W.label("%d / %d joueurs ont lu leurs quêtes" % [lus, joueurs.size()], "Doux", 16)
	p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bas.add_child(p)
	var sceaux := HFlowContainer.new()
	sceaux.alignment = FlowContainer.ALIGNMENT_CENTER
	sceaux.add_theme_constant_override("h_separation", 18)
	for j in joueurs:
		var e := W.hbox(4)
		e.add_child(W.pastille(j.c, 15))
		e.add_child(W.label("✓" if j.lu else "…", "Titre" if j.lu else "Doux", 15))
		sceaux.add_child(e)
	bas.add_child(sceaux)
	if Reseau.est_hote():
		var hh := W.hbox(12)
		hh.alignment = BoxContainer.ALIGNMENT_CENTER
		hh.add_child(W.bouton("Annuler la partie", func():
			m.confirmer("Annuler la partie ?", "Les quêtes distribuées seront perdues et tout le monde reviendra au salon.", "Annuler la partie", func(): Reseau.hote("annuler"), true), "BoutonDanger"))
		hh.add_child(W.bouton("Redistribuer", func():
			m.confirmer("Redistribuer ?", "Chaque joueur recevra de nouvelles quêtes.", "Redistribuer", func(): Reseau.hote("distribuer"))))
		hh.add_child(W.bouton("Lancer la partie", func():
			if lus < joueurs.size():
				m.confirmer("Lancer la partie ?", "Tout le monde n’a pas encore lu ses quêtes.", "Lancer quand même", func(): Reseau.hote("commencer"))
			else:
				Reseau.hote("commencer"), "BoutonPrincipal", 18))
		bas.add_child(hh)
	else:
		var att := W.label("L’hôte lancera la partie quand tout le monde aura lu.", "Doux", 15)
		att.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bas.add_child(att)
	v.add_child(W.cadre(bas))
	return v


static func jeu(m) -> Control:
	var s: Dictionary = Reseau.salon
	var h := W.hbox(18)

	# Colonne de gauche : l'orbe du temps et le destin.
	var gauche := W.vbox(16)
	gauche.custom_minimum_size.x = 280
	var horloge := W.vbox(10)
	horloge.add_child(W.titre("Le temps", 22))
	var orbe := W.Orbe.new()
	orbe.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	horloge.add_child(orbe)
	m.a_jour.append(func():
		orbe.temps_ms = Reseau.temps()
		orbe.queue_redraw())
	if Reseau.est_hote():
		var hb := W.hbox(8)
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		var marche := Reseau.horloge_en_marche()
		hb.add_child(W.bouton("Pause" if marche else ("Reprendre" if Reseau.temps() > 0 else "Lancer l’horloge"), func(): Reseau.hote("horloge"), "BoutonPrincipal"))
		hb.add_child(W.bouton("↺", func():
			m.confirmer("Remettre à zéro ?", "L’horloge repart de 00:00.", "Remettre à zéro", func(): Reseau.hote("horloge_zero")), "", 16))
		horloge.add_child(hb)
		if not marche and Reseau.temps() == 0:
			var a := W.paragraphe(Reseau.infos_jeu().horloge, "Doux", 14)
			a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			horloge.add_child(a)
	elif not Reseau.horloge_en_marche():
		var a := W.label("Horloge en pause", "Doux", 14)
		a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		horloge.add_child(a)
	gauche.add_child(W.cadre(horloge))
	if Suivi.possible():
		gauche.add_child(_suivi(m))
	gauche.add_child(_destin(m, s))
	h.add_child(gauche)

	# Centre : mes quêtes.
	var centre := W.vbox(12)
	centre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	centre.size_flags_stretch_ratio = 1.6
	if Reseau.animateur:
		centre.add_child(W.titre("Les quêtes de tous", 24))
		centre.add_child(Animateur.toutes_quetes(m))
	else:
		centre.add_child(W.titre("Tes quêtes", 24))
		centre.add_child(_mes_quetes(false))
	h.add_child(centre)

	# Droite : joueurs et chroniques.
	var droite := W.vbox(16)
	droite.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	droite.add_child(_liste_joueurs(s))
	droite.add_child(_chroniques())
	if Reseau.est_hote():
		var fin := W.vbox(8)
		fin.add_child(W.bouton("Fin de la partie : le Jugement", func():
			m.confirmer("La partie est terminée ?", "Toutes les quêtes vont être révélées, une par une, devant tous les joueurs.", "Ouvrir le Jugement", func(): Reseau.hote("jugement")), "BoutonPrincipal", 17))
		fin.add_child(W.bouton("Annuler la partie", func():
			m.confirmer("Annuler la partie ?", "Personne ne marquera de points et tout le monde reviendra au salon.", "Annuler la partie", func(): Reseau.hote("annuler"), true), "BoutonDanger", 14))
		droite.add_child(W.cadre(fin))
	h.add_child(droite)
	return h


static func _destin(m, s: Dictionary) -> Control:
	var v := W.vbox(10)
	v.add_child(W.titre("Coups du destin", 22))
	var actif: Dictionary = s.get("actif", {})
	if not actif.is_empty():
		var a := W.vbox(4)
		a.add_child(W.label(actif.titre, "Titre", 18))
		a.add_child(W.riche(W.bb(actif.texte), 15))
		var reste := W.label("", "", 16)
		reste.add_theme_color_override("font_color", T.OR_CLAIR)
		a.add_child(reste)
		var fin: int = actif.fin
		m.a_jour.append(func(): reste.text = "Reste : " + W.Orbe._format(maxi(0, fin - Reseau.temps())))
		v.add_child(W.cadre(a, "Carte"))
	var o: Dictionary = s.get("options", {})
	if o.get("destin", "normal") == "aucun":
		v.add_child(W.label("Désactivés pour cette partie.", "Doux", 15))
	else:
		var barre := ProgressBar.new()
		barre.show_percentage = false
		barre.custom_minimum_size.y = 12
		var fond := StyleBoxFlat.new()
		fond.bg_color = Color(0, 0, 0, 0.6)
		fond.border_color = T.METAL[2]
		fond.set_border_width_all(1)
		var plein := StyleBoxFlat.new()
		plein.bg_color = Color("8e1c1c") if T.STYLE == "pierre" else T.METAL[1]
		barre.add_theme_stylebox_override("background", fond)
		barre.add_theme_stylebox_override("fill", plein)
		var base: int = s.get("destin_base", 0)
		var prochain: int = s.get("destin_prochain", -1)
		m.a_jour.append(func():
			barre.value = 0.0 if prochain <= base else clampf(float(Reseau.temps() - base) / float(prochain - base), 0.0, 1.0) * 100.0)
		v.add_child(W.label("Le destin se prépare…", "Doux", 14))
		v.add_child(barre)
	if Reseau.est_hote():
		v.add_child(Salon.choix_destin(o.get("destin", "normal")))
		var b := W.bouton("Provoquer le destin", func(): Reseau.hote("destin"))
		b.disabled = not actif.is_empty()
		v.add_child(b)
	return W.cadre(v)


static func _liste_joueurs(s: Dictionary) -> Control:
	var v := W.vbox(6)
	v.add_child(W.titre("Les joueurs", 22))
	for j in s.get("joueurs", []):
		var ligne := W.hbox(8)
		var p := W.pastille(j.c, 16)
		if j.elimine:
			p.modulate = Color(1, 1, 1, 0.45)
		ligne.add_child(p)
		if not j.connecte:
			ligne.add_child(W.label("déconnecté", "Doux", 13))
		ligne.add_child(W.espace(0, 0, true))
		if j.elimine:
			var tr := TextureRect.new()
			tr.texture = W.icone("crane", 20, "#c9c2b0")
			tr.tooltip_text = Reseau.infos_jeu().sorti.capitalize()
			ligne.add_child(tr)
		if Reseau.est_hote():
			var c: int = j.c
			ligne.add_child(W.bouton("Revenu" if j.elimine else Reseau.infos_jeu().sortir, func(): Reseau.hote("eliminer", c), "", 12))
		v.add_child(ligne)
	return W.cadre(v)


static func _chroniques() -> Control:
	var v := W.vbox(8)
	v.add_child(W.titre("Chroniques", 22))
	if Reseau.journal.is_empty():
		v.add_child(W.label("Rien encore. Le destin attend son heure.", "Doux", 15))
	for ev in Reseau.journal.slice(0, 12):
		var t := W.Orbe._format(ev.t)
		if ev.type == "debut":
			v.add_child(W.riche("[color=@sombre]%s[/color]  [b][color=@or]%s[/color][/b]\n%s" % [t, W.echappe(ev.titre), W.bb(ev.texte)], 15))
		else:
			v.add_child(W.riche("[color=@sombre]%s[/color]  [i][color=@doux]%s[/color][/i]" % [t, W.bb(ev.texte)], 14))
	return W.cadre(v)


# ---------------------------------------------------------------- suivi de SpeedRunners

static func _avancement(q: Dictionary, i: int) -> Control:
	var r: Dictionary = Suivi.resultat(i)
	var l := W.label("", "", 15)
	if r.is_empty():
		return l
	var suite := "%s : %d / %d" % [q.regle.get("quoi", "En jeu"), r.fait, r.but]
	if r.etat == "reussie":
		suite += "  ✓" if q.regle.mixte else "  ✓  accomplie"
	elif r.etat == "ratee":
		suite += "  ✗  ratée"
	l.text = suite + ("  ·  le reste au Jugement" if q.regle.mixte else "")
	l.add_theme_color_override("font_color", {"reussie": T.VERT, "ratee": T.ROUGE.lightened(0.2)}.get(r.etat, T.OR_CLAIR))
	return l


## Choix de sa case, réglages de l’overlay et état de la lecture.
static func _suivi(m) -> Control:
	var v := W.vbox(8)
	v.add_child(W.titre("Suivi en jeu", 22))
	v.add_child(W.paragraphe("Ta place dans le bandeau en haut de SpeedRunners :", "Doux", 14))
	var occupants := {}
	for j in Reseau.salon.get("joueurs", []):
		if j.get("case", -1) >= 0:
			occupants[j.case] = j.c
	var mienne: int = Suivi.case_de(Reseau.moi.get("c", -1))
	var cases := W.hbox(6)
	for n in 4:
		var place := n
		var b := W.bouton(str(n + 1), func(): Reseau.demander("s_case", [place]), "BoutonChoisi" if n == mienne else "", 17)
		b.name = "case_%d" % n
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if occupants.has(n):
			b.icon = W.icone("roue", 14, "#" + W.couleur(occupants[n]).to_html(false))
			b.tooltip_text = "%s (%s)" % [W.pseudo_de(occupants[n]), W.nom_couleur(occupants[n])]
		cases.add_child(b)
	v.add_child(cases)
	v.add_child(W.bouton("Je ne cours pas", func(): Reseau.demander("s_case", [-1]), "BoutonChoisi" if mienne < 0 else "", 13))
	var etat := W.paragraphe("", "Doux", 13)
	v.add_child(etat)
	m.a_jour.append(func():
		var vu: bool = Suivi.bandeau_vu >= 0 and Time.get_ticks_msec() - Suivi.bandeau_vu < 3000
		etat.text = ("Bandeau : lu ✓" if vu else "Bandeau : pas à l’écran") + "\n" + _etat_compteurs())
	v.add_child(W.separateur())
	v.add_child(W.label("Overlay", "Titre", 16))
	var modes := W.hbox(4)
	for x in [["complet", "Complet"], ["discret", "Discret"], ["masque", "Masqué"]]:
		var id: String = x[0]
		var b := W.bouton(x[1], func(): Suivi.regler("mode", id), "BoutonChoisi" if Suivi.mode == id else "", 12)
		b.name = "overlay_" + id
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		modes.add_child(b)
	v.add_child(modes)
	v.add_child(W.paragraphe("« Discret » n’affiche que l’avancement : tes voisins n’apprennent rien.", "Doux", 12))
	var coins := W.hbox(4)
	for x in [[0, "↖"], [1, "↗"], [2, "↙"], [3, "↘"]]:
		var c: int = x[0]
		var b := W.bouton(x[1], func(): Suivi.regler("coin", c), "BoutonChoisi" if Suivi.coin == c else "", 15)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		coins.add_child(b)
	v.add_child(coins)
	if DisplayServer.get_screen_count() > 1:
		var ecrans := W.hbox(4)
		var actuel: int = Suivi.ecran if Suivi.ecran >= 0 else DisplayServer.get_primary_screen()
		for n in DisplayServer.get_screen_count():
			var e := n
			var b := W.bouton("Écran %d" % (n + 1), func(): Suivi.regler("ecran", e), "BoutonChoisi" if n == actuel else "", 12)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ecrans.add_child(b)
		v.add_child(ecrans)
	return W.cadre(v)


static func _etat_compteurs() -> String:
	if Suivi.compteurs.chemin == "":
		return "Compteurs Steam : introuvables. Lance SpeedRunners une fois."
	if Suivi.dernier_releve == "":
		return "Compteurs Steam : attendus à la fin du match"
	return "Compteurs Steam : reçus à %s ✓" % Suivi.dernier_releve
