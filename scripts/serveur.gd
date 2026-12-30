## Logique de la partie : tourne uniquement sur le PC de l'hôte.
## Les quêtes ne sortent d'ici que vers leur propriétaire (r.envoyer), puis vers tous au Jugement.
## L'interface de l'hôte ne lit jamais ces données : elle reçoit les mêmes messages que les autres.
extends RefCounted

const Donnees := preload("res://scripts/donnees.gd")
const Regles := preload("res://scripts/suivi/regles.gd")
const FICHIER_PARTIE := "user://partie_en_cours.dat"
const FICHIER_ANIMATION := "user://partie_animee.dat" # mode animateur, hors ligne
const FICHIER_HOTE := "user://hote.cfg"
const CLE := "LAN-MJC|quetes-secretes|v1"
const FREQUENCES := {"rare": [12.0, 16.0], "normal": [8.0, 12.0], "frequent": [5.0, 8.0]}

var r: Node
var hors_ligne := false # mode animateur : joueurs virtuels sur ce seul PC, l'animateur voit tout
var _fichier := FICHIER_PARTIE
var _prochain_virtuel := 1000
var id := ""
var nom := ""
var jeu := Donnees.JEU_DEFAUT # le jeu auquel on joue : voir Donnees.JEUX
var phase := "salon" # salon, revelation, jeu, jugement, resultats
const MAX_CHANGEMENTS := 5
var options := {"secondaire": true, "pactes": true, "changement": 1, "destin": "normal"}
var joueurs := {} # jeton -> fiche
var off: Array = [] # quêtes désactivées dans le grimoire
var pantheon := {}
var historique: Array = []
var horloge := {"cumul": 0, "depuis": -1}
var destin := {}
var jugement := {}
var resultats := {}
var tirage := 0 # change à chaque distribution : les clients remettent leur suivi à zéro
var _index := {}
var _dernier_tic := 0
var _dernier_sync := 0


func _init(reseau: Node, nom_salon: String, reprendre: bool, animation := false) -> void:
	r = reseau
	hors_ligne = animation
	_fichier = _chemin(animation)
	nom = nom_salon
	id = "%08x" % randi()
	_definir_jeu(r.profil.jeu)
	destin = _destin_vierge()
	_charger_hote()
	if reprendre:
		_charger_partie()
	if hors_ligne and phase == "salon":
		# Mode animateur : on retrouve la bande de joueurs de la dernière fois.
		var cfg := ConfigFile.new()
		cfg.load(FICHIER_HOTE)
		for j in cfg.get_value("animateur", "joueurs", []):
			var peer := _prochain_virtuel
			_prochain_virtuel += 1
			rejoindre(peer, "v%d" % peer, j.pseudo, j.c, r.VERSION)
			changer_niveau(peer, j.get("niveau", Donnees.NIVEAU_DEFAUT))


func _definir_jeu(id_jeu: String) -> void:
	jeu = id_jeu if Donnees.existe(id_jeu) else Donnees.JEU_DEFAUT
	_index = {}
	for q in Donnees.quetes(jeu):
		_index[q.id] = q


func _max() -> int:
	return mini(r.MAX_JOUEURS, Donnees.jeu(jeu).max)


static func _chemin(animation: bool) -> String:
	return FICHIER_ANIMATION if animation else FICHIER_PARTIE


static func partie_a_reprendre(animation := false) -> bool:
	return FileAccess.file_exists(_chemin(animation))


static func oublier_partie(animation := false) -> void:
	if FileAccess.file_exists(_chemin(animation)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_chemin(animation)))


func annonce() -> Dictionary:
	return {"jeu": "lan-mjc", "id": id, "nom": nom, "partie": jeu, "joueurs": joueurs.size(), "max": _max(), "phase": phase, "version": r.VERSION}


# ---------------------------------------------------------------- joueurs

func fiche_jeton(jeton: String):
	return joueurs.get(jeton)


func _fiche_peer(peer: int):
	for f in joueurs.values():
		if f.peer == peer and f.connecte:
			return f
	return null


func _fiche_couleur(c: int):
	for f in joueurs.values():
		if f.c == c:
			return f
	return null


func _fiches() -> Array:
	var l := joueurs.values()
	l.sort_custom(func(a, b): return a.c < b.c)
	return l


func _libre(c: int, jeton: String) -> bool:
	if c < 0 or c >= r.MAX_JOUEURS:
		return false
	for f in joueurs.values():
		if f.c == c and f.jeton != jeton:
			return false
	return true


func _premiere_libre() -> int:
	for c in r.MAX_JOUEURS:
		if _libre(c, ""):
			return c
	return -1


func _pseudo(p: String, jeton: String) -> String:
	p = p.strip_edges().replace("\n", " ").left(16)
	if p == "":
		p = "Joueur"
	var base := p
	var n := 2
	var pris := true
	while pris:
		pris = false
		for f in joueurs.values():
			if f.jeton != jeton and f.pseudo.to_lower() == p.to_lower():
				pris = true
				p = "%s %d" % [base, n]
				n += 1
				break
	return p


# Un pseudo déjà porté par un autre joueur du salon (sans tenir compte des majuscules) ; "" si libre.
func _pseudo_pris(p: String, jeton: String) -> String:
	p = p.strip_edges().replace("\n", " ").left(16)
	if p == "" or hors_ligne:
		return ""
	for f in joueurs.values():
		if f.jeton != jeton and f.pseudo.to_lower() == p.to_lower():
			return "Le pseudo « %s » est déjà pris dans ce salon : choisis-en un autre." % f.pseudo
	return ""


