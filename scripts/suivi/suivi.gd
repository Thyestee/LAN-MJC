## Suivi automatique des quêtes de SpeedRunners : lit le bandeau à l'écran et les compteurs Steam de CE PC,
## évalue MES quêtes, met à jour l'overlay et prévient l'hôte du résultat (gardé secret jusqu'au Jugement).
## Le jeu n'est jamais modifié et aucune touche n'est envoyée.
extends Node

const Bandeau := preload("res://scripts/suivi/bandeau.gd")
const Compteurs := preload("res://scripts/suivi/compteurs.gd")
const Manches := preload("res://scripts/suivi/manches.gd")
const Regles := preload("res://scripts/suivi/regles.gd")
const Overlay := preload("res://scripts/suivi/overlay.gd")
const FICHIER := "user://reglages.cfg"
const JEU := "speed"
const CADENCE := 0.25
const CADENCE_COMPTEURS := 1.0

signal change

var actif := false
var journal: Array = [] # voir regles.gd
var resultats: Array = [] # un résultat par quête, {} si elle ne se vérifie pas
var bandeau_vu := -1 # ms de la dernière lecture réussie
var compteurs := Compteurs.new()
var dernier_releve := "" # heure à laquelle les derniers compteurs sont arrivés
var mode := "complet" # overlay : complet, discret, masque
var coin := 2 # 0 à 3 : haut gauche, haut droite, bas gauche, bas droite
var ecran := -1 # -1 : l'écran principal
var source: Callable # tests : s’il est rempli, on ne lit pas l’écran
var overlay: Window
var _manches := Manches.new()
var _match := {}
var _dernier_match := -1 # indice dans le journal du match qui attend ses compteurs
var _tirage := 0
var _attente := 0.0
var _attente_compteurs := 0.0
var _envoye := ""


func _ready() -> void:
	var cfg := ConfigFile.new()
	cfg.load(FICHIER)
	mode = cfg.get_value("suivi", "mode", "complet")
	coin = clampi(int(cfg.get_value("suivi", "coin", 2)), 0, 3)
	ecran = int(cfg.get_value("suivi", "ecran", -1))
	_manches.match_commence.connect(_sur_match)
	_manches.manche_finie.connect(_sur_manche)
	_manches.match_fini.connect(_sur_fin_match)
	Reseau.etat_change.connect(_sur_etat)


func regler(cle: String, valeur: Variant) -> void:
	set(cle, valeur)
	var cfg := ConfigFile.new()
	cfg.load(FICHIER)
	cfg.set_value("suivi", cle, valeur)
	cfg.save(FICHIER)
	_maj_overlay()
	change.emit()


## Le suivi a-t-il un sens ici ? (SpeedRunners, joueur réel, sur son propre PC)
func possible() -> bool:
	return Reseau.jeu() == JEU and Reseau.moi.has("c") and not Reseau.animateur


## La case du bandeau d'une couleur (0 à 3), -1 si ce joueur ne court pas.
func case_de(c: int) -> int:
	for j in Reseau.salon.get("joueurs", []):
		if j.c == c:
			return j.get("case", -1)
	return -1


func _sur_etat() -> void:
	var en_jeu: bool = possible() and Reseau.salon.get("phase", "") == "jeu"
	if en_jeu and _tirage != Reseau.salon.get("tirage", 0):
		_nouvelle_partie()
	if en_jeu != actif:
		actif = en_jeu
		if not actif:
			_manches.clore_match()
			var gains := compteurs.nouveautes()
			if not gains.is_empty():
				ajouter_compteurs(gains)
			_evaluer()
	elif actif and resultats.size() != Reseau.mes_quetes.size():
		_evaluer()
	_maj_overlay()


func _chemin() -> String:
	return "user://suivi_%s.dat" % Reseau.profil.jeton.left(8)


# Une nouvelle distribution repart de zéro ; si LAN MJC redémarre en pleine partie, on reprend le journal.
func _nouvelle_partie() -> void:
	_tirage = Reseau.salon.get("tirage", 0)
	journal = []
	resultats = []
	_envoye = ""
	dernier_releve = ""
	_dernier_match = -1
	_manches = Manches.new()
	_manches.match_commence.connect(_sur_match)
	_manches.manche_finie.connect(_sur_manche)
	_manches.match_fini.connect(_sur_fin_match)
	var fa := FileAccess.open(_chemin(), FileAccess.READ)
	if fa:
		var d = fa.get_var()
		if d is Dictionary and d.get("tirage", 0) == _tirage:
			journal = d.journal
	compteurs.remettre_a_zero()
	_evaluer()


