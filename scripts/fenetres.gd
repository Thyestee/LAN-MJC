## Fenêtres : règles, Panthéon de la LAN, grimoire des quêtes (hôte).
extends RefCounted

const T := preload("res://scripts/theme_jeu.gd")
const W := preload("res://scripts/widgets.gd")
const Donnees := preload("res://scripts/donnees.gd")

const REGLES := """[font_size=21][color=@or]Le principe[/color][/font_size]
Chaque joueur reçoit en secret une [b]quête principale[/b] ({CATEGORIES}) et, si l’hôte l’a choisi, une [b]quête secondaire[/b] (un défi). Vous jouez à {JEU} comme d’habitude… ou presque. À la fin, le Jugement révèle toutes les quêtes et attribue les points.

[font_size=21][color=@or]Mise en place[/color][/font_size]
{MISE_EN_PLACE}

[font_size=21][color=@or]Le niveau[/color][/font_size]
Dans le salon, chacun indique son niveau à ce jeu : [b]Débutant[/b], [b]Confirmé[/b] ou [b]Expert[/b]. Les objectifs de ses quêtes s’y adaptent, mais elles rapportent autant de points. Un pacte entre deux joueurs se joue au niveau du moins expérimenté. LAN MJC retient ton niveau pour chaque jeu.

[font_size=21][color=@or]Pendant la partie[/color][/font_size]
• Tes quêtes restent affichées : reviens sur LAN MJC (Alt+Tab) pour les relire.
• Les coups du destin s’affichent en grand sur tous les écrans, avec une notification sonore (volume réglable avec le bouton « Son », en haut à droite). Certains visent un joueur, d’autres lui envoient un ordre secret.
• Les points bonus gagnés pendant la partie sont comptés au Jugement.
{NOTES}

[font_size=21][color=@or]Le Jugement[/color][/font_size]
Quand la partie est finie, l’hôte ouvre le Jugement. Les sceaux sont brisés un par un et chaque joueur vote « Accomplie » ou « Échouée » pour chaque quête (à égalité, la quête est accomplie).{SUIVI}
Points : la valeur de chaque quête accomplie, +1 pour les vainqueurs de la partie, les bonus du destin, et +1 pour le [b]Poignard d’or[/b] (la plus belle trahison, élue par tous).{DETTE} Les points s’accumulent de partie en partie, tous jeux confondus, dans le Panthéon de la LAN.

[font_size=21][color=@or]Code d’honneur[/color][/font_size]
• Mentir est permis. Montrer sa quête aussi… à tes risques et périls.
• On ne regarde pas l’écran des autres, sauf quand une quête demande un témoin.
• En cas de litige, l’hôte tranche.
• Ce qui se passe à la LAN reste à la LAN."""


static func regles(m) -> void:
	var infos := Reseau.infos_jeu()
	var cats := Donnees.categories(Reseau.jeu())
	var noms := []
	for c in cats:
		if c != "defi":
			noms.append(cats[c].nom.to_lower())
	var texte := REGLES.replace("{CATEGORIES}", ", ".join(noms)).replace("{JEU}", infos.nom) \
		.replace("{MISE_EN_PLACE}", infos.mise_en_place).replace("{NOTES}", infos.notes) \
		.replace("{SUIVI}", " Celles que le jeu a vérifiées ne se votent pas, sauf si l’hôte conteste le résultat." if Reseau.jeu() == "speed" else "") \
		.replace("{DETTE}", " Un joueur qui n’a pas remboursé L’Usurier perd 2 points." if Reseau.jeu() == "wc3" else "")
	var corps := W.riche(texte, 17)
	corps.custom_minimum_size.x = 760
	var f: Control = m.modale("Les règles  ·  " + infos.nom, corps, 820)
	m.bouton_modale(f, "Fermer", Callable(), "BoutonPrincipal")


