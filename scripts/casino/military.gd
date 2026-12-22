class_name Military
extends Node3D
## Con 5 estrellas llega el ejército: un TANQUE que te persigue por la calle y dispara obuses, y un
## HELICÓPTERO que te sobrevuela y ametralla. Se pueden destruir: el tanque aguanta mucho (las balas
## casi no le hacen nada, usa granadas, francotirador o rifles), el helicóptero menos.
## Al bajar de 5 estrellas se retiran.

const TANK_HP := 900.0
const HELI_HP := 350.0

var units := []
var destroyed := 0
var _spawn_cd := 0.0


func _ready() -> void:
	Game.military = self


func _process(dt: float) -> void:
	if Game.in_menu or Game.player == null:
		return
	_spawn_cd -= dt
	if Game.wanted >= 5 and _spawn_cd <= 0.0:
		_spawn_cd = 20.0
		if _count("tank") < 1:
			spawn("tank")
		if _count("heli") < 1:
			spawn("heli")
	var pp: Vector3 = Game.player.global_position
	for u in units.duplicate():
		if u["dead"]:
			u["t"] -= dt
			if u["t"] <= 0.0:
				u["node"].queue_free()
				units.erase(u)
			continue
		if Game.wanted < 5:
			u["leave"] += dt
			if u["leave"] > 8.0:
				u["node"].queue_free()
				units.erase(u)
				continue
		match u["kind"]:
			"tank": _tank(u, dt, pp)
			"heli": _heli(u, dt, pp)


func _count(kind: String) -> int:
	var n := 0
	for u in units:
		if u["kind"] == kind and not u["dead"]:
			n += 1
	return n


func spawn(kind: String) -> Dictionary:
	var pp: Vector3 = Game.player.global_position
	var n := Node3D.new()
	add_child(n)
	var u := {"kind": kind, "node": n, "hp": TANK_HP if kind == "tank" else HELI_HP, "dead": false, "t": 0.0, "fire_t": 3.0, "leave": 0.0, "angle": randf() * TAU}
	if kind == "tank":
		_tank_model(n, u)
		n.global_position = Vector3(0, 0, clampf(pp.z + (45.0 if pp.z < 0.0 else -45.0), -40.0, 55.0))
		u["radius"] = 2.2
		Game.say("¡Un TANQUE entra en el Strip!")
	else:
		_heli_model(n, u)
		n.global_position = pp + Vector3(30, 22, 30)
		u["radius"] = 2.0
		Game.say("¡Un HELICÓPTERO militar te sobrevuela!")
	Sfx.play("alarm", 0.7)
	units.append(u)
	return u


func _tank_model(n: Node3D, u: Dictionary) -> void:
	var olive := B.mat(Color(0.25, 0.3, 0.18), 0.0, 0.4, 0.6)
	var dark := B.mat(Color(0.1, 0.1, 0.08), 0.0, 0.3, 0.7)
	B.box(n, Vector3(3.4, 1.0, 6.2), Vector3(0, 0.9, 0), olive)
	for s in [-1.0, 1.0]:
		B.box(n, Vector3(0.7, 0.9, 6.6), Vector3(s * 1.75, 0.45, 0), dark)
	var turret := Node3D.new()
	turret.position = Vector3(0, 1.6, -0.3)
	n.add_child(turret)
	B.box(turret, Vector3(2.2, 0.8, 2.6), Vector3(0, 0.2, 0), olive)
	var barrel := B.cyl(turret, 0.13, 0.15, 3.6, Vector3(0, 0.25, -2.9), dark, 10)
	barrel.rotation.x = PI / 2
	u["turret"] = turret
	var mz := Marker3D.new()
	mz.position = Vector3(0, 0.25, -4.7)
	turret.add_child(mz)
	u["muzzle"] = mz
	var snd := AudioStreamPlayer3D.new()
	snd.stream = Sfx.loop("engine")
	snd.pitch_scale = 0.45
	snd.unit_size = 10.0
	snd.autoplay = true
	n.add_child(snd)
	u["center"] = Vector3(0, 1.2, 0)


func _heli_model(n: Node3D, u: Dictionary) -> void:
	var olive := B.mat(Color(0.22, 0.27, 0.17), 0.0, 0.4, 0.5)
	var glass := B.mat(Color(0.1, 0.15, 0.2), 0.0, 0.9, 0.1)
	B.sphere(n, 1.4, Vector3.ZERO, olive).scale = Vector3(1, 0.9, 1.7)
	B.sphere(n, 0.9, Vector3(0, 0.2, -1.4), glass).scale = Vector3(1, 0.8, 0.8)
	B.box(n, Vector3(0.4, 0.4, 4.0), Vector3(0, 0.3, 3.2), olive)
	B.box(n, Vector3(0.1, 1.2, 0.6), Vector3(0, 0.8, 5.0), olive)
	for s in [-1.0, 1.0]:
		B.box(n, Vector3(0.1, 0.1, 2.6), Vector3(s * 0.9, -1.3, 0), B.mat(Color(0.1, 0.1, 0.1)))
	var rotor := Node3D.new()
	rotor.position = Vector3(0, 1.4, 0)
	n.add_child(rotor)
	for k in 2:
		B.box(rotor, Vector3(0.3, 0.05, 9.0), Vector3.ZERO, B.mat(Color(0.12, 0.12, 0.12))).rotation.y = k * PI / 2
	u["rotor"] = rotor
	var spot := SpotLight3D.new()
	spot.spot_range = 40.0
	spot.spot_angle = 18.0
	spot.light_energy = 4.0
	spot.rotation.x = -PI / 2
	spot.position = Vector3(0, -1.2, -1.0)
	n.add_child(spot)
	u["spot"] = spot
	var snd := AudioStreamPlayer3D.new()
	snd.stream = Sfx.loop("engine")
	snd.pitch_scale = 1.8
	snd.unit_size = 14.0
	snd.autoplay = true
	n.add_child(snd)
	u["center"] = Vector3.ZERO


