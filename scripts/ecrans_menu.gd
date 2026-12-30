## Écrans hors ligne : accueil (héberger ou rejoindre), recherche des salons, connexion en cours.
extends RefCounted

const T := preload("res://scripts/theme_jeu.gd")
const W := preload("res://scripts/widgets.gd")
const Donnees := preload("res://scripts/donnees.gd")
const Serveur := preload("res://scripts/serveur.gd")


static func _centre(enfant: Control, largeur := 640) -> Control:
	var c := CenterContainer.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var p := W.cadre(enfant)
	p.custom_minimum_size.x = largeur
	c.add_child(p)
	return c


static func _champ_pseudo() -> LineEdit:
	var e := LineEdit.new()
	e.name = "pseudo"
	e.max_length = 16
	e.placeholder_text = "Ton pseudo"
	e.text = Reseau.profil.pseudo
	e.text_changed.connect(func(t):
		Reseau.profil.pseudo = t.strip_edges()
		Reseau.sauver_profil())
	return e


static func _pseudo_ok(m) -> bool:
	if Reseau.profil.pseudo.strip_edges() == "":
		m.message("Entre d’abord ton pseudo.")
		return false
	return true


## Le menu des jeux : la première chose que l'on voit.
static func jeux(m) -> Control:
	var v := W.vbox(16)
	v.add_child(W.titre("À quoi joue-t-on ce soir ?", 30))
	var aide := W.paragraphe("Chaque jeu a ses quêtes secrètes, ses coups du destin et son ambiance. Si tu rejoins le salon d’un autre joueur, son jeu s’affichera tout seul.", "Doux")
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(aide)
	v.add_child(W.menu_jeux(Reseau.jeu(), func(id): m.choisir_jeu(id)))
	return v


static func accueil(m) -> Control:
	var v := W.vbox(14)
	v.add_child(W.titre(Reseau.infos_jeu().accueil, 28))
	var intro := W.paragraphe("Chaque joueur lance LAN MJC sur son propre PC. L’un d’eux héberge le salon, les autres le rejoignent par le réseau local. Les quêtes secrètes sont distribuées automatiquement : chacun ne voit que la sienne, l’hôte compris.", "Doux")
	intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(intro)
	v.add_child(W.separateur())
	v.add_child(W.label("Ton pseudo", "Titre", 18))
	v.add_child(_champ_pseudo())
	v.add_child(W.espace(0, 6))

	var choix := W.hbox(20)
	var rejoindre := W.vbox(8)
	rejoindre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rejoindre.add_child(W.label("Rejoindre", "Titre", 20))
	rejoindre.add_child(W.paragraphe("Trouve le salon d’un autre joueur sur le réseau local.", "Doux", 15))
	var br := W.bouton("Rejoindre une partie", func():
		if _pseudo_ok(m):
			m.aller("rejoindre"), "BoutonPrincipal", 18)
	br.size_flags_vertical = Control.SIZE_SHRINK_END
	rejoindre.add_child(W.espace(0, 0))
	rejoindre.add_child(br)
	choix.add_child(rejoindre)

	var heberger := W.vbox(8)
	heberger.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heberger.add_child(W.label("Héberger", "Titre", 20))
	var nom := LineEdit.new()
	nom.name = "nom_salon"
	nom.max_length = 30
	nom.placeholder_text = "Nom du salon"
	nom.text = "LAN MJC"
	heberger.add_child(nom)
	var joue := CheckBox.new()
	joue.text = "Je joue aussi"
	joue.button_pressed = true
	joue.tooltip_text = "Décoche si tu arbitres sans jouer : tu ne recevras pas de quête."
	heberger.add_child(joue)
	var lancer := func(reprendre: bool):
		if joue.button_pressed and not _pseudo_ok(m):
			return
		var err: String = Reseau.heberger(nom.text.strip_edges() if nom.text.strip_edges() != "" else "LAN MJC", joue.button_pressed, reprendre)
		if err != "":
			m.message(err)
		else:
			m.message("Si Windows demande l’autorisation du pare-feu, autorise LAN MJC sur les réseaux privés.")
	heberger.add_child(W.bouton("Héberger un salon", func(): lancer.call(false), "BoutonPrincipal", 18))
	choix.add_child(heberger)
	v.add_child(choix)

	v.add_child(W.separateur())
	var modes := W.hbox(20)
	var anim := W.vbox(8)
	anim.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	anim.add_child(W.label("Mode animateur", "Titre", 20))
	anim.add_child(W.paragraphe("Sans réseau, sur ce seul PC : l’animateur saisit les joueurs, leur montre leurs quêtes un par un et voit tout.", "Doux", 15))
	anim.add_child(W.bouton("Animer une partie hors ligne", func():
		Reseau.animer(false)
		m.rendre()))
	if Serveur.partie_a_reprendre(true):
		var h := W.hbox(8)
		h.add_child(W.bouton("Reprendre la partie animée", func():
			Reseau.animer(true)
			m.rendre(), "", 14))
		h.add_child(W.bouton("L’oublier", func():
			m.confirmer("Oublier la partie animée ?", "Les quêtes de cette partie seront perdues.", "Oublier", func():
				Serveur.oublier_partie(true)
				m.rendre(), true), "", 14))
		anim.add_child(h)
	modes.add_child(anim)
	var test := W.vbox(8)
	test.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	test.add_child(W.label("Mode test", "Titre", 20))
	test.add_child(W.paragraphe("Ouvre un salon réservé à ce PC et des clients de test dans d’autres fenêtres, pour essayer seul.", "Doux", 15))
	test.add_child(W.bouton("Simuler une partie", func(): _fenetre_test(m)))
	modes.add_child(test)
	v.add_child(modes)

	if Serveur.partie_a_reprendre():
		v.add_child(W.separateur())
		var p := W.paragraphe("Une partie hébergée sur ce PC a été interrompue. Tu peux la reprendre : les joueurs retrouveront leurs quêtes en se reconnectant.", "Doux", 15)
		p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(p)
		var h := W.hbox(12)
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_child(W.bouton("Reprendre la partie interrompue", func(): lancer.call(true), "BoutonPrincipal"))
		h.add_child(W.bouton("L’oublier", func():
			m.confirmer("Oublier la partie ?", "Les quêtes de cette partie seront perdues.", "Oublier", func():
				Serveur.oublier_partie()
				m.rendre(), true)))
		v.add_child(h)
	return _centre(v, 760)


