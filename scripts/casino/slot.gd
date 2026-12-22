class_name SlotMachine
extends Node3D
## Tragaperras: tiras de la palanca (o GIRAR) y los rodillos se paran SOLOS, uno detrás de otro.
## AUTO hace tiradas seguidas. Retorno teórico ~90%.

const SYMS := ["cereza", "limon", "campana", "bar", "siete", "diamante"]
const STRIP := [0, 1, 2, 0, 3, 1, 4, 0, 2, 1, 5, 0, 3, 1, 0, 2, 4, 1, 0, 3]
const PAY3 := [6, 10, 15, 25, 50, 150]
const BETS := [1, 5, 10, 25, 50]

var bet_i := 1
var spinning := false
var auto := false
var reels := [{"pos": 0.0, "state": "idle"}, {"pos": 7.0, "state": "idle"}, {"pos": 13.0, "state": "idle"}]
var vp: SubViewport
var lever: Node3D
var top_mat: StandardMaterial3D
var win_lbl: Label3D
var bet_btn: Btn3D
var auto_btn: Btn3D
var spin_btn: Btn3D
var _flash := 0.0
<<<<<<< HEAD
var _win_t := 0.0
var hurried := false
## Palanca física en VR: la agarras con el grip y tiras hacia ti.
var grabbed: XRController3D = null
var lever_angle := 0.0
var _armed := true
var _lever_tw: Tween
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
var _t := 0.0


func _init(color := Color(1, 0.3, 0.6), max_bet := 50) -> void:
	var allowed := []
	for b in BETS:
		if b <= max_bet:
			allowed.append(b)
	set_meta("bets", allowed)
	set_meta("color", color)


func _ready() -> void:
<<<<<<< HEAD
	add_to_group("juego")
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	var col: Color = get_meta("color")
	var body := B.mat(Color(0.55, 0.55, 0.62), 0.0, 0.85, 0.25)
	B.box(self, Vector3(1.3, 1.05, 0.85), Vector3(0, 0.525, 0), body, true)
	B.box(self, Vector3(1.3, 1.1, 0.7), Vector3(0, 1.6, -0.07), body)
	B.box(self, Vector3(1.32, 0.08, 0.87), Vector3(0, 1.06, 0), B.mat(col, 2.0))
	top_mat = B.mat(col, 2.5).duplicate()
	B.box(self, Vector3(1.3, 0.42, 0.5), Vector3(0, 2.36, -0.1), top_mat)
	var title := B.label(self, "IMPERIAL 7", Vector3(0, 2.36, 0.155), 64, Color(1, 1, 1), 0.004, 10)
	title.modulate = Color(1, 0.95, 0.7)
	B.box(self, Vector3(1.1, 0.04, 0.3), Vector3(0, 1.1, 0.35), B.mat(Color(0.15, 0.15, 0.18)))
	vp = Painter.make(self, Vector2i(384, 192), _draw_reels)
	var screen := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(1.0, 0.5)
	screen.mesh = qm
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.albedo_texture = vp.get_texture()
	screen.material_override = sm
	screen.position = Vector3(0, 1.7, 0.285)
	add_child(screen)
	B.label(self, "3 DIAMANTES x150 · 3 SIETES x50 · 3 BAR x25\n3 CAMPANAS x15 · 3 LIMONES x10 · 3 CEREZAS x6 · 2 CEREZAS x2", Vector3(0, 1.3, 0.29), 36, Color(1, 0.9, 0.6), 0.0012, 4)
	win_lbl = B.label(self, "", Vector3(0, 2.0, 0.3), 48, Color(1, 1, 0.5), 0.0025, 8)
	var bets: Array = get_meta("bets")
	bet_i = mini(bet_i, bets.size() - 1)
	bet_btn = Btn3D.make(self, Vector3(0.3, 0.05, 0.18), Vector3(-0.38, 1.14, 0.36), "", Color(0.15, 0.3, 0.7), _next_bet)
	auto_btn = Btn3D.make(self, Vector3(0.3, 0.05, 0.18), Vector3(0.0, 1.14, 0.36), "AUTO", Color(0.5, 0.2, 0.6), _toggle_auto, "Tiradas automáticas")
	spin_btn = Btn3D.make(self, Vector3(0.3, 0.05, 0.18), Vector3(0.38, 1.14, 0.36), "GIRAR", Color(0.1, 0.6, 0.2), spin)
