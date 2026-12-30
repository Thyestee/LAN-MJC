## Le catalogue des jeux : couleurs des joueurs, niveaux, et pour chaque jeu ses quêtes, son destin et ses textes.
## Les quêtes elles-mêmes sont dans scripts/jeux/ ; l'apparence de chaque jeu est dans theme_jeu.gd.
extends RefCounted

const Warcraft := preload("res://scripts/jeux/warcraft3.gd")
const Rocket := preload("res://scripts/jeux/rocket_league.gd")
const Speed := preload("res://scripts/jeux/speedrunners.gd")
const Strikers := preload("res://scripts/jeux/strikers_club.gd")
const Bapbap := preload("res://scripts/jeux/bapbap.gd")
const Meccha := preload("res://scripts/jeux/meccha_chameleon.gd")
const Communes := preload("res://scripts/jeux/communes.gd")

const COULEURS = [
  { "id": 0, "nom": "Rouge", "hex": "#FF0303" },
  { "id": 1, "nom": "Bleu", "hex": "#0042FF" },
  { "id": 2, "nom": "Turquoise", "hex": "#1CE6B9" },
  { "id": 3, "nom": "Violet", "hex": "#540081" },
  { "id": 4, "nom": "Jaune", "hex": "#FFFC00" },
  { "id": 5, "nom": "Orange", "hex": "#FE8A0E" },
  { "id": 6, "nom": "Vert", "hex": "#20C000" },
  { "id": 7, "nom": "Rose", "hex": "#E55BB0" },
  { "id": 8, "nom": "Gris", "hex": "#959697" },
  { "id": 9, "nom": "Bleu clair", "hex": "#7EBFF1" },
  { "id": 10, "nom": "Vert foncé", "hex": "#106246" },
  { "id": 11, "nom": "Marron", "hex": "#4E2A04" },
  { "id": 12, "nom": "Bordeaux", "hex": "#9B0000" },
  { "id": 13, "nom": "Bleu marine", "hex": "#0000C3" },
  { "id": 14, "nom": "Cyan", "hex": "#00EAFF" },
  { "id": 15, "nom": "Magenta", "hex": "#BE00FE" },
  { "id": 16, "nom": "Blé", "hex": "#EBCD87" },
  { "id": 17, "nom": "Pêche", "hex": "#F8A48B" },
  { "id": 18, "nom": "Menthe", "hex": "#BFFF80" },
  { "id": 19, "nom": "Lavande", "hex": "#DCB9EB" },
  { "id": 20, "nom": "Charbon", "hex": "#282828" },
  { "id": 21, "nom": "Neige", "hex": "#EBF0FF" },
  { "id": 22, "nom": "Émeraude", "hex": "#00781E" },
  { "id": 23, "nom": "Noisette", "hex": "#A46F33" },
]

# Le niveau est propre à chaque joueur et à chaque jeu : il règle les objectifs, jamais les points.
const NIVEAUX = ["Débutant", "Confirmé", "Expert"]
const NIVEAU_DEFAUT := 1

const JEU_DEFAUT := "wc3"

const _SERIE = """1. Chaque joueur lance LAN MJC sur son propre PC, sur le même réseau local.
2. Un joueur héberge un salon ; les autres cliquent sur « Rejoindre une partie ». Si le salon n’apparaît pas, tapez l’adresse affichée en haut à gauche de l’écran de l’hôte.
3. Chacun choisit sa couleur, son pseudo et son niveau.
4. L’hôte distribue les quêtes. Chacun lit les siennes sur son écran : personne d’autre ne les voit, pas même l’hôte.
"""