func rejoindre(peer: int, jeton: String, pseudo: String, c: int, version: String) -> void:
	if version != r.VERSION:
		r.refuser(peer, "Ton client est en version %s, celui de l’hôte en %s : prenez la même version." % [version, r.VERSION])
		return
	var f = joueurs.get(jeton)
	if f == null:
		if phase != "salon":
			r.refuser(peer, "Une partie est déjà en cours dans ce salon. Attends la prochaine !")
			return
		if joueurs.size() >= _max():
			r.refuser(peer, "Le salon est complet (%d joueurs)." % _max())
			return
		var pris := _pseudo_pris(pseudo, jeton)
		if pris != "":
			if peer == 1:
				r.info.emit(pris) # l'hôte qui veut jouer : on ne ferme pas son salon
				maj_tous()
			else:
				r.refuser(peer, pris)
			return
		f = {"jeton": jeton, "peer": peer, "c": -1, "pseudo": "", "connecte": true, "lu": false, "niveau": Donnees.NIVEAU_DEFAUT,
			"changes": 0, "rejetees": [], "elimine": false, "quetes": [], "ordres": []}
		joueurs[jeton] = f
		f.c = c if _libre(c, jeton) else _premiere_libre()
		f.pseudo = _pseudo(pseudo, jeton)
	else:
		if f.connecte and f.peer != peer and (f.peer == 1 or r.multiplayer.get_peers().has(f.peer)):
			r.refuser(peer, "Ce joueur est déjà connecté depuis un autre client.")
			return
		f.peer = peer
		f.connecte = true
		if phase == "salon" and _pseudo_pris(pseudo, jeton) == "":
			f.pseudo = _pseudo(pseudo, jeton)
	maj_tous()
	_envoyer_tout(f)


func deconnexion(peer: int) -> void:
	var f = _fiche_peer(peer)
	if f == null:
		return
	if phase == "salon":
		joueurs.erase(f.jeton)
	else:
		f.connecte = false
	maj_tous()


func changer_couleur(peer: int, c: int) -> void:
	var f = _fiche_peer(peer)
	if f and phase == "salon" and _libre(c, f.jeton):
		f.c = c
		maj_tous()
		r.envoyer(peer, "r_moi", [_moi(f)])


func changer_pseudo(peer: int, p: String) -> void:
	var f = _fiche_peer(peer)
	if f and phase == "salon":
		var pris := _pseudo_pris(p, f.jeton)
		if pris != "":
			r.envoyer(peer, "r_info", [pris])
		else:
			f.pseudo = _pseudo(p, f.jeton)
		maj_tous()
		r.envoyer(peer, "r_moi", [_moi(f)])


# Le niveau ne change que les objectifs des quêtes à venir : il se règle avant la distribution.
func changer_niveau(peer: int, n: int) -> void:
	var f = _fiche_peer(peer)
	if f and phase == "salon" and n >= 0 and n < Donnees.NIVEAUX.size() and f.niveau != n:
		f.niveau = n
		maj_tous()


## La case de ce joueur dans le bandeau de SpeedRunners (0 à 3), -1 s’il ne court pas. Une case n’a qu’un occupant.
func changer_case(peer: int, n: int) -> void:
	var f = _fiche_peer(peer)
	if f == null or n < -1 or n > 3 or f.get("case", -1) == n:
		return
	for x in joueurs.values():
		if n >= 0 and x.get("case", -1) == n:
			x.case = -1
	f.case = n
	sauver()
	maj_tous()


## Le client d’un joueur a vérifié ses propres quêtes. Personne d’autre ne l’apprend avant le Jugement.
func noter_suivi(peer: int, colis: Dictionary) -> void:
	var f = _fiche_peer(peer)
	if f == null or phase != "jeu" and phase != "jugement" or int(colis.get("tirage", 0)) != tirage:
		return
	var l = colis.get("resultats")
	if not (l is Array) or l.size() != f.quetes.size():
		return
	if phase == "jugement" and jugement.res[f.jeton].revele:
		return # sceau brisé : le résultat ne bouge plus
	var propre := []
	for x in l:
		if x is Dictionary and x.get("etat") in ["en_cours", "reussie", "ratee"]:
			propre.append({"etat": x.etat, "fait": int(x.get("fait", 0)), "but": int(x.get("but", 1)), "fiable": x.get("fiable") == true})
		else:
			propre.append({})
	f.suivi = {"resultats": propre}
	sauver()


# Ce que le jeu a établi pour la quête k : {} si elle ne se vérifie pas, ou si ce client n’a pas pu la suivre.
func _suivi(f, k: int) -> Dictionary:
	var s: Dictionary = f.get("suivi", {})
	if k >= s.get("resultats", []).size() or not s.resultats[k].get("fiable", false):
		return {}
	return s.resultats[k]


# La quête k est-elle tranchée par le jeu ? (entièrement vérifiable, suivie, et non contestée par l’hôte)
func _tranchee(f, k: int) -> bool:
	var q = _index.get(f.quetes[k].id)
	return q != null and q.has("suivi") and not q.get("mixte", false) and not _suivi(f, k).is_empty() \
		and not jugement.res[f.jeton].get("contestees", {}).has(k)


func _accomplie(f, k: int) -> bool:
	if _tranchee(f, k):
		return _suivi(f, k).etat == "reussie"
	return _verdict(jugement.res[f.jeton].votes[k])