<<<<<<< HEAD
	_build_lights(col)
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	lever = Node3D.new()
	lever.position = Vector3(0.75, 1.3, 0.0)
	add_child(lever)
	B.cyl(lever, 0.03, 0.03, 0.75, Vector3(0, 0.37, 0), B.mat(Color(0.85, 0.85, 0.9), 0.0, 0.9, 0.2), 8)
	B.sphere(lever, 0.1, Vector3(0, 0.78, 0), B.mat(Color(0.9, 0.05, 0.05), 0.8))
	Btn3D.make(lever, Vector3(0.22, 0.22, 0.22), Vector3(0, 0.78, 0), "", Color.TRANSPARENT, spin, "Tirar de la palanca")
	_update_labels()


<<<<<<< HEAD
## Marco de bombillas alrededor de la pantalla y el cartel. Persiguen en reposo, corren más al
## girar y destellan de colores al ganar. Máx. 3 destellos/s (seguro para fotosensibilidad en VR).
var _light_mats := []
var _light_t := 0.0


func _build_lights(col: Color) -> void:
	var sets := [[], [], []]
	var k := 0
	var pts := []
	for i in 9:
		pts.append(Vector3(-0.6 + i * 0.15, 2.0, 0.3))
		pts.append(Vector3(-0.6 + i * 0.15, 1.4, 0.3))
	for i in 4:
		pts.append(Vector3(-0.6, 1.4 + i * 0.15, 0.3))
		pts.append(Vector3(0.6, 1.4 + i * 0.15, 0.3))
	for i in 9:
		pts.append(Vector3(-0.6 + i * 0.15, 2.58, 0.16))
	for p in pts:
		sets[k % 3].append(Transform3D(Basis(), p))
		k += 1
	var bm := SphereMesh.new()
	bm.radius = 0.028
	bm.height = 0.056
	bm.radial_segments = 6
	bm.rings = 3
	for s in 3:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = col.lerp(Color(1, 1, 0.8), 0.5)
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = 3.0
		B.multi(self, bm, m, sets[s])
		_light_mats.append(m)
	var pl := OmniLight3D.new()
	pl.light_color = col
	pl.light_energy = 0.6
	pl.omni_range = 2.5
	pl.position = Vector3(0, 2.2, 0.8)
	add_child(pl)
	_light_mats.append(pl)


func _update_lights(dt: float) -> void:
	_light_t += dt
	var step_rate := 3.0 if spinning else 2.0
	var stage := int(_light_t * step_rate) % 3
	var col: Color = get_meta("color")
	for s in 3:
		var m: StandardMaterial3D = _light_mats[s]
		if _flash > 0.0:
			# Al ganar: colores que cambian (3 cambios por segundo como máximo)
			var c := Color.from_hsv(fmod(int(_light_t * 3.0) * 0.17 + s * 0.33, 1.0), 0.9, 1.0)
			m.emission = c
			m.emission_energy_multiplier = 6.0
		else:
			m.emission = col
			m.emission_energy_multiplier = 5.0 if s == stage else 0.5
	var pl: OmniLight3D = _light_mats[3]
	pl.light_energy = 1.8 if _flash > 0.0 else (0.9 if spinning else 0.5)


=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
func _bet() -> int:
	return get_meta("bets")[bet_i]


func _next_bet() -> void:
	if spinning:
		return
	bet_i = (bet_i + 1) % get_meta("bets").size()
	_update_labels()


func _toggle_auto() -> void:
	auto = not auto
	_update_labels()
	if auto and not spinning:
		spin()


func _update_labels() -> void:
	bet_btn.set_text("APUESTA $%d" % _bet())
	auto_btn.set_text("AUTO: SÍ" if auto else "AUTO: NO")
<<<<<<< HEAD
	spin_btn.hint = "Girar ($%d). Se paran solos; pulsa otra vez para pararlos antes" % _bet()


## Volver a pulsar mientras gira: los rodillos que faltan se paran ya, uno detrás de otro, rápido.
func hurry() -> void:
	if not spinning or hurried:
		return
	hurried = true
	var k := 0
	for r in reels:
		if r["state"] == "spin":
			r["stop_at"] = minf(r["stop_at"], _t + 0.05 + k * 0.18)
			r["speed"] *= 1.4
			k += 1
	Sfx.play("stop", 1.4)
