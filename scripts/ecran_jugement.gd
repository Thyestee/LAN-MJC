## Le Jugement : les quêtes sont révélées une par une, tout le monde vote ; puis le tableau d'honneur.
extends RefCounted

const T := preload("res://scripts/theme_jeu.gd")
const W := preload("res://scripts/widgets.gd")
const Fenetres := preload("res://scripts/fenetres.gd")


static func construire(m) -> Control:
	var j: Dictionary = Reseau.jugement
	var v := W.vbox(16)
	v.add_child(W.titre("Le Jugement", 32))
	if j.is_empty():
		v.add_child(W.label("Le tribunal s’installe…", "Doux"))
		return v
	if j.etape == "poignard":
		v.add_child(_poignard(m, j))
		return v

	var sous := W.label("Révélation %d sur %d" % [j.i + 1, j.n], "Doux", 16)
	sous.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sous)
	var tete := W.hbox()
	tete.alignment = BoxContainer.ALIGNMENT_CENTER
	tete.add_child(W.pastille(j.c, 30))
	v.add_child(tete)

	var corps := W.vbox(14)
	corps.custom_minimum_size.x = 780
	if not j.revele:
		var sceau := TextureRect.new()
		sceau.texture = W.icone("sceau", 120, "#9b1c1c")
		sceau.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		corps.add_child(sceau)
		var t := W.paragraphe("Le sceau est encore intact. Avant qu’il soit brisé, %s peut plaider sa cause… et les espions peuvent annoncer ce qu’ils ont deviné !" % W.pseudo_de(j.c), "Doux", 17)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		corps.add_child(t)
		if Reseau.est_hote():
			var h := W.hbox()
			h.alignment = BoxContainer.ALIGNMENT_CENTER
			h.add_child(W.bouton("Briser le sceau", func(): Reseau.hote("reveler"), "BoutonPrincipal", 20))
			corps.add_child(h)
	else:
		for k in j.quetes.size():
			corps.add_child(W.carte_quete(j.quetes[k], _votes(j, k)))
		corps.add_child(_bonus(j))
	var centre := CenterContainer.new()
	centre.add_child(corps)
	v.add_child(centre)

	if Reseau.est_hote():
		var nav := W.hbox(12)
		nav.alignment = BoxContainer.ALIGNMENT_CENTER
		var prec := W.bouton("◀ Précédent", func(): Reseau.hote("precedent"))
		prec.disabled = j.i == 0
		nav.add_child(prec)
		var suiv := W.bouton("Joueur suivant ▶" if j.i < j.n - 1 else "Le Poignard d’or ▶", func(): Reseau.hote("suivant"), "BoutonPrincipal", 18)
		suiv.disabled = not j.revele
		nav.add_child(suiv)
		v.add_child(nav)
	return v


static func _votes(j: Dictionary, k: int) -> Control:
	var v := W.vbox(6)
	var vote: Dictionary = j.votes[k]
	var mien = vote.detail.get(str(Reseau.moi.get("c", -1)))
	var h := W.hbox(10)
	var ok: bool = j.verdicts[k]
	var suivi: Dictionary = j.suivis[k] if j.get("suivis", []).size() > k else {}
	if suivi.get("tranchee", false):
		return _verifiee(v, k, ok, suivi)
	var verdict := W.label(("Verdict : accomplie ✓" if ok else "Verdict : échouée ✗") if vote.oui + vote.non > 0 else "En attente des votes", "Titre", 17)
	verdict.add_theme_color_override("font_color", (T.VERT if ok else T.ROUGE) if vote.oui + vote.non > 0 else T.TEXTE_DOUX)
	h.add_child(verdict)
	h.add_child(W.espace(0, 0, true))
	if Reseau.animateur:
		var index := k
		var tranche = vote.detail.get("mj")
		h.add_child(W.bouton("Accomplie", func(): Reseau.serveur.verdict_animateur(index, true), "BoutonChoisi" if tranche == true else "", 14))
		h.add_child(W.bouton("Échouée", func(): Reseau.serveur.verdict_animateur(index, false), "BoutonDanger" if tranche == false else "", 14))
		v.add_child(h)
		if j.get("dettes", []).size() > k and j.dettes[k] > 0:
			v.add_child(_debiteur(j, k))
		return v
	elif Reseau.moi.has("c"):
		var index := k
		h.add_child(W.bouton("Accomplie (%d)" % vote.oui, func():
			Reseau.demander("s_voter", [index, true]), "BoutonChoisi" if mien == true else "", 14))
		h.add_child(W.bouton("Échouée (%d)" % vote.non, func():
			Reseau.demander("s_voter", [index, false]), "BoutonDanger" if mien == false else "", 14))
	else:
		h.add_child(W.label("Pour : %d · Contre : %d" % [vote.oui, vote.non], "", 15))
	v.add_child(h)
	if not suivi.is_empty():
		var note := W.hbox(10)
		note.add_child(W.label("%s : %d / %d. %s" % [suivi.get("quoi", "Relevé en jeu"), suivi.fait, suivi.but, "Résultat contesté : votez." if suivi.contestee else "Le reste se juge ici : votez."], "Doux", 14))
		if suivi.contestee and Reseau.est_hote():
			note.add_child(W.bouton("Garder l’avis du jeu", func(): Reseau.hote("contester", k), "", 12))
		v.add_child(note)
	var pour := []
	var contre := []
	for c in vote.detail:
		(pour if vote.detail[c] else contre).append(W.nom_couleur(int(c)))
	if not pour.is_empty() or not contre.is_empty():
		v.add_child(W.label("Pour : %s   ·   Contre : %s" % [", ".join(pour) if pour else "—", ", ".join(contre) if contre else "—"], "Doux", 13))
	if j.get("dettes", []).size() > k and j.dettes[k] > 0:
		v.add_child(_debiteur(j, k))
	return v


