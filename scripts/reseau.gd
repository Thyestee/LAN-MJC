## Réseau local : hébergement, découverte des salons, messages entre les clients et l'hôte.
## L'hôte fait tourner le Serveur ; celui-ci n'envoie à chaque joueur que SES quêtes.
## L'interface de l'hôte passe par les mêmes messages que les autres : elle ne voit que les siennes.
extends Node

const Serveur := preload("res://scripts/serveur.gd")
const Donnees := preload("res://scripts/donnees.gd")

signal etat_change
signal evenement(ev: Dictionary)
signal ordre_secret(texte: String)
signal salons_maj
signal quitte(raison: String)
signal info(texte: String)
signal ordre_animateur(c: int, texte: String) # mode animateur : un ordre secret à montrer à ce joueur

var VERSION: String = str(ProjectSettings.get_setting("application/config/version", "1.0"))
const PORT_JEU := 41235
const PORT_DECOUVERTE := 41234
const MAX_JOUEURS := 24
const DEMANDE := "LANMJC?"

var serveur: Serveur = null # seulement sur le PC de l'hôte
var en_ligne := false

# Ce que voit ce client : l'état public du salon et ses propres secrets.
var salon: Dictionary = {}
var moi: Dictionary = {} # {c, pseudo} si ce client joue
var mes_quetes: Array = []
var mes_ordres: Array = []
var journal: Array = []
var jugement: Dictionary = {}
var resultats: Dictionary = {}
var pantheon: Dictionary = {}
var _horloge := {"cumul": 0, "marche": false, "recu": 0}

# jeu : le dernier jeu choisi ; niveaux : le niveau de ce joueur dans chaque jeu.
var profil := {"pseudo": "", "couleur": 0, "jeton": "", "jeu": Donnees.JEU_DEFAUT, "niveaux": {}}
var _niveau_annonce := "" # le jeu pour lequel l'hôte connaît déjà notre niveau
var trouves: Dictionary = {} # ip -> annonce du salon
var _udp: PacketPeerUDP = null
var _recherche := 0.0
var _connexion_depuis := -1
var _fichier_profil := "user://profil.cfg"
var _local := false # --local : tout reste sur ce PC (tests), sans toucher au pare-feu
var _local_ligne := false
var animateur := false # mode animateur hors ligne : pas de réseau, l'animateur voit toutes les quêtes
var clients_test: Array = [] # PID des clients de test lancés par ce PC
var auto_rejoindre := "" # --rejoindre=IP : client de test qui se connecte tout seul
var numero_test := 0


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--profil="):
			_fichier_profil = "user://profil_%s.cfg" % a.substr(9).validate_filename()
		elif a == "--local":
			_local = true
			_local_ligne = true
		elif a.begins_with("--rejoindre="):
			auto_rejoindre = a.substr(12)
		elif a.begins_with("--client-test="):
			numero_test = int(a.substr(14))
	_charger_profil()
	multiplayer.peer_disconnected.connect(func(id): if serveur: serveur.deconnexion(id))
	multiplayer.connected_to_server.connect(_sur_connecte)
	multiplayer.connection_failed.connect(func(): fermer("Impossible de joindre l’hôte."))
	multiplayer.server_disconnected.connect(func(): fermer("L’hôte a fermé le salon."))


func _process(delta: float) -> void:
	if _connexion_depuis >= 0 and Time.get_ticks_msec() - _connexion_depuis > 8000:
		fermer("L’hôte ne répond pas. Vérifie l’adresse et le pare-feu de son PC.")
	if serveur:
		serveur.tic()
	if _udp:
		_decouverte(delta)


# ---------------------------------------------------------------- profil

func _charger_profil() -> void:
	var cfg := ConfigFile.new()
	cfg.load(_fichier_profil)
	profil.pseudo = cfg.get_value("profil", "pseudo", "")
	profil.couleur = cfg.get_value("profil", "couleur", 0)
	profil.jeton = cfg.get_value("profil", "jeton", "")
	profil.jeu = cfg.get_value("profil", "jeu", Donnees.JEU_DEFAUT)
	if not Donnees.existe(profil.jeu):
		profil.jeu = Donnees.JEU_DEFAUT
	profil.niveaux = cfg.get_value("profil", "niveaux", {})
	if profil.jeton == "":
		profil.jeton = "%08x%08x%08x" % [randi(), randi(), Time.get_ticks_usec() & 0xffffffff]
		sauver_profil()


