## Partie simulée de SpeedRunners pour le pilote de test : quêtes imposées, bandeau et compteurs inventés.
extends RefCounted

const QUETES = [["sr-serie", "sr-tacle"], ["sr-finale", "sr-depassement"], ["sr-poissard", "sr-duel"], ["sr-tenace", "sr-grappin"]]


## L'hôte impose des quêtes connues : le joueur n reçoit QUETES[n], visant l'hôte.
static func imposer() -> void:
	var sv = Reseau.serveur
	var hote: int = Reseau.moi.c
	for f in sv.joueurs.values():
		var n := 0 if f.c == hote else int(f.pseudo.right(1))
		if n >= QUETES.size():
			continue
		for k in 2:
			f.quetes[k] = {"id": QUETES[n][k], "type": f.quetes[k].type, "cibles": [], "partenaire": -1, "niveau": 0, "changes": 0}
			if QUETES[n][k] in ["sr-duel", "sr-tenace"]:
				f.quetes[k].cibles = [hote]
	for f in sv.joueurs.values():
		sv._envoyer_tout(f)


## Match de trois manches, gagné deux fois par la case 0. Sortis en premier : 2, 2, puis 3.
static func jouer() -> void:
	var t := 1000000
	for x in [["o0 o0 o0 o0", 3], ["o0 o0 X0 o0", 2], ["o0 X0 X0 o0", 2], ["o0 X0 X0 X0", 1], ["o1 o0 o0 o0", 4],
			["o1 o0 X0 o0", 2], ["o1 o0 X0 X0", 2], ["o1 X0 X0 X0", 1], ["o2 o0 o0 o0", 4],
			["o2 o0 o0 X0", 2], ["X2 o0 o0 X0", 2], ["X2 X0 o0 X0", 1], ["o2 o0 o1 o0", 4], ["-- -- -- --", 6]]:
		var cases := []
		for c in String(x[0]).split(" "):
			cases.append({"vu": c != "--", "sorti": c.begins_with("X"), "points": int(c.right(1)) if c != "--" else 0})
		for i in int(x[1]) * 4:
			Suivi.lecture(cases, t)
			t += 250
	Suivi.ajouter_compteurs({"overtakes": 70, "slide_tackles": 1, "hooks_shot": 40})


## Attendu, joueur par joueur (l’hôte est le 0).
static func attendu(n: int) -> Array:
	return [["reussie", "en_cours"], ["reussie", "reussie"], ["reussie", "reussie"], ["en_cours", "en_cours"]][n]
