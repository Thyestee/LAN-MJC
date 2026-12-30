## Vérifie les règles du suivi de SpeedRunners et la reconstitution des manches.
## Lancement : godot --headless --path . --script res://tests/verifier_suivi.gd
extends SceneTree

const Regles := preload("res://scripts/suivi/regles.gd")
const Manches := preload("res://scripts/suivi/manches.gd")
const Compteurs := preload("res://scripts/suivi/compteurs.gd")
var erreurs := 0
var essais := 0


func _verifier(quoi: String, obtenu: Variant, attendu: Variant) -> void:
	essais += 1
	if var_to_str(obtenu) != var_to_str(attendu):
		erreurs += 1
		print("ERREUR ", quoi, " : obtenu ", obtenu, ", attendu ", attendu)


func _regle(d: Dictionary, manches: Array, stats := {}, releve := true) -> Array:
	var r := {"but": 1, "max": 1, "A": 2, "P": 2}
	r.merge(d, true)
	var j := [{"manches": manches, "stats": stats, "releve": releve}]
	var x := Regles.evaluer(r, j, 1)
	return [x.etat, x.fait, x.fiable]


func _init() -> void:
	# Joueur 1 = moi, 2 = cible ou partenaire. Rang 1 = vainqueur.
	var g := {1: 1, 2: 2, 3: 3, 4: 4}
	var p := {1: 4, 2: 1, 3: 2, 4: 3}
	var t := {1: 2, 2: 4, 3: 1, 4: 3}
	_verifier("manches", _regle({"type": "manches", "but": 2}, [g, p, g]), ["reussie", 2, true])
	_verifier("manches en cours", _regle({"type": "manches", "but": 3}, [g, p, g]), ["en_cours", 2, true])
	_verifier("manches_match", _regle({"type": "manches_match", "but": 2}, [g, g]), ["reussie", 2, true])
	_verifier("finale", _regle({"type": "finale", "but": 2}, [g, p, t]), ["reussie", 2, true])
	_verifier("finale à égalité", _regle({"type": "finale"}, [{1: 2, 2: 2, 3: 1}]), ["en_cours", 0, true])
	_verifier("finale à deux", _regle({"type": "finale"}, [{1: 1, 2: 2}]), ["en_cours", 0, true])
	_verifier("sorti_premier", _regle({"type": "sorti_premier"}, [g, p]), ["reussie", 1, true])
	_verifier("revanche", _regle({"type": "revanche", "max": 1}, [p, g]), ["reussie", 1, true])
	_verifier("revanche manquée", _regle({"type": "revanche", "max": 1}, [p, t]), ["en_cours", 0, true])
	_verifier("revanche souple", _regle({"type": "revanche", "max": 2}, [p, t]), ["reussie", 1, true])
	_verifier("devant", _regle({"type": "devant", "but": 3}, [g, p, t]), ["en_cours", 2, true])
	_verifier("chute", _regle({"type": "chute"}, [g, t]), ["reussie", 1, true])
	_verifier("cible_gagne", _regle({"type": "cible_gagne"}, [g, p]), ["reussie", 1, true])
	_verifier("cible jamais croisée", _regle({"type": "devant"}, [{1: 1, 3: 2}]), ["en_cours", 0, false])
	_verifier("ma case inconnue", _regle({"type": "manches"}, [{2: 1, 3: 2, -10: 3}]), ["en_cours", 0, false])
	_verifier("finale_avec", _regle({"type": "finale_avec"}, [g]), ["reussie", 1, true])
	_verifier("course_au gagnée", _regle({"type": "course_au", "but": 2}, [p, g, g, p]), ["reussie", 2, true])
	_verifier("course_au perdue", _regle({"type": "course_au", "but": 2}, [g, p, p, g]), ["ratee", 1, true])
	_verifier("stat", _regle({"type": "stat", "cles": ["jumps", "died"], "but": 5}, [], {"jumps": 4, "died": 2}), ["reussie", 5, true])
	_verifier("stat sans relevé", _regle({"type": "stat", "cles": ["jumps"], "but": 5}, [g], {}, false), ["en_cours", 0, false])
	_verifier("sobre", _regle({"type": "sobre", "cles": ["hooks_shot"], "max": 4}, [p, g], {"hooks_shot": 4}), ["reussie", 1, true])
	_verifier("sobre dépassé", _regle({"type": "sobre", "cles": ["hooks_shot"], "max": 4}, [g], {"hooks_shot": 5}), ["en_cours", 0, true])
	_verifier("sobre sans victoire", _regle({"type": "sobre", "cles": ["hooks_shot"], "max": 4}, [p], {"hooks_shot": 1}), ["en_cours", 0, true])
	var incomplet := [{"manches": [g], "stats": {"jumps": 9}, "releve": true}, {"manches": [g], "stats": {}, "releve": false}]
	for essai in [[5, "reussie", true], [20, "en_cours", false]]:
		var r := Regles.evaluer({"type": "stat", "cles": ["jumps"], "but": essai[0]}, incomplet, 1)
		_verifier("un match sans compteurs, but %d" % essai[0], [r.etat, r.fiable], [essai[1], essai[2]])
	_manches()
	_compteurs()
	print("%d essais, TOTAL ERREURS : %d" % [essais, erreurs])
	quit(1 if erreurs else 0)


