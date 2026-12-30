## Vérifie toutes les quêtes de tous les jeux, puis la distribution de 2 joueurs jusqu'au maximum.
## Lancement : godot --headless --path . --script res://tests/verifier_quetes.gd
extends SceneTree

const Donnees := preload("res://scripts/donnees.gd")
const Serveur := preload("res://scripts/serveur.gd")
const Regles := preload("res://scripts/suivi/regles.gd")
const Compteurs := preload("res://scripts/suivi/compteurs.gd")

var erreurs := 0


# Remplace le réseau : le serveur croit parler à de vrais clients.
class FauxReseau extends Node:
	signal info(t)
	signal ordre_animateur(c, t)
	const MAX_JOUEURS := 24
	const VERSION := "test"
	var profil := {"jeu": "wc3", "jeton": "x", "pseudo": "x", "couleur": 0}
	func envoyer(_p, _m, _a): pass
	func diffuser(_m, _a): pass
	func refuser(_p, _r): pass
	func sauver_profil(): pass


func _err(t: String) -> void:
	erreurs += 1
	print("ERREUR ", t)


func _init() -> void:
	var vus := {}
	var communes := Donnees.Communes.QUETES.map(func(q): return q.id)
	for jeu in Donnees.JEUX:
		var cats := Donnees.categories(jeu)
		for q in Donnees.quetes(jeu):
			var cle: String = q.id
			if vus.has(cle) and not communes.has(cle):
				_err("identifiant en double : " + cle)
			vus[cle] = true
			if not cats.has(q.cat):
				_err("catégorie inconnue : " + cle)
			var brut := " ".join(q.objectifs)
			if brut.contains("{A}") != (q.get("cibles", 0) >= 1) or brut.contains("{B}") != (q.get("cibles", 0) >= 2):
				_err("cibles incohérentes : " + cle)
			if brut.contains("{P}") != q.get("duo", false):
				_err("partenaire incohérent : " + cle)
			var versions := []
			for n in 3:
				var o := Donnees.objectifs(q, n)
				var t := " / ".join(o)
				versions.append(t)
				if o.is_empty():
					_err("aucun objectif : %s niveau %d" % [cle, n])
				for mauvais in ["<", ">", "|", "(s)", "(en)", "  ", " .", "..", " ,"]:
					if t.contains(mauvais):
						_err("texte suspect « %s » : %s niveau %d : %s" % [mauvais, cle, n, t])
			if q.has("suivi"):
				_controler_suivi(q)
			if versions[0] == versions[2]:
				_err("même texte pour débutant et expert : " + cle)
		for e in Donnees.destins(jeu):
			var nb: int = e.get("joueurs", 0)
			if e.texte.contains("{X}") != (nb >= 1) or e.texte.contains("{Y}") != (nb >= 2):
				_err("destin incohérent : " + e.id)
			if e.has("duree") != e.has("fin"):
				_err("destin sans fin : " + e.id)
	var faux := FauxReseau.new()
	for jeu in Donnees.JEUX:
		faux.profil.jeu = jeu
		var pactes := 0
		for n in range(2, Donnees.jeu(jeu).max + 1):
			var s := Serveur.new(faux, "t", false, true)
			s.joueurs.clear()
			for i in n:
				s.rejoindre(2000 + i, "j%d" % i, "J%d" % i, i, "test")
				s.changer_niveau(2000 + i, i % 3)
			for essai in 40:
				s.phase = "salon"
				var e := s.distribuer()
				if e != "":
					_err("%s à %d joueurs : %s" % [jeu, n, e])
					break
				var principales := []
				for f in s.joueurs.values():
					if f.quetes.size() != 2:
						_err("%s à %d : %d quêtes" % [jeu, n, f.quetes.size()])
					for qj in f.quetes:
						if qj.cibles.has(f.c) or qj.cibles.has(qj.partenaire):
							_err("cible invalide")
						if qj.partenaire < 0 and qj.niveau != f.niveau:
							_err("niveau perdu")
						if qj.partenaire >= 0:
							pactes += 1
							if qj.niveau != mini(f.niveau, s._fiche_couleur(qj.partenaire).niveau):
								_err("niveau de pacte faux")
						elif principales.has(qj.id):
							_err("%s à %d : quête en double %s" % [jeu, n, qj.id])
						principales.append(qj.id)
					for q in s._quetes_pour(f, false):
						for o in q.objectifs:
							if o.contains("{A}") or o.contains("{B}") or o.contains("{P}"):
								_err("joueur non remplacé : " + q.titre)
		print("%s : %d quêtes, %d coups du destin, 2 à %d joueurs, %d pactes" % [jeu, Donnees.quetes(jeu).size(), Donnees.destins(jeu).size(), Donnees.jeu(jeu).max, pactes / 2])
	_ancienne_partie(faux)
	faux.free()
	print("TOTAL ERREURS : ", erreurs)
	quit(1 if erreurs else 0)