func sauver_profil() -> void:
	var cfg := ConfigFile.new()
	for k in profil:
		cfg.set_value("profil", k, profil[k])
	cfg.save(_fichier_profil)


# ---------------------------------------------------------------- connexion

func heberger(nom_salon: String, joue: bool, reprendre: bool) -> String:
	var peer := ENetMultiplayerPeer.new()
	if _local:
		peer.set_bind_ip("127.0.0.1")
	if peer.create_server(PORT_JEU, 32) != OK:
		return "Impossible d’ouvrir le port %d : un autre salon tourne peut-être déjà sur ce PC." % PORT_JEU
	_vider()
	multiplayer.multiplayer_peer = peer
	serveur = Serveur.new(self, nom_salon, reprendre)
	en_ligne = true
	_udp = PacketPeerUDP.new()
	if _udp.bind(PORT_DECOUVERTE, "127.0.0.1" if _local else "*") != OK:
		_udp = null
		info.emit("La découverte automatique est indisponible : les joueurs devront taper l’adresse de ce PC.")
	if joue or serveur.fiche_jeton(profil.jeton):
		s_rejoindre(profil.jeton, profil.pseudo, profil.couleur, VERSION)
	else:
		serveur.maj_tous()
	return ""


## Mode animateur : une partie sur ce seul PC, sans réseau, avec des joueurs virtuels.
func animer(reprendre: bool) -> String:
	_vider()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	animateur = true
	serveur = Serveur.new(self, "Partie animée", reprendre, true)
	en_ligne = true
	serveur.maj_tous()
	return ""


## Mode test : héberge un salon réservé à ce PC et ouvre des clients de test dans d'autres fenêtres.
func tester(nb_clients: int, joue: bool) -> String:
	_local = true
	var err := heberger("Salon de test", joue, false)
	if err != "":
		_local = _local_ligne
		return err
	for i in nb_clients:
		ajouter_client_test()
	return ""


func ajouter_client_test() -> void:
	var n := clients_test.size() + 1
	var args := PackedStringArray()
	if not OS.has_feature("template"):
		args.append_array(["--path", ProjectSettings.globalize_path("res://")])
	var decalage := 36 * ((n - 1) % 12)
	args.append_array(["--resolution", "1024x640", "--position", "%d,%d" % [60 + decalage, 60 + decalage],
		"--", "--local", "--profil=test%d" % n, "--rejoindre=127.0.0.1", "--client-test=%d" % n])
	var pid := OS.create_process(OS.get_executable_path(), args)
	if pid > 0:
		clients_test.append(pid)


func arreter_clients_test() -> void:
	for pid in clients_test:
		OS.kill(pid)
	clients_test.clear()


func rejoindre(ip: String) -> String:
	ip = ip.strip_edges()
	if not ip.is_valid_ip_address():
		return "Adresse invalide : tape quelque chose comme 192.168.1.20"
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client(ip, PORT_JEU) != OK:
		return "Impossible de se connecter à %s." % ip
	chercher(false)
	_vider()
	multiplayer.multiplayer_peer = peer
	_connexion_depuis = Time.get_ticks_msec()
	return ""


func _sur_connecte() -> void:
	_connexion_depuis = -1
	en_ligne = true
	rpc_id(1, "s_rejoindre", profil.jeton, profil.pseudo, profil.couleur, VERSION)


func quitter() -> void:
	_connexion_depuis = -1
	arreter_clients_test()
	animateur = false
	_local = _local_ligne
	if serveur:
		serveur.sauver()
		serveur = null
	if multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = null
	en_ligne = false
	if _udp:
		_udp.close()
		_udp = null
	_vider()
	etat_change.emit()


func fermer(raison: String) -> void:
	quitter()
	quitte.emit(raison)


func _vider() -> void:
	_niveau_annonce = ""
	salon = {}
	moi = {}
	mes_quetes = []
	mes_ordres = []
	journal = []
	jugement = {}
	resultats = {}
	_horloge = {"cumul": 0, "marche": false, "recu": 0}


## Le jeu à afficher : celui du salon si on y est, sinon le dernier choisi sur ce PC.
func jeu() -> String:
	var j: String = salon.get("jeu", profil.jeu)
	return j if Donnees.existe(j) else Donnees.JEU_DEFAUT


func infos_jeu() -> Dictionary:
	return Donnees.jeu(jeu())


func max_joueurs() -> int:
	return salon.get("max", MAX_JOUEURS)


