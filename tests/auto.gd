## Pilote de test (exclu de l'export) : joue une partie complète, hôte ou client, et écrit un rapport.
## Lancement : godot --path . -- --local --profil=X --auto=hote|clientN --sortie=DOSSIER [--joueurs=N] [--jeu=ID]
## Le rôle « vitrine » photographie le menu, puis chaque jeu à tour de rôle
extends Node

const Simule := preload("res://tests/suivi_simule.gd")

var role := ""
var sortie := ""
var nb_joueurs := 3
var jeu := "wc3"
var m: Control
var rapport := {"role": "", "erreurs": [], "vu_salon": [], "captures": []}


func _ready() -> void:
	m = get_parent()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--auto="):
			role = a.substr(7)
		elif a.begins_with("--sortie="):
			sortie = a.substr(9)
		elif a.begins_with("--joueurs="):
			nb_joueurs = int(a.substr(10))
		elif a.begins_with("--jeu="):
			jeu = a.substr(6)
	rapport.role = role
	if jeu == "speed" and role != "reel":
		Suivi.source = func(): return null # le bandeau est inventé : on ne lit pas l’écran
	get_tree().create_timer(600.0 if role == "reel" else 150.0).timeout.connect(func():
		rapport.erreurs.append("délai dépassé")
		_fin())
	if role == "hote":
		_hote()
	elif role == "animateur":
		_animateur()
	elif role == "reel":
		_reel()
	elif role == "vitrine":
		_vitrine()
	elif role == "test":
		_mode_test()
	else:
		_client(int(role.substr(6)))


func _attendre(t: float) -> void:
	await get_tree().create_timer(t).timeout


func _jusqua(cond: Callable, max_s := 30.0, quoi := "") -> bool:
	var t := 0.0
	while not cond.call():
		await get_tree().create_timer(0.2).timeout
		t += 0.2
		if t > max_s:
			rapport.erreurs.append("attente trop longue : " + quoi)
			return false
	return true


