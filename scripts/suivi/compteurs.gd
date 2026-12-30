## Lit les compteurs que SpeedRunners confie à Steam (objets, dépassements, sauts…), à la fin de chaque match.
## Steam en garde une copie dans un petit fichier local : on le lit, on n'y écrit jamais.
extends RefCounted

const APP := "207140"
const CLES = {
	"weapon_hook_shot": "1", "weapon_hook_hit": "2", "weapon_hook_dodged": "3", "weapon_bomb_planted": "4", "weapon_bomb_victims": "5",
	"weapon_bomb_suicides": "6", "weapon_shockwave_fired": "8", "weapon_shockwave_obstacles_removed": "9", "weapon_shockwave_victims": "10",
	"weapon_crate_dropped": "11", "weapon_crate_suicide": "12", "weapon_crate_victims": "13", "weapon_crate_air_victims": "14",
	"weapon_crate_rocket_victims": "15", "weapon_rocket_shot": "16", "weapon_rocket_victims": "17", "weapon_rocket_suicide": "18",
	"weapon_drill_used": "19", "weapon_drill_victims": "20", "weapon_drill_obstacles_removed": "21", "game_wins": "22", "game_losses": "23",
	"slide_tackles": "27", "jumps": "28", "obstacles_hit": "29", "died": "30", "hooks_shot": "33", "hooks_hit": "34",
	"slide_tackles_in_air": "35", "overtakes": "37",
}

var chemin := ""
var _octets: PackedByteArray
var _p := 0
var _date := -1
var _reference := {}


## Cherche le fichier du compte Steam connecté. Renvoie false si Steam ou les statistiques du jeu sont introuvables.
func trouver() -> bool:
	if chemin != "" and FileAccess.file_exists(chemin):
		return true
	chemin = ""
	if OS.get_name() != "Windows":
		return false
	var dossier := _registre("HKCU\\Software\\Valve\\Steam", "SteamPath")
	if dossier == "":
		return false
	dossier = dossier.replace("\\", "/").path_join("appcache/stats")
	var compte := _registre("HKCU\\Software\\Valve\\Steam\\ActiveProcess", "ActiveUser").hex_to_int()
	var essai := dossier.path_join("UserGameStats_%d_%s.bin" % [compte, APP])
	if compte > 0 and FileAccess.file_exists(essai):
		chemin = essai
		return true
	# Steam fermé ou compte inconnu : le fichier modifié en dernier.
	var recent := 0
	for f in DirAccess.get_files_at(dossier):
		if f.begins_with("UserGameStats_") and f.ends_with("_%s.bin" % APP):
			var d := FileAccess.get_modified_time(dossier.path_join(f))
			if d > recent:
				recent = d
				chemin = dossier.path_join(f)
	return chemin != ""


static func _registre(cle: String, valeur: String) -> String:
	var sortie := []
	if OS.execute("reg", ["query", cle, "/v", valeur], sortie) != 0 or sortie.is_empty():
		return ""
	for ligne in String(sortie[0]).split("\n"):
		var i := ligne.find("REG_")
		if ligne.strip_edges().begins_with(valeur) and i >= 0:
			var reste := ligne.substr(i).strip_edges()
			return reste.substr(reste.find(" ")).strip_edges()
	return ""


## Repart de zéro : ce qui a été joué avant ne compte pas.
func remettre_a_zero() -> void:
	_date = -1
	_reference = {}
	if trouver():
		_reference = _valeurs()
		_date = FileAccess.get_modified_time(chemin)


## Ce qui a été ajouté depuis le dernier appel : {} si rien n'a bougé.
func nouveautes() -> Dictionary:
	if chemin == "" or not FileAccess.file_exists(chemin):
		return {}
	var date := FileAccess.get_modified_time(chemin)
	if date == _date and Time.get_unix_time_from_system() - date > 3.0:
		return {} # la date est à la seconde près : on relit encore un peu après une écriture
	var v := _valeurs()
	if v.is_empty():
		return {} # Steam est en train d'écrire : on repassera
	_date = date
	if _reference.is_empty():
		_reference = v
		return {}
	var delta := {}
	for k in v:
		var d: int = v[k] - _reference.get(k, 0)
		if d > 0:
			delta[k] = d
	_reference = v
	return delta


func _valeurs() -> Dictionary:
	_octets = FileAccess.get_file_as_bytes(chemin)
	_p = 0
	var d = _table()
	if not (d is Dictionary) or not (d.get("cache") is Dictionary):
		return {}
	var res := {}
	for nom in CLES:
		var e = d.cache.get(CLES[nom])
		res[nom] = int(e.data) if e is Dictionary and e.get("data") is int else 0
	return res


# Format « KeyValues » binaire de Valve. Renvoie null si le fichier est tronqué.
func _table() -> Variant:
	var d := {}
	while _p < _octets.size():
		var t := _octets[_p]
		_p += 1
		if t == 8 or t == 11:
			return d
		var k = _texte()
		if k == null:
			return null
		match t:
			0:
				var sous = _table()
				if sous == null:
					return null
				d[k] = sous
			1:
				d[k] = _texte()
				if d[k] == null:
					return null
			2, 3, 4, 6:
				if _p + 4 > _octets.size():
					return null
				d[k] = _octets.decode_float(_p) if t == 3 else _octets.decode_s32(_p)
				_p += 4
			7, 10:
				if _p + 8 > _octets.size():
					return null
				d[k] = _octets.decode_s64(_p)
				_p += 8
			_:
				return null
	return d


func _texte() -> Variant:
	var fin := _octets.find(0, _p)
	if fin < 0:
		return null
	var s := _octets.slice(_p, fin).get_string_from_utf8()
	_p = fin + 1
	return s