# Chaque image est décrite par « o0 X1 -- o0 » : en course, éliminé, illisible ; le chiffre est le nombre de points.
func _jouer(images: Array) -> Array:
	var m := Manches.new()
	var res := []
	m.manche_finie.connect(func(r): res.append(r))
	m.match_fini.connect(func(): res.append("fin"))
	var temps := 0
	for x in images:
		var cases := []
		for c in String(x[0]).split(" "):
			cases.append({"vu": c != "--", "sorti": c.begins_with("X"), "points": int(c.right(1)) if c != "--" else 0, "doute": c.begins_with("?")})
		var fin: int = temps + int(x[1] * 1000)
		while temps < fin:
			m.lecture(cases, temps)
			temps += 250
	return res


func _manches() -> void:
	_verifier("deux manches", _jouer([
		["o0 o0 o0 o0", 3], ["X0 o0 o0 o0", 2], ["X0 X0 o0 o0", 2], ["-- X0 o0 --", 1], ["X0 X0 o0 X0", 1], ["-- -- -- --", 1],
		["o0 o0 o1 o0", 4], ["o0 o0 o1 X0", 2], ["o0 X0 X1 X0", 2], ["o1 o0 o1 o0", 3], ["-- -- -- --", 6]]),
		[{2: 1, 3: 2, 1: 3, 0: 4}, {0: 1, 1: 2, 2: 2, 3: 4}, "fin"])
	_verifier("points avant les portraits", _jouer([
		["o0 o0 o0 o0", 2], ["X0 o0 o0 o0", 1], ["X0 X0 o0 o0", 1], ["X0 X0 o1 X0", 4], ["o0 o0 o1 o0", 3], ["-- -- -- --", 6]]),
		[{2: 1, 3: 2, 1: 3, 0: 4}, "fin"])
	_verifier("lecture isolée fausse", _jouer([
		["o0 o0 o0 o0", 2], ["X0 o0 o0 o0", 0.25], ["o0 o0 o0 o0", 2], ["-- -- -- --", 6]]), ["fin"])
	_verifier("faux retour d’un éliminé", _jouer([
		["o0 o0 o0 o0", 2], ["X0 o0 o0 o0", 1.5], ["o0 o0 o0 o0", 1], ["X0 o0 o0 o0", 3], ["X0 X0 o0 o0", 2], ["X0 X0 X0 o0", 1],
		["o0 o0 o0 o1", 3], ["-- -- -- --", 6]]), [{3: 1, 2: 2, 1: 3, 0: 4}, "fin"])
	_verifier("explosion sur un portrait", _jouer([
		["o0 o0 o0 o0", 2], ["X0 o0 o0 o0", 1.5], ["?0 o0 o0 o0", 2], ["X0 X0 o0 o0", 2], ["X0 X0 X0 o0", 1],
		["o0 o0 o0 o1", 3], ["-- -- -- --", 6]]), [{3: 1, 2: 2, 1: 3, 0: 4}, "fin"])
	_verifier("vainqueur dans une case illisible", _jouer([
		["o0 o0 o0 --", 2], ["X0 o0 o0 --", 2], ["X0 o0 X0 --", 2], ["o0 o0 o0 --", 3], ["-- -- -- --", 6]]), [{1: 2, 2: 3, 0: 4}, "fin"])
	_verifier("match quitté en route", _jouer([["o0 o0 o0 o0", 2], ["X0 o0 o0 o0", 2], ["-- -- -- --", 6]]), ["fin"])
	_verifier("dernière manche sans points", _jouer([
		["o0 o2 -- --", 2], ["X0 o2 -- --", 2], ["-- -- -- --", 6]]), [{1: 1, 0: 2}, "fin"])
	_verifier("deux matchs collés", _jouer([
		["o0 o2 -- --", 2], ["X0 o2 -- --", 2], ["o0 o3 -- --", 3], ["o0 o0 -- --", 3], ["o0 X0 -- --", 2], ["o1 o0 -- --", 3], ["-- -- -- --", 6]]),
		[{1: 1, 0: 2}, "fin", {0: 1, 1: 2}, "fin"])


# Un faux fichier de Steam, au même format binaire : gains, écriture en cours, fichier tronqué.
func _fichier(chemin: String, sauts: int, court := false) -> void:
	var b := StreamPeerBuffer.new()
	var chaine := func(s: String):
		b.put_data(s.to_utf8_buffer())
		b.put_u8(0)
	b.put_u8(0)
	chaine.call("cache")
	b.put_u8(0)
	chaine.call("28")
	b.put_u8(2)
	chaine.call("data")
	b.put_32(sauts)
	b.put_u8(8)
	b.put_u8(2)
	chaine.call("PendingChanges")
	b.put_32(0)
	b.put_u8(8)
	b.put_u8(8)
	var f := FileAccess.open(chemin, FileAccess.WRITE)
	f.store_buffer(b.data_array.slice(0, 20) if court else b.data_array)
	f.close()


func _compteurs() -> void:
	var c := Compteurs.new()
	c.chemin = "user://faux_stats.bin"
	_fichier(c.chemin, 100)
	c.remettre_a_zero()
	_verifier("rien de neuf", c.nouveautes(), {})
	_fichier(c.chemin, 137)
	_verifier("gain", c.nouveautes(), {"jumps": 37})
	_fichier(c.chemin, 150, true)
	_verifier("fichier tronqué", c.nouveautes(), {})
	_fichier(c.chemin, 150)
	_verifier("après la troncature", c.nouveautes(), {"jumps": 13})
	DirAccess.remove_absolute(ProjectSettings.globalize_path(c.chemin))