=======
	spin_btn.hint = "Girar ($%d). Los rodillos se paran solos" % _bet()
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2


func spin() -> void:
	if spinning:
<<<<<<< HEAD
		hurry()
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
		return
	if not Game.pay(_bet()):
		auto = false
		_update_labels()
		return
	spinning = true
<<<<<<< HEAD
	hurried = false
	win_lbl.text = ""
	Sfx.play("lever")
	if grabbed == null:
		_lever_tw = create_tween()
		_lever_tw.tween_property(lever, "rotation:x", 1.0, 0.15)
		_lever_tw.tween_property(lever, "rotation:x", 0.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
=======
	win_lbl.text = ""
	Sfx.play("lever")
	var tw := create_tween()
	tw.tween_property(lever, "rotation:x", 1.0, 0.15)
	tw.tween_property(lever, "rotation:x", 0.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for k in 3:
		var r: Dictionary = reels[k]
		r["state"] = "spin"
		r["target"] = randi() % STRIP.size()
		r["stop_at"] = _t + 1.1 + k * 0.55
		r["speed"] = 16.0 + k * 2.0


<<<<<<< HEAD
## La bola de la palanca sigue a la mano mientras aprietas el grip. Al bajarla del todo
## gira (o, si ya gira, se para antes). Hay que volver a subirla para tirar otra vez.
func _update_lever(dt: float) -> void:
	var p = Game.player
	if p == null or not p.xr:
		grabbed = null
		return
	var ball: Vector3 = lever.to_global(Vector3(0, 0.78, 0))
	if grabbed == null:
		for ctrl in [p.rc, p.lc]:
			if Game.hands and not Game.hands.is_free(ctrl):
				continue
			if ctrl.is_button_pressed("grip_click") and ctrl.global_position.distance_to(ball) < 0.18:
				grabbed = ctrl
				if _lever_tw:
					_lever_tw.kill()
				ctrl.trigger_haptic_pulse("haptic", 0.0, 0.3, 0.05, 0.0)
				break
		if grabbed == null:
			return
	if not grabbed.is_button_pressed("grip_click"):
		grabbed = null
		_lever_tw = create_tween()
		_lever_tw.tween_property(lever, "rotation:x", 0.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		return
	pull_to(lever_angle_from(grabbed.global_position))


func lever_angle_from(hand: Vector3) -> float:
	var lp := (lever.get_parent() as Node3D).to_local(hand) - lever.position
	return clampf(atan2(lp.z, lp.y), 0.0, 1.15)


## Mueve la palanca a un ángulo (0 arriba, 1.15 abajo). Al pasar de 1.0 tira.
func pull_to(a: float) -> void:
	lever_angle = a
	lever.rotation.x = a
	if a > 1.0 and _armed:
		_armed = false
		if grabbed:
			grabbed.trigger_haptic_pulse("haptic", 0.0, 0.8, 0.1, 0.0)
		if spinning:
			hurry()
		else:
			spin()
	elif a < 0.35:
		_armed = true


func _process(dt: float) -> void:
	_t += dt
	_update_lever(dt)
	_update_lights(dt)
	if _flash > 0.0:
		_flash -= dt
		top_mat.emission_energy_multiplier = 2.5 + 3.0 * absf(sin(_t * 14.0))
	if _win_t > 0.0:
		_win_t -= dt
		if _win_t <= 0.0:
			win_lbl.text = ""
=======
func _process(dt: float) -> void:
	_t += dt
	if _flash > 0.0:
		_flash -= dt
		top_mat.emission_energy_multiplier = 2.5 + 3.0 * absf(sin(_t * 14.0))
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	if not spinning:
		return
	var done := true
	for r in reels:
		match r["state"]:
			"spin":
				done = false
				r["pos"] += r["speed"] * dt
				if _t >= r["stop_at"]:
					var base := ceilf(r["pos"]) + 3.0
					var n := STRIP.size()
					var final: float = base + float(posmod(int(r["target"]) - int(base), n))
					r["from"] = r["pos"]
					r["to"] = final
					r["k"] = 0.0
					r["state"] = "stopping"
			"stopping":
				done = false
				r["k"] += dt / 0.6
				var u: float = minf(r["k"], 1.0)
				var c1 := 1.4
				var e := 1.0 + (c1 + 1.0) * pow(u - 1.0, 3.0) + c1 * pow(u - 1.0, 2.0)
				r["pos"] = lerpf(r["from"], r["to"], e)
				if u >= 1.0:
					r["pos"] = r["to"]
					r["state"] = "idle"
					Sfx.play("stop")
	(vp.get_child(0) as Painter).queue_redraw()
	if done:
		spinning = false
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		_payout()


func _payout() -> void:
	var s := []
	for r in reels:
		s.append(STRIP[posmod(int(roundf(r["pos"])), STRIP.size())])
	var mult := 0
	if s[0] == s[1] and s[1] == s[2]:
		mult = PAY3[s[0]]
	else:
		var cherries := s.count(0)
		if cherries == 2:
			mult = 2
	var win := mult * _bet()
	if win > 0:
		Game.add_money(win)
		win_lbl.text = "¡PREMIO $%d!" % win
		Sfx.play("bigwin" if mult >= 25 else "win")
		_flash = 2.0 if mult >= 25 else 0.8
		Game.say("Tragaperras: ¡ganas $%d!" % win)
	else:
		win_lbl.text = "Sin premio"
<<<<<<< HEAD
	_win_t = 3.0
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	if auto:
		await get_tree().create_timer(0.9).timeout
		if auto:
			if Game.money >= _bet():
				spin()
			else:
				auto = false
				_update_labels()
				Game.say("Sin saldo para seguir en automático")


func _draw_reels(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, 0, 384, 192), Color(0.02, 0.02, 0.06))
	for k in 3:
		var x0 := 8 + k * 125
		ci.draw_rect(Rect2(x0, 6, 118, 180), Color(0.97, 0.95, 0.9))
		var pos: float = reels[k]["pos"]
		var base := floorf(pos)
		var frac := pos - base
		for row in range(-2, 3):
			var idx := posmod(int(base) - row, STRIP.size())
			var y := 96.0 + (row + frac) * 62.0
			if y < -30.0 or y > 222.0:
				continue
			_sym(ci, STRIP[idx], Vector2(x0 + 59, y), 24.0)
		ci.draw_rect(Rect2(x0, 0, 118, 10), Color(0.02, 0.02, 0.06))
		ci.draw_rect(Rect2(x0, 182, 118, 10), Color(0.02, 0.02, 0.06))
	ci.draw_line(Vector2(0, 96), Vector2(384, 96), Color(1, 0.1, 0.1, 0.7), 3.0)


func _sym(ci: CanvasItem, s: int, c: Vector2, z: float) -> void:
	match s:
		0:
			ci.draw_line(c + Vector2(-8, 0), c + Vector2(4, -22), Color(0.2, 0.55, 0.1), 3.0)
			ci.draw_line(c + Vector2(10, 2), c + Vector2(4, -22), Color(0.2, 0.55, 0.1), 3.0)
			ci.draw_circle(c + Vector2(-9, 6), z * 0.5, Color(0.85, 0.05, 0.1))
			ci.draw_circle(c + Vector2(11, 8), z * 0.5, Color(0.75, 0.02, 0.08))
		1:
			Painter.ellipse(ci, c, Vector2(z * 0.95, z * 0.65), Color(1.0, 0.85, 0.1))
		2:
			Painter.poly(ci, c, z, [[-0.35, -0.6], [0.35, -0.6], [0.55, 0.3], [0.8, 0.5], [-0.8, 0.5], [-0.55, 0.3]], Color(1.0, 0.7, 0.1))
			ci.draw_circle(c + Vector2(0, z * 0.6), z * 0.18, Color(0.7, 0.45, 0.05))
		3:
			ci.draw_rect(Rect2(c - Vector2(z * 1.5, z * 0.5), Vector2(z * 3.0, z)), Color(0.08, 0.08, 0.1))
			Painter.text(ci, "BAR", c, 26, Color(1, 1, 1))
		4:
			Painter.text(ci, "7", c + Vector2(0, -4), 58, Color(0.9, 0.05, 0.1))
		_:
			Painter.poly(ci, c, z, [[0.0, -0.8], [0.8, -0.2], [0.0, 0.8], [-0.8, -0.2]], Color(0.2, 0.85, 1.0))
			Painter.poly(ci, c, z, [[0.0, -0.8], [0.3, -0.2], [0.0, 0.8], [-0.3, -0.2]], Color(0.6, 0.95, 1.0))
