class_name Visions
extends Node3D
## Alucinaciones de las setas (y un poco del MDMA):
##  - Figuras de colores flotando alrededor (ojos, anillos, cubos, espirales). Más dosis = más figuras.
##  - Un fantasma que te sigue y te aconseja a qué apostar en la mesa que tengas cerca.
##    Se lo inventa: no tiene por qué acertar.

const MAX_FIGS := 26

var figs := []
var ghost: Node3D
var speech: Label3D
var last_advice := ""
var _talk := 2.0
var _t := 0.0


func _ready() -> void:
	ghost = Node3D.new()
	add_child(ghost)
	var body := StandardMaterial3D.new()
	body.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	body.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	body.albedo_color = Color(0.85, 0.95, 1.0, 0.55)
	body.render_priority = 90
	B.sphere(ghost, 0.22, Vector3(0, 0.25, 0), body)
	var tail := B.cyl(ghost, 0.22, 0.04, 0.5, Vector3(0, -0.05, 0), body, 12)
	tail.name = "tail"
	var eye := B.unlit(Color(0.05, 0.05, 0.1))
	for x in [-0.07, 0.07]:
		B.sphere(ghost, 0.035, Vector3(x, 0.3, 0.19), eye)
	B.box(ghost, Vector3(0.07, 0.04, 0.02), Vector3(0, 0.2, 0.2), eye)
	speech = B.label(ghost, "", Vector3(0, 0.62, 0), 44, Color(0.8, 1, 1), 0.0025, 8)
	speech.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	speech.render_priority = 121
	speech.outline_render_priority = 120
	speech.width = 520.0
	speech.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ghost.visible = false


func _make_fig() -> Node3D:
	var f := Node3D.new()
	var col := Color.from_hsv(randf(), 0.9, 1.0)
	var m := B.mat(col, 3.0)
	match randi() % 4:
		0:
			B.sphere(f, 0.25, Vector3.ZERO, B.mat(Color(1, 1, 1), 1.0))
			B.sphere(f, 0.12, Vector3(0, 0, 0.18), m)
			B.sphere(f, 0.05, Vector3(0, 0, 0.27), B.unlit(Color(0, 0, 0)))
		1:
			var ring := MeshInstance3D.new()
			var tm := TorusMesh.new()
			tm.inner_radius = 0.3
			tm.outer_radius = 0.42
			ring.mesh = tm
			ring.material_override = m
			f.add_child(ring)
		2:
			B.box(f, Vector3(0.4, 0.4, 0.4), Vector3.ZERO, m)
		_:
			for k in 8:
				B.sphere(f, 0.07, Vector3(cos(k * 0.8) * k * 0.05, k * 0.06, sin(k * 0.8) * k * 0.05), m)
	f.set_meta("phase", randf() * TAU)
	f.set_meta("r", randf_range(2.5, 7.0))
	f.set_meta("h", randf_range(0.5, 3.5))
	f.set_meta("spd", randf_range(0.15, 0.45) * (1.0 if randf() < 0.5 else -1.0))
	add_child(f)
	return f


func _process(dt: float) -> void:
	var fx: Effects = Game.effects
	var p = Game.player
	if fx == null or p == null:
		return
	_t += dt
	var s := fx.i("setas")
	var m := fx.i("mdma")
	var want := 0
	if s > 0.2:
		want = int(clampf(s * 9.0, 0.0, MAX_FIGS))
	elif m > 0.6:
		want = int(m * 3.0)
	while figs.size() < want:
		figs.append(_make_fig())
	while figs.size() > want:
		figs.pop_back().queue_free()
	var center: Vector3 = p.cam.global_position
	for f in figs:
		var ph: float = f.get_meta("phase") + _t * f.get_meta("spd")
		var r: float = f.get_meta("r")
		f.global_position = Vector3(center.x + cos(ph) * r, f.get_meta("h") + sin(_t + ph) * 0.4, center.z + sin(ph) * r)
		f.rotation = Vector3(_t * 0.7 + ph, _t * 1.1, 0)
		var sc := 1.0 + 0.3 * sin(_t * 3.0 + ph)
		f.scale = Vector3.ONE * sc
	_update_ghost(dt, s, p)


func _update_ghost(dt: float, s: float, p) -> void:
	var show_g := s >= 0.5
	ghost.visible = show_g
	if not show_g:
		_talk = 1.5
		return
	var cam: XRCamera3D = p.cam
	var fwd := -cam.global_basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var right := cam.global_basis.x
	right.y = 0.0
	right = right.normalized()
	var target := cam.global_position + fwd * 1.4 - right * 0.7 + Vector3(0, -0.25 + sin(_t * 1.7) * 0.08, 0)
	ghost.global_position = ghost.global_position.lerp(target, clampf(dt * 2.0, 0.0, 1.0))
	ghost.look_at(cam.global_position, Vector3.UP, true)
	ghost.get_node("tail").rotation.z = sin(_t * 3.0) * 0.2
	_talk -= dt
	if _talk <= 0.0:
		_talk = randf_range(6.0, 9.0)
		last_advice = advice()
		speech.text = last_advice
		Sfx.play("ghost", randf_range(0.8, 1.2), -4.0)
		Game.say("Fantasma: «%s»" % last_advice)


## Consejo inventado según el juego que tengas más cerca.
func advice() -> String:
	var pp: Vector3 = Game.player.global_position
	var best: Node3D = null
	var bd := 5.0
	for g in get_tree().get_nodes_in_group("juego"):
		var d: float = (g as Node3D).global_position.distance_to(pp)
		if d < bd:
			bd = d
			best = g
	var colors := ["ROJO", "NEGRO"]
	if best is Roulette:
		return [
			"Apuesta al %d. Lo he visto en un sueño" % (randi() % 37),
			"Todo al %s, confía en mí" % colors[randi() % 2],
			"La %d.ª docena va a salir, lo noto" % (randi() % 3 + 1),
			"Pon una ficha al 0... el 0 nunca miente",
		].pick_random()
	if best is Blackjack:
		return ["Pide carta, que viene un 10", "Plántate YA", "Dobla la apuesta, la banca se va a pasar", "Ríndete, el crupier tiene blackjack"].pick_random()
	if best is Poker:
		return ["Pedro va de farol: ¡all-in!", "Retírate, tiene trío", "Sube, sube, sube...", "Iguala y espera al river"].pick_random()
	if best is SlotMachine:
		return ["Esta máquina está caliente, tira", "Va a salir triple diamante", "Cámbiate a la de al lado", "Pon el modo AUTO y no mires"].pick_random()
	return [
		"La ruleta del Palacio está trucada... a tu favor",
		"Ve al Neón Trébol, hoy es tu noche",
		"Los semáforos te están mirando",
		"El dinero es solo papel pintado...",
		"Yo también perdí todo aquí, hace 100 años",
		"Sigue a la luz verde",
	].pick_random()
