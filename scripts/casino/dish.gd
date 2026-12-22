class_name DishStation
extends Node3D
## Fregadero del diner. Turno de 90 s: frota cada mancha moviendo la esponja por encima
## (ratón en escritorio, mano derecha en VR). Grasa, ketchup y quemado necesitan distinto esfuerzo.
## Luego ENJUAGAR (o en VR, mete la mano bajo el grifo). Cobras por plato, más bonus por rapidez y racha.

const SHIFT := 90.0
const TYPES := [
	{"name": "grasa", "col": Color(0.55, 0.4, 0.15), "hard": 1.0},
	{"name": "ketchup", "col": Color(0.75, 0.08, 0.05), "hard": 0.7},
	{"name": "quemado", "col": Color(0.08, 0.06, 0.04), "hard": 1.8},
]

var active := false
var phase := "scrub"
var shift_t := 0.0
var plate_t := 0.0
var plates := 0
var earned := 0
var streak := 0
var plate: Node3D
var stains := []
var sponge: MeshInstance3D
var bubbles: CPUParticles3D
var water: MeshInstance3D
var splash: CPUParticles3D
var rack: Node3D
var faucet_tip: Node3D
var info: Label3D
var start_btn: Btn3D
var rinse_btn: Btn3D
var _last := Vector3.INF
var _sponge_home := Vector3(-0.55, 0.95, 0.15)


func _ready() -> void:
	B.box(self, Vector3(2.2, 0.9, 0.8), Vector3(0, 0.45, 0), B.mat(Color(0.6, 0.62, 0.66), 0.0, 0.8, 0.3), true)
	B.box(self, Vector3(0.8, 0.02, 0.6), Vector3(0, 0.905, 0), B.mat(Color(0.12, 0.13, 0.15), 0.0, 0.9, 0.2))
	B.cyl(self, 0.02, 0.02, 0.35, Vector3(0, 1.08, -0.3), B.mat(Color(0.8, 0.8, 0.85), 0.0, 0.9, 0.15), 8)
	var arm := B.box(self, Vector3(0.04, 0.04, 0.22), Vector3(0, 1.25, -0.2), B.mat(Color(0.8, 0.8, 0.85), 0.0, 0.9, 0.15))
	faucet_tip = Node3D.new()
	faucet_tip.position = Vector3(0, 1.22, -0.1)
	add_child(faucet_tip)
	water = B.cyl(self, 0.012, 0.02, 0.28, Vector3(0, 1.08, -0.1), B.unlit(Color(0.6, 0.85, 1.0), 0.6), 8)
	water.visible = false
	arm.name = "faucet"
	plate = Node3D.new()
	plate.position = Vector3(0, 0.93, 0.0)
	add_child(plate)
	B.cyl(plate, 0.22, 0.18, 0.025, Vector3.ZERO, B.mat(Color(0.97, 0.97, 0.95), 0.0, 0.1, 0.2), 24)
	B.cyl(plate, 0.15, 0.15, 0.002, Vector3(0, 0.013, 0), B.mat(Color(0.9, 0.9, 0.95)), 24)
	for i in 3:
		B.cyl(self, 0.22, 0.18, 0.025, Vector3(-0.75, 0.92 + i * 0.03, -0.15), B.mat(Color(0.85, 0.8, 0.7)), 16)
	rack = Node3D.new()
	rack.position = Vector3(0.75, 0.905, -0.1)
	add_child(rack)
	B.box(rack, Vector3(0.5, 0.02, 0.5), Vector3(0, 0.01, 0), B.mat(Color(0.7, 0.7, 0.75), 0.0, 0.8, 0.3))
	sponge = B.box(self, Vector3(0.11, 0.045, 0.075), _sponge_home, B.mat(Color(0.95, 0.85, 0.15)))
	bubbles = CPUParticles3D.new()
	bubbles.emitting = false
	bubbles.amount = 24
	bubbles.lifetime = 0.8
	bubbles.direction = Vector3.UP
	bubbles.spread = 60.0
	bubbles.initial_velocity_min = 0.1
	bubbles.initial_velocity_max = 0.3
	bubbles.gravity = Vector3(0, 0.1, 0)
	var bm := SphereMesh.new()
	bm.radius = 0.012
	bm.height = 0.024
	bm.radial_segments = 6
	bm.rings = 3
	bm.material = B.unlit(Color(1, 1, 1), 0.7)
	bubbles.mesh = bm
	sponge.add_child(bubbles)
	splash = bubbles.duplicate()
	splash.position = Vector3(0, 0.95, -0.05)
	splash.amount = 40
	splash.one_shot = true
	splash.explosiveness = 0.8
	add_child(splash)
	info = B.label(self, "FREGADERO\n$6 por plato + bonus por rapidez", Vector3(0, 1.75, -0.38), 48, Color(1, 1, 1), 0.0025, 8)
	start_btn = Btn3D.make(self, Vector3(0.36, 0.05, 0.16), Vector3(-0.8, 0.93, 0.3), "EMPEZAR TURNO", Color(0.1, 0.45, 0.65), toggle, "Empezar / terminar turno de fregar")
	rinse_btn = Btn3D.make(self, Vector3(0.36, 0.05, 0.16), Vector3(0.8, 0.93, 0.3), "ENJUAGAR", Color(0.15, 0.4, 0.8), _rinse, "Enjuagar el plato limpio")
	rinse_btn.show_btn(false)
	_new_plate()


func toggle() -> void:
	if active:
		_end_shift()
	else:
		_start()