func _moi(f) -> Dictionary:
	return {"c": f.c, "pseudo": f.pseudo}


# ---------------------------------------------------------------- envois

func etat_public() -> Dictionary:
	var liste := []
	for f in _fiches():
		liste.append({"c": f.c, "pseudo": f.pseudo, "connecte": f.connecte, "lu": f.lu, "elimine": f.elimine,
			"hote": f.peer == 1, "niveau": f.niveau, "case": f.get("case", -1)})
	return {
		"nom": nom, "jeu": jeu, "max": _max(), "phase": phase, "tirage": tirage, "options": options.duplicate(), "joueurs": liste,
		"actives": _disponibles(false, 24).size() + _disponibles(true, 24).size(), "total_quetes": Donnees.quetes(jeu).size(),
		"actif": destin.actif.duplicate(), "destin_base": destin.base, "destin_prochain": destin.prochain,
		"pantheon": pantheon.duplicate(true), "historique": historique.slice(0, 10),
	}


func maj_tous() -> void:
	r.diffuser("r_salon", [etat_public()])
	if hors_ligne and phase == "salon":
		var cfg := ConfigFile.new()
		cfg.load(FICHIER_HOTE)
		cfg.set_value("animateur", "joueurs", _fiches().map(func(f): return {"c": f.c, "pseudo": f.pseudo, "niveau": f.niveau}))
		cfg.save(FICHIER_HOTE)


func _envoyer_tout(f) -> void:
	r.envoyer(f.peer, "r_moi", [_moi(f)])
	r.envoyer(f.peer, "r_secrets", [_quetes_pour(f, false), f.ordres.duplicate()])
	r.envoyer(f.peer, "r_horloge", [temps(), horloge.depuis >= 0])
	r.envoyer(f.peer, "r_journal", [destin.journal.duplicate(true)])
	r.envoyer(f.peer, "r_jugement", [etat_jugement()])
	r.envoyer(f.peer, "r_resultats", [resultats.duplicate(true)])


func _envoyer_secrets(f) -> void:
	if f.connecte:
		r.envoyer(f.peer, "r_secrets", [_quetes_pour(f, false), f.ordres.duplicate()])


static func _tok(c: int) -> String:
	return "{c:%d}" % c


# Les quêtes d'un joueur, prêtes à afficher : {A}, {B}, {P} deviennent {c:N}.
func _quetes_pour(f, pour_jugement: bool) -> Array:
	var liste := []
	var restants := _restants(f)
	for qj in f.quetes:
		var q = _index.get(qj.id)
		if q == null:
			continue
		var subs := {}
		if qj.cibles.size() > 0:
			subs["{A}"] = _tok(qj.cibles[0])
		if qj.cibles.size() > 1:
			subs["{B}"] = _tok(qj.cibles[1])
		if qj.partenaire >= 0:
			subs["{P}"] = _tok(qj.partenaire)
		var objs := []
		var niveau: int = qj.get("niveau", Donnees.NIVEAU_DEFAUT)
		for o in Donnees.objectifs(q, niveau):
			var t: String = o
			for k in subs:
				t = t.replace(k, subs[k])
			objs.append(t)
		var cat = Donnees.categories(jeu)[q.cat]
		liste.append({
			"type": qj.type, "cat": q.cat, "cat_nom": cat.nom, "icone": cat.icone, "titre": q.titre,
			"recit": q.get("recit", ""), "objectifs": objs, "points": q.points, "niveau": niveau,
			"peut_changer": not pour_jugement and phase == "revelation" and restants > 0 and qj.partenaire < 0,
			"changes_restants": restants,
			"regle": Regles.pour(q, niveau, qj.cibles, qj.partenaire),
		})
	return liste


# ---------------------------------------------------------------- tirage des quêtes

func _disponibles(secondaire: bool, n: int) -> Array:
	return Donnees.quetes(jeu).filter(func(q):
		return not off.has(q.id) and (q.cat == "defi") == secondaire and q.get("min", 2) <= n and q.get("cibles", 0) <= n - 1)


# Mélange en alternant les catégories, pour varier les quêtes d'une même partie.
func _tirage(liste: Array) -> Array:
	var copie := liste.duplicate()
	copie.shuffle()
	var par_cat := {}
	for q in copie:
		if not par_cat.has(q.cat):
			par_cat[q.cat] = []
		par_cat[q.cat].append(q)
	var cats := par_cat.keys()
	cats.shuffle()
	var res := []
	var reste := true
	while reste:
		reste = false
		for c in cats:
			if not par_cat[c].is_empty():
				res.append(par_cat[c].pop_back())
				reste = true
	return res


static func _nouvelle(q, type: String, partenaire: int, niveau: int) -> Dictionary:
	return {"id": q.id, "type": type, "cibles": [], "partenaire": partenaire, "niveau": niveau}