# Une partie commencée en 1.3 n'a ni jeu ni niveau : elle doit reprendre telle quelle, sur Warcraft III.
func _ancienne_partie(faux) -> void:
	faux.profil.jeu = "wc3"
	var s := Serveur.new(faux, "t", false, true)
	s.joueurs.clear()
	for i in 4:
		s.rejoindre(3000 + i, "a%d" % i, "A%d" % i, i, "test")
	s.distribuer()
	var avant := s.joueurs.values().map(func(f): return f.quetes.map(func(q): return q.id))
	for f in s.joueurs.values():
		f.erase("niveau")
		for qj in f.quetes:
			qj.erase("niveau")
	var fa := FileAccess.open_encrypted_with_pass(Serveur.FICHIER_ANIMATION, FileAccess.WRITE, Serveur.CLE)
	fa.store_var({"id": "x", "nom": "t", "phase": s.phase, "options": s.options, "joueurs": s.joueurs,
		"horloge": s.horloge, "destin": s.destin, "jugement": {}})
	fa.close()
	faux.profil.jeu = "meccha"
	var t := Serveur.new(faux, "t", true, true)
	if t.jeu != "wc3" or t.joueurs.values().map(func(f): return f.quetes.map(func(q): return q.id)) != avant:
		_err("reprise d'une partie de la 1.3")
	for f in t.joueurs.values():
		if t._quetes_pour(f, false).size() != 2 or f.niveau != 1:
			_err("quêtes perdues à la reprise")
	print("reprise 1.3 : ", t.jeu, ", ", t.joueurs.size(), " joueurs")
	Serveur.oublier_partie(true)
	# Trop de joueurs pour le jeu choisi : la distribution s'explique au lieu de donner des doublons.
	var u := Serveur.new(faux, "t", false, true)
	u.joueurs.clear()
	u._definir_jeu("wc3")
	for i in 20:
		u.rejoindre(4000 + i, "b%d" % i, "B%d" % i, i, "test")
	u.action_hote("jeu", "meccha")
	print("20 joueurs sur Meccha : ", u.distribuer())
	if u.phase != "salon":
		_err("distribution au-delà du maximum")


# Une quête vérifiée par le jeu doit annoncer exactement ce que sa règle mesure.
func _controler_suivi(q: Dictionary) -> void:
	var s: Dictionary = q.suivi
	if not Regles.TYPES.has(s.type):
		_err("règle inconnue : " + q.id)
	for c in s.get("cles", []):
		if not Compteurs.CLES.has(c):
			_err("compteur inconnu %s : %s" % [c, q.id])
	if s.type in ["stat", "stat_match", "sobre"] and s.get("cles", []).is_empty():
		_err("règle sans compteur : " + q.id)
	if s.type in ["devant", "chute", "cible_gagne"] and q.get("cibles", 0) < 1:
		_err("règle sans cible : " + q.id)
	if s.type in ["finale_avec", "course_au"] and not q.get("duo", false):
		_err("règle sans partenaire : " + q.id)
	for n in 3:
		var r := Regles.pour(q, n, [1], 2)
		var texte := " ".join(Donnees.objectifs(q, n))
		var attendu := []
		if s.type == "sobre":
			attendu.append(r.max)
		elif s.get("but") is Array:
			attendu.append(r.but)
		for x in attendu:
			if RegEx.create_from_string("\\b%d\\b" % x).search(texte) == null:
				_err("%s niveau %d : la règle attend %d, pas le texte : %s" % [q.id, n, x, texte])