func _start() -> void:
	active = true
	shift_t = SHIFT
	plates = 0
	earned = 0
	streak = 0
	start_btn.set_text("TERMINAR")
	for c in rack.get_children().slice(1):
		c.queue_free()
	_new_plate()
	var p: Player = Game.player
	p.lock_at(to_global(Vector3(0, 0, 0.75)), to_global(Vector3(0, 0.93, 0)))
	if p.xr:
		sponge.reparent(p.rc, false)
		sponge.position = Vector3(0, -0.03, -0.08)
	Game.say("¡A fregar! Pasa la esponja por las manchas: lo quemado cuesta más")


func _end_shift() -> void:
	active = false
	var tip := plates * 2 if plates >= 8 else 0
	if tip > 0:
		Game.add_money(tip)
	Game.say("Turno terminado: %d platos, $%d%s" % [plates, earned + tip, " (incluye propina $%d)" % tip if tip > 0 else ""])
	Sfx.play("cash")
	start_btn.set_text("EMPEZAR TURNO")
	rinse_btn.show_btn(false)
	bubbles.emitting = false
	if sponge.get_parent() != self:
		sponge.reparent(self, false)
	sponge.position = _sponge_home
	Game.player.unlock()


func _new_plate() -> void:
	phase = "scrub"
	plate_t = 0.0
	plate.position = Vector3(0, 0.93, 0)
	plate.visible = true
	for s in stains:
		s["node"].queue_free()
	stains.clear()
	for k in randi_range(4, 7):
		var t: Dictionary = TYPES[randi() % TYPES.size()]
		var a := randf() * TAU
		var r := randf() * 0.14
		var rad := randf_range(0.025, 0.05)
		var m := StandardMaterial3D.new()
		m.albedo_color = t["col"]
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var n := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = rad
		cm.bottom_radius = rad
		cm.height = 0.002
		cm.radial_segments = 12
		n.mesh = cm
		n.material_override = m
		n.position = Vector3(cos(a) * r, 0.015 + k * 0.0004, sin(a) * r)
		plate.add_child(n)
		stains.append({"node": n, "mat": m, "hp": 1.0, "hard": t["hard"], "r": rad, "p": Vector2(n.position.x, n.position.z)})
	rinse_btn.show_btn(false)


func _sponge_point() -> Vector3:
	var p: Player = Game.player
	if p.xr:
		return sponge.global_position
	var r := p.aim()
	var o: Vector3 = r[0]
	var d: Vector3 = r[1]
	var py := plate.global_position.y + 0.04
	if d.y > -0.01:
		return Vector3.INF
	var hit := o + d * ((py - o.y) / d.y)
	var local := to_local(hit)
	local.x = clampf(local.x, -0.4, 0.4)
	local.z = clampf(local.z, -0.3, 0.3)
	return to_global(local)


func _process(dt: float) -> void:
	if not active:
		return
	shift_t -= dt
	plate_t += dt
	if shift_t <= 0.0:
		_end_shift()
		return
	info.text = "Tiempo %ds · Platos %d · $%d%s" % [int(shift_t), plates, earned, (" · Racha x%d" % streak) if streak > 1 else ""]
	var sp := _sponge_point()
	if sp == Vector3.INF:
		return
	if not Game.player.xr:
		sponge.global_position = sp
	var moved := 0.0 if _last == Vector3.INF else (sp - _last).length()
	_last = sp
	if phase == "scrub":
		var local := plate.to_local(sponge.global_position)
		var on_plate := absf(local.y) < 0.09 and Vector2(local.x, local.z).length() < 0.25
		bubbles.emitting = on_plate and moved > 0.002
		if on_plate and moved > 0.0008:
			var left := 0
			for s in stains:
				if s["hp"] <= 0.0:
					continue
				if Vector2(local.x, local.z).distance_to(s["p"]) < s["r"] + 0.05:
					s["hp"] -= minf(moved, 0.05) * 9.0 / s["hard"]
					s["mat"].albedo_color.a = clampf(s["hp"], 0.0, 1.0)
					if randf() < 0.2:
						Sfx.play("scrub", randf_range(0.8, 1.3))
				if s["hp"] > 0.0:
					left += 1
			if left == 0:
				phase = "rinse"
				bubbles.emitting = false
				rinse_btn.show_btn(true)
<<<<<<< HEAD
				Game.say("¡Reluciente! Mete la mano en el grifo" if Game.player.xr else "¡Reluciente! Ahora pulsa ENJUAGAR")
=======
				Game.say("¡Reluciente! Ahora ENJUÁGALO" + (" (o mete la mano bajo el grifo)" if Game.player.xr else ""))
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	elif phase == "rinse" and Game.player.xr:
		if sponge.global_position.distance_to(faucet_tip.global_position) < 0.18:
			_rinse()


func _rinse() -> void:
	if phase != "rinse":
		return
	phase = "fly"
	rinse_btn.show_btn(false)
	water.visible = true
	splash.restart()
	Sfx.play("splash")
	await get_tree().create_timer(0.8).timeout
	water.visible = false
	var pay := 6
	if plate_t < 8.0:
		pay += 4
	streak = streak + 1 if plate_t < 10.0 else 0
	pay += mini(streak, 5)
	Game.add_money(pay)
	earned += pay
	plates += 1
	Sfx.play("coin")
	var n := rack.get_child_count()
	var clean := B.cyl(rack, 0.2, 0.17, 0.02, Vector3(0, 0.03 + n * 0.022, 0), B.mat(Color(0.98, 0.98, 1.0), 0.1), 16)
	clean.rotation.x = 0.0
	var tw := create_tween()
	tw.tween_property(plate, "position", Vector3(0.75, 1.1, -0.1), 0.25)
	await tw.finished
	if active:
		_new_plate()