## max : joueurs acceptés dans le salon ; joueurs : ce que le jeu accueille lui-même.
const JEUX = {
  "wc3": {
    "nom": "Warcraft III", "devise": "Alliance libre", "icone": "epees", "max": 24,
    "accroche": "Trahisons, alliances et coups de poignard en partie libre.",
    "joueurs": "Il faut au moins 2 joueurs, et jusqu’à 24 (le maximum de Warcraft III Reforged).",
    "accueil": "Bienvenue, seigneur de guerre", "attente": "Les messagers galopent vers le salon.",
    "couleur": "Choisis la même couleur que dans Warcraft III :",
    "horloge": "Lance l’horloge au moment où la partie démarre dans Warcraft III.",
    "sortir": "Éliminer", "sorti": "éliminé",
    "mise_en_place": _SERIE + """5. Prenez dans Warcraft III la même couleur que dans LAN MJC, et créez la partie en chacun pour soi, sans verrouiller les équipes, pour pouvoir changer d’alliance en jeu (menu Alliés, F11).
6. L’hôte lance l’horloge de LAN MJC au début de la partie.""",
    "notes": "• [i]Bâtiment principal[/i] : hôtel de ville, donjon, château, grande salle, bastion, forteresse, nécropole, salles des morts, citadelle noire, arbre de vie, des âges ou de l’éternité. Le chat général s’ouvre avec Maj+Entrée ; les ressources s’envoient depuis le menu Alliés (F11).",
  },
  "rocket": {
    "nom": "Rocket League", "devise": "Sur quatre roues", "icone": "roue", "max": 16,
    "accroche": "Du foot, des moteurs et des coéquipiers pas toujours fiables.",
    "joueurs": "De 2 à 16 joueurs. Un match en accueille 8 : au-delà, tournez à chaque match.",
    "accueil": "Bienvenue au garage", "attente": "Les moteurs chauffent.",
    "couleur": "Choisis ta couleur dans LAN MJC :",
    "horloge": "Lance l’horloge au coup d’envoi du premier match.",
    "sortir": "Absent", "sorti": "absent",
    "mise_en_place": _SERIE + """5. Une partie, c’est une série de 4 à 6 matchs privés. [b]Mélangez les équipes à chaque match[/b] : chacun doit jouer avec et contre tout le monde.
6. L’hôte lance l’horloge de LAN MJC au premier coup d’envoi.""",
    "notes": "• [i]La série[/i] : tous les matchs joués avant le Jugement. Une quête qui demande un coéquipier ou un adversaire attend le bon match.\n• [i]Percuter[/i] : toucher une voiture. [i]Démolir[/i] : la faire exploser.",
  },
  "speed": {
    "nom": "SpeedRunners", "devise": "Courez, trahissez", "icone": "eclair", "max": 16,
    "accroche": "Des courses, des objets et aucune excuse valable.",
    "joueurs": "De 2 à 16 joueurs. Une course en accueille 4 : au-delà, tournez à chaque course.",
    "accueil": "À vos marques", "attente": "Échauffement en cours.",
    "couleur": "Choisis ta couleur dans LAN MJC :",
    "horloge": "Lance l’horloge au départ de la première course.",
    "sortir": "Absent", "sorti": "absent",
    "mise_en_place": _SERIE + """5. Une partie, c’est une série de 3 à 6 courses. À plus de 4 joueurs, tournez pour que tout le monde se croise.
6. L’hôte lance l’horloge de LAN MJC au premier départ.""",
    "notes": "• [i]Manche[/i] : jusqu’à ce qu’il ne reste qu’un coureur à l’écran. [i]Course[/i] : plusieurs manches, jusqu’à la victoire finale. [i]Partie[/i] : toutes les courses jouées avant le Jugement.\n• [b]Suivi en jeu[/b] : sur l’écran de jeu, clique sur ta place (1 à 4) dans le bandeau en haut de SpeedRunners. Un overlay affiche l’avancement de tes quêtes, et celles qui se jouent entièrement en jeu sont vérifiées toutes seules ; les autres se votent. Les compteurs d’objets n’arrivent qu’à la fin de chaque course : terminez-la avant d’ouvrir le Jugement.",
  },
  "strikers": {
    "nom": "Strikers Club", "devise": "Onze d’intrigants", "icone": "ballon", "max": 16,
    "accroche": "Du beau jeu, des petits arrangements et de grandes simulations.",
    "joueurs": "De 2 à 16 joueurs. Si le match a moins de places, tournez à chaque match.",
    "accueil": "Bienvenue au vestiaire", "attente": "Les équipes sont dans le tunnel.",
    "couleur": "Choisis ta couleur dans LAN MJC :",
    "horloge": "Lance l’horloge au coup d’envoi du premier match.",
    "sortir": "Absent", "sorti": "absent",
    "mise_en_place": _SERIE + """5. Une partie, c’est une série de 3 à 5 matchs. [b]Mélangez les équipes à chaque match[/b] : chacun doit jouer avec et contre tout le monde.
6. L’hôte lance l’horloge de LAN MJC au premier coup d’envoi.""",
    "notes": "• [i]La série[/i] : tous les matchs joués avant le Jugement. Une quête qui demande un coéquipier ou un adversaire attend le bon match.",
  },
  "bapbap": {
    "nom": "BAPBAP", "devise": "Bagarre générale", "icone": "poing", "max": 16,
    "accroche": "Des baffes, des pouvoirs absurdes et des amitiés en danger.",
    "joueurs": "De 2 à 16 joueurs. Une bagarre en accueille 8 : au-delà, tournez à chaque manche.",
    "accueil": "Bienvenue dans la rue", "attente": "On retrousse les manches.",
    "couleur": "Choisis ta couleur dans LAN MJC :",
    "horloge": "Lance l’horloge au début de la première manche.",
    "sortir": "Absent", "sorti": "absent",
    "mise_en_place": _SERIE + """5. Une partie, c’est une bagarre complète, ou plusieurs courtes, de préférence en chacun pour soi. En équipes, mélangez-les souvent.
6. L’hôte lance l’horloge de LAN MJC à la première manche.""",
    "notes": "• [i]Mettre K.-O.[/i] : porter le dernier coup. [i]Pouvoir[/i] : ce que chacun choisit entre les manches.",
  },
  "meccha": {
    "nom": "Meccha Chameleon", "devise": "Vu, pas vu", "icone": "pinceau", "max": 16,
    "accroche": "De la peinture, des cachettes et des indics un peu partout.",
    "joueurs": "De 2 à 16 joueurs. Si la manche a moins de places, tournez à chaque manche.",
    "accueil": "Bienvenue à l’atelier", "attente": "La peinture sèche.",
    "couleur": "Choisis ta couleur dans LAN MJC :",
    "horloge": "Lance l’horloge au début de la première manche.",
    "sortir": "Absent", "sorti": "absent",
    "mise_en_place": _SERIE + """5. Une partie, c’est 4 à 8 manches. [b]Changez de chasseurs à chaque manche[/b] : chacun doit passer des deux côtés.
6. L’hôte lance l’horloge de LAN MJC à la première manche.""",
    "notes": "• [i]Être trouvé[/i] : être éliminé par un chasseur. [i]Survivre[/i] : être encore caché à la fin de la manche. Une quête de chasseur attend que ce soit ton tour de chasser.",
  },
}