# SpeedRunners : le jeu a parlé, on ne vote pas. L’hôte peut contester si le suivi s’est trompé.
static func _verifiee(v: VBoxContainer, k: int, ok: bool, s: Dictionary) -> Control:
	var h := W.hbox(10)
	var l := W.label("%s  (%d / %d)" % ["Vérifiée par le jeu : accomplie ✓" if ok else "Vérifiée par le jeu : échouée ✗", s.fait, s.but], "Titre", 17)
	l.add_theme_color_override("font_color", T.VERT if ok else T.ROUGE)
	h.add_child(l)
	h.add_child(W.espace(0, 0, true))
	if Reseau.est_hote():
		var b := W.bouton("Contester", func(): Reseau.hote("contester", k), "", 13)
		b.tooltip_text = "Le suivi s’est trompé ? Tout le monde votera à la place."
		h.add_child(b)
	v.add_child(h)
	return v


# Quête à dette (L’Usurier) : le créancier dit à qui il a prêté ; si la quête échoue, le débiteur perd des points.
static func _debiteur(j: Dictionary, k: int) -> Control:
	var v := W.vbox(6)
	var pts: int = j.dettes[k]
	var choisi: int = j.debiteurs[k] if j.get("debiteurs", []).size() > k else -1
	var ok: bool = j.verdicts[k]
	var texte := "Débiteur : [b]personne n’a été désigné[/b]" if choisi < 0 else "Débiteur : %s" % W.bb_joueur(choisi)
	if choisi >= 0:
		texte += ("   ·   [color=#6fd65a]dette remboursée[/color]" if ok else "   ·   [color=#e0453a]dette impayée : −%d pts pour le débiteur[/color]" % pts)
	v.add_child(W.riche(texte, 15))
	var createur: bool = Reseau.moi.get("c", -1) == j.c and not Reseau.animateur
	if not (createur or Reseau.est_hote()):
		return v
	v.add_child(W.label(("À qui as-tu prêté ?" if createur else "Qui doit de l’or à %s ?" % W.pseudo_de(j.c)) + " Si la quête échoue, le débiteur perd %d points." % pts, "Doux", 13))
	var grille := HFlowContainer.new()
	grille.add_theme_constant_override("h_separation", 6)
	grille.add_theme_constant_override("v_separation", 6)
	var index := k
	for jo in Reseau.salon.get("joueurs", []):
		var c: int = jo.c
		if c == j.c or c < 0:
			continue
		var cible := -1 if c == choisi else c
		var b := W.bouton(jo.pseudo, func():
			if createur:
				Reseau.demander("s_debiteur", [index, cible])
			else:
				Reseau.hote("debiteur", [index, cible]), "BoutonChoisi" if c == choisi else "", 13)
		b.icon = W.icone("crane", 16, "#" + W.couleur(c).to_html(false))
		b.tooltip_text = "Désigner %s comme débiteur (cliquer à nouveau pour annuler)" % W.nom_couleur(c)
		grille.add_child(b)
	v.add_child(grille)
	return v


static func _bonus(j: Dictionary) -> Control:
	var h := W.hbox(14)
	if Reseau.est_hote():
		var vic := CheckBox.new()
		vic.text = "Vainqueur de la partie (+1)"
		vic.button_pressed = j.victoire
		vic.toggled.connect(func(_b): Reseau.hote("victoire"))
		h.add_child(vic)
		h.add_child(W.espace(10, 0))
		h.add_child(W.label("Points bonus du destin :", "", 16))
		h.add_child(W.bouton("−", func(): Reseau.hote("bonus", -1), "", 16))
		h.add_child(W.label(str(j.bonus), "Titre", 20))
		h.add_child(W.bouton("+", func(): Reseau.hote("bonus", 1), "", 16))
	else:
		h.add_child(W.label("Vainqueur : %s   ·   Bonus du destin : %d" % ["oui" if j.victoire else "non", j.bonus], "", 16))
	var impayes: Array = j.get("impayes", [])
	if not impayes.is_empty():
		var du := 0
		for d in impayes:
			du += d.points
		var l := W.label("Dettes impayées : −%d" % du, "", 16)
		l.add_theme_color_override("font_color", T.ROUGE.lightened(0.25))
		l.tooltip_text = ", ".join(impayes.map(func(d): return "%s (%s)" % [d.titre, W.nom_couleur(d.c)]))
		h.add_child(W.espace(10, 0))
		h.add_child(l)
	h.add_child(W.espace(0, 0, true))
	h.add_child(W.label("Total : %d pts" % j.total, "Titre", 22))
	return W.cadre(h, "Carte")