func mon_niveau() -> int:
	return profil.niveaux.get(jeu(), Donnees.NIVEAU_DEFAUT)


func choisir_niveau(n: int) -> void:
	profil.niveaux[jeu()] = n
	sauver_profil()
	demander("s_niveau", [n])


# À l'entrée au salon et quand l'hôte change de jeu, on donne à l'hôte le niveau enregistré pour ce jeu.
func _annoncer_niveau() -> void:
	if animateur or not moi.has("c") or salon.is_empty() or _niveau_annonce == jeu():
		return
	_niveau_annonce = jeu()
	demander.call_deferred("s_niveau", [mon_niveau()])


func est_hote() -> bool:
	return serveur != null


func temps() -> int:
	return _horloge.cumul + (Time.get_ticks_msec() - _horloge.recu if _horloge.marche else 0)


func horloge_en_marche() -> bool:
	return _horloge.marche


## Adresses IPv4 de ce PC sur le réseau local (à donner aux joueurs).
func adresses_locales() -> Array:
	var res := []
	for a in IP.get_local_addresses():
		if a.count(".") == 3 and not a.begins_with("127.") and not a.begins_with("169.254."):
			res.append(a)
	return res


# ---------------------------------------------------------------- découverte des salons

func chercher(actif: bool) -> void:
	if serveur:
		return
	if _udp:
		_udp.close()
		_udp = null
	trouves.clear()
	if not actif:
		return
	_udp = PacketPeerUDP.new()
	for essai in 30:
		if _udp.bind(randi_range(49200, 64000), "127.0.0.1" if _local else "*") == OK:
			break
	_udp.set_broadcast_enabled(true)
	_recherche = 0.0


func _decouverte(delta: float) -> void:
	if serveur:
		while _udp.get_available_packet_count() > 0:
			var paquet := _udp.get_packet().get_string_from_utf8()
			if paquet == DEMANDE:
				_udp.set_dest_address(_udp.get_packet_ip(), _udp.get_packet_port())
				_udp.put_packet(JSON.stringify(serveur.annonce()).to_utf8_buffer())
		return
	_recherche -= delta
	if _recherche <= 0.0:
		_recherche = 1.5
		var cibles := ["255.255.255.255", "127.0.0.1"]
		if _local:
			cibles = ["127.0.0.1"]
		for a in ([] if _local else adresses_locales()):
			var p: PackedStringArray = a.split(".")
			cibles.append("%s.%s.%s.255" % [p[0], p[1], p[2]])
		for c in cibles:
			_udp.set_dest_address(c, PORT_DECOUVERTE)
			_udp.put_packet(DEMANDE.to_utf8_buffer())
	var change := false
	while _udp.get_available_packet_count() > 0:
		var brut := _udp.get_packet().get_string_from_utf8()
		var ip := _udp.get_packet_ip()
		var d = JSON.parse_string(brut)
		if d is Dictionary and d.get("jeu", "") == "lan-mjc":
			if ip == "127.0.0.1" and not trouves.has(ip):
				for a in trouves.keys(): # le même salon vu par le réseau : garder une seule entrée
					if trouves[a].get("id", "") == d.get("id", ""):
						ip = a
			d["vu"] = Time.get_ticks_msec()
			change = change or not trouves.has(ip)
			trouves[ip] = d
	for ip in trouves.keys():
		if Time.get_ticks_msec() - trouves[ip].vu > 5000:
			trouves.erase(ip)
			change = true
	if change:
		salons_maj.emit()


# ---------------------------------------------------------------- envoi (côté serveur)

func envoyer(peer: int, methode: StringName, args: Array) -> void:
	if peer == 1:
		callv(methode, args)
	elif peer > 1 and multiplayer.get_peers().has(peer):
		callv("rpc_id", [peer, methode] + args)


func diffuser(methode: StringName, args: Array) -> void:
	callv(methode, args)
	callv("rpc", [methode] + args)


func refuser(peer: int, raison: String) -> void:
	envoyer(peer, "r_refus", [raison])
	if peer > 1:
		get_tree().create_timer(0.6).timeout.connect(func():
			if multiplayer.multiplayer_peer and multiplayer.get_peers().has(peer):
				multiplayer.multiplayer_peer.disconnect_peer(peer))


# ---------------------------------------------------------------- envoi (côté client)

## Envoie une demande au serveur, qu'il soit sur ce PC ou ailleurs.
func demander(methode: StringName, args: Array = []) -> void:
	if serveur:
		callv(methode, args)
	elif en_ligne:
		callv("rpc_id", [1, methode] + args)


