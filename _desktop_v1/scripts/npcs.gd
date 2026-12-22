class_name Npcs
extends Node3D
## Peatones (se les puede robar la cartera) y policía.
## La policía te detiene si te ve con droga en la mano, si vas visiblemente colocado
## o si cometes delitos (robos, atracos). Te puedes escapar o sobornarles.

var peds := []
var cops := []
var cashiers := []
var _scan := 0.0
var _escape := 0.0
var _suspicion := 0.0
var _drunk_warned := 0.0


func _ready() -> void:
	var jackets := [Color(0.75, 0.2, 0.2), Color(0.2, 0.45, 0.75), Color(0.55, 0.25, 0.6), Color(0.1, 0.55, 0.45), Color(0.8, 0.4, 0.1), Color(0.9, 0.8, 0.2), Color(0.9, 0.9, 0.9), Color(0.2, 0.2, 0.2)]
	var hairs := [Color(0.1, 0.07, 0.05), Color(0.4, 0.25, 0.1), Color(0.85, 0.7, 0.4), Color(0.6, 0.6, 0.6)]
	var skins := [Color(0.93, 0.74, 0.58), Color(0.7, 0.5, 0.35), Color(0.45, 0.3, 0.2), Color(0.98, 0.82, 0.7)]
	for i in 18:
		var g := B.human(jackets[i % jackets.size()], Color(0.15, 0.15, 0.25), hairs[i % hairs.size()], skins[i % skins.size()])
		var side := -1.0 if i % 2 == 0 else 1.0
		g.position = Vector3(side * randf_range(13.6, 15.4), 0, randf_range(-40.0, 50.0))
		add_child(g)
		B.cull(g, 60.0)
		peds.append({"g": g, "dir": 1.0 if randf() < 0.5 else -1.0, "speed": randf_range(1.0, 1.6), "t": randf() * 6.0, "pause": randf_range(3.0, 12.0), "phone": 0.0, "cd": 0.0, "flee": 0.0})
	var routes := [
		[Vector3(-14.5, 0, 48), Vector3(-14.5, 0, -40)],
		[Vector3(14.5, 0, -40), Vector3(14.5, 0, 48)],
		[Vector3(17.5, 0, -21), Vector3(14.0, 0, -21), Vector3(14.0, 0, 10), Vector3(14.0, 0, -35)],
	]
	for i in 3:
		var body := CharacterBody3D.new()
		body.collision_layer = 4
		body.collision_mask = 1
		var cs := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.3
		cap.height = 1.7
		cs.shape = cap
		cs.position.y = 0.85
		body.add_child(cs)
		var model := B.human(Color(0.1, 0.2, 0.5), Color(0.08, 0.1, 0.25), Color(0.05, 0.05, 0.08))
		B.box(model, Vector3(0.36, 0.1, 0.36), Vector3(0, 1.77, 0), B.mat(Color(0.05, 0.08, 0.2)))
		B.box(model, Vector3(0.1, 0.08, 0.02), Vector3(0.12, 1.3, 0.14), B.mat(Color(1, 0.85, 0.3), 1.5))
		body.add_child(model)
		var siren := AudioStreamPlayer3D.new()
		siren.stream = Sfx.loop("siren")
		siren.unit_size = 6.0
		siren.volume_db = -10.0
		body.add_child(siren)
		add_child(body)
		body.global_position = routes[i][0]
		cops.append({"body": body, "model": model, "route": routes[i], "wp": 1, "t": 0.0, "siren": siren, "stuck": 0.0, "side": 0.0, "last": body.global_position})