func distribuer() -> String:
	var fiches := _fiches()
	var n := fiches.size()
	if n < 2:
		return "Il faut au moins 2 joueurs pour distribuer les quêtes."
	if n > _max():
		return "Vous êtes %d, mais les quêtes de %s sont prévues pour %d joueurs au plus." % [n, Donnees.jeu(jeu).nom, _max()]
	var principales := _disponibles(false, n)
	var solos := _tirage(principales.filter(func(q): return not q.get("duo", false)))
	# Une réserve trop petite permettrait à l'hôte de deviner les quêtes des autres : on exige un minimum.
	var minimum := maxi(8, n)
	if solos.size() < minimum:
		return "Le grimoire doit garder au moins %d quêtes principales actives (il en reste %d) : sinon on pourrait deviner les quêtes des autres." % [minimum, solos.size()]
	if options.secondaire and _disponibles(true, n).size() < minimum:
		return "Le grimoire doit garder au moins %d défis actifs pour la quête secondaire (il en reste %d)." % [minimum, _disponibles(true, n).size()]
	for f in fiches:
		f.quetes = []
		f.ordres = []
		f.lu = false
		f.changes = 0
		f.rejetees = []
		f.elimine = false
		f.suivi = {}
	var libres := fiches.duplicate()
	libres.shuffle()
	# Pactes secrets : deux joueurs partagent la même quête (1 pacte possible dès 4 joueurs, 2 dès 8).
	if options.pactes:
		var duos := principales.filter(func(q): return q.get("duo", false))
		duos.shuffle()
		var nb_max := 2 if n >= 8 else (1 if n >= 4 else 0)
		for k in nb_max:
			if duos.is_empty() or libres.size() < 2:
				break
			if randf() > 0.65:
				continue
			var q = duos.pop_back()
			var a = libres.pop_back()
			var b = libres.pop_back()
			var niveau := mini(a.niveau, b.niveau) # une quête commune se joue au niveau du moins expérimenté
			a.quetes.append(_nouvelle(q, "principale", b.c, niveau))
			b.quetes.append(_nouvelle(q, "principale", a.c, niveau))
	for i in libres.size():
		libres[i].quetes.append(_nouvelle(solos[i % solos.size()], "principale", -1, libres[i].niveau))
	if options.secondaire:
		var defis := _tirage(_disponibles(true, n))
		var ordre := fiches.duplicate()
		ordre.shuffle()
		for i in ordre.size():
			ordre[i].quetes.append(_nouvelle(defis[i % defis.size()], "secondaire", -1, ordre[i].niveau))
	_choisir_cibles(fiches)
	tirage = randi() | 1
	phase = "revelation"
	horloge = {"cumul": 0, "depuis": -1}
	destin = _destin_vierge()
	jugement = {}
	resultats = {}
	sauver()
	maj_tous()
	_diffuser_horloge()
	r.diffuser("r_journal", [[]])
	r.diffuser("r_jugement", [{}])
	r.diffuser("r_resultats", [{}])
	for f in fiches:
		_envoyer_secrets(f)
	return ""


static func _rang(q) -> int:
	var role: String = q.get("role", "")
	return 0 if role == "nuire" else (2 if role == "proteger" else 1)


# Choisit {A} et {B} pour chaque quête qui n'a pas encore ses cibles : les quêtes « nuire » d'abord,
# les quêtes « protéger » visent de préférence un joueur menacé, et chacun est visé équitablement.
func _choisir_cibles(fiches: Array) -> void:
	var compte := {}
	var menaces := {}
	var a_faire := []
	for f in fiches:
		compte[f.c] = 0
	for f in fiches:
		for qj in f.quetes:
			var q = _index.get(qj.id)
			if q == null or q.get("cibles", 0) == 0:
				continue
			if qj.cibles.size() > 0:
				for c in qj.cibles:
					compte[c] = compte.get(c, 0) + 1
					if q.get("role", "") == "nuire":
						menaces[c] = true
			else:
				a_faire.append([f, qj, q])
	a_faire.sort_custom(func(x, y): return _rang(x[2]) < _rang(y[2]))
	for item in a_faire:
		var f = item[0]
		var qj = item[1]
		var q = item[2]
		var candidats := []
		for x in fiches:
			if x.c != f.c and x.c != qj.partenaire:
				candidats.append(x.c)
		candidats.shuffle()
		var protege: bool = q.get("role", "") == "proteger"
		candidats.sort_custom(func(a, b):
			if protege and menaces.has(a) != menaces.has(b):
				return menaces.has(a)
			return compte[a] < compte[b])
		qj.cibles = candidats.slice(0, q.cibles)
		for c in qj.cibles:
			compte[c] += 1
			if q.get("role", "") == "nuire":
				menaces[c] = true


# Nombre de changements de quête par joueur : un entier de 0 à MAX_CHANGEMENTS (un booléen dans la 1.1).
func _normaliser_options() -> void:
	var n = options.get("changement", 1)
	if n is bool:
		n = 1 if n else 0
	options.changement = clampi(int(n), 0, MAX_CHANGEMENTS)


func _restants(f) -> int:
	return maxi(0, options.changement - f.get("changes", 0))


func marquer_lu(peer: int) -> void:
	var f = _fiche_peer(peer)
	if f and phase == "revelation" and not f.lu:
		f.lu = true
		sauver()
		maj_tous()


func changer_quete(peer: int, index: int) -> void:
	var f = _fiche_peer(peer)
	if f == null or phase != "revelation" or _restants(f) <= 0:
		return
	if index < 0 or index >= f.quetes.size() or f.quetes[index].partenaire >= 0:
		return
	var prises := {}
	for x in joueurs.values():
		for qj in x.quetes:
			prises[qj.id] = true
	var choix := _disponibles(f.quetes[index].type == "secondaire", joueurs.size()).filter(func(q):
		return not q.get("duo", false) and not prises.has(q.id))
	# On évite de redonner une quête que ce joueur a déjà écartée, tant que la réserve le permet.
	var neuves := choix.filter(func(q): return not f.rejetees.has(q.id))
	if not neuves.is_empty():
		choix = neuves
	if choix.is_empty():
		return
	f.rejetees.append(f.quetes[index].id)
	f.quetes[index] = _nouvelle(choix.pick_random(), f.quetes[index].type, -1, f.niveau)
	f.changes += 1
	_choisir_cibles(_fiches())
	sauver()
	_envoyer_secrets(f)


