## Notifications sonores, synthétisées au démarrage (aucun fichier audio), avec un volume réglable.
## « destin » : un coup du destin commence ; « ordre » : un ordre secret ; « appel » : tes quêtes, la fin d'un destin, le Jugement.
extends Node

const TAUX := 22050
const FICHIER := "user://reglages.cfg"

var volume := 70 # de 0 (muet) à 100
var _sons := {}
var _lecteur: AudioStreamPlayer


func _ready() -> void:
	var cfg := ConfigFile.new()
	cfg.load(FICHIER)
	volume = clampi(int(cfg.get_value("son", "volume", 70)), 0, 100)
	_lecteur = AudioStreamPlayer.new()
	add_child(_lecteur)
	_fabriquer()
	_appliquer()


func regler(v: int) -> void:
	volume = clampi(v, 0, 100)
	_appliquer()
	var cfg := ConfigFile.new()
	cfg.load(FICHIER)
	cfg.set_value("son", "volume", volume)
	cfg.save(FICHIER)


func jouer(nom: String) -> void:
	# Les clients de test s'ouvrent sur le même PC que l'hôte : un seul son suffit.
	if volume <= 0 or not _sons.has(nom) or Reseau.numero_test > 0:
		return
	_lecteur.stream = _sons[nom]
	_lecteur.play()


func _appliquer() -> void:
	_lecteur.volume_db = linear_to_db(maxf(volume / 100.0, 0.0001))


# ---------------------------------------------------------------- synthèse

func _fabriquer() -> void:
	var b := _buf(2.2)
	_tambour(b, 0.0, 1.0)
	_tambour(b, 0.28, 1.2)
	_cor(b, 0.5, 146.8, 1.2, 0.36)
	_cor(b, 0.5, 220.0, 1.2, 0.26)
	_sons.destin = _wav(b)

	b = _buf(1.6)
	_tambour(b, 0.0, 0.6)
	_note(b, 0.2, 311.1, 1.1, 0.28)
	_note(b, 0.2, 233.1, 1.1, 0.24)
	_note(b, 0.45, 277.2, 1.0, 0.22)
	_sons.ordre = _wav(b)

	b = _buf(1.2)
	var notes := [523.3, 659.3, 784.0]
	for i in notes.size():
		_note(b, i * 0.11, notes[i], 0.7, 0.3)
	_sons.appel = _wav(b)


func _buf(secondes: float) -> PackedFloat32Array:
	var b := PackedFloat32Array()
	b.resize(int(secondes * TAUX))
	return b


func _tambour(b: PackedFloat32Array, t0: float, fort: float) -> void:
	var n0 := int(t0 * TAUX)
	var ph := 0.0
	for i in int(0.6 * TAUX):
		if n0 + i >= b.size():
			break
		var t := float(i) / TAUX
		ph += TAU * (42.0 + 78.0 * exp(-t * 7.0)) / TAUX
		var son := sin(ph) * 0.9 + (randf() * 2.0 - 1.0) * exp(-t * 30.0) * 0.35
		b[n0 + i] += son * exp(-t * 7.0) * fort


# Cor de guerre : deux dents de scie désaccordées dans un filtre passe-bas qui s'ouvre.
func _cor(b: PackedFloat32Array, t0: float, freq: float, duree: float, vol: float) -> void:
	var n0 := int(t0 * TAUX)
	var p1 := 0.0
	var p2 := 0.0
	var f1 := 0.0
	var f2 := 0.0
	for i in int((duree + 0.4) * TAUX):
		if n0 + i >= b.size():
			break
		var t := float(i) / TAUX
		p1 = fmod(p1 + freq * 0.997 / TAUX, 1.0)
		p2 = fmod(p2 + freq * 1.003 / TAUX, 1.0)
		var scie := (p1 * 2.0 - 1.0) + (p2 * 2.0 - 1.0)
		var coupure := lerpf(300.0, 2200.0, t / 0.12) if t < 0.12 else lerpf(2200.0, 900.0, clampf((t - 0.12) / maxf(duree - 0.12, 0.01), 0.0, 1.0))
		var a := 1.0 - exp(-TAU * coupure / TAUX)
		f1 += a * (scie - f1)
		f2 += a * (f1 - f2)
		var env := 1.0
		if t < 0.08:
			env = t / 0.08
		elif t > duree * 0.7:
			env = maxf(0.0, 1.0 - (t - duree * 0.7) / (duree * 0.3 + 0.35))
		b[n0 + i] += f2 * env * vol


func _note(b: PackedFloat32Array, t0: float, freq: float, duree: float, vol: float) -> void:
	var n0 := int(t0 * TAUX)
	var ph := 0.0
	for i in int(duree * TAUX):
		if n0 + i >= b.size():
			break
		var t := float(i) / TAUX
		ph = fmod(ph + freq / TAUX, 1.0)
		var tri := 4.0 * absf(ph - 0.5) - 1.0
		b[n0 + i] += tri * vol * minf(1.0, t / 0.01) * exp(-t * 5.0)


func _wav(b: PackedFloat32Array) -> AudioStreamWAV:
	var crete := 0.001
	for v in b:
		crete = maxf(crete, absf(v))
	var gain := 0.9 / crete
	var octets := PackedByteArray()
	octets.resize(b.size() * 2)
	for i in b.size():
		octets.encode_s16(i * 2, int(clampf(b[i] * gain, -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = TAUX
	w.stereo = false
	w.data = octets
	return w