func _physics_process(dt: float) -> void:
	if Game.in_menu or Game.player == null:
		return
	var pp: Vector3 = Game.player.global_position
	for p in peds:
		var g: Node3D = p["g"]
		p["cd"] = maxf(0.0, p["cd"] - dt)
		if p["phone"] > 0.0:
			p["phone"] -= dt
			g.get_meta("arms")[1].rotation.x = -2.4
			g.get_meta("arms")[0].rotation.x = 0.0
			for l in g.get_meta("legs"):
				l.rotation.x = 0.0
			continue
		p["pause"] -= dt
		if p["pause"] <= 0.0:
			p["pause"] = randf_range(8.0, 18.0)
			p["phone"] = randf_range(2.0, 4.0)
		var spd: float = p["speed"] * (2.6 if p["flee"] > 0.0 else 1.0)
		p["flee"] = maxf(0.0, p["flee"] - dt)
		var ahead := g.position + Vector3(0, 0, p["dir"] * 1.0)
		if ahead.distance_to(Vector3(pp.x, 0, pp.z)) < 0.9:
			spd = 0.0
		g.position.z += p["dir"] * spd * dt
		if g.position.z > 50.0 or g.position.z < -42.0:
			p["dir"] = -p["dir"]
		g.rotation.y = 0.0 if p["dir"] > 0.0 else PI
		p["t"] += dt * spd * 5.0
		B.walk(g, p["t"], 0.7 if spd > 0.0 else 0.0)
	_update_cops(dt, pp)


