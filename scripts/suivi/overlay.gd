## Petite fenêtre transparente posée par-dessus SpeedRunners : mes quêtes et leur avancement.
## Elle ne prend jamais le clavier ni la souris ; on la règle depuis LAN MJC.
extends Window

const T := preload("res://scripts/theme_jeu.gd")
const W := preload("res://scripts/widgets.gd")
const MARGE := 24

var _boite: PanelContainer
var _signature := ""


func _init() -> void:
	visible = false # force_native ne se règle que sur une fenêtre cachée
	force_native = true
	borderless = true
	transparent = true
	transparent_bg = true
	always_on_top = true
	unfocusable = true
	mouse_passthrough = true
	title = "LAN MJC — Suivi"
	size = Vector2i(400, 80)
	theme = T.construire()


func actualiser() -> void:
	var sig := var_to_str([Suivi.mode, Suivi.coin, Suivi.ecran, Suivi.resultats, Reseau.mes_quetes, Suivi.case_de(Reseau.moi.get("c", -1)), Reseau.salon.get("actif", {}).get("titre", ""), DisplayServer.get_screen_count()])
	if sig == _signature:
		return
	_signature = sig
	if _boite:
		remove_child(_boite)
		_boite.queue_free()
	_boite = PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color(T.CONTOUR, 0.78)
	s.border_color = T.OR
	s.border_width_left = 4
	s.set_corner_radius_all(6)
	s.set_content_margin_all(10)
	_boite.add_theme_stylebox_override("panel", s)
	var v := W.vbox(8)
	_boite.add_child(v)
	if Suivi.mode == "discret":
		_discret(v)
	else:
		_complet(v)
	add_child(_boite)
	_ajuster.call_deferred()


func _complet(v: VBoxContainer) -> void:
	for k in Reseau.mes_quetes.size():
		var q: Dictionary = Reseau.mes_quetes[k]
		var bloc := W.vbox(1)
		var h := W.hbox(8)
		var t := W.label(q.titre, "Titre", 16)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.clip_text = true
		h.add_child(t)
		h.add_child(_etat(q, k))
		bloc.add_child(h)
		for o in q.objectifs:
			var l := W.paragraphe(W.voix(o), "", 12)
			l.add_theme_color_override("font_color", T.TEXTE_DOUX)
			bloc.add_child(l)
		v.add_child(bloc)
	if Reseau.salon.get("actif", {}).has("titre"):
		v.add_child(W.label("Destin : " + Reseau.salon.actif.titre, "", 13))
	_alerte(v)


# Aucun titre : un voisin qui regarde l'écran n'apprend rien.
func _discret(v: VBoxContainer) -> void:
	var h := W.hbox(14)
	for k in Reseau.mes_quetes.size():
		h.add_child(_etat(Reseau.mes_quetes[k], k))
	v.add_child(h)
	_alerte(v)


func _alerte(v: VBoxContainer) -> void:
	if Suivi.case_de(Reseau.moi.get("c", -1)) < 0:
		var l := W.label("Choisis ta case dans LAN MJC", "", 12)
		l.add_theme_color_override("font_color", T.ROUGE.lightened(0.35))
		v.add_child(l)


func _etat(q: Dictionary, k: int) -> Label:
	var r: Dictionary = Suivi.resultat(k)
	var l := W.label("au Jugement", "", 13)
	l.add_theme_color_override("font_color", T.TEXTE_DOUX)
	if not r.is_empty():
		l.text = {"reussie": "✓ %d / %d", "ratee": "✗ %d / %d"}.get(r.etat, "%d / %d") % [r.fait, r.but]
		if q.regle.mixte:
			l.text = "%d / %d · à juger" % [r.fait, r.but] # le vote a le dernier mot
			l.add_theme_font_size_override("font_size", 14)
			return l
		l.add_theme_font_size_override("font_size", 17)
		l.add_theme_color_override("font_color", {"reussie": T.VERT, "ratee": T.ROUGE.lightened(0.25)}.get(r.etat, T.OR_CLAIR))
	return l


func _ajuster() -> void:
	if _boite == null:
		return
	var large := 380 if Suivi.mode == "complet" else 0
	_boite.custom_minimum_size.x = large
	_boite.size = Vector2.ZERO
	await get_tree().process_frame
	if _boite == null:
		return
	_boite.reset_size()
	_boite.position = Vector2.ZERO
	size = Vector2i(_boite.size.ceil())
	var n: int = Suivi.ecran if Suivi.ecran >= 0 and Suivi.ecran < DisplayServer.get_screen_count() else DisplayServer.get_primary_screen()
	var zone := Rect2i(DisplayServer.screen_get_position(n), DisplayServer.screen_get_size(n))
	var haut := zone.position.y + int(zone.size.y * 0.17) # sous le bandeau des joueurs
	position = Vector2i(
		zone.position.x + MARGE if Suivi.coin % 2 == 0 else zone.end.x - size.x - MARGE,
		haut if Suivi.coin < 2 else zone.end.y - size.y - MARGE)