static func _poignard(m, j: Dictionary) -> Control:
	var v := W.vbox(14)
	v.add_child(W.titre("Le Poignard d’or", 26))
	var t := W.paragraphe(("Avec l’avis de la tablée, désigne " if Reseau.animateur else "Votez pour ") + "la plus belle trahison ou la manigance la plus réussie de la partie. Le lauréat gagne 1 point (en cas d’égalité, tous les ex æquo).", "Doux")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var mien = j.votes.get("mj") if Reseau.animateur else j.votes.get(str(Reseau.moi.get("c", -1)))
	var grille := HFlowContainer.new()
	grille.alignment = FlowContainer.ALIGNMENT_CENTER
	grille.add_theme_constant_override("h_separation", 10)
	grille.add_theme_constant_override("v_separation", 10)
	for jo in Reseau.salon.get("joueurs", []):
		var c: int = jo.c
		var n: int = j.decompte.get(c, 0)
		var gagnant: bool = j.gagnants.has(c)
		var b := W.bouton("%s%s  (%d)" % ["♛ " if gagnant else "", jo.pseudo, n], func():
			if Reseau.animateur:
				Reseau.serveur.poignard_animateur(c)
			else:
				Reseau.demander("s_poignard", [c]), "BoutonChoisi" if mien == c else ("BoutonPrincipal" if gagnant else ""), 15)
		b.icon = W.icone("dague", 20, "#" + W.couleur(c).to_html(false))
		b.disabled = not Reseau.animateur and (not Reseau.moi.has("c") or c == Reseau.moi.get("c", -1))
		grille.add_child(b)
	v.add_child(grille)
	if Reseau.est_hote():
		var nav := W.hbox(12)
		nav.alignment = BoxContainer.ALIGNMENT_CENTER
		nav.add_child(W.bouton("◀ Précédent", func(): Reseau.hote("precedent")))
		nav.add_child(W.bouton("Proclamer les résultats", func():
			Reseau.hote("proclamer"), "BoutonPrincipal", 20))
		v.add_child(nav)
	else:
		v.add_child(W.label("L’hôte proclamera les résultats quand tout le monde aura voté.", "Doux", 15))
	return W.cadre(v)


static func resultats(m) -> Control:
	var res: Dictionary = Reseau.resultats
	var v := W.vbox(16)
	v.add_child(W.titre("Le Tableau d’honneur", 32))
	var lignes: Array = res.get("lignes", [])
	if lignes.is_empty():
		return v
	var grille := GridContainer.new()
	grille.columns = 7
	grille.add_theme_constant_override("h_separation", 22)
	grille.add_theme_constant_override("v_separation", 12)
	for entete in ["Rang", "Joueur", "Quêtes", "Victoire", "Bonus", "Poignard", "Total"]:
		grille.add_child(W.label(entete, "Titre", 16))
	var rang := 0
	var precedent := -999
	for i in lignes.size():
		var l: Dictionary = lignes[i]
		if l.total != precedent:
			rang = i + 1
			precedent = l.total
		var r := W.hbox(4)
		if rang == 1:
			var tr := TextureRect.new()
			tr.texture = W.icone("couronne", 22)
			r.add_child(tr)
		r.add_child(W.label(str(rang), "Titre", 20))
		grille.add_child(r)
		var p := W.hbox(6)
		p.add_child(W.pastille(l.c, 17, false))
		p.add_child(W.label(l.pseudo, "", 17))
		grille.add_child(p)
		var q := ""
		for x in l.quetes:
			q += ("[color=#6fd65a]✓[/color] " if x.ok else "[color=#e0453a]✗[/color] ") + W.echappe(x.titre) + "\n"
		for d in l.get("dettes", []):
			q += "[color=#e0453a]−%d[/color] Dette impayée envers %s\n" % [d.points, W.bb_joueur(d.c)]
		var rq := W.riche(q.strip_edges(), 15)
		rq.custom_minimum_size.x = 280
		grille.add_child(rq)
		grille.add_child(W.label("+1" if l.victoire else "—", "", 17))
		grille.add_child(W.label(("%+d" % l.bonus) if l.bonus != 0 else "—", "", 17))
		grille.add_child(W.label("+1" if l.poignard else "—", "", 17))
		grille.add_child(W.label(str(l.total), "Titre", 24))
	var centre := CenterContainer.new()
	centre.add_child(W.cadre(grille))
	v.add_child(centre)
	var bas := W.hbox(12)
	bas.alignment = BoxContainer.ALIGNMENT_CENTER
	bas.add_child(W.bouton("Panthéon de la LAN", func(): Fenetres.pantheon(m)))
	if Reseau.est_hote():
		bas.add_child(W.bouton("Nouvelle partie", func(): Reseau.hote("nouvelle"), "BoutonPrincipal", 18))
	else:
		bas.add_child(W.label("L’hôte relancera une partie depuis le salon.", "Doux", 15))
	v.add_child(bas)
	return v
