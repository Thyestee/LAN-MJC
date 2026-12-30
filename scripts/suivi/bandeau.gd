## Lit le bandeau du haut de SpeedRunners sur une image de l'écran : les quatre cartes de joueur.
## Rien n'est lu dans le jeu lui-même, seulement ce qui est affiché. Mesures prises en 1920 × 1080.
extends RefCounted

const CASES := 4
const LARGEUR := 1920.0
const ZONE := Rect2i(0, 50, 1920, 90) # la bande utile de l'écran, en 1920 × 1080
const _X0 := 228.0 # centre du premier portrait
const _PAS := 456.0
const _Y := 95.0
const _RAYON_ANNEAU := 32.0
const _RAYON_PORTRAIT := 21.0
const _POINT_X := 79.0 # premier engrenage, à droite du portrait
const _POINT_PAS := 60.0
const _POINT_Y := 8.0


## La zone à capturer sur un écran de cette taille.
static func zone(taille: Vector2i) -> Rect2i:
	var e := taille.x / LARGEUR
	return Rect2i(roundi(ZONE.position.x * e), roundi(ZONE.position.y * e), roundi(ZONE.size.x * e), roundi(ZONE.size.y * e))


## Une fiche par case : vu (la carte est lisible), sorti (portrait rayé), doute (portrait en partie masqué), points (engrenages allumés).
static func lire(img: Image, echelle := 1.0) -> Array:
	var res := []
	for i in CASES:
		res.append(_case(img, Vector2(_X0 + _PAS * i, _Y - ZONE.position.y), echelle))
	return res


static func _px(img: Image, p: Vector2, e: float) -> Color:
	var x := clampi(roundi(p.x * e), 0, img.get_width() - 1)
	var y := clampi(roundi(p.y * e), 0, img.get_height() - 1)
	return img.get_pixel(x, y)


static func _proche(c: Color, r: float, g: float, b: float, tol: float) -> bool:
	return absf(c.r - r) < tol and absf(c.g - g) < tol and absf(c.b - b) < tol


static func _case(img: Image, centre: Vector2, e: float) -> Dictionary:
	var absent := {"vu": false, "sorti": false, "points": 0}
	# L'anneau cyan autour du portrait (la coiffure d'un personnage peut en cacher une partie).
	var anneau := 0
	for k in 16:
		var a := TAU * k / 16.0
		if _proche(_px(img, centre + Vector2.from_angle(a) * _RAYON_ANNEAU, e), 0.153, 0.725, 0.99, 0.13):
			anneau += 1
	if anneau < 8:
		return absent
	# Le fond bleu très pâle de la carte, entre les engrenages et le bord.
	var fond := 0
	for d in [Vector2(109, 14), Vector2(169, 14), Vector2(228, 10), Vector2(236, 0), Vector2(228, -12), Vector2(232, 20)]:
		if _proche(_px(img, centre + d, e), 0.745, 0.88, 0.945, 0.1):
			fond += 1
	if fond < 4:
		return absent
	# Portrait d'un joueur éliminé : uniquement du blanc et du bleu, sans contour sombre ni couleur chaude.
	var blanc := 0
	var bleu := 0
	var autre := 0
	var pas := 3
	for dy in range(-21, 22, pas):
		for dx in range(-21, 22, pas):
			if Vector2(dx, dy).length() > _RAYON_PORTRAIT:
				continue
			var c := _px(img, centre + Vector2(dx, dy), e)
			if c.b < 0.6 or c.r > c.b + 0.06 or c.g < 0.42:
				autre += 1
			elif c.r > 0.82:
				blanc += 1
			elif c.b - c.r > 0.45:
				bleu += 1
	var total := 0
	for dy in range(-21, 22, pas):
		for dx in range(-21, 22, pas):
			total += int(Vector2(dx, dy).length() <= _RAYON_PORTRAIT)
	var sorti := autre <= total * 0.04 and blanc >= total * 0.25 and bleu >= total * 0.12
	var points := 0
	for k in 3:
		var plein := 0
		var n := 0
		for dy in range(-12, 13, 4):
			for dx in range(-12, 13, 4):
				n += 1
				var c := _px(img, centre + Vector2(_POINT_X + _POINT_PAS * k + dx, _POINT_Y + dy), e)
				if c.b - c.r > 0.5:
					plein += 1
		if plein >= n * 0.6:
			points = k + 1
	# Une explosion peut masquer une partie d’un portrait rayé : dans le doute, on ne conclut pas.
	var doute := not sorti and blanc >= total * 0.12 and bleu >= total * 0.08
	return {"vu": true, "sorti": sorti, "points": points, "doute": doute}