# ---------------------------------------------------------------- horloge et coups du destin

static func _destin_vierge() -> Dictionary:
	return {"prochain": -1, "base": 0, "actif": {}, "journal": [], "recents": []}


func temps() -> int:
	return horloge.cumul + (Time.get_ticks_msec() - horloge.depuis if horloge.depuis >= 0 else 0)


func _diffuser_horloge() -> void:
	_dernier_sync = Time.get_ticks_msec()
	r.diffuser("r_horloge", [temps(), horloge.depuis >= 0])


func _basculer_horloge() -> void:
	if horloge.depuis >= 0:
		horloge.cumul = temps()
		horloge.depuis = -1
	else:
		horloge.depuis = Time.get_ticks_msec()
		if destin.prochain < 0:
			_planifier()
	_diffuser_horloge()
	sauver()
	maj_tous()


func _planifier() -> void:
	var f = FREQUENCES.get(options.destin)
	if f == null:
		destin.prochain = -1
		return
	destin.base = temps()
	destin.prochain = destin.base + int(randf_range(f[0], f[1]) * 60000.0)


func tic() -> void:
	var maintenant := Time.get_ticks_msec()
	if maintenant - _dernier_tic < 250:
		return
	_dernier_tic = maintenant
	if phase != "jeu" or horloge.depuis < 0:
		return
	var t := temps()
	if not destin.actif.is_empty() and t >= destin.actif.fin:
		_fin_evenement()
	if destin.prochain >= 0 and t >= destin.prochain:
		if not destin.actif.is_empty():
			destin.prochain = destin.actif.fin + 60000
		else:
			declencher()
	if maintenant - _dernier_sync > 10000:
		_diffuser_horloge()


func declencher() -> void:
	var vivants := _fiches().filter(func(f): return not f.elimine)
	var possibles := Donnees.destins(jeu).filter(func(e):
		return e.get("joueurs", 0) <= vivants.size() and (not e.has("duree") or destin.actif.is_empty()))
	var frais := possibles.filter(func(e): return not destin.recents.has(e.id))
	if not frais.is_empty():
		possibles = frais
	if possibles.is_empty():
		return
	var e = possibles.pick_random()
	vivants.shuffle()
	var cibles := vivants.slice(0, e.get("joueurs", 0))
	var subs := {}
	if cibles.size() > 0:
		subs["{X}"] = _tok(cibles[0].c)
	if cibles.size() > 1:
		subs["{Y}"] = _tok(cibles[1].c)
	if e.get("revele", false):
		var cat_nom := "inconnue"
		for qj in cibles[0].quetes:
			if qj.type == "principale" and _index.has(qj.id):
				cat_nom = Donnees.categories(jeu)[_index[qj.id].cat].nom
		subs["{CAT}"] = cat_nom
	var t := temps()
	var duree: int = e.get("duree", 0)
	var ev := {"type": "debut", "id": e.id, "titre": e.titre, "texte": _remplacer(e.texte, subs), "t": t,
		"duree": duree, "fin": t + duree * 60000 if duree > 0 else -1}
	destin.recents = ([e.id] + destin.recents).slice(0, 6)
	destin.journal.push_front(ev)
	if duree > 0:
		destin.actif = ev.duplicate()
		destin.actif["texte_fin"] = _remplacer(e.get("fin", ""), subs)
	_planifier()
	r.diffuser("r_evenement", [ev])
	if e.get("secret", false) and cibles.size() > 0:
		var ordre: String = e.ordres.pick_random()
		cibles[0].ordres.push_front({"texte": ordre, "t": t})
		if cibles[0].connecte:
			r.envoyer(cibles[0].peer, "r_ordre", [ordre])
		if hors_ligne:
			r.ordre_animateur.emit(cibles[0].c, ordre)
	sauver()
	maj_tous()


func _fin_evenement() -> void:
	var a: Dictionary = destin.actif
	destin.actif = {}
	var ev := {"type": "fin", "id": a.id, "titre": a.titre, "texte": a.get("texte_fin", ""), "t": temps(), "duree": 0, "fin": -1}
	destin.journal.push_front(ev)
	r.diffuser("r_evenement", [ev])
	sauver()
	maj_tous()


static func _remplacer(t: String, subs: Dictionary) -> String:
	for k in subs:
		t = t.replace(k, subs[k])
	return t


# ---------------------------------------------------------------- jugement

func _debut_jugement() -> void:
	if horloge.depuis >= 0:
		_basculer_horloge()
	var res := {}
	var ordre := []
	for f in _fiches():
		ordre.append(f.jeton)
		var votes := []
		var debiteurs := []
		for qj in f.quetes:
			votes.append({})
			debiteurs.append(-1)
		res[f.jeton] = {"revele": false, "votes": votes, "debiteurs": debiteurs, "victoire": false, "bonus": 0}
	jugement = {"etape": "revelations", "i": 0, "ordre": ordre, "res": res, "poignard": {}}
	phase = "jugement"
	_diffuser_jugement()
	maj_tous()


static func _verdict(votes: Dictionary) -> bool:
	var oui := 0
	var non := 0
	for v in votes.values():
		if v:
			oui += 1
		else:
			non += 1
	return oui > 0 and oui >= non


