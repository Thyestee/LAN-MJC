## Pilote de test (exclu de l'export) : joue une partie complète, hôte ou client, et écrit un rapport.
## Lancement : godot --path . -- --local --profil=X --auto=hote|clientN --sortie=DOSSIER [--joueurs=N]
extends Node

var role := ""
var sortie := ""
var nb_joueurs := 3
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
	rapport.role = role
	get_tree().create_timer(150.0).timeout.connect(func():
		rapport.erreurs.append("délai dépassé")
		_fin())
	if role == "hote":
		_hote()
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
	rapport.vu_salon.append(var_to_str(Reseau.salon))
	if n == 1:
		await _capture("revelation")
		# Essai du changement de quête
		var avant: String = Reseau.mes_quetes[0].titre
		Reseau.demander("s_changer", [0])
		await _attendre(1.0)
		rapport["changement"] = [avant, Reseau.mes_quetes[0].titre]
		_noter_secrets()
	Reseau.demander("s_lu")
	await _jusqua(func(): return _phase() == "jeu", 40.0, "début du jeu")
	await _jusqua(func(): return not Reseau.journal.is_empty(), 20.0, "coup du destin")
	await _attendre(1.0)
	rapport["ordres"] = Reseau.mes_ordres.duplicate()
	if n == 1:
		await _capture("destin")
	_fermer_modales()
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
	await _capture("accueil")
	var err: String = Reseau.heberger("Salon de test", true, false)
	if err != "":
		rapport.erreurs.append(err)
		_fin()
		return
	await _jusqua(func(): return Reseau.salon.get("joueurs", []).size() >= nb_joueurs, 30.0, "arrivée des joueurs")
	await _attendre(2.5)
	await _capture("salon")
	# Une couleur déjà prise doit être refusée.
	var prise: int = Reseau.salon.joueurs[1].c
	Reseau.demander("s_couleur", [prise])
	await _attendre(0.3)
	rapport["couleur_prise_refusee"] = Reseau.moi.c != prise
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
	await _capture("jeu")
	rapport.vu_salon.append(var_to_str(Reseau.salon) + var_to_str(Reseau.journal))
	Reseau.hote("jugement")
	await _attendre(1.0)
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


func _fin() -> void:
	var f := FileAccess.open(sortie.path_join(role + ".txt"), FileAccess.WRITE)
	if f:
		f.store_string(var_to_str(rapport))
		f.close()
	get_tree().quit()