static func pantheon(m) -> void:
	var donnees: Dictionary = Reseau.pantheon
	var historique: Array = Reseau.salon.get("historique", [])
	if not Reseau.en_ligne:
		var cfg := ConfigFile.new()
		if cfg.load("user://hote.cfg") == OK:
			donnees = cfg.get_value("hote", "pantheon", {})
			historique = cfg.get_value("hote", "historique", [])
	var corps := W.vbox(12)
	var entrees := donnees.values()
	entrees.sort_custom(func(a, b): return a.points > b.points)
	if entrees.is_empty():
		var l := W.paragraphe("Aucune partie jugée pour l’instant. Le Panthéon est tenu par le PC qui héberge : les points s’y accumulent de partie en partie.", "Doux")
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		corps.add_child(l)
	else:
		var g := GridContainer.new()
		g.columns = 7
		g.add_theme_constant_override("h_separation", 20)
		g.add_theme_constant_override("v_separation", 8)
		for e in ["Rang", "Joueur", "Points", "Parties", "Quêtes", "Victoires", "Poignards"]:
			g.add_child(W.label(e, "Titre", 15))
		var rang := 0
		var prec := -999
		for i in entrees.size():
			var p: Dictionary = entrees[i]
			if p.points != prec:
				rang = i + 1
				prec = p.points
			var r := W.label(str(rang), "Titre", 18)
			if rang <= 3:
				r.add_theme_color_override("font_color", [T.OR_CLAIR, Color("d9dde3"), Color("d08a4a")][rang - 1])
			g.add_child(r)
			g.add_child(W.label(p.pseudo, "", 17))
			g.add_child(W.label(str(p.points), "Titre", 18))
			for k in ["parties", "quetes", "victoires", "poignards"]:
				g.add_child(W.label(str(p.get(k, 0)), "", 16))
		corps.add_child(g)
	if not historique.is_empty():
		corps.add_child(W.separateur())
		corps.add_child(W.label("Dernières parties", "Titre", 18))
		for h in historique.slice(0, 8):
			var l: Array = h.get("lignes", [])
			var premier: String = l[0].pseudo if l else "?"
			var pts: int = l[0].total if l else 0
			corps.add_child(W.label("%s  ·  %s  ·  %s  ·  vainqueur du Jugement : %s (%d pts)" % [Donnees.jeu(h.get("jeu", Donnees.JEU_DEFAUT)).nom, str(h.date).replace("T", " à ").left(19), W.Orbe._format(h.duree), premier, pts], "Doux", 15))
	var f: Control = m.modale("Le Panthéon de la LAN", corps, 760)
	if Reseau.est_hote() and not entrees.is_empty():
		m.bouton_modale(f, "Effacer le Panthéon", func():
			m.confirmer("Effacer le Panthéon ?", "Tous les points cumulés et l’historique des parties seront perdus.", "Effacer", func(): Reseau.serveur.effacer_pantheon(), true), "BoutonDanger")
	m.bouton_modale(f, "Fermer", Callable(), "BoutonPrincipal")


## Grimoire (hôte) : activer ou désactiver des quêtes, par exemple celles qui ne vont pas avec vos cartes.
static func grimoire(m) -> void:
	if not Reseau.est_hote():
		return
	var off: Array = Reseau.serveur.off.duplicate()
	var corps := W.vbox(6)
	var cases := []
	var note := W.paragraphe("Décoche les quêtes qui ne vous conviennent pas. Les objectifs sont donnés ici au niveau Confirmé. Au moins 8 quêtes principales et 8 défis (et au moins autant que de joueurs) doivent rester actifs : sinon on pourrait deviner les quêtes des autres.", "Doux", 15)
	corps.add_child(note)
	var cats := Donnees.categories(Reseau.jeu())
	for cat in cats:
		corps.add_child(W.label(cats[cat].nom, "Titre", 20))
		for q in Donnees.quetes(Reseau.jeu()):
			if q.cat != cat:
				continue
			var ligne := W.hbox(10)
			var c := CheckBox.new()
			c.button_pressed = not off.has(q.id)
			c.set_meta("id", q.id)
			cases.append(c)
			ligne.add_child(c)
			var texte := "[b]%s[/b]  [color=@sombre]%d pt%s%s[/color]\n[color=@doux]%s[/color]" % [W.echappe(q.titre), q.points,
				"s" if q.points > 1 else "", " · en duo" if q.get("duo", false) else "",
				W.echappe(" / ".join(Donnees.objectifs(q, Donnees.NIVEAU_DEFAUT)).replace("{A}", "‹joueur A›").replace("{B}", "‹joueur B›").replace("{P}", "‹partenaire›"))]
			ligne.add_child(W.riche(texte, 15))
			corps.add_child(ligne)
		corps.add_child(W.espace(0, 6))
	corps.custom_minimum_size.x = 780
	var f: Control = m.modale("Le Grimoire  ·  " + Reseau.infos_jeu().nom, corps, 840)
	m.bouton_modale(f, "Annuler")
	m.bouton_modale(f, "Tout activer", func(): Reseau.hote("grimoire", []))
	m.bouton_modale(f, "Valider", func():
		var nouveau := []
		for c in cases:
			if not c.button_pressed:
				nouveau.append(c.get_meta("id"))
		Reseau.hote("grimoire", nouveau), "BoutonPrincipal")