func _gagnants_poignard() -> Array:
	var decompte := {}
	for c in jugement.get("poignard", {}).values():
		decompte[c] = decompte.get(c, 0) + 1
	var meilleur := 0
	for n in decompte.values():
		meilleur = max(meilleur, n)
	return decompte.keys().filter(func(c): return meilleur > 0 and decompte[c] == meilleur)


func _points(f) -> int:
	var rj = jugement.res[f.jeton]
	var total := 0
	for k in f.quetes.size():
		if _accomplie(f, k) and _index.has(f.quetes[k].id):
			total += _index[f.quetes[k].id].points
	total += (1 if rj.victoire else 0) + rj.bonus
	for d in _dettes_de(f):
		total -= d.points
	if _gagnants_poignard().has(f.c):
		total += 1
	return total


# Dettes impayées de ce joueur : quêtes « à dette » échouées (comme L’Usurier) dont il a été désigné débiteur.
func _dettes_de(f) -> Array:
	var liste := []
	for g in _fiches():
		if g == f or not jugement.res.has(g.jeton):
			continue
		var rg = jugement.res[g.jeton]
		var debiteurs: Array = rg.get("debiteurs", [])
		for k in mini(debiteurs.size(), g.quetes.size()):
			var q = _index.get(g.quetes[k].id)
			if q and q.get("dette", 0) > 0 and debiteurs[k] == f.c and not _accomplie(g, k):
				liste.append({"c": g.c, "titre": q.titre, "points": q.dette})
	return liste


# Le créancier (ou l’hôte) désigne qui lui doit de l’or ; -1 efface.
func designer_debiteur(peer: int, k: int, c: int, par_hote := false) -> void:
	if phase != "jugement" or jugement.etape != "revelations":
		return
	var f = joueurs[jugement.ordre[jugement.i]]
	var rj = jugement.res[f.jeton]
	var demandeur = _fiche_peer(peer)
	if not par_hote and (demandeur == null or demandeur.jeton != f.jeton):
		return
	if not rj.revele or k < 0 or k >= f.quetes.size() or _index.get(f.quetes[k].id, {}).get("dette", 0) <= 0:
		return
	if c != -1 and (c == f.c or _fiche_couleur(c) == null):
		return
	if not rj.has("debiteurs"):
		rj.debiteurs = []
		for x in f.quetes:
			rj.debiteurs.append(-1)
	rj.debiteurs[k] = c
	_diffuser_jugement()


func etat_jugement() -> Dictionary:
	if jugement.is_empty():
		return {}
	if jugement.etape == "poignard":
		var decompte := {}
		for c in jugement.poignard.values():
			decompte[c] = decompte.get(c, 0) + 1
		return {"etape": "poignard", "votes": jugement.poignard.duplicate(), "decompte": decompte, "gagnants": _gagnants_poignard()}
	var f = joueurs[jugement.ordre[jugement.i]]
	var rj = jugement.res[f.jeton]
	var votes := []
	var verdicts := []
	var dettes := []
	var suivis := []
	for k in f.quetes.size():
		var q = _index.get(f.quetes[k].id)
		var v: Dictionary = rj.votes[k]
		var oui := v.values().count(true)
		votes.append({"oui": oui, "non": v.size() - oui, "detail": v.duplicate()})
		# Avant que le sceau soit brisé, rien de ce que le jeu a vérifié ne doit filtrer.
		verdicts.append(rj.revele and _accomplie(f, k))
		var s := _suivi(f, k).duplicate() if rj.revele else {}
		if not s.is_empty():
			s.tranchee = _tranchee(f, k)
			s.contestee = rj.get("contestees", {}).has(k)
			if q and q.suivi.has("quoi"):
				s.quoi = q.suivi.quoi
		suivis.append(s)
		dettes.append(q.get("dette", 0) if q else 0)
	return {
		"etape": "revelations", "i": jugement.i, "n": jugement.ordre.size(), "c": f.c, "pseudo": f.pseudo,
		"revele": rj.revele, "quetes": _quetes_pour(f, true) if rj.revele else [], "votes": votes,
		"verdicts": verdicts, "victoire": rj.victoire, "bonus": rj.bonus, "total": _points(f) if rj.revele else rj.bonus, "suivis": suivis,
		"dettes": dettes, "debiteurs": rj.get("debiteurs", []).duplicate(), "impayes": _dettes_de(f),
	}


func _diffuser_jugement() -> void:
	r.diffuser("r_jugement", [etat_jugement()])
	sauver()


func voter(peer: int, k: int, oui: bool) -> void:
	var f = _fiche_peer(peer)
	if f == null or phase != "jugement" or jugement.etape != "revelations":
		return
	var rj = jugement.res[jugement.ordre[jugement.i]]
	if not rj.revele or k < 0 or k >= rj.votes.size() or _tranchee(joueurs[jugement.ordre[jugement.i]], k):
		return
	rj.votes[k][str(f.c)] = oui
	_diffuser_jugement()


func voter_poignard(peer: int, c: int) -> void:
	var f = _fiche_peer(peer)
	if f == null or phase != "jugement" or jugement.etape != "poignard" or c == f.c or _fiche_couleur(c) == null:
		return
	jugement.poignard[str(f.c)] = c
	_diffuser_jugement()