func _capture(nom: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img:
		img.save_png(sortie.path_join("%s_%s.png" % [role, nom]))
		rapport.captures.append(nom)


func _phase() -> String:
	return Reseau.salon.get("phase", "")


func _fermer_modales() -> void:
	for c in m.couche.get_children():
		c.queue_free()


func _noter_secrets() -> void:
	var titres := []
	for q in Reseau.mes_quetes:
		titres.append(q.titre)
	rapport["mes_quetes"] = titres
	rapport["moi"] = Reseau.moi.duplicate()


func _client(n: int) -> void:
	Reseau.profil.pseudo = "Joueur %d" % n
	Reseau.profil.niveaux[jeu] = n % 3
	await _attendre(1.5 + n * 0.4)
	m.aller("rejoindre")
	var trouve := await _jusqua(func(): return not Reseau.trouves.is_empty(), 10.0, "découverte du salon")
	rapport["decouverte"] = trouve
	if n == 1:
		await _capture("rejoindre")
	m.Menus._connecter(m, Reseau.trouves.keys()[0] if trouve else "127.0.0.1")
	await _jusqua(func(): return _phase() == "salon" and Reseau.moi.has("c"), 10.0, "entrée au salon")
	Reseau.demander("s_couleur", [n * 3 % 24])
	await _jusqua(func(): return Reseau.moi.get("c", -1) == n * 3 % 24, 5.0, "changement de couleur")
	if n == 1:
		await _capture("salon")
	await _jusqua(func(): return _phase() == "revelation" and not Reseau.mes_quetes.is_empty(), 40.0, "révélation")
	await _attendre(0.5)
	_noter_secrets()
	rapport["jeu_affiche"] = m._jeu_affiche
	rapport["jeu_suivi"] = m._jeu_affiche == jeu
	rapport["niveau_ok"] = Reseau.mes_quetes.all(func(q): return q.niveau == n % 3 or not q.peut_changer)
	rapport.vu_salon.append(var_to_str(Reseau.salon))
	if n == 1:
		await _capture("revelation")
		# Essai des changements de quête : l'hôte en autorise 2, le 3e doit être refusé.
		var k := 0 if Reseau.mes_quetes[0].get("peut_changer", false) else 1
		var titres := [Reseau.mes_quetes[k].titre]
		var restants := [Reseau.mes_quetes[k].get("changes_restants", -1)]
		for essai in 3:
			Reseau.demander("s_changer", [k])
			await _attendre(1.0)
			titres.append(Reseau.mes_quetes[k].titre)
			restants.append(Reseau.mes_quetes[k].get("changes_restants", -1))
		rapport["changement"] = titres
		rapport["changements_restants"] = restants
		rapport["changements_ok"] = restants == [2, 1, 0, 0] and titres[0] != titres[1] and titres[1] != titres[2] and titres[2] != titres[0] and titres[2] == titres[3]
		_noter_secrets()
	Reseau.demander("s_lu")
	await _jusqua(func(): return _phase() == "jeu", 40.0, "début du jeu")
	await _jusqua(func(): return not Reseau.journal.is_empty(), 20.0, "coup du destin")
	await _attendre(1.0)
	rapport["ordres"] = Reseau.mes_ordres.duplicate()
	if n == 1:
		await _capture("destin")
	_fermer_modales()
	if jeu == "speed":
		await _suivre(n)
	rapport.vu_salon.append(var_to_str(Reseau.salon) + var_to_str(Reseau.journal))
	await _jusqua(func(): return _phase() == "jugement", 40.0, "jugement")
	var reveles := {}
	while _phase() == "jugement":
		var j: Dictionary = Reseau.jugement
		if j.get("etape", "") == "revelations" and j.revele:
			var cle := str(j.c)
			if not reveles.has(cle):
				var t := []
				for q in j.quetes:
					t.append(q.titre)
				reveles[cle] = t
				for k in j.quetes.size():
					Reseau.demander("s_voter", [k, (k + n) % 3 != 0])
				if n == 1 and j.i == 0:
					await _attendre(0.6)
					await _capture("jugement")
		elif j.get("etape", "") == "poignard" and not j.votes.has(str(Reseau.moi.c)):
			var cible := 0 if Reseau.moi.c != 0 else 3
			Reseau.demander("s_poignard", [cible])
			if n == 1:
				await _attendre(0.6)
				await _capture("poignard")
		await _attendre(0.25)
	rapport["reveles"] = reveles
	await _jusqua(func(): return _phase() == "resultats", 20.0, "résultats")
	await _attendre(1.0)
	rapport["resultats"] = Reseau.resultats.duplicate(true)
	if n == 1:
		await _capture("resultats")
	await _jusqua(func(): return not Reseau.en_ligne, 30.0, "fermeture du salon")
	_fin()


func _hote() -> void:
	Reseau.profil.pseudo = "Hôte"
	await _attendre(0.8)
	# Le salon s'ouvre sur un autre jeu ; l'hôte en change ensuite et tous les écrans doivent suivre.
	m.choisir_jeu("strikers" if jeu != "strikers" else "wc3")
	await _attendre(0.3)
	await _capture("accueil")
	var err: String = Reseau.heberger("Salon de test", true, false)
	if err != "":
		rapport.erreurs.append(err)
		_fin()
		return
	await _jusqua(func(): return Reseau.salon.get("joueurs", []).size() >= nb_joueurs, 30.0, "arrivée des joueurs")
	await _attendre(2.5)
	Reseau.hote("options", {"changement": 2})
	Reseau.hote("jeu", jeu)
	await _attendre(1.0)
	rapport["niveaux"] = Reseau.salon.joueurs.map(func(j): return [j.pseudo, j.niveau])
	rapport["niveaux_ok"] = Reseau.salon.joueurs.all(func(j): return j.hote or j.niveau == int(j.pseudo.right(1)) % 3)
	await _attendre(0.5)
	rapport["option_changements"] = Reseau.salon.get("options", {}).get("changement")
	await _capture("salon")
	# Une couleur déjà prise doit être refusée.
	var prise: int = Reseau.salon.joueurs[1].c
	Reseau.demander("s_couleur", [prise])
	await _attendre(0.3)
	rapport["couleur_prise_refusee"] = Reseau.moi.c != prise
	# Un pseudo déjà pris (même avec d'autres majuscules) doit être refusé, à l'arrivée comme au renommage.
	var sv = Reseau.serveur
	var nb_avant: int = sv.joueurs.size()
	sv.rejoindre(999, "jeton-doublon", Reseau.salon.joueurs[1].pseudo.to_upper(), -1, Reseau.VERSION)
	var f1 = sv._fiche_couleur(Reseau.salon.joueurs[1].c)
	var ancien: String = f1.pseudo
	sv.changer_pseudo(f1.peer, "hôte")
	await _attendre(0.3)
	rapport["pseudo_double_refuse"] = sv.joueurs.size() == nb_avant and not sv.joueurs.has("jeton-doublon") and f1.pseudo == ancien
	m.Fenetres.grimoire(m)
	await _attendre(0.5)
	await _capture("grimoire")
	_fermer_modales()
	m.Fenetres.regles(m)
	await _attendre(0.5)
	await _capture("regles")
	_fermer_modales()
	Reseau.hote("distribuer")
	await _jusqua(func(): return _phase() == "revelation", 5.0, "distribution")
	await _attendre(0.5)
	_noter_secrets()
	rapport.vu_salon.append(var_to_str(Reseau.salon))
	# Ce que l'hôte connaît vraiment côté serveur (pour vérifier que l'interface n'en affiche pas plus).
	var tout := {}
	for f in Reseau.serveur.joueurs.values():
		tout[str(f.c)] = f.quetes.map(func(q): return q.id)
	rapport["serveur_quetes"] = tout
	await _capture("revelation")
	await _jusqua(func(): return Reseau.salon.joueurs.all(func(j): return j.lu or j.hote), 30.0, "lecture")
	Reseau.demander("s_lu")
	await _attendre(1.0)
	var chemin := OS.get_user_data_dir().path_join("partie_en_cours.dat")
	rapport["sauvegarde"] = FileAccess.get_file_as_bytes(chemin).size()
	DirAccess.copy_absolute(chemin, sortie.path_join("partie_chiffree.dat"))
	if jeu == "speed":
		Simule.imposer()
		await _attendre(0.5)
	Reseau.hote("commencer")
	await _attendre(0.5)
	Reseau.hote("horloge")
	await _attendre(1.5)
	Reseau.hote("destin")
	await _attendre(1.2)
	await _capture("destin")
	_fermer_modales()
	await _attendre(2.0)
	Reseau.hote("eliminer", Reseau.salon.joueurs[2].c)
	await _attendre(0.8)
	if jeu == "speed":
		await _suivre(0)
		await _attendre(2.0)
	await _capture("jeu")
	rapport.vu_salon.append(var_to_str(Reseau.salon) + var_to_str(Reseau.journal))
	Reseau.hote("jugement")
	await _attendre(1.0)
	rapport["jugement_scelle"] = var_to_str(Reseau.jugement)
	var n: int = Reseau.jugement.n
	var reveles := {}
	for i in n:
		Reseau.hote("reveler")
		await _attendre(0.5)
		var j: Dictionary = Reseau.jugement
		var t := []
		for q in j.quetes:
			t.append(q.titre)
		reveles[str(j.c)] = t
		if j.get("suivis", []).any(func(x): return not x.is_empty()):
			rapport.get_or_add("suivis", {})[str(j.c)] = j.suivis.duplicate(true)
			if i == 0:
				var avant: bool = j.verdicts[0]
				Reseau.hote("contester", 0)
				await _attendre(0.4)
				var pendant: Dictionary = Reseau.jugement.suivis[0]
				await _capture("conteste")
				Reseau.hote("contester", 0)
				await _attendre(0.4)
				rapport["contestation_ok"] = pendant.contestee and not pendant.tranchee and Reseau.jugement.suivis[0].tranchee and Reseau.jugement.verdicts[0] == avant
		for k in j.quetes.size():
			Reseau.demander("s_voter", [k, true])
		if i == 0:
			Reseau.hote("victoire")
			Reseau.hote("bonus", 2)
		await _attendre(1.8)
		if i == 0:
			await _capture("jugement")
		Reseau.hote("suivant")
		await _attendre(0.4)
	rapport["reveles"] = reveles
	var cible: int = Reseau.salon.joueurs[1].c
	Reseau.demander("s_poignard", [cible])
	await _attendre(3.0)
	await _capture("poignard")
	Reseau.hote("proclamer")
	await _attendre(1.5)
	rapport["resultats"] = Reseau.resultats.duplicate(true)
	await _capture("resultats")
	m.Fenetres.pantheon(m)
	await _attendre(0.5)
	await _capture("pantheon")
	_fermer_modales()
	rapport["sauvegarde_apres"] = FileAccess.file_exists(chemin)
	Reseau.hote("nouvelle")
	await _attendre(1.0)
	rapport["retour_salon"] = _phase() == "salon"
	Reseau.quitter()
	await _attendre(1.0)
	_fin()



# SpeedRunners : choisir sa case, vivre le match inventé, comparer le suivi à ce qui est attendu.
func _suivre(n: int) -> void:
	Reseau.demander("s_case", [n if n < 4 else -1])
	await _jusqua(func(): return Reseau.salon.joueurs.filter(func(j): return j.case >= 0).size() >= mini(nb_joueurs, 4), 10.0, "cases")
	await _attendre(0.3)
	Simule.jouer()
	await _attendre(0.4)
	var etats := Suivi.resultats.map(func(r): return r.get("etat", ""))
	rapport["suivi"] = Suivi.resultats.duplicate(true)
	rapport["suivi_ok"] = n >= 4 or etats == Simule.attendu(n)
	if Suivi.overlay:
		for mode in ["discret", "complet"]:
			Suivi.regler("mode", mode)
			await _attendre(0.4)
			await RenderingServer.frame_post_draw
			Suivi.overlay.get_texture().get_image().save_png(sortie.path_join("%s_overlay_%s.png" % [role, mode]))

func _fin() -> void:
	var f := FileAccess.open(sortie.path_join(role + ".txt"), FileAccess.WRITE)
	if f:
		f.store_string(var_to_str(rapport))
		f.close()
	get_tree().quit()


func _vitrine() -> void:
	await _attendre(0.6)
	await _capture("0_menu")
	for id in ["wc3", "rocket", "speed", "strikers", "bapbap", "meccha"]:
		m.choisir_jeu(id)
		await _attendre(0.3)
		await _capture(id + "_1_accueil")
		Reseau.animer(false)
		while Reseau.salon.joueurs.size() < 5:
			Reseau.serveur.ajouter_virtuel("Joueur %d" % (Reseau.salon.joueurs.size() + 1))
		await _attendre(0.3)
		await _capture(id + "_2_salon")
		m.Fenetres.regles(m)
		await _attendre(0.3)
		await _capture(id + "_3_regles")
		_fermer_modales()
		Reseau.hote("distribuer")
		await _attendre(0.2)
		m.Animateur.montrer(m, Reseau.salon.joueurs[0].c)
		await _attendre(0.3)
		await _capture(id + "_4_quetes")
		_fermer_modales()
		Reseau.hote("commencer")
		Reseau.hote("horloge")
		Reseau.hote("destin")
		await _attendre(0.4)
		_fermer_modales()
		await _attendre(0.2)
		await _capture(id + "_5_jeu")
		Reseau.hote("jugement")
		Reseau.hote("reveler")
		await _attendre(0.3)
		await _capture(id + "_6_jugement")
		Reseau.hote("annuler")
		Reseau.quitter()
	_fin()


func _animateur() -> void:
	await _attendre(0.8)
	m.choisir_jeu(jeu)
	Reseau.animer(false)
	await _attendre(0.3)
	for k in 5:
		Reseau.serveur.ajouter_virtuel("Joueur %d" % (k + 1))
	await _attendre(0.3)
	var f = Reseau.serveur.fiche_de(Reseau.salon.joueurs[0].c)
	Reseau.serveur.changer_couleur(f.peer, 7)
	Reseau.serveur.changer_pseudo(f.peer, "Arthas")
	Reseau.serveur.changer_niveau(f.peer, 2)
	await _attendre(0.5)
	rapport["salon"] = Reseau.salon.joueurs.map(func(j): return [j.c, j.pseudo])
	await _capture("salon")
	m.Animateur._choisir_couleur(m, 7)
	await _attendre(0.4)
	await _capture("couleur")
	_fermer_modales()
	# Fenêtre du son : le volume réglé est enregistré.
	m._fenetre_son()
	await _attendre(0.3)
	var curseur = m.find_child("volume", true, false)
	if curseur:
		curseur.value = 40
	await _attendre(0.3)
	await _capture("son")
	rapport["volume"] = [Notif.volume, ConfigFile.new().load("user://reglages.cfg") == OK]
	_fermer_modales()
	await _attendre(0.3)
	Reseau.hote("distribuer")
	await _attendre(0.5)
	rapport["phase_apres_distribution"] = _phase()
	await _capture("revelation")
	var c0: int = Reseau.salon.joueurs[0].c
	m.Animateur.montrer(m, c0)
	await _attendre(0.5)
	await _capture("montrer")
	_fermer_modales()
	m.Animateur.tout_voir = true
	m.rendre()
	await _attendre(0.5)
	await _capture("tout_voir")
	m.Animateur.tout_voir = false
	for j in Reseau.salon.joueurs:
		Reseau.serveur.marquer_lu(Reseau.serveur.fiche_de(j.c).peer)
	Reseau.hote("commencer")
	Reseau.hote("horloge")
	await _attendre(1.0)
	# Provoque le destin jusqu'à tomber sur un ordre secret (au plus 25 essais).
	var ordre := false
	for essai in 25:
		Reseau.hote("destin")
		await _attendre(0.15)
		_fermer_modales()
		if Reseau.serveur.joueurs.values().any(func(x): return not x.ordres.is_empty()):
			ordre = true
			break
		if not Reseau.salon.actif.is_empty():
			Reseau.serveur.destin.actif = {}
	rapport["ordre_secret"] = ordre
	await _attendre(0.4)
	await _capture("ordre")
	_fermer_modales()
	await _attendre(0.5)
	await _capture("jeu")
	# Quitter puis reprendre la partie animée.
	var avant := var_to_str(Reseau.serveur.joueurs.values().map(func(x): return x.quetes))
	Reseau.quitter()
	await _attendre(0.5)
	rapport["sauvegarde_animee"] = m.Menus.Serveur.partie_a_reprendre(true)
	Reseau.animer(true)
	await _attendre(0.5)
	rapport["reprise_phase"] = _phase()
	rapport["reprise_identique"] = var_to_str(Reseau.serveur.joueurs.values().map(func(x): return x.quetes)) == avant
	Reseau.hote("jugement")
	await _attendre(0.5)
	# Le premier jugé devient L'Usurier : son débiteur (le 2e joueur) perd 2 points si la quête échoue.
	var sv = Reseau.serveur
	var f0 = sv.joueurs[sv.jugement.ordre[0]]
	var f1 = sv.joueurs[sv.jugement.ordre[1]]
	if jeu == "wc3":
		f0.quetes[0] = {"id": "usurier", "type": "principale", "cibles": [], "partenaire": -1}
	var n: int = Reseau.jugement.n
	for i in n:
		Reseau.hote("reveler")
		await _attendre(0.3)
		for k in Reseau.jugement.quetes.size():
			Reseau.serveur.verdict_animateur(k, (i + k) % 2 == 0)
		if i == 0 and jeu == "wc3":
			var avant_dette: int = sv._points(f1)
			Reseau.hote("debiteur", [0, f0.c])
			Reseau.hote("debiteur", [0, f1.c])
			sv.verdict_animateur(0, true)
			var rembourse: int = sv._points(f1)
			sv.verdict_animateur(0, false)
			await _attendre(0.3)
			rapport["dette"] = {"avant": avant_dette, "rembourse": rembourse, "impaye": sv._points(f1),
				"soi_meme_refuse": Reseau.jugement.debiteurs[0] == f1.c, "affiche": Reseau.jugement.dettes[0]}
			rapport["dette_ok"] = rapport.dette.rembourse == avant_dette and rapport.dette.impaye == avant_dette - 2 and rapport.dette.soi_meme_refuse
		await _attendre(0.3)
		if i == 0:
			await _capture("jugement")
		Reseau.hote("suivant")
		await _attendre(0.2)
	Reseau.serveur.poignard_animateur(Reseau.salon.joueurs[2].c)
	await _attendre(0.4)
	await _capture("poignard")
	Reseau.hote("proclamer")
	await _attendre(0.6)
	rapport["resultats"] = Reseau.resultats.duplicate(true)
	await _capture("resultats")
	Reseau.hote("nouvelle")
	await _attendre(0.3)
	Reseau.quitter()
	await _attendre(0.3)
	# La bande de joueurs doit revenir à la prochaine animation.
	Reseau.animer(false)
	await _attendre(0.3)
	rapport["joueurs_retrouves"] = Reseau.salon.joueurs.map(func(j): return [j.c, j.pseudo, j.niveau])
	Reseau.quitter()
	_fin()


func _mode_test() -> void:
	Reseau.profil.pseudo = "Hôte"
	await _attendre(0.8)
	var err: String = Reseau.tester(2, true)
	if err != "":
		rapport.erreurs.append(err)
	await _jusqua(func(): return Reseau.salon.get("joueurs", []).size() >= 3, 40.0, "arrivée des clients de test")
	await _attendre(2.0)
	rapport["joueurs"] = Reseau.salon.joueurs.map(func(j): return j.pseudo)
	await _capture("salon")
	Reseau.ajouter_client_test()
	await _jusqua(func(): return Reseau.salon.get("joueurs", []).size() >= 4, 40.0, "client de test supplémentaire")
	rapport["joueurs_apres_ajout"] = Reseau.salon.joueurs.size()
	var pids: Array = Reseau.clients_test.duplicate()
	rapport["pids"] = pids
	Reseau.quitter()
	await _attendre(2.0)
	rapport["clients_fermes"] = pids.all(func(p): return not OS.is_process_running(p))
	_fin()


# Suivi d'une vraie partie de SpeedRunners lancée à côté : tout est noté dans reel.log jusqu'à ce que « stop » existe.
func _reel() -> void:
	Reseau.profil.pseudo = "Hôte"
	await _attendre(0.8)
	m.choisir_jeu("speed")
	Reseau.heberger("Essai réel", true, false)
	await _attendre(0.5)
	for k in 3:
		Reseau.serveur.rejoindre(2000 + k, "faux%d" % k, "Joueur %d" % (k + 1), 3 + k, Reseau.VERSION)
		Reseau.serveur.changer_case(2000 + k, k + 1)
	await _attendre(0.3)
	Reseau.hote("distribuer")
	await _attendre(0.4)
	Simule.imposer()
	var f = Reseau.serveur._fiche_peer(1)
	f.quetes[0].id = "sr-tenace"
	f.quetes[0].cibles = [3]
	f.quetes[1].id = "sr-kangourou"
	Reseau.serveur._envoyer_tout(f)
	Reseau.hote("commencer")
	Reseau.demander("s_case", [0])
	await _attendre(0.5)
	var fa := FileAccess.open(sortie.path_join("reel.log"), FileAccess.WRITE)
	var avant := ""
	var cout := 0
	var pire := 0
	var n := 0
	while not FileAccess.file_exists(sortie.path_join("stop")):
		var t := Time.get_ticks_usec()
		var cases: Array = Suivi.voir()
		t = Time.get_ticks_usec() - t
		cout += t
		pire = maxi(pire, t)
		n += 1
		var ligne := " ".join(cases.map(func(c): return ("X" if c.sorti else "o") + str(c.points) if c.vu else "--")) + "  " + var_to_str(Suivi.journal).replace("\n", "") + "  " + var_to_str(Suivi.resultats).replace("\n", "")
		if ligne != avant:
			avant = ligne
			fa.store_line(Time.get_time_string_from_system() + "  " + ligne)
			fa.flush()
		await _attendre(0.5)
	fa.store_line("lecture d'écran : %d us en moyenne, %d us au pire, %d mesures" % [cout / maxi(n, 1), pire, n])
	fa.close()
	_fin()