func _los(from: Vector3, to: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(from, to, 1)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _cop_sees(c: Dictionary, pp: Vector3, max_d: float) -> bool:
	var b: CharacterBody3D = c["body"]
	var d := b.global_position.distance_to(pp)
	if d > max_d:
		return false
	var fwd := Vector3(sin(c["model"].rotation.y), 0, cos(c["model"].rotation.y))
	var to := (pp - b.global_position).normalized()
	if d > 5.0 and fwd.dot(to) < 0.2:
		return false
	return _los(b.global_position + Vector3(0, 1.6, 0), pp + Vector3(0, 1.4, 0))


func _update_cops(dt: float, pp: Vector3) -> void:
	_scan -= dt
	_drunk_warned -= dt
	var fx: Effects = Game.effects
	if _scan <= 0.0:
		_scan = 0.4
		if Game.wanted == 0:
			for c in cops:
				if Game.held_is_illegal() and _cop_sees(c, pp, 12.0):
					Game.add_wanted(2)
					Sfx.play("alarm")
					Game.say("¡ALTO, POLICÍA! Te han visto con %s en la mano" % Shop.ITEMS[Game.held_id]["name"])
					break
				if fx.visibly_high() and _cop_sees(c, pp, 7.0):
					_suspicion += 0.4
					if _suspicion > 1.6:
						_suspicion = 0.0
						Game.add_wanted(1)
						Sfx.play("alarm")
						Game.say("El policía nota que vas colocado: ¡te persigue!")
						break
				elif fx.alcohol > 0.7 and _drunk_warned <= 0.0 and _cop_sees(c, pp, 5.0):
					_drunk_warned = 30.0
					Game.say("Policía: «Váyase a casa a dormirla, caballero»")
	var chasing := Game.wanted > 0
	var any_close := false
	for c in cops:
		var b: CharacterBody3D = c["body"]
		var target: Vector3
		var spd := 1.6
		if chasing:
			target = pp
			spd = 3.6 + Game.wanted * 0.7
		else:
			target = c["route"][c["wp"]]
			if b.global_position.distance_to(target) < 1.0:
				c["wp"] = (c["wp"] + 1) % c["route"].size()
		if not c["siren"].playing and chasing:
			c["siren"].play()
		elif c["siren"].playing and not chasing:
			c["siren"].stop()
		var to := target - b.global_position
		to.y = 0.0
		var dist := to.length()
		var dir := to.normalized()
		if c["side"] > 0.0:
			c["side"] -= dt
			dir = (dir + dir.cross(Vector3.UP) * 1.2).normalized()
		b.velocity = Vector3(dir.x * spd, b.velocity.y - 14.0 * dt, dir.z * spd)
		if b.is_on_floor():
			b.velocity.y = 0.0
		b.move_and_slide()
		c["stuck"] += dt
		if c["stuck"] > 1.0:
			if b.global_position.distance_to(c["last"]) < spd * 0.3:
				c["side"] = 1.2
			c["stuck"] = 0.0
			c["last"] = b.global_position
		if dir.length() > 0.1:
			c["model"].rotation.y = atan2(dir.x, dir.z)
		c["t"] += dt * spd * 4.0
		B.walk(c["model"], c["t"], 0.8)
		if chasing:
			if dist < 1.4:
				_arrest()
				return
			if dist < 28.0 and _los(b.global_position + Vector3(0, 1.6, 0), pp + Vector3(0, 1.4, 0)):
				any_close = true
	if chasing:
		if any_close:
			_escape = 0.0
		else:
			_escape += dt
			if _escape > 10.0:
				_escape = 0.0
				Game.add_wanted(-1)
				Game.say("Les estás dando esquinazo" if Game.wanted > 0 else "Has despistado a la policía")


func _arrest() -> void:
	var drug := Game.held_is_illegal()
	var fine := 100 * Game.wanted + (150 if drug else 0)
	var paid := mini(fine, Game.money)
	Game.add_money(-paid)
	if drug:
		Game.player.drop(true)
	Game.effects.clear_illegal()
	Game.clear_wanted()
	_escape = 0.0
	Game.player.teleport(Game.STATION_SPAWN, -PI / 2)
	for c in cops:
		c["body"].global_position = c["route"][0]
		c["wp"] = 1
	Sfx.play("deny")
	Game.say("¡DETENIDO! Multa de $%d%s. Sales de comisaría." % [paid, " y droga requisada" if drug else ""])


func try_steal() -> void:
	var pp: Vector3 = Game.player.global_position
	for h in cashiers:
		var hp: Vector3 = h["node"].to_global(h["local"])
		if hp.distance_to(pp) < 2.6:
			if Game.time < h["cd"]:
				Game.say("La caja está vacía. Vuelve más tarde")
				return
			var v := randi_range(150, 450)
			Game.add_money(v)
			Game.add_wanted(2)
			h["cd"] = Game.time + 120.0
			Sfx.play("alarm")
			Game.say("¡Atraco a la caja! +$%d · ¡Salta la alarma!" % v)
			return
	var best = null
	var bd := 1.9
	for p in peds:
		var d: float = p["g"].global_position.distance_to(pp)
		if d < bd:
			bd = d
			best = p
	if best == null:
		Game.say("No hay nadie a tu alcance")
		return
	if best["cd"] > 0.0:
		Game.say("Ya le has robado: va con la mano en el bolsillo")
		return
	best["cd"] = 60.0
	best["flee"] = 6.0
	var fx: Effects = Game.effects
	var witness := false
	for c in cops:
		if _cop_sees(c, pp, 15.0):
			witness = true
	if randf() < 0.7 + fx.steal_bonus():
		var v := int(randi_range(15, 80) * (1.0 + 0.5 * fx.i("esteroides")))
		Game.add_money(v)
		Sfx.play("steal")
		if witness:
			Game.add_wanted(1)
			Game.say("Cartera robada (+$%d)... ¡pero un policía lo ha visto!" % v)
		elif randf() < 0.25:
			Game.add_wanted(1)
			Game.say("Cartera robada (+$%d). «¡Al ladrón!»" % v)
		else:
			Game.say("Cartera robada: +$%d" % v)
	else:
		Game.add_wanted(1)
		Sfx.play("deny")
		Game.say("¡Te ha pillado! «¡Socorro, policía!»")


func try_bribe() -> void:
	if Game.wanted == 0:
		Game.say("Nadie te busca")
		return
	var pp: Vector3 = Game.player.global_position
	for c in cops:
		if c["body"].global_position.distance_to(pp) < 4.0:
			var cost := 100 + 100 * Game.wanted
			if Game.pay(cost):
				Game.clear_wanted()
				Sfx.play("cash")
				Game.say("El agente se guarda $%d y mira hacia otro lado" % cost)
			return
	Game.say("Acércate a un policía para sobornarlo")