func _sauver() -> void:
	var fa := FileAccess.open(_chemin(), FileAccess.WRITE)
	if fa:
		fa.store_var({"tirage": _tirage, "journal": journal})


func _process(delta: float) -> void:
	if not actif:
		return
	_attente -= delta
	if _attente <= 0.0:
		_attente = CADENCE
		_lire_bandeau()
	_attente_compteurs -= delta
	if _attente_compteurs <= 0.0:
		_attente_compteurs = CADENCE_COMPTEURS
		var gains := compteurs.nouveautes()
		if not gains.is_empty():
			ajouter_compteurs(gains)


func _lire_bandeau() -> void:
	var cases := voir()
	if not cases.is_empty():
		lecture(cases, Time.get_ticks_msec())


## Les quatre cases telles qu’on les voit maintenant à l’écran.
func voir() -> Array:
	if source.is_valid():
		return []
	var n := ecran if ecran >= 0 and ecran < DisplayServer.get_screen_count() else DisplayServer.get_primary_screen()
	var taille := DisplayServer.screen_get_size(n)
	var z := Bandeau.zone(taille)
	z.position += DisplayServer.screen_get_position(n)
	var img := DisplayServer.screen_get_image_rect(z)
	return [] if img == null or img.is_empty() else Bandeau.lire(img, taille.x / Bandeau.LARGEUR)


func lecture(cases: Array, t: int) -> void:
	if cases.filter(func(c): return c.vu).size() >= 2:
		bandeau_vu = t
	_manches.lecture(cases, t)


# ---------------------------------------------------------------- journal

func _sur_match() -> void:
	_match = {"manches": [], "stats": {}, "releve": false}
	journal.append(_match)
	_dernier_match = journal.size() - 1


func _sur_manche(rangs: Dictionary) -> void:
	# On traduit les cases en couleurs avec les places annoncées à cet instant.
	var par_case := {}
	for j in Reseau.salon.get("joueurs", []):
		if j.get("case", -1) >= 0:
			par_case[int(j.case)] = int(j.c)
	var x := {}
	for i in rangs:
		x[par_case.get(i, -10 - i)] = rangs[i] # une case que personne n'a prise compte quand même
	_match.manches.append(x)
	_sauver()
	_evaluer()


func _sur_fin_match() -> void:
	_sauver()
	_evaluer()


## Les compteurs arrivent à la fin du match : ils vont au dernier match vu.
func ajouter_compteurs(gains: Dictionary) -> void:
	if _dernier_match < 0 or _dernier_match >= journal.size() or (journal[_dernier_match].releve and not _manches.ouvert):
		journal.append({"manches": [], "stats": {}, "releve": false}) # match joué sans bandeau lisible
		_dernier_match = journal.size() - 1
	var m: Dictionary = journal[_dernier_match]
	for k in gains:
		m.stats[k] = m.stats.get(k, 0) + gains[k]
	m.releve = true
	dernier_releve = Time.get_time_string_from_system().left(5)
	_sauver()
	_evaluer()


func _evaluer() -> void:
	var avant := resultats
	resultats = []
	var moi: int = Reseau.moi.get("c", -1)
	for q in Reseau.mes_quetes:
		var r: Dictionary = q.get("regle", {})
		resultats.append(Regles.evaluer(r, journal, moi) if not r.is_empty() else {})
	for k in resultats.size():
		if k < avant.size() and resultats[k].get("etat") != avant[k].get("etat") and resultats[k].get("etat", "en_cours") != "en_cours":
			Notif.jouer("appel")
	var colis := {"tirage": _tirage, "resultats": resultats}
	var cle := var_to_str(colis)
	if cle != _envoye and possible() and Reseau.salon.get("phase", "") in ["jeu", "jugement"] and not resultats.is_empty():
		_envoye = cle
		Reseau.demander("s_suivi", [colis])
	_maj_overlay()
	change.emit()


func resultat(k: int) -> Dictionary:
	return resultats[k] if k < resultats.size() else {}


# ---------------------------------------------------------------- overlay

func _maj_overlay() -> void:
	var montrer: bool = actif and mode != "masque" and Reseau.numero_test == 0 and DisplayServer.get_name() != "headless"
	if not montrer:
		if overlay:
			overlay.queue_free()
			overlay = null
		return
	if overlay == null:
		overlay = Overlay.new()
		add_child(overlay)
		overlay.show()
	overlay.actualiser()