func hote(action: String, arg: Variant = null) -> void:
	if serveur:
		serveur.action_hote(action, arg)


func _expediteur() -> int:
	var id := multiplayer.get_remote_sender_id()
	return 1 if id == 0 else id


# ---------------------------------------------------------------- messages reçus par le serveur

@rpc("any_peer", "call_remote", "reliable")
func s_rejoindre(jeton: String, pseudo: String, couleur: int, version: String) -> void:
	if serveur:
		serveur.rejoindre(_expediteur(), jeton, pseudo, couleur, version)


@rpc("any_peer", "call_remote", "reliable")
func s_couleur(c: int) -> void:
	if serveur:
		serveur.changer_couleur(_expediteur(), c)


@rpc("any_peer", "call_remote", "reliable")
func s_pseudo(p: String) -> void:
	if serveur:
		serveur.changer_pseudo(_expediteur(), p)


@rpc("any_peer", "call_remote", "reliable")
func s_niveau(n: int) -> void:
	if serveur:
		serveur.changer_niveau(_expediteur(), n)


@rpc("any_peer", "call_remote", "reliable")
func s_case(n: int) -> void:
	if serveur:
		serveur.changer_case(_expediteur(), n)


@rpc("any_peer", "call_remote", "reliable")
func s_suivi(colis: Dictionary) -> void:
	if serveur:
		serveur.noter_suivi(_expediteur(), colis)


@rpc("any_peer", "call_remote", "reliable")
func s_lu() -> void:
	if serveur:
		serveur.marquer_lu(_expediteur())


@rpc("any_peer", "call_remote", "reliable")
func s_changer(index: int) -> void:
	if serveur:
		serveur.changer_quete(_expediteur(), index)


@rpc("any_peer", "call_remote", "reliable")
func s_voter(k: int, oui: bool) -> void:
	if serveur:
		serveur.voter(_expediteur(), k, oui)


@rpc("any_peer", "call_remote", "reliable")
func s_debiteur(k: int, c: int) -> void:
	if serveur:
		serveur.designer_debiteur(_expediteur(), k, c)


@rpc("any_peer", "call_remote", "reliable")
func s_poignard(c: int) -> void:
	if serveur:
		serveur.voter_poignard(_expediteur(), c)


# ---------------------------------------------------------------- messages reçus par les clients

@rpc("authority", "call_remote", "reliable")
func r_salon(etat: Dictionary) -> void:
	salon = etat
	if etat.get("pantheon") is Dictionary:
		pantheon = etat.pantheon
	_annoncer_niveau()
	etat_change.emit()


@rpc("authority", "call_remote", "reliable")
func r_moi(infos: Dictionary) -> void:
	moi = infos
	if infos.has("c"):
		profil.couleur = infos.c
		profil.pseudo = infos.pseudo
		sauver_profil()
		_annoncer_niveau()
	else:
		_niveau_annonce = ""
	etat_change.emit()


@rpc("authority", "call_remote", "reliable")
func r_secrets(quetes: Array, ordres: Array) -> void:
	mes_quetes = quetes
	mes_ordres = ordres
	etat_change.emit()


@rpc("authority", "call_remote", "reliable")
func r_ordre(texte: String) -> void:
	mes_ordres.push_front({"texte": texte, "t": temps()})
	ordre_secret.emit(texte)
	etat_change.emit()


@rpc("authority", "call_remote", "reliable")
func r_horloge(cumul: int, marche: bool) -> void:
	_horloge = {"cumul": cumul, "marche": marche, "recu": Time.get_ticks_msec()}
	etat_change.emit()


@rpc("authority", "call_remote", "reliable")
func r_journal(liste: Array) -> void:
	journal = liste
	etat_change.emit()


@rpc("authority", "call_remote", "reliable")
func r_evenement(ev: Dictionary) -> void:
	journal.push_front(ev)
	evenement.emit(ev)
	etat_change.emit()


@rpc("authority", "call_remote", "reliable")
func r_jugement(etat: Dictionary) -> void:
	jugement = etat
	etat_change.emit()


@rpc("authority", "call_remote", "reliable")
func r_resultats(res: Dictionary) -> void:
	resultats = res
	etat_change.emit()


@rpc("authority", "call_remote", "reliable")
func r_refus(raison: String) -> void:
	fermer(raison)


@rpc("authority", "call_remote", "reliable")
func r_info(texte: String) -> void:
	info.emit(texte)