static func rejoindre(m) -> Control:
	var v := W.vbox(14)
	v.add_child(W.titre("Rejoindre une partie", 28))
	var liste := W.vbox(8)
	if Reseau.trouves.is_empty():
		var l := W.paragraphe("Recherche des salons sur le réseau local…", "Doux")
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		liste.add_child(l)
	for ip in Reseau.trouves:
		var s: Dictionary = Reseau.trouves[ip]
		var ligne := W.hbox(14)
		var infos := W.vbox(0)
		infos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		infos.add_child(W.label(str(s.get("nom", "Salon")), "Titre", 20))
		var phase := "en préparation" if s.get("phase", "") == "salon" else "partie en cours"
		var jeu: String = str(s.get("partie", ""))
		if Donnees.existe(jeu):
			infos.add_child(W.label(Donnees.jeu(jeu).nom, "", 16))
		infos.add_child(W.label("%s  ·  %d / %d joueurs  ·  %s" % [ip, int(s.get("joueurs", 0)), int(s.get("max", 24)), phase], "Doux", 15))
		ligne.add_child(infos)
		var adresse: String = ip
		var b := W.bouton("Rejoindre", func(): _connecter(m, adresse), "BoutonPrincipal")
		if s.get("version", "") != Reseau.VERSION:
			b.disabled = true
			b.tooltip_text = "Version différente (%s)" % s.get("version", "?")
		ligne.add_child(b)
		liste.add_child(W.cadre(ligne, "Carte"))
	v.add_child(liste)
	v.add_child(W.separateur())
	v.add_child(W.label("Ou tape l’adresse du PC de l’hôte (affichée en haut à gauche de son écran) :", "", 16))
	var h := W.hbox(10)
	var ip := LineEdit.new()
	ip.name = "ip_manuelle"
	ip.placeholder_text = "192.168.1.20"
	ip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ip.text_submitted.connect(func(t): _connecter(m, t))
	h.add_child(ip)
	h.add_child(W.bouton("Rejoindre", func(): _connecter(m, ip.text)))
	v.add_child(h)
	var bas := W.hbox(10)
	bas.add_child(W.bouton("Retour", func(): m.aller("accueil")))
	v.add_child(bas)
	return _centre(v, 760)


static func _connecter(m, ip: String) -> void:
	var err: String = Reseau.rejoindre(ip)
	if err != "":
		m.message(err)
		return
	m.vue_locale = "connexion"
	m.rendre()


static func attente(m) -> Control:
	var v := W.vbox(16)
	v.add_child(W.titre("Connexion à l’hôte…", 26))
	var l := W.paragraphe(Reseau.infos_jeu().attente, "Doux")
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	var h := W.hbox()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(W.bouton("Annuler", func():
		Reseau.quitter()
		m.aller("accueil")))
	v.add_child(h)
	return _centre(v, 520)


static func _fenetre_test(m) -> void:
	var corps := W.vbox(12)
	corps.add_child(W.paragraphe("Chaque client de test s’ouvre dans sa propre fenêtre, comme le PC d’un autre joueur, et rejoint ton salon tout seul. Tu peux jouer chacun d’eux à tour de rôle. Les fenêtres se ferment avec le salon.", "Doux", 16))
	var ligne := W.hbox(12)
	ligne.add_child(W.label("Nombre de clients de test :", "", 17))
	var nb := SpinBox.new()
	nb.min_value = 1
	nb.max_value = Reseau.MAX_JOUEURS - 1
	nb.value = 3
	ligne.add_child(nb)
	corps.add_child(ligne)
	var joue := CheckBox.new()
	joue.text = "Je joue aussi depuis cette fenêtre"
	joue.button_pressed = true
	corps.add_child(joue)
	var f: Control = m.modale("Simuler une partie", corps, 560)
	m.bouton_modale(f, "Annuler")
	m.bouton_modale(f, "Lancer le test", func():
		if Reseau.profil.pseudo.strip_edges() == "":
			Reseau.profil.pseudo = "Hôte"
		var err: String = Reseau.tester(int(nb.value), joue.button_pressed)
		if err != "":
			m.message(err), "BoutonPrincipal")