func _proclamer() -> void:
	var gagnants := _gagnants_poignard()
	var lignes := []
	for f in _fiches():
		var rj = jugement.res[f.jeton]
		var quetes := []
		var reussies := 0
		for k in f.quetes.size():
			var q = _index.get(f.quetes[k].id)
			var ok := _accomplie(f, k)
			reussies += int(ok)
			quetes.append({"titre": q.titre if q else "?", "ok": ok, "points": q.points if q else 0, "type": f.quetes[k].type})
		lignes.append({"c": f.c, "pseudo": f.pseudo, "quetes": quetes, "reussies": reussies, "victoire": rj.victoire,
			"bonus": rj.bonus, "poignard": gagnants.has(f.c), "dettes": _dettes_de(f), "total": _points(f)})
	lignes.sort_custom(func(a, b): return a.total > b.total)
	for l in lignes:
		var cle: String = l.pseudo.to_lower()
		var p: Dictionary = pantheon.get(cle, {"pseudo": l.pseudo, "points": 0, "parties": 0, "quetes": 0, "victoires": 0, "poignards": 0})
		p.pseudo = l.pseudo
		p.points += l.total
		p.parties += 1
		p.quetes += l.reussies
		p.victoires += int(l.victoire)
		p.poignards += int(l.poignard)
		pantheon[cle] = p
	historique.push_front({"jeu": jeu, "date": Time.get_datetime_string_from_system(false, true), "duree": temps(), "lignes": lignes})
	historique = historique.slice(0, 30)
	resultats = {"lignes": lignes, "duree": temps()}
	phase = "resultats"
	_sauver_hote()
	sauver()
	r.diffuser("r_resultats", [resultats.duplicate(true)])
	maj_tous()


func _retour_salon() -> void:
	for jeton in joueurs.keys():
		if not joueurs[jeton].connecte:
			joueurs.erase(jeton)
	for f in joueurs.values():
		f.quetes = []
		f.ordres = []
		f.lu = false
		f.changes = 0
		f.rejetees = []
		f.elimine = false
		f.suivi = {}
	phase = "salon"
	jugement = {}
	resultats = {}
	destin = _destin_vierge()
	horloge = {"cumul": 0, "depuis": -1}
	sauver()
	maj_tous()
	_diffuser_horloge()
	r.diffuser("r_journal", [[]])
	r.diffuser("r_jugement", [{}])
	r.diffuser("r_resultats", [{}])
	for f in joueurs.values():
		_envoyer_secrets(f)


# ---------------------------------------------------------------- commandes de l'hôte

func action_hote(action: String, arg: Variant = null) -> void:
	var rj = null
	if phase == "jugement" and jugement.etape == "revelations":
		rj = jugement.res[jugement.ordre[jugement.i]]
	match action:
		"options":
			if phase == "salon" and arg is Dictionary:
				options.merge(arg, true)
				_normaliser_options()
				_sauver_hote()
				maj_tous()
		"jeu":
			if phase == "salon" and Donnees.existe(str(arg)) and arg != jeu:
				_definir_jeu(arg)
				r.profil.jeu = jeu
				r.sauver_profil()
				maj_tous()
		"participer":
			if phase != "salon":
				return
			if arg:
				rejoindre(1, r.profil.jeton, r.profil.pseudo, r.profil.couleur, r.VERSION)
			elif fiche_jeton(r.profil.jeton):
				joueurs.erase(r.profil.jeton)
				r.envoyer(1, "r_moi", [{}])
				maj_tous()
		"exclure":
			var f = _fiche_couleur(int(arg))
			if f and phase == "salon" and f.peer != 1:
				joueurs.erase(f.jeton)
				r.refuser(f.peer, "L’hôte t’a retiré du salon.")
				maj_tous()
		"distribuer":
			if phase == "salon" or phase == "revelation":
				var err := distribuer()
				if err != "":
					r.info.emit(err)
		"commencer":
			if phase == "revelation":
				phase = "jeu"
				sauver()
				maj_tous()
		"horloge":
			if phase == "jeu":
				_basculer_horloge()
		"horloge_zero":
			if phase == "jeu":
				horloge.cumul = 0
				if horloge.depuis >= 0:
					horloge.depuis = Time.get_ticks_msec()
				destin.prochain = -1
				if horloge.depuis >= 0:
					_planifier()
				_diffuser_horloge()
				sauver()
				maj_tous()
		"frequence":
			if FREQUENCES.has(arg) or arg == "aucun":
				options.destin = arg
				_sauver_hote()
				destin.prochain = -1
				if phase == "jeu" and horloge.depuis >= 0:
					_planifier()
				maj_tous()
		"destin":
			if phase == "jeu":
				declencher()
		"eliminer":
			var f = _fiche_couleur(int(arg))
			if f and phase == "jeu":
				f.elimine = not f.elimine
				sauver()
				maj_tous()
		"jugement":
			if phase == "jeu":
				_debut_jugement()
		"reveler":
			if rj:
				rj.revele = true
				_diffuser_jugement()
		"suivant":
			if rj and rj.revele:
				if jugement.i < jugement.ordre.size() - 1:
					jugement.i += 1
				else:
					jugement.etape = "poignard"
				_diffuser_jugement()
		"precedent":
			if phase == "jugement":
				if jugement.etape == "poignard":
					jugement.etape = "revelations"
				elif jugement.i > 0:
					jugement.i -= 1
				_diffuser_jugement()
		"victoire":
			if rj:
				rj.victoire = not rj.victoire
				_diffuser_jugement()
		"debiteur":
			if arg is Array and arg.size() == 2:
				designer_debiteur(0, int(arg[0]), int(arg[1]), true)
		"contester":
			# Le suivi s’est trompé : l’hôte rend la quête au vote (ou revient à ce que le jeu a vu).
			var k := int(arg)
			if rj and rj.revele and k >= 0 and k < rj.votes.size():
				if not rj.has("contestees"):
					rj.contestees = {}
				if not rj.contestees.erase(k):
					rj.contestees[k] = true
				_diffuser_jugement()
		"bonus":
			if rj:
				rj.bonus = clampi(rj.bonus + int(arg), -9, 9)
				_diffuser_jugement()
		"proclamer":
			if phase == "jugement" and jugement.etape == "poignard":
				_proclamer()
		"nouvelle", "annuler":
			if phase != "salon":
				_retour_salon()
		"grimoire":
			if arg is Array:
				# Le grimoire ne montre que le jeu en cours : on garde ce qui est désactivé pour les autres.
				off = off.filter(func(x): return not _index.has(x)) + arg
				_sauver_hote()
				maj_tous()


