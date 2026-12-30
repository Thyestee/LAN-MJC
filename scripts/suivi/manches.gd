## Suit les manches d'un match à partir des lectures successives du bandeau : qui est sorti, dans quel ordre, qui gagne.
extends RefCounted

signal manche_finie(rangs: Dictionary) # case -> rang (1 : vainqueur) ; les ex æquo partagent leur rang
signal match_fini
signal match_commence

const DELAI_POINTS := 1500 # ms : les engrenages peuvent s'allumer un peu après le retour des portraits
const DELAI_ABSENCE := 4000
const LECTURES := 3 # lectures identiques avant de croire au retour d’un éliminé (2 pour le reste)
const DOUTES_MAX := 12 # au-delà, ce n’est pas une explosion : le personnage est simplement bleu et blanc

var ouvert := false
var points := [0, 0, 0, 0]
var _brut := [[], [], [], []] # les dernières lectures de chaque case
var _doutes := [0, 0, 0, 0]
var _coureurs := {}
var _sortis: Array = [] # groupes de cases, dans l'ordre des éliminations
var _ignores := {} # portraits encore rayés d'une manche déjà comptée
var _gagnant := -1
var _echeance := -1
var _vu_a := 0


func lecture(cases: Array, t: int) -> void:
	var vues := cases.filter(func(c): return c.vu).size()
	if vues >= 2:
		_vu_a = t
	if not ouvert:
		if vues < 2:
			return
		_ouvrir()
	elif vues == 0:
		if _echeance >= 0 and t >= _echeance:
			_clore_manche()
		if t - _vu_a > DELAI_ABSENCE:
			clore_match()
		return
	var groupe := []
	for i in cases.size():
		var c: Dictionary = cases[i]
		if not c.vu:
			_brut[i] = []
			continue
		_doutes[i] = _doutes[i] + 1 if c.get("doute", false) else 0
		if _doutes[i] > 0 and _doutes[i] < DOUTES_MAX:
			_brut[i] = []
			continue
		_brut[i] = (_brut[i] + [[c.sorti, c.points]]).slice(-LECTURES)
		var n: int = _brut[i].size()
		if n < 2 or _brut[i][n - 1] != _brut[i][n - 2]:
			continue # une seule lecture ne suffit pas : un objet peut passer devant
		if not _coureurs.has(i):
			_coureurs[i] = true
			points[i] = c.points # déjà affichés quand on arrive : ce n’est pas une victoire
		if c.points < points[i]:
			# Les engrenages s'éteignent : un nouveau match a commencé sans que le bandeau disparaisse.
			clore_match()
			_ouvrir()
			return
		if c.points > points[i]:
			points[i] = c.points
			_gagnant = i
			_programmer(t)
		if c.sorti:
			if not _ignores.has(i) and not _est_sorti(i):
				groupe.append(i)
		elif _ignores.has(i):
			_ignores.erase(i)
		elif _est_sorti(i) and n == LECTURES and _brut[i].all(func(x): return not x[0]):
			_programmer(t) # un éliminé revient : la manche précédente est terminée
	if not groupe.is_empty() and _echeance < 0:
		_sortis.append(groupe)
	if _echeance >= 0 and t >= _echeance:
		_clore_manche(cases)


func _programmer(t: int) -> void:
	if _echeance < 0:
		_echeance = t + DELAI_POINTS


func _est_sorti(i: int) -> bool:
	return _sortis.any(func(g): return g.has(i))


func _ouvrir() -> void:
	ouvert = true
	points = [0, 0, 0, 0]
	_brut = [[], [], [], []]
	_coureurs = {}
	_sortis = []
	_ignores = {}
	_gagnant = -1
	_echeance = -1
	match_commence.emit()


func _clore_manche(cases := []) -> void:
	_echeance = -1
	var restants := _coureurs.keys().filter(func(i): return not _est_sorti(i))
	if _gagnant < 0 and restants.size() > 1:
		# Personne n’a marqué et il reste du monde : ce n’était pas une fin de manche, mais un portrait mal lu.
		for i in cases.size():
			if cases[i].vu and not cases[i].sorti:
				_sortis = _sortis.map(func(x): return x.filter(func(y): return y != i)).filter(func(x): return not x.is_empty())
		return
	var g := _gagnant
	# Le dernier en course a gagné, mais on ne le déduit que si le bandeau a disparu avant les points :
	# s’il est là et que personne n’y marque, le vainqueur est une case qu’on n’arrive pas à lire.
	if g < 0 and cases.is_empty() and restants.size() == 1:
		g = restants[0]
	if g >= 0 or not _sortis.is_empty():
		var ordre := []
		if g >= 0:
			ordre.append([g])
		var autres := restants.filter(func(i): return i != g)
		if not autres.is_empty():
			ordre.append(autres)
		var fin := _sortis.duplicate()
		fin.reverse()
		for groupe in fin:
			var l: Array = groupe.filter(func(i): return i != g)
			if not l.is_empty():
				ordre.append(l)
		var rangs := {}
		var rang := 1 if g >= 0 else 2
		for groupe in ordre:
			for i in groupe:
				rangs[i] = rang
			rang += groupe.size()
		manche_finie.emit(rangs)
	_sortis = []
	_gagnant = -1
	_ignores = {}
	for i in cases.size():
		if cases[i].vu and cases[i].sorti:
			_ignores[i] = true


func clore_match() -> void:
	if not ouvert:
		return
	# La dernière manche : elle ne compte que si on en connaît le vainqueur.
	if _gagnant >= 0 or (_coureurs.size() >= 2 and _coureurs.keys().filter(func(i): return not _est_sorti(i)).size() == 1):
		_clore_manche()
	ouvert = false
	match_fini.emit()
