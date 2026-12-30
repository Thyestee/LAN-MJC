## Décide si une quête vérifiable est réussie, d'après le journal des matchs de ce joueur.
## Journal : [{"manches": [{couleur: rang}], "stats": {compteur: gain}}]. Rang 1 : vainqueur de la manche.
##
## Une règle, dans les données des quêtes (« but » et « max » donnent une valeur par niveau) :
##   stat          somme de compteurs sur toute la partie          cles, but
##   stat_match    la même chose, en un seul match                 cles, but
##   sobre         gagner une manche dans un match où la somme des compteurs ne dépasse pas max
##   manches       manches gagnées en tout                         but
##   manches_match manches gagnées dans un même match              but
##   finale        manches finies parmi les deux derniers          but
##   sorti_premier manches où l'on sort le premier                 but
##   revanche      sortir le premier, puis finir la manche suivante au rang max ou mieux : but fois
##   devant        manches où l'on tient plus longtemps que {A}    but
##   chute         manches où {A} sort le premier et pas nous      but
##   cible_gagne   manches gagnées par {A} alors que l'on court    but
##   finale_avec   manches où l'on finit à deux avec {P}           but
##   course_au     premier de {P} et nous à gagner but manches : l'autre échoue
extends RefCounted

const TYPES = ["stat", "stat_match", "sobre", "manches", "manches_match", "finale", "sorti_premier", "revanche", "devant", "chute", "cible_gagne", "finale_avec", "course_au"]


## La règle telle qu'on l'envoie au joueur : une seule valeur par niveau, et les couleurs visées.
static func pour(q: Dictionary, niveau: int, cibles: Array, partenaire: int) -> Dictionary:
	if not q.has("suivi"):
		return {}
	var n := clampi(niveau, 0, 2)
	var r: Dictionary = q.suivi.duplicate(true)
	r.but = r.but[n] if r.get("but") is Array else r.get("but", 1)
	if r.get("max") is Array:
		r.max = r.max[n]
	r["A"] = cibles[0] if not cibles.is_empty() else -1
	r["P"] = partenaire
	r["mixte"] = q.get("mixte", false)
	return r


## {"etat": "en_cours" | "reussie" | "ratee", "fait", "but", "fiable"}
## fiable : on a vu de quoi juger. Sinon (case jamais choisie, cible jamais croisée, compteurs manquants…), la quête revient au vote.
static func evaluer(r: Dictionary, journal: Array, moi: int) -> Dictionary:
	var fait := 0
	var but: int = r.but
	var ratee := false
	match r.type:
		"stat":
			for m in journal:
				fait += _somme(m, r.cles)
		"stat_match":
			for m in journal:
				fait = maxi(fait, _somme(m, r.cles))
		"sobre":
			for m in journal:
				if m.get("releve", false) and m.manches.any(func(x): return x.get(moi, 0) == 1) and _somme(m, r.cles) <= r.max:
					fait += 1
		"manches_match":
			for m in journal:
				fait = maxi(fait, m.manches.filter(func(x): return x.get(moi, 0) == 1).size())
		"revanche":
			for m in journal:
				for i in range(1, m.manches.size()):
					if _premier_sorti(m.manches[i - 1], moi) and m.manches[i].has(moi) and m.manches[i][moi] <= r.max:
						fait += 1
		"course_au":
			var lui := 0
			for x in _manches(journal):
				if x.get(moi, 0) == 1:
					fait += 1
				elif x.get(r.P, 0) == 1:
					lui += 1
				if fait >= but:
					break
				if lui >= but:
					ratee = true
					break
		_:
			for x in _manches(journal):
				if x.has(moi) and _compte(r, x, moi):
					fait += 1
	var etat := "reussie" if fait >= but else ("ratee" if ratee else "en_cours")
	return {"etat": etat, "fait": mini(fait, but), "but": but, "fiable": _fiable(r, journal, moi, etat == "reussie")}


static func _fiable(r: Dictionary, journal: Array, moi: int, reussie: bool) -> bool:
	if r.type in ["stat", "stat_match", "sobre"]:
		# Une réussite mesurée est certaine ; un échec ne l’est que si Steam a livré les compteurs de tous les matchs vus.
		var releves := journal.filter(func(m): return m.get("releve", false)).size()
		if reussie:
			return true
		if releves == 0 or journal.any(func(m): return not m.manches.is_empty() and not m.get("releve", false)):
			return false
		if r.type != "sobre":
			return true
	var autre: int = r.A if r.type in ["devant", "chute", "cible_gagne"] else (r.P if r.type in ["finale_avec", "course_au"] else moi)
	return _manches(journal).any(func(x): return x.has(moi) and x.has(autre))


static func _compte(r: Dictionary, x: Dictionary, moi: int) -> bool:
	match r.type:
		"manches":
			return x[moi] == 1
		"finale":
			return x.size() >= 3 and _finaliste(x, moi)
		"sorti_premier":
			return _premier_sorti(x, moi)
		"devant":
			return x.has(r.A) and x[moi] < x[r.A]
		"chute":
			return _premier_sorti(x, r.A) and x[moi] < x[r.A]
		"cible_gagne":
			return x.get(r.A, 0) == 1
		"finale_avec":
			return x.size() >= 3 and _finaliste(x, moi) and _finaliste(x, r.P)
	return false


static func _manches(journal: Array) -> Array:
	var l := []
	for m in journal:
		l.append_array(m.manches)
	return l


static func _somme(m: Dictionary, cles: Array) -> int:
	var s := 0
	for k in cles:
		s += m.stats.get(k, 0)
	return s


# Les deux derniers en course ; un ex æquo à la deuxième place ne compte pas.
static func _finaliste(x: Dictionary, c: int) -> bool:
	return x.has(c) and x[c] <= 2 and x.values().filter(func(v): return v <= 2).size() <= 2


static func _premier_sorti(x: Dictionary, c: int) -> bool:
	if x.size() < 2 or not x.has(c):
		return false
	var pire: int = x.values().max()
	return pire > 1 and x[c] == pire and x.values().count(pire) == 1