func _tank(u: Dictionary, dt: float, pp: Vector3) -> void:
	var n: Node3D = u["node"]
	var to := Vector3(pp.x, 0, pp.z) - Vector3(n.global_position.x, 0, n.global_position.z)
	var dist := to.length()
	if dist > 14.0 and u["leave"] <= 0.0:
		var dir := to.normalized()
		var nx := clampf(n.global_position.x + dir.x * 3.5 * dt, -11.0, 11.0)
		var nz := clampf(n.global_position.z + dir.z * 3.5 * dt, -45.0, 60.0)
		n.global_position = Vector3(nx, 0, nz)
		n.rotation.y = lerp_angle(n.rotation.y, atan2(-dir.x, -dir.z), dt * 1.5)
	var turret: Node3D = u["turret"]
	var aim := atan2(-(pp.x - n.global_position.x), -(pp.z - n.global_position.z)) - n.rotation.y
	turret.rotation.y = lerp_angle(turret.rotation.y, aim, dt * 2.0)
	u["fire_t"] -= dt
	if u["fire_t"] <= 0.0 and dist < 45.0 and u["leave"] <= 0.0:
		u["fire_t"] = randf_range(4.0, 5.5)
		var from: Vector3 = u["muzzle"].global_position
		var miss := Vector3(randf_range(-3, 3), 0, randf_range(-3, 3)) * clampf(dist / 20.0, 0.4, 1.5)
		var at := pp + miss
		Game.weapons.enemy_tracer(from, at + Vector3(0, 0.5, 0))
		Sfx.play("boom", 0.7)
		get_tree().create_timer(0.25).timeout.connect(func() -> void: Game.weapons.explode(at, 1.3, 6.0))


func _heli(u: Dictionary, dt: float, pp: Vector3) -> void:
	var n: Node3D = u["node"]
	u["rotor"].rotation.y += dt * 25.0
	u["angle"] += dt * 0.35
	var target := pp + Vector3(cos(u["angle"]) * 18.0, 20.0, sin(u["angle"]) * 18.0)
	if u["leave"] > 0.0:
		target = n.global_position + Vector3(0, 10, 40)
	n.global_position = n.global_position.lerp(target, clampf(dt * 0.6, 0.0, 1.0))
	var to := pp - n.global_position
	n.rotation.y = atan2(-to.x, -to.z)
	u["spot"].look_at(pp, Vector3.UP)
	u["fire_t"] -= dt
	if u["fire_t"] <= 0.0 and u["leave"] <= 0.0:
		u["fire_t"] = randf_range(2.5, 3.5)
		for k in 5:
			get_tree().create_timer(k * 0.12).timeout.connect(_heli_shot.bind(u))


func _heli_shot(u: Dictionary) -> void:
	var n: Node3D = u["node"]
	if is_instance_valid(n) and not u["dead"] and Game.npcs:
		Game.npcs._enemy_shot(n.global_position + Vector3(0, -1.3, 0), Game.player.global_position, 0.22, 7.0)


## Daño: las balas apenas arañan el tanque; los explosivos y el francotirador sí.
func damage(u: Dictionary, amount: float, wtype: String) -> void:
	if u["dead"]:
		return
	var k := 1.0
	if u["kind"] == "tank":
		k = 1.0 if wtype == "boom" else (0.6 if amount >= 150.0 else 0.15)
	else:
		k = 1.5 if wtype == "boom" else 1.0
	u["hp"] -= amount * k
	Game.weapons._spark(u["node"].global_position + u["center"] + Vector3(randf_range(-1, 1), randf_range(-0.5, 0.5), randf_range(-1, 1)), Color(1, 0.9, 0.5))
	if u["hp"] <= 0.0:
		_destroy(u)


func _destroy(u: Dictionary) -> void:
	u["dead"] = true
	u["t"] = 25.0
	destroyed += 1
	var n: Node3D = u["node"]
	Game.weapons.explode(n.global_position + u["center"], 2.0, 8.0)
	for c in n.get_children():
		if c is GeometryInstance3D:
			(c as GeometryInstance3D).material_override = B.mat(Color(0.06, 0.05, 0.05), 0.0, 0.2, 0.9)
		elif c is AudioStreamPlayer3D:
			c.stop()
		elif c is SpotLight3D:
			c.visible = false
	if u["kind"] == "heli":
		var tw := n.create_tween()
		tw.tween_property(n, "global_position", Vector3(n.global_position.x, 0.8, n.global_position.z), 1.2).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(n, "rotation:z", 1.2, 1.2)
		tw.tween_callback(func() -> void: Game.weapons.explode(n.global_position, 1.5, 7.0))
	Game.say("¡Has destruido %s!" % ("el TANQUE" if u["kind"] == "tank" else "el HELICÓPTERO"))