const _SOURCES = {
  "wc3": Warcraft, "rocket": Rocket, "speed": Speed, "strikers": Strikers, "bapbap": Bapbap, "meccha": Meccha,
}

static var _quetes := {}
static var _destins := {}
static var _regex_niveau: RegEx
static var _regex_pluriel: RegEx


static func existe(id: String) -> bool:
	return JEUX.has(id)


static func jeu(id: String) -> Dictionary:
	return JEUX.get(id, JEUX[JEU_DEFAUT])


static func _source(id: String) -> Script:
	return _SOURCES.get(id, Warcraft)


## Les quêtes d'un jeu : les siennes, plus la réserve commune aux jeux à manches.
static func quetes(id: String) -> Array:
	if not _quetes.has(id):
		var l: Array = _source(id).QUETES.duplicate()
		if id != "wc3":
			l.append_array(Communes.QUETES)
		_quetes[id] = l
	return _quetes[id]


static func destins(id: String) -> Array:
	if not _destins.has(id):
		var l: Array = _source(id).DESTIN.duplicate()
		if id != "wc3":
			l.append_array(Communes.DESTIN)
		_destins[id] = l
	return _destins[id]


static func categories(id: String) -> Dictionary:
	return _source(id).CATEGORIES


static func niveau(n: int) -> String:
	return NIVEAUX[clampi(n, 0, NIVEAUX.size() - 1)]


## Applique un niveau à un texte : <a|b|c> devient a, b ou c, puis « but(s) » s'accorde avec le nombre qui précède.
static func pour_niveau(texte: String, n: int) -> String:
	if _regex_niveau == null:
		_regex_niveau = RegEx.create_from_string("<([^<>|]*)\\|([^<>|]*)\\|([^<>|]*)>")
		_regex_pluriel = RegEx.create_from_string("(\\d+)|\\((s|en)\\)")
	var res := ""
	var debut := 0
	for m in _regex_niveau.search_all(texte):
		res += texte.substr(debut, m.get_start() - debut) + m.get_string(clampi(n, 0, 2) + 1)
		debut = m.get_end()
	res += texte.substr(debut)
	var accorde := ""
	var nombre := 2
	debut = 0
	for m in _regex_pluriel.search_all(res):
		if m.get_string(1) != "":
			nombre = int(m.get_string(1))
			continue
		accorde += res.substr(debut, m.get_start() - debut) + (m.get_string(2) if nombre > 1 else "")
		debut = m.get_end()
	res = (accorde + res.substr(debut)).strip_edges().replace("..", ".") # « K.-O. » en fin de phrase
	return "" if res == "." else res


static func objectifs(q: Dictionary, n: int) -> Array:
	return q.objectifs.map(func(o): return pour_niveau(o, n)).filter(func(o): return o != "")
