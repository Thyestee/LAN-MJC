## Sons synthétisés au démarrage (aucun fichier audio) et voix du narrateur (synthèse vocale de Windows).
extends Node

const TAUX := 22050
const FICHIER := "user://reglages.cfg"

var actifs := true
var voix_active := true
var _sons := {}
var _lecteurs: Array[AudioStreamPlayer] = []
var _voix_fr := ""


func _ready() -> void:
	var cfg := ConfigFile.new()
	cfg.load(FICHIER)
	actifs = cfg.get_value("sons", "actifs", true)
	voix_active = cfg.get_value("sons", "voix", true)
	for i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_lecteurs.append(p)
	var voix := DisplayServer.tts_get_voices_for_language("fr")
	if voix.size() > 0:
		_voix_fr = voix[0]
	_fabriquer()


func sauver() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("sons", "actifs", actifs)
	cfg.set_value("sons", "voix", voix_active)
	cfg.save(FICHIER)


func jouer(nom: String) -> void:
	if not actifs or not _sons.has(nom):
		return
	for p in _lecteurs:
		if not p.playing:
			p.stream = _sons[nom]
			p.play()
			return
	_lecteurs[0].stream = _sons[nom]
	_lecteurs[0].play()


func voix_dispo() -> bool:
	return _voix_fr != ""


func dire(texte: String) -> void:
	if not voix_active or _voix_fr == "":
		return
	DisplayServer.tts_stop()
	DisplayServer.tts_speak(texte, _voix_fr, 85, 0.9, 0.95)


func taire() -> void:
	if _voix_fr != "":
		DisplayServer.tts_stop()


# ---------------------------------------------------------------- synthèse

func _fabriquer() -> void:
	var b := _buf(0.16)
	_balayage(b, 0.0, 220.0, 90.0, 0.12, 0.5)
	_bruit(b, 0.0, 0.03, 0.15)
	_sons.clic = _wav(b)

	b = _buf(2.0)
	_cor(b, 0.0, 196.0, 0.5, 0.3)
	_cor(b, 0.22, 246.9, 0.5, 0.3)
	_cor(b, 0.44, 293.7, 1.2, 0.32)
	_cor(b, 0.44, 392.0, 1.2, 0.22)
	_sons.quete = _wav(b)

	b = _buf(2.9)
	_tambour(b, 0.0, 1.0)
	_tambour(b, 0.32, 1.0)
	_tambour(b, 0.64, 1.3)
	_cor(b, 1.0, 146.8, 1.4, 0.36)
	_cor(b, 1.0, 220.0, 1.4, 0.26)
	_sons.destin = _wav(b)

	b = _buf(2.0)
	_tambour(b, 0.0, 0.8)
	_cor(b, 0.15, 220.0, 0.6, 0.28)
	_cor(b, 0.6, 164.8, 1.0, 0.28)
	_sons.fin = _wav(b)

	b = _buf(1.0)
	var notes := [523.3, 659.3, 784.0, 1046.5]
	for i in notes.size():
		_note(b, i * 0.09, notes[i], 0.5, 0.3)
	_sons.succes = _wav(b)

	b = _buf(1.6)
	_cor(b, 0.0, 196.0, 0.35, 0.26)
	_cor(b, 0.3, 138.6, 0.9, 0.26)
	_sons.echec = _wav(b)

	b = _buf(0.8)
	for i in 6:
		_bruit(b, i * 0.045, 0.04, 0.45)
	_tambour(b, 0.05, 0.4)
	_sons.sceau = _wav(b)

	b = _buf(1.8)
	_tambour(b, 0.0, 0.7)
	_note(b, 0.25, 311.1, 1.2, 0.25)
	_note(b, 0.25, 233.1, 1.2, 0.25)
	_note(b, 0.55, 277.2, 1.1, 0.2)
	_sons.ordre = _wav(b)

	b = _buf(3.4)
	_tambour(b, 0.0, 0.9)
	_tambour(b, 0.25, 0.9)
	var fanfare := [261.6, 329.6, 392.0, 523.3]
	for i in fanfare.size():
		_cor(b, 0.5 + i * 0.28, fanfare[i], 1.6 if i == 3 else 0.5, 0.28)
	_cor(b, 1.34, 392.0, 1.6, 0.18)
	_sons.gloire = _wav(b)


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
	var total := int((duree + 0.4) * TAUX)
	var p1 := 0.0
	var p2 := 0.0
	var f1 := 0.0
	var f2 := 0.0
	for i in total:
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


func _balayage(b: PackedFloat32Array, t0: float, de: float, a: float, duree: float, vol: float) -> void:
	var n0 := int(t0 * TAUX)
	var ph := 0.0
	for i in int(duree * TAUX):
		if n0 + i >= b.size():
			break
		var t := float(i) / TAUX
		ph = fmod(ph + lerpf(de, a, t / duree) / TAUX, 1.0)
		b[n0 + i] += (4.0 * absf(ph - 0.5) - 1.0) * vol * exp(-t * 30.0)


func _bruit(b: PackedFloat32Array, t0: float, duree: float, vol: float) -> void:
	var n0 := int(t0 * TAUX)
	var f := 0.0
	for i in int(duree * TAUX):
		if n0 + i >= b.size():
			break
		var t := float(i) / TAUX
		var x := randf() * 2.0 - 1.0
		f += 0.5 * (x - f)
		b[n0 + i] += (x - f) * vol * exp(-t * 80.0)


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