# ---------------------------------------------------------------- sauvegardes

## La partie en cours est chiffrée sur le disque de l'hôte : on peut la reprendre après un plantage,
## sans pouvoir y lire les quêtes des autres en ouvrant le fichier.
func sauver() -> void:
	if phase == "salon" or phase == "resultats":
		oublier_partie(hors_ligne)
		return
	var fa := FileAccess.open_encrypted_with_pass(_fichier, FileAccess.WRITE, CLE)
	if fa == null:
		return
	fa.store_var({"id": id, "tirage": tirage, "jeu": jeu, "nom": nom, "phase": phase, "options": options, "joueurs": joueurs,
		"horloge": {"cumul": temps(), "depuis": -1}, "destin": destin, "jugement": jugement})
	fa.close()


func _charger_partie() -> void:
	var fa := FileAccess.open_encrypted_with_pass(_fichier, FileAccess.READ, CLE)
	if fa == null:
		return
	var d = fa.get_var()
	fa.close()
	if not (d is Dictionary) or not d.has("joueurs"):
		return
	id = d.id
	nom = d.nom
	_definir_jeu(d.get("jeu", Donnees.JEU_DEFAUT))
	phase = d.phase
	tirage = d.get("tirage", 0)
	options.merge(d.options, true)
	_normaliser_options()
	joueurs = d.joueurs
	horloge = d.horloge
	destin = d.destin
	jugement = d.jugement
	for f in joueurs.values():
		# Sauvegardes de la 1.1 : un seul changement possible, noté par un booléen.
		if not f.has("changes"):
			f.changes = 1 if f.get("change", false) else 0
			f.rejetees = []
			f.erase("change")
		if not f.has("niveau"):
			f.niveau = Donnees.NIVEAU_DEFAUT
		if hors_ligne:
			_prochain_virtuel = maxi(_prochain_virtuel, f.peer + 1)
		else:
			f.connecte = false
			f.peer = -1


func _charger_hote() -> void:
	var cfg := ConfigFile.new()
	cfg.load(FICHIER_HOTE)
	options.merge(cfg.get_value("hote", "options", {}), true)
	_normaliser_options()
	off = cfg.get_value("hote", "off", [])
	pantheon = cfg.get_value("hote", "pantheon", {})
	historique = cfg.get_value("hote", "historique", [])


func _sauver_hote() -> void:
	var cfg := ConfigFile.new()
	cfg.load(FICHIER_HOTE) # garde les autres sections (joueurs du mode animateur)
	cfg.set_value("hote", "options", options)
	cfg.set_value("hote", "off", off)
	cfg.set_value("hote", "pantheon", pantheon)
	cfg.set_value("hote", "historique", historique)
	cfg.save(FICHIER_HOTE)


func effacer_pantheon() -> void:
	pantheon = {}
	historique = []
	_sauver_hote()
	maj_tous()


# ---------------------------------------------------------------- mode animateur (hors ligne)

## Ajoute un joueur sans PC : l'animateur gère sa couleur, son pseudo et lui montre ses quêtes.
func ajouter_virtuel(pseudo: String) -> void:
	if not hors_ligne or phase != "salon" or joueurs.size() >= _max():
		return
	var peer := _prochain_virtuel
	_prochain_virtuel += 1
	rejoindre(peer, "v%d" % peer, pseudo, _premiere_libre(), r.VERSION)


## L'animateur tranche lui-même chaque quête au lieu du vote des joueurs.
func verdict_animateur(k: int, oui: bool) -> void:
	if not hors_ligne or phase != "jugement" or jugement.etape != "revelations":
		return
	var rj = jugement.res[jugement.ordre[jugement.i]]
	if rj.revele and k >= 0 and k < rj.votes.size():
		rj.votes[k] = {"mj": oui}
		_diffuser_jugement()


## L'animateur décerne le Poignard d'or (un second clic sur le même joueur l'annule).
func poignard_animateur(c: int) -> void:
	if not hors_ligne or phase != "jugement" or jugement.etape != "poignard":
		return
	if jugement.poignard.get("mj", -1) == c:
		jugement.poignard = {}
	elif _fiche_couleur(c) != null:
		jugement.poignard = {"mj": c}
	_diffuser_jugement()


## Pour l'écran de l'animateur : les quêtes de chacun, prêtes à afficher.
func quetes_de(c: int) -> Array:
	var f = _fiche_couleur(c)
	return _quetes_pour(f, false) if f else []


func ordres_de(c: int) -> Array:
	var f = _fiche_couleur(c)
	return f.ordres.duplicate() if f else []


func fiche_de(c: int):
	return _fiche_couleur(c)
