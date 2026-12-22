class_name Npcs
extends Node3D
<<<<<<< HEAD
## Toda la gente del juego: peatones por clases, clientela y personal de cada local (porteros,
## barmans, crupieres, cajeros, bailarinas, camellos, cocineros, guardias...) y la policía.
## TODOS se pueden herir, matar, agarrar, desmembrar y saquear.
##
## Testigos: las estrellas SOLO suben si te ve un policía o un guardia (o si oye disparos sin
## silenciador, o salta una alarma). Si nadie de la policía lo ve, no pasa nada.
##   Herir +1 · matar +3 · herir a un policía +2 (táser +1) · matar a un policía +4
##   Saquear un cadáver delante de un policía +1 · disparar en la calle con un policía cerca +1
## Policía según estrellas: 1-2★ te persiguen para detenerte; desde 3★ DISPARAN; 4★ llegan SWAT
## (más resistentes); 5★ soldados (y military.gd manda tanque y helicóptero).
## Atracadores: algún macarra se te acerca y te intenta robar (minijuego). Si te roba, persíguelo:
## pégale o mátalo y saquéale para recuperar tu dinero.

const WARN_TIME := 1.8
const REACTION := 2.0
const SEE_DIST := 12.0
const WITNESS_DIST := 22.0
const HEAR_GUN := 35.0
const HEAR_SILENCED := 7.0
const CHASE_BASE := 2.5
const CHASE_PER_STAR := 0.3
const PATROL_SPEED := 1.5
const ESCAPE_TIME := 6.0
const LOSE_SIGHT := 20.0
const ARREST_DIST := 1.1
const BRIBE_PER_STAR := 50
const BRIBE_DIST := 7.0
const CORPSE_TIME := 45.0
const COP_RESPAWN := 30.0
const DEALER_RESPAWN := 180.0
const STAFF_RESPAWN := 90.0
const SHOOT_FROM := 3
const NO_MUGGERS := ["policia", "swat", "soldado", "seguridad", "portero", "ejecutivo", "rico", "objetivo"]
const COPS_PER_STAR := [3, 3, 4, 6, 8, 9]
const COP_HP := {"policia": 150.0, "swat": 300.0, "soldado": 400.0, "seguridad": 160.0}
const COP_DMG := {"policia": 8.0, "swat": 12.0, "soldado": 15.0, "seguridad": 9.0}
const COP_ACC := {"policia": 0.3, "swat": 0.4, "soldado": 0.5, "seguridad": 0.35}
const PED_WEAPONS := ["pistola", "cuchillo", "bate", "revolver", "taser", "subfusil"]
const STREET := ["turista", "turista", "turista", "fiestero", "fiestero", "ejecutivo", "macarra", "rico", "vagabundo"]
const STUN := {"gun": 3.5, "boom": 5.0, "melee": 2.5, "punch": 1.6, "taser": 6.0, "rip": 4.0}
const ROUTES := [
	[Vector3(-14.5, 0, 48), Vector3(-14.5, 0, -40)],
	[Vector3(14.5, 0, -40), Vector3(14.5, 0, 48)],
	[Vector3(17.5, 0, -21), Vector3(14.0, 0, -21), Vector3(14.0, 0, 10), Vector3(14.0, 0, -35)],
]

## Personal y clientela registrados por city.gd / table.gd antes de crear este nodo.
static var pending := []
=======
## Peatones (se les puede robar la cartera) y policía.
## La policía te detiene si te ve con droga en la mano, si vas visiblemente colocado
## o si cometes delitos (robos, atracos). Te puedes escapar o sobornarles.
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2

var peds := []
var cops := []
var cashiers := []
<<<<<<< HEAD
var dealer_spot: Node3D
var robo: Robo
var weapons: Weapons
var kills := 0
var enemy_shots := 0
var _scan := 0.0
var _escape := 0.0
var _drunk_warned := 0.0
var _react := 0.0
var _prev_wanted := 0
var _alert_t := 0.0
var _alert_cop = null
var _heard_until := -1.0
var _cop_check := 0.0
var _mug_t := 120.0
var _mugger = null


## Registra a alguien que ya está colocado en un local. opts: role, seated, tag (dict con "g"
## que se actualiza al reaparecer), guard, seller, loot, door, weapon.
static func register(g: Node3D, cls: String, opts := {}) -> void:
	pending.append({"g": g, "cls": cls, "opts": opts})


func _ready() -> void:
	for i in 18:
		peds.append(_street_ped(Vector3((-1.0 if i % 2 == 0 else 1.0) * randf_range(13.6, 15.4), 0, randf_range(-40.0, 50.0))))
	if dealer_spot:
		var d := People.make("camello", 0)
		d.rotation.y = -PI / 2
		dealer_spot.add_child(d)
		register(d, "camello", {"role": "camello", "seller": "camello", "weapon": "pistola"})
	for e in pending:
		if is_instance_valid(e["g"]):
			peds.append(_static_entry(e["g"], e["cls"], e["opts"]))
	pending.clear()
	for i in 3:
		cops.append(_spawn_cop(ROUTES[i][0], "policia", false, ROUTES[i]))


func _base(g: Node3D, cls: String) -> Dictionary:
	return {"g": g, "cls": cls, "dir": 1.0 if randf() < 0.5 else -1.0, "speed": randf_range(1.0, 1.6), "t": randf() * 6.0,
		"pause": randf_range(3.0, 12.0), "phone": 0.0, "cd": 0.0, "flee": 0.0, "frozen": false, "down": 0.0,
		"hp": 100.0, "dead": false, "dead_t": 0.0, "trash": [], "weapon": "", "static": false, "role": cls,
		"seated": false, "loot": 0, "looted": false, "held": false, "mug": "", "cower": 0.0, "dealer": false,
		"female": g.get_meta("female", false), "guard": false, "hostile": false, "shoot_t": 1.0}


func _street_ped(pos: Vector3, cls := "") -> Dictionary:
	if cls == "":
		cls = STREET.pick_random()
	var g := People.make(cls)
	g.position = pos
	add_child(g)
	B.cull(g, 60.0)
	var p := _base(g, cls)
	if randf() < (0.6 if cls == "macarra" else 0.2):
		p["weapon"] = PED_WEAPONS.pick_random()
	if cls == "rico" or cls == "ejecutivo":
		p["loot"] = randi_range(40, 160)
	return p


func _static_entry(g: Node3D, cls: String, opts: Dictionary) -> Dictionary:
	var p := _base(g, cls)
	p["static"] = true
	p["role"] = opts.get("role", cls)
	p["seated"] = opts.get("seated", false)
	p["tag"] = opts.get("tag", null)
	p["guard"] = opts.get("guard", false)
	p["seller"] = opts.get("seller", "")
	p["dealer"] = p["seller"] == "camello"
	p["door"] = opts.get("door", null)
	p["weapon"] = opts.get("weapon", "")
	p["loot"] = opts.get("loot", randi_range(10, 60))
	p["parent"] = g.get_parent()
	p["xform"] = g.transform
	p["hp"] = 80.0 if p["dealer"] else (160.0 if p["guard"] else 100.0)
	if p["door"] != null:
		p["door"]["bouncer"] = p
	if p["tag"] != null:
		p["tag"]["g"] = g
	B.cull(g, 40.0)
	return p


func _spawn_cop(pos: Vector3, cls: String, extra: bool, route := []) -> Dictionary:
	var body := CharacterBody3D.new()
	body.collision_layer = 2
	body.collision_mask = 1
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.7
	cs.shape = cap
	cs.position.y = 0.85
	body.add_child(cs)
	var siren := AudioStreamPlayer3D.new()
	siren.stream = Sfx.loop("siren")
	siren.unit_size = 6.0
	siren.volume_db = -10.0
	body.add_child(siren)
	add_child(body)
	body.global_position = pos
	if route.is_empty():
		route = [pos, pos + Vector3(0, 0, -20)]
	var c := {"body": body, "route": route, "wp": 1, "t": 0.0, "siren": siren, "stuck": 0.0, "side": 0.0, "last": pos,
		"down": 0.0, "hp": COP_HP[cls], "dead": false, "dead_t": 0.0, "trash": [], "cs": cs, "cls": cls, "extra": extra,
		"shoot_t": randf_range(0.5, 1.5), "held": false, "looted": false, "loot": randi_range(20, 80), "gone_t": 0.0}
	_cop_model(c)
	return c


func _cop_model(c: Dictionary) -> void:
	var model := People.make(c["cls"] if c["cls"] != "seguridad" else "policia")
	c["body"].add_child(model)
	var gun := Weapons.model("rifle" if c["cls"] == "soldado" else ("subfusil" if c["cls"] == "swat" else "pistola"))
	model.get_meta("arms")[1].add_child(gun)
	gun.position = Vector3(0, -0.6, 0.05)
	gun.rotation.x = PI / 2
	gun.visible = false
	var bubble := B.label(model, "", Vector3(0, 2.2, 0), 64, Color(1, 0.9, 0.3), 0.004, 10)
	bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	c["model"] = model
	c["bubble"] = bubble
	c["gun"] = gun


func chase_speed() -> float:
	return CHASE_BASE + CHASE_PER_STAR * Game.wanted


func alive_dealer():
	for p in peds:
		if p["dealer"] and not p["dead"]:
			return p
	return null


func living_cops() -> int:
	var n := 0
	for c in cops:
		if not c["dead"]:
			n += 1
	return n


# ---------------------------------------------------------------- bucle

=======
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


>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
func _physics_process(dt: float) -> void:
	if Game.in_menu or Game.player == null:
		return
	var pp: Vector3 = Game.player.global_position
<<<<<<< HEAD
	var party: bool = Game.effects != null and Game.effects.i("mdma") > 0.5
	_update_bleeding(dt)
	_update_falls(dt)
	for p in peds.duplicate():
		var g: Node3D = p["g"]
		p["cd"] = maxf(0.0, p["cd"] - dt)
		p["cower"] = maxf(0.0, p["cower"] - dt)
		if p["held"]:
			continue
		if p["dead"]:
			p["dead_t"] -= dt
			if p["dead_t"] <= 0.0:
				_respawn_ped(p)
			continue
		if p["down"] > 0.0:
			p["down"] -= dt
			if p["down"] <= 0.0:
				g.rotation.x = 0.0
			continue
		if p["static"]:
			_static_idle(p, dt, pp)
			continue
		if p["frozen"]:
			B.walk(g, 0.0, 0.0)
			continue
		if p["mug"] != "":
			_mugger_move(p, dt, pp)
			continue
		if p["cower"] > 0.0 and p["flee"] <= 0.0:
			_cower_pose(g)
			continue
		if party and g.global_position.distance_to(pp) < 9.0:
			p["t"] += dt * 6.0
			g.position.y = absf(sin(p["t"])) * 0.12
			g.rotation.y += dt * 1.5
			for a in g.get_meta("arms"):
				a.rotation.x = -2.6 + sin(p["t"]) * 0.5
			for l in g.get_meta("legs"):
				l.rotation.x = sin(p["t"]) * 0.3
			continue
		g.position.y = 0.0
=======
	for p in peds:
		var g: Node3D = p["g"]
		p["cd"] = maxf(0.0, p["cd"] - dt)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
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
<<<<<<< HEAD
		var spd: float = p["speed"] * (2.8 if p["flee"] > 0.0 else 1.0)
		p["flee"] = maxf(0.0, p["flee"] - dt)
		var ahead := g.position + Vector3(0, 0, p["dir"] * 1.0)
		if ahead.distance_to(Vector3(pp.x, 0, pp.z)) < 0.9 and p["flee"] <= 0.0:
			spd = 0.0
		# Vuelve a su acera si se había apartado
		var lane := signf(g.position.x) * clampf(absf(g.position.x), 13.6, 15.4)
		var step := Vector3(move_toward(g.position.x, lane, dt) - g.position.x, 0, p["dir"] * spd * dt)
		if _blocked(g, step):
			# Pared, farola o lo que sea delante: da media vuelta en vez de atravesarlo
			p["dir"] = -p["dir"]
		else:
			g.position += step
=======
		var spd: float = p["speed"] * (2.6 if p["flee"] > 0.0 else 1.0)
		p["flee"] = maxf(0.0, p["flee"] - dt)
		var ahead := g.position + Vector3(0, 0, p["dir"] * 1.0)
		if ahead.distance_to(Vector3(pp.x, 0, pp.z)) < 0.9:
			spd = 0.0
		g.position.z += p["dir"] * spd * dt
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
		if g.position.z > 50.0 or g.position.z < -42.0:
			p["dir"] = -p["dir"]
		g.rotation.y = 0.0 if p["dir"] > 0.0 else PI
		p["t"] += dt * spd * 5.0
		B.walk(g, p["t"], 0.7 if spd > 0.0 else 0.0)
<<<<<<< HEAD
	_update_mugging(dt, pp)
	_update_cops(dt, pp)


func _static_idle(p: Dictionary, dt: float, pp: Vector3) -> void:
	var g: Node3D = p["g"]
	if p["seated"] or p["tag"] != null:
		return
	if p["cower"] > 0.0:
		_cower_pose(g)
		return
	p["t"] += dt
	B.walk(g, 0.0, 0.0)
	g.get_meta("arms")[0].rotation.x = sin(p["t"] * 0.8) * 0.05
	g.position.y = p["xform"].origin.y


## Manos arriba y agachado (cuando hay tiros cerca o le apuntas).
func _cower_pose(g: Node3D) -> void:
	for a in g.get_meta("arms"):
		a.rotation.x = -2.9
	for l in g.get_meta("legs"):
		l.rotation.x = -0.5
	g.position.y = -0.15


## ¿Hay una pared (capa del mundo) justo delante si el peatón da este paso? Mira 0,35 m más allá.
func _blocked(g: Node3D, step: Vector3) -> bool:
	var flat := Vector3(step.x, 0, step.z)
	if flat.length() < 0.0001:
		return false
	var from := g.global_position + Vector3(0, 0.9, 0)
	return not _los(from, from + flat + flat.normalized() * 0.35)


=======
	_update_cops(dt, pp)


>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
func _los(from: Vector3, to: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(from, to, 1)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _cop_sees(c: Dictionary, pp: Vector3, max_d: float) -> bool:
<<<<<<< HEAD
	if c["down"] > 0.0 or c["dead"] or c["held"]:
		return false
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	var b: CharacterBody3D = c["body"]
	var d := b.global_position.distance_to(pp)
	if d > max_d:
		return false
	var fwd := Vector3(sin(c["model"].rotation.y), 0, cos(c["model"].rotation.y))
	var to := (pp - b.global_position).normalized()
	if d > 5.0 and fwd.dot(to) < 0.2:
		return false
	return _los(b.global_position + Vector3(0, 1.6, 0), pp + Vector3(0, 1.4, 0))


<<<<<<< HEAD
func _guard_sees(p: Dictionary, pp: Vector3) -> bool:
	if not p["guard"] or p["dead"] or p["down"] > 0.0 or p["held"]:
		return false
	var gp: Vector3 = p["g"].global_position
	return gp.distance_to(pp) < 15.0 and _los(gp + Vector3(0, 1.6, 0), pp + Vector3(0, 1.4, 0))


## ¿Algún policía o guardia te ve ahora (o acaba de oír disparos)?
func witnessed(pp := Vector3.INF) -> bool:
	if pp == Vector3.INF:
		pp = Game.player.global_position
	if Game.time < _heard_until:
		return true
	for c in cops:
		if _cop_sees(c, pp, WITNESS_DIST):
			return true
	for p in peds:
		if _guard_sees(p, pp):
			return true
	return false


## Un delito: solo da estrellas si hay testigo policial.
## Si nadie lo ve no pasa nada y no se dice nada (salvo que el aviso importe: always).
func crime(stars: int, what: String, always := false) -> void:
	if stars <= 0:
		return
	if witnessed():
		Game.add_wanted(stars)
		Sfx.play("alarm")
		Game.say("%s · ★ +%d" % [what, stars])
	elif always:
		Game.say(what)


## Disparos: la gente huye o se agacha; un policía cercano los oye.
func gunfire(at: Vector3, silenced: bool, legal := false) -> void:
	scare(at, 6.0 if silenced else 25.0)
	if legal:
		return
	for c in cops:
		if not c["dead"] and c["down"] <= 0.0 and c["body"].global_position.distance_to(at) < (HEAR_SILENCED if silenced else HEAR_GUN):
			_heard_until = Game.time + 3.0
			if Game.wanted == 0:
				Game.add_wanted(1)
				Game.say("¡Disparos! ★ Un policía los ha oído")
			return


func _bubble(c, t: String) -> void:
	if c != null and is_instance_valid(c["bubble"]):
		c["bubble"].text = t


# ---------------------------------------------------------------- policía

## Droga en la mano: primero el alto, luego (si sigue en la mano y a la vista) persecución.
func _check_drug(dt: float, pp: Vector3) -> void:
	if _alert_t > 0.0:
		if not Game.held_is_illegal() or _alert_cop["dead"]:
			_alert_t = 0.0
			_bubble(_alert_cop, "")
			if not _alert_cop["dead"]:
				Game.say("El policía se encoge de hombros y sigue su ronda")
			_alert_cop = null
			return
		_alert_t -= dt
		if _alert_t <= 0.0:
			_bubble(_alert_cop, "")
			if _cop_sees(_alert_cop, pp, SEE_DIST + 4.0):
				Game.add_wanted(2)
				Sfx.play("alarm")
				Game.say("¡ALTO, POLICÍA! Te han visto con %s en la mano" % Shop.ITEMS[Game.held_id]["name"])
			else:
				Game.say("Te has escondido a tiempo: el policía te pierde de vista")
			_alert_cop = null
		return
	if not Game.held_is_illegal() or _scan > 0.0:
		return
	for c in cops:
		if _cop_sees(c, pp, SEE_DIST):
			_alert_t = WARN_TIME
			_alert_cop = c
			_bubble(c, "¡EH, TÚ!")
			Sfx.play("deny")
			Game.say("Policía: «¡Eh, tú! ¿Qué llevas en la mano?» Tíralo, tómatelo o escóndete YA")
			return


## Más policía cuanto más estrellas; desde 4★ SWAT y con 5★ soldados.
func _ensure_cops(pp: Vector3) -> void:
	var want: int = COPS_PER_STAR[clampi(Game.wanted, 0, 5)]
	var alive := living_cops()
	if Game.wanted > 0 and alive < want:
		var cls := "policia" if Game.wanted < 4 else ("swat" if Game.wanted == 4 else "soldado")
		var z := clampf(pp.z + (30.0 if randf() < 0.5 else -30.0), -40.0, 50.0)
		var x := (-1.0 if randf() < 0.5 else 1.0) * 10.0
		cops.append(_spawn_cop(Vector3(x, 0, z), cls, true))
		Game.say(["Llegan refuerzos de policía", "Llega otra patrulla", "¡Ha llegado el SWAT!", "¡El ejército entra en el Strip!"][clampi(Game.wanted - 2, 0, 3)] if Game.wanted >= 2 else "Llega otra patrulla")
	if Game.wanted == 0:
		for c in cops.duplicate():
			if c["extra"]:
				c["gone_t"] += 1.0
				if c["gone_t"] > 10.0:
					_clear_trash(c)
					c["body"].queue_free()
					cops.erase(c)


func _update_cops(dt: float, pp: Vector3) -> void:
	_scan -= dt
	_drunk_warned -= dt
	_cop_check -= dt
	if _cop_check <= 0.0:
		_cop_check = 1.0
		_ensure_cops(pp)
	if Game.wanted > _prev_wanted:
		_react = REACTION
		_escape = 0.0
	_prev_wanted = Game.wanted
	if Game.wanted == 0:
		_check_drug(dt, pp)
		if _scan <= 0.0 and Game.effects.alcohol > 0.7 and _drunk_warned <= 0.0:
			for c in cops:
				if _cop_sees(c, pp, 5.0):
					_drunk_warned = 30.0
					Game.say("Policía: «Váyase a casa a dormirla, caballero»")
					break
	if _scan <= 0.0:
		_scan = 0.4
	var chasing := Game.wanted > 0
	var shooting := Game.wanted >= SHOOT_FROM
	_react = maxf(0.0, _react - dt)
	var any_close := false
	for c in cops:
		var b: CharacterBody3D = c["body"]
		if c["held"]:
			continue
		if c["dead"]:
			c["dead_t"] -= dt
			if c["dead_t"] <= 0.0:
				if c["extra"]:
					_clear_trash(c)
					b.queue_free()
					cops.erase(c)
				else:
					_respawn_cop(c)
			continue
		if c["down"] > 0.0:
			c["down"] -= dt
			b.velocity = Vector3.ZERO
			if c["siren"].playing:
				c["siren"].stop()
			if c["down"] <= 0.0:
				c["model"].rotation.x = 0.0
			continue
		var armed_cop: bool = not c.get("gun_taken", false)
		c["gun"].visible = shooting and armed_cop
		var target: Vector3
		var spd := PATROL_SPEED
		var halt := false
		if chasing:
			target = pp
			spd = chase_speed()
			halt = _react > 0.0
=======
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
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
		else:
			target = c["route"][c["wp"]]
			if b.global_position.distance_to(target) < 1.0:
				c["wp"] = (c["wp"] + 1) % c["route"].size()
<<<<<<< HEAD
			halt = _alert_t > 0.0 and c == _alert_cop
			if halt:
				target = pp
		if not c["siren"].playing and chasing and not halt:
=======
		if not c["siren"].playing and chasing:
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
			c["siren"].play()
		elif c["siren"].playing and not chasing:
			c["siren"].stop()
		var to := target - b.global_position
		to.y = 0.0
		var dist := to.length()
		var dir := to.normalized()
<<<<<<< HEAD
		var sees := false
		if shooting and dist < 26.0:
			sees = _los(b.global_position + Vector3(0, 1.6, 0), pp + Vector3(0, 1.3, 0))
			if sees and dist < 11.0:
				halt = true
		if halt:
			b.velocity = Vector3(0, b.velocity.y - 14.0 * dt, 0)
		else:
			if c["side"] > 0.0:
				c["side"] -= dt
				dir = (dir + dir.cross(Vector3.UP) * 1.2).normalized()
			b.velocity = Vector3(dir.x * spd, b.velocity.y - 14.0 * dt, dir.z * spd)
		if b.is_on_floor():
			b.velocity.y = 0.0
		b.move_and_slide()
		if not halt:
			c["stuck"] += dt
			if c["stuck"] > 1.0:
				if b.global_position.distance_to(c["last"]) < spd * 0.3:
					c["side"] = 1.2
				c["stuck"] = 0.0
				c["last"] = b.global_position
			c["t"] += dt * spd * 4.0
		if dir.length() > 0.1:
			c["model"].rotation.y = atan2(dir.x, dir.z)
		B.walk(c["model"], c["t"], 0.0 if halt else 0.8)
		if shooting and sees and _react <= 0.0 and armed_cop:
			c["model"].get_meta("arms")[1].rotation.x = -1.5
			_cop_shoot(c, dt, pp, dist)
		if chasing:
			if not shooting and dist < ARREST_DIST and not halt:
				_arrest()
				return
			if dist < LOSE_SIGHT and _los(b.global_position + Vector3(0, 1.6, 0), pp + Vector3(0, 1.4, 0)):
				any_close = true
	_update_guards(dt, pp)
=======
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
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	if chasing:
		if any_close:
			_escape = 0.0
		else:
			_escape += dt
<<<<<<< HEAD
			if _escape > ESCAPE_TIME:
				_escape = 0.0
				Game.add_wanted(-1)
				_prev_wanted = Game.wanted
				Game.say("Les estás dando esquinazo" if Game.wanted > 0 else "Has despistado a la policía")


func _cop_shoot(c: Dictionary, dt: float, pp: Vector3, dist: float) -> void:
	c["shoot_t"] -= dt
	if c["shoot_t"] > 0.0:
		return
	var cls: String = c["cls"]
	c["shoot_t"] = randf_range(0.9, 1.4) if cls != "soldado" else randf_range(0.5, 0.8)
	var from: Vector3 = c["body"].global_position + Vector3(0, 1.4, 0)
	var acc: float = COP_ACC[cls] + 0.05 * (Game.wanted - SHOOT_FROM) - dist * 0.008
	_enemy_shot(from, pp, acc, COP_DMG[cls])


## Disparo enemigo (policía, guardia, militares): trazadora, sonido y quizá daño al jugador.
func _enemy_shot(from: Vector3, pp: Vector3, acc: float, dmg: float) -> void:
	enemy_shots += 1
	var hit := randf() < clampf(acc, 0.05, 0.8)
	var aim := pp + Vector3(0, 1.2, 0)
	if not hit:
		aim += Vector3(randf_range(-1.2, 1.2), randf_range(-0.6, 0.8), randf_range(-1.2, 1.2))
	Sfx.play("shot", randf_range(0.85, 1.0), -6.0)
	if weapons:
		weapons.enemy_tracer(from, aim)
	if hit:
		Game.hurt(dmg, from)


## Los guardias (banco) disparan si te ven con estrellas o si los has atacado.
func _update_guards(dt: float, pp: Vector3) -> void:
	for p in peds:
		if not p["guard"] or p["dead"] or p["down"] > 0.0 or p["held"]:
			continue
		if not (p["hostile"] or Game.wanted > 0):
			continue
		if not _guard_sees(p, pp):
			continue
		var g: Node3D = p["g"]
		var to := pp - g.global_position
		g.rotation.y = atan2(to.x, to.z) - p["parent"].global_rotation.y
		g.get_meta("arms")[1].rotation.x = -1.5
		p["shoot_t"] -= dt
		if p["shoot_t"] <= 0.0:
			p["shoot_t"] = randf_range(1.0, 1.5)
			_enemy_shot(g.global_position + Vector3(0, 1.4, 0), pp, COP_ACC["seguridad"], COP_DMG["seguridad"])


func _arrest() -> void:
	var drug := Game.held_is_illegal()
	var armed := Game.confiscate_weapons()
=======
			if _escape > 10.0:
				_escape = 0.0
				Game.add_wanted(-1)
				Game.say("Les estás dando esquinazo" if Game.wanted > 0 else "Has despistado a la policía")


func _arrest() -> void:
	var drug := Game.held_is_illegal()
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	var fine := 100 * Game.wanted + (150 if drug else 0)
	var paid := mini(fine, Game.money)
	Game.add_money(-paid)
	if drug:
		Game.player.drop(true)
<<<<<<< HEAD
	Game.clear_wanted()
	_prev_wanted = 0
	_escape = 0.0
	_react = 0.0
	Game.player.teleport(Game.STATION_SPAWN, -PI / 2)
	for c in cops:
		if not c["dead"] and not c["extra"]:
			c["body"].global_position = c["route"][0]
			c["wp"] = 1
	Sfx.play("deny")
	var lost := []
	if drug:
		lost.append("droga")
	if armed > 0:
		lost.append("%d arma%s" % [armed, "s" if armed > 1 else ""])
	Game.say("¡DETENIDO! Multa de $%d%s. Sales de comisaría." % [paid, (" · Requisado: " + ", ".join(lost)) if lost.size() else ""])


# ---------------------------------------------------------------- daño, muerte y botín

func _root(kind: String, ref: Dictionary) -> Node3D:
	return ref["model"] if kind == "cop" else ref["g"]


func _mover(kind: String, ref: Dictionary) -> Node3D:
	return ref["body"] if kind == "cop" else ref["g"]


func who(kind: String, ref: Dictionary) -> String:
	if kind == "cop":
		return {"policia": "un policía", "swat": "un agente del SWAT", "soldado": "un soldado"}.get(ref["cls"], "un policía")
	var f: bool = ref.get("female", false)
	match ref["role"]:
		"camello": return "el camello"
		"portero": return "al portero"
		"crupier": return "a la crupier" if f else "al crupier"
		"cajero": return "a la cajera" if f else "al cajero"
		"barman": return "a la camarera" if f else "al barman"
		"bailarina": return "a una bailarina"
		"bailarin": return "a un bailarín"
		"guardia": return "al guardia de seguridad"
		"cocinero": return "al cocinero"
		"camarera": return "a la camarera"
	return "una peatona" if f else "un peatón"


## Un arma, un puñetazo o un tirón alcanza a alguien.
## kind: "ped" (incluye a todo el personal) o "cop". wtype: gun, melee, punch, taser, boom, rip.
func damage(kind: String, ref: Dictionary, amount: float, wtype: String, dir := Vector3.ZERO, gore := false, launch := 0.0) -> void:
	var cop := kind == "cop"
	var root := _root(kind, ref)
	if dir == Vector3.ZERO:
		dir = (root.global_position - Game.player.global_position).normalized()
	dir.y = 0.0
	dir = dir.normalized()
	if ref["dead"]:
		if gore and not root.get_meta("dismembered", false):
			Gore.dismember(root, self, dir, ref["trash"])
		return
	ref["hp"] -= amount
	if not cop:
		ref["frozen"] = false
		if ref["guard"]:
			ref["hostile"] = true
	if wtype != "taser":
		Gore.spray(self, root.global_position + Vector3(0, 1.2, 0), dir, 8)
	if launch > 0.0:
		_launch(kind, ref, dir, launch)
	scare(root.global_position, 15.0)
	if ref["hp"] <= 0.0:
		_kill(kind, ref, dir, gore or ref["hp"] < -70.0)
		return
	ref["down"] = STUN[wtype]
	var tw := root.create_tween()
	tw.tween_property(root, "rotation:x", -PI / 2, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	var w := who(kind, ref)
	if cop:
		# El policía herido sabe quién ha sido
		var s := 1 if wtype == "taser" else 2
		Game.add_wanted(s)
		Sfx.play("alarm")
		Game.say("¡Has herido a %s! ★ +%d%s" % [w, s, " · Está electrocutado: ¡huye!" if wtype == "taser" else ""])
	else:
		crime(1, ("¡Zas! %s electrocutado" if wtype == "taser" else "Hieres a %s") % w)


## Sale volando por los aires (puñetazo con esteroides, explosiones).
func _launch(kind: String, ref: Dictionary, dir: Vector3, dist: float) -> void:
	var root := _mover(kind, ref)
	var from := root.global_position
	var to := from + dir * dist
	var q := PhysicsRayQueryParameters3D.create(from + Vector3(0, 1, 0), to + Vector3(0, 1, 0), 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit:
		to = Vector3(hit.position.x, from.y, hit.position.z) - dir * 0.5
	var tw := root.create_tween()
	var peak := from.lerp(to, 0.5) + Vector3(0, minf(dist * 0.35, 4.0), 0)
	tw.tween_property(root, "global_position", peak, 0.25).set_ease(Tween.EASE_OUT)
	tw.tween_property(root, "global_position", to, 0.3).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void: Sfx.play("thud"))


func _kill(kind: String, ref: Dictionary, dir: Vector3, gore: bool) -> void:
	var cop := kind == "cop"
	var root := _root(kind, ref)
	ref["dead"] = true
	ref["down"] = 0.0
	ref["held"] = false
	if not cop:
		ref["mug"] = ""
	root.set_meta("dead", true)
	if cop:
		ref["dead_t"] = COP_RESPAWN
	elif ref["static"]:
		ref["dead_t"] = DEALER_RESPAWN if ref["dealer"] else STAFF_RESPAWN
	else:
		ref["dead_t"] = CORPSE_TIME
	kills += 1
	var tw := root.create_tween()
	tw.tween_property(root, "rotation:x", -PI / 2, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	Gore.puddle(self, root.global_position, ref["trash"])
	if gore:
		Gore.dismember(root, self, dir, ref["trash"])
	var at := root.global_position
	var dropped := ""
	if cop:
		ref["siren"].stop()
		ref["cs"].set_deferred("disabled", true)
		ref["gun"].visible = false
		dropped = "" if ref.get("gun_taken", false) else {"policia": "pistola", "swat": "subfusil", "soldado": "rifle"}.get(ref["cls"], "pistola")
	elif ref["weapon"] != "":
		dropped = ref["weapon"]
		ref["weapon"] = ""
	if dropped != "" and weapons:
		weapons.spawn_pickup(dropped, Vector3(at.x, 0, at.z) + dir.cross(Vector3.UP) * 0.7)
	var w := who(kind, ref)
	var loot := "" if dropped == "" else " · Ha soltado: %s" % Shop.ITEMS[dropped]["name"]
	if not cop and ref["dealer"]:
		Shop.set_free("camello", Game.time + DEALER_RESPAWN)
		crime(3, "Has matado al camello: su mercancía es GRATIS" + loot, true)
	elif not cop and ref.get("door") != null:
		crime(3, "Has matado al portero: ya no controla la entrada" + loot, true)
	elif cop:
		crime(4, "%s a %s%s" % ["Has destrozado" if gore else "Has matado", w, loot])
	else:
		crime(3, "%s %s%s" % ["Has destrozado" if gore else "Has matado", w if w.begins_with("a ") or w.begins_with("al ") else "a " + w, loot])


func _clear_trash(ref: Dictionary) -> void:
	for n in ref["trash"]:
		if is_instance_valid(n):
			n.queue_free()
	ref["trash"].clear()


func _respawn_ped(p: Dictionary) -> void:
	_clear_trash(p)
	var old: Node3D = p["g"]
	var i := peds.find(p)
	var fresh: Dictionary
	if p["static"]:
		var parent: Node3D = p["parent"]
		var g := People.make(p["cls"], 1 if p["female"] else 0)
		parent.add_child(g)
		g.transform = p["xform"]
		if p["seated"]:
			B.seat(g)
			g.transform.origin = p["xform"].origin
		var opts := {"role": p["role"], "seated": p["seated"], "tag": p["tag"], "guard": p["guard"], "seller": p["seller"], "door": p["door"]}
		if p["dealer"] or p["guard"] or p["role"] == "portero":
			opts["weapon"] = "pistola"
		fresh = _static_entry(g, p["cls"], opts)
		if p["dealer"]:
			Shop.set_free("camello", 0.0)
			Game.say("Ha llegado un camello nuevo al callejón")
	else:
		var pp: Vector3 = Game.player.global_position
		var z := randf_range(-40.0, 50.0)
		if absf(z - pp.z) < 15.0:
			z = clampf(pp.z + (25.0 if z >= pp.z else -25.0), -40.0, 50.0)
		fresh = _street_ped(Vector3((-1.0 if randf() < 0.5 else 1.0) * randf_range(13.6, 15.4), 0, z))
	old.queue_free()
	if p == _mugger:
		_mugger = null
	peds[i] = fresh


func _respawn_cop(c: Dictionary) -> void:
	_clear_trash(c)
	c["model"].queue_free()
	c["cls"] = "policia"
	c["gun_taken"] = false
	_cop_model(c)
	c["dead"] = false
	c["hp"] = COP_HP["policia"]
	c["down"] = 0.0
	c["looted"] = false
	c["cs"].set_deferred("disabled", false)
	c["body"].global_position = Game.STATION_SPAWN + Vector3(-2, 0, 0)
	c["wp"] = 0
	Game.say("Llega un policía de refuerzo desde la comisaría")


## La gente cercana huye o se agacha con las manos arriba.
func scare(at: Vector3, radius: float) -> void:
	for p in peds:
		var g: Node3D = p["g"]
		if p["down"] > 0.0 or p["dead"] or p["held"] or p["guard"]:
			continue
		var d := g.global_position.distance_to(at)
		if d >= radius:
			continue
		if p["static"] or d < 5.0:
			p["cower"] = 5.0
		else:
			p["flee"] = 6.0
			p["phone"] = 0.0
			p["dir"] = 1.0 if g.global_position.z >= at.z else -1.0


# ---------------------------------------------------------------- agarrar y desmembrar

## Gente a la que se puede agarrar: [{kind, ref, parts:[[nodo, nombre]], center}]
func grabbables() -> Array:
	var out := []
	for p in peds:
		if p["held"] and false:
			continue
		out.append({"kind": "ped", "ref": p, "root": p["g"]})
	for c in cops:
		out.append({"kind": "cop", "ref": c, "root": c["model"]})
	return out


## La parte del cuerpo más cercana a un punto (brazo, pierna, cabeza o torso) y su distancia.
func nearest_part(root: Node3D, at: Vector3) -> Array:
	var best: Node3D = null
	var bd := 99.0
	var parts: Array = []
	parts.append_array(root.get_meta("arms", []))
	parts.append_array(root.get_meta("legs", []))
	parts.append_array(root.get_meta("head", []))
	for part in parts:
		if not is_instance_valid(part) or part.get_parent() != root:
			continue
		var c: Vector3 = part.global_position
		if root.get_meta("arms", []).has(part):
			c = part.to_global(Vector3(0, -0.4, 0))
		elif root.get_meta("legs", []).has(part):
			c = part.to_global(Vector3(0, -0.4, 0))
		var d := c.distance_to(at)
		if d < bd:
			bd = d
			best = part
	var torso := root.to_global(Vector3(0, 1.15, 0))
	if torso.distance_to(at) < bd:
		return [null, torso.distance_to(at)]
	return [best, bd]


func set_held(kind: String, ref: Dictionary, on: bool, throw_vel := Vector3.ZERO) -> void:
	ref["held"] = on
	_root(kind, ref).set_meta("held", on)
	# Mientras lo llevas no choca con tu cuerpo (si no, XR Tools te empuja y todo tiembla)
	if kind == "cop" and not ref["dead"]:
		ref["body"].collision_layer = 0 if on else 2
	if on:
		ref["carry_v"] = Vector3.ZERO
		ref["sway"] = Vector2.ZERO
		if not ref["dead"]:
			Sfx.play("deny", 1.4)
			Game.say("Agarras a %s · ¡Tira de una extremidad con la otra mano para arrancarla!" % who(kind, ref))
		if kind == "cop":
			ref["body"].velocity = Vector3.ZERO
	else:
		ref["flip"] = false
		if not ref["dead"]:
			ref["down"] = maxf(ref["down"], 1.5)
		var v: Vector3 = throw_vel if throw_vel != Vector3.ZERO else ref.get("carry_v", Vector3.ZERO)
		_start_fall(kind, ref, v)


func move_held(kind: String, ref: Dictionary, pos: Vector3) -> void:
	var mover := _mover(kind, ref)
	var target := Vector3(pos.x, maxf(0.0, pos.y), pos.z)
	# Velocidad con la que lo mueves (para el balanceo y para lanzarlo al soltarlo)
	var dt := maxf(get_physics_process_delta_time(), 0.001)
	var vel: Vector3 = (target - mover.global_position) / dt
	ref["carry_v"] = ref.get("carry_v", Vector3.ZERO).lerp(vel, 0.3)
	mover.global_position = target
	var root := _root(kind, ref)
	var t := Time.get_ticks_msec() / 1000.0
	if ref["dead"] or ref["down"] > 0.0:
		# Muñeco de trapo: el cuerpo cuelga y se balancea; brazos, piernas y cabeza cuelgan sueltos
		var cv: Vector3 = ref["carry_v"]
		var local_v := root.global_basis.inverse() * cv
		ref["sway"] = ref.get("sway", Vector2.ZERO).lerp(Vector2(clampf(local_v.z * 0.12, -0.9, 0.9), clampf(-local_v.x * 0.12, -0.9, 0.9)), 0.15)
		var sw: Vector2 = ref["sway"]
		# Cogido de una pierna: cuelga cabeza abajo
		root.rotation.x = sw.x + (PI if ref.get("flip", false) else 0.0)
		root.rotation.z = sw.y
		for a in root.get_meta("arms"):
			if is_instance_valid(a) and a.get_parent() == root:
				a.rotation.x = -sw.x * 1.6 + sin(t * 3.0) * 0.1
				a.rotation.z = -sw.y * 1.2
		for l in root.get_meta("legs"):
			if is_instance_valid(l) and l.get_parent() == root:
				l.rotation.x = -sw.x * 1.3
		for h in root.get_meta("head"):
			if is_instance_valid(h) and h.get_parent() == root:
				h.rotation.x = 0.5 - sw.x * 0.8
	else:
		root.rotation.z = sin(t * 11.0) * 0.15
		for a in root.get_meta("arms"):
			if is_instance_valid(a) and a.get_parent() == root:
				a.rotation.x = -1.5 + sin(t * 14.0) * 0.8


# ---------------------------------------------------------------- cuerpos que caen y desangrarse

var _falls := []


## Al soltar a alguien cae con gravedad (y con la velocidad con la que lo lanzas) y queda tirado.
func _start_fall(kind: String, ref: Dictionary, vel: Vector3) -> void:
	for f in _falls:
		if is_same(f["ref"], ref):
			return
	_falls.append({"kind": kind, "ref": ref, "v": vel.limit_length(9.0)})


func _update_falls(dt: float) -> void:
	for f in _falls.duplicate():
		var ref: Dictionary = f["ref"]
		var mover := _mover(f["kind"], ref)
		if ref["held"] or not is_instance_valid(mover):
			_falls.erase(f)
			continue
		var v: Vector3 = f["v"]
		v.y -= 12.0 * dt
		var step := v * dt
		var from := mover.global_position + Vector3(0, 0.5, 0)
		# Choca con las paredes en vez de atravesarlas
		if not _los(from, from + Vector3(step.x, 0, step.z) * 1.5 + Vector3(step.x, 0, step.z).normalized() * 0.25):
			v.x *= -0.2
			v.z *= -0.2
			step = Vector3(0, step.y, 0)
		var np := mover.global_position + step
		var root := _root(f["kind"], ref)
		root.rotation.x = lerpf(root.rotation.x, -PI / 2, minf(1.0, dt * 6.0))
		if np.y <= 0.0:
			np.y = 0.0
			mover.global_position = np
			root.rotation.x = -PI / 2
			root.rotation.z = 0.0
			Sfx.play("thud", randf_range(0.8, 1.0), -4.0)
			_falls.erase(f)
			continue
		mover.global_position = np
		f["v"] = v


## Tras arrancarle una extremidad se desangra (si no muere antes).
const BLEED_DPS := 22.0


func _update_bleeding(dt: float) -> void:
	for list in [peds, cops]:
		for ref in list:
			if ref.get("bleed", 0.0) <= 0.0 or ref["dead"]:
				continue
			ref["bleed"] -= dt
			ref["hp"] -= BLEED_DPS * dt
			if ref["hp"] <= 0.0:
				ref["bleed"] = 0.0
				_kill("cop" if is_same(list, cops) else "ped", ref, Vector3.FORWARD, false)


## Arranca una extremidad. Devuelve la pieza (RigidBody3D) para que la mano la sostenga.
func rip(kind: String, ref: Dictionary, part: Node3D, dir: Vector3) -> RigidBody3D:
	var root := _root(kind, ref)
	if part == null or part.get_parent() != root:
		var arms: Array = root.get_meta("arms")
		for a in arms:
			if is_instance_valid(a) and a.get_parent() == root:
				part = a
				break
	if part == null or part.get_parent() != root:
		return null
	var is_head: bool = root.get_meta("head", []).has(part)
	# Al arrancarle a un policía el brazo del arma, el arma cae al suelo como arma de verdad
	# (antes se iba pegada al brazo y desaparecía al reaparecer el policía)
	if kind == "cop" and not ref.get("gun_taken", false) and is_instance_valid(ref["gun"]) and ref["gun"].get_parent() == part:
		ref["gun_taken"] = true
		ref["gun"].visible = false
		ref["gun"].reparent(root, true)
		if weapons:
			weapons.spawn_pickup({"swat": "subfusil", "soldado": "rifle"}.get(ref["cls"], "pistola"), part.global_position)
	var rb := Gore.rip(root, part, self, dir, ref["trash"])
	Game.say("¡Le arrancas %s!" % ("la cabeza" if is_head else ("un brazo" if root.get_meta("arms").has(part) else "una pierna")))
	if not ref["dead"]:
		damage(kind, ref, 999.0 if is_head else 60.0, "rip", dir, false)
		# Sin un brazo o una pierna se desangra en un par de segundos
		if not ref["dead"]:
			ref["bleed"] = 10.0
	return rb


# ---------------------------------------------------------------- atracadores

func _update_mugging(dt: float, pp: Vector3) -> void:
	_mug_t -= dt
	if _mugger != null or _mug_t > 0.0:
		return
	_mug_t = randf_range(100.0, 200.0)
	var outdoors := absf(pp.x) < 17.0 and pp.z > -42.0 and pp.z < 52.0
	if Game.money < 150 or Game.wanted > 0 or not outdoors or (robo and robo.active):
		return
	var best = null
	var bd := 40.0
	for p in peds:
		# Policías, guardias y gente de uniforme nunca atracan
		if p["static"] or p["dead"] or p["down"] > 0.0 or p["held"] or p["guard"] or NO_MUGGERS.has(p["cls"]):
			continue
		var d: float = p["g"].global_position.distance_to(pp)
		if d > 8.0 and d < bd and (p["cls"] == "macarra" or best == null):
			bd = d
			best = p
	if best:
		start_mugging(best)


func start_mugging(p: Dictionary) -> void:
	_mugger = p
	p["mug"] = "approach"
	p["mug_t"] = 25.0


func _mugger_move(p: Dictionary, dt: float, pp: Vector3) -> void:
	var g: Node3D = p["g"]
	p["mug_t"] -= dt
	var to := Vector3(pp.x, 0, pp.z) - Vector3(g.position.x, 0, g.position.z)
	if p["mug"] == "approach":
		if p["mug_t"] <= 0.0:
			p["mug"] = ""
			_mugger = null
			return
		if to.length() < 1.3:
			p["mug"] = "robbing"
			Sfx.play("deny")
			Game.say("Atracador: «¡La cartera o te rajo!» ¡Defiéndete!")
			if robo and not robo.active:
				robo.start("defensa", func(ok: bool) -> void: _mug_result(p, ok))
			return
		var dir := to.normalized()
		if _blocked(g, dir * 3.0 * dt):
			# No atraviesa paredes: si no puede llegar hasta ti, se rinde
			p["mug_t"] = minf(p["mug_t"], 0.5)
		else:
			g.position += dir * 3.0 * dt
		g.rotation.y = atan2(dir.x, dir.z)
		p["t"] += dt * 12.0
		B.walk(g, p["t"], 0.9)
	elif p["mug"] == "robbing":
		B.walk(g, 0.0, 0.0)
		g.get_meta("arms")[1].rotation.x = -1.4
	elif p["mug"] == "flee":
		p["mug_t"] -= dt
		var dir := -to.normalized()
		if _blocked(g, dir * 4.5 * dt):
			dir = Vector3(0, 0, signf(dir.z) if absf(dir.z) > 0.01 else 1.0)
		if not _blocked(g, dir * 4.5 * dt):
			g.position += dir * 4.5 * dt
		g.position.x = clampf(g.position.x, -16.0, 16.0)
		g.position.z = clampf(g.position.z, -42.0, 50.0)
		g.rotation.y = atan2(dir.x, dir.z)
		p["t"] += dt * 16.0
		B.walk(g, p["t"], 1.0)
		if p["mug_t"] <= 0.0:
			p["mug"] = ""
			_mugger = null


func _mug_result(p: Dictionary, ok: bool) -> void:
	if p["dead"]:
		return
	p["mug"] = "flee"
	p["mug_t"] = 15.0
	if ok:
		Game.say("¡Le apartas de un empujón! El atracador sale corriendo")
	else:
		var amount := mini(int(Game.money * 0.25), 400)
		Game.add_money(-amount)
		p["loot"] += amount
		p["looted"] = false
		Game.say("Te ha robado $%d y huye. ¡Persíguelo, pégale o dispárale y saquéale para recuperarlo!" % amount)


# ---------------------------------------------------------------- robos, saqueo y sobornos

## X / F: forzar una caja, saquear un cadáver (o a alguien tumbado) o robar una cartera.
func try_steal() -> void:
	if robo == null or robo.active:
		return
=======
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
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	var pp: Vector3 = Game.player.global_position
	for h in cashiers:
		var hp: Vector3 = h["node"].to_global(h["local"])
		if hp.distance_to(pp) < 2.6:
			if Game.time < h["cd"]:
				Game.say("La caja está vacía. Vuelve más tarde")
				return
<<<<<<< HEAD
			Game.say("Fuerzas la cerradura de la caja: acierta 3 veces")
			robo.start("caja", func(ok: bool) -> void: _caja_result(h, ok))
			return
	# Saquear: cadáveres o gente tumbada
	var body = null
	var bk := ""
	var bd := 1.9
	for p in peds:
		if p["dead"] or p["down"] > 0.0:
			var d: float = p["g"].global_position.distance_to(pp)
			if d < bd:
				bd = d
				body = p
				bk = "ped"
	for c in cops:
		if c["dead"] or c["down"] > 0.0:
			var d: float = c["body"].global_position.distance_to(pp)
			if d < bd:
				bd = d
				body = c
				bk = "cop"
	if body != null:
		loot(bk, body)
		return
	var best = null
	bd = 1.9
	for p in peds:
		if p["dead"] or p["static"]:
			continue
=======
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
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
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
<<<<<<< HEAD
	best["frozen"] = true
	robo.start("cartera", func(ok: bool) -> void: _wallet_result(best, ok))


func loot(kind: String, ref: Dictionary) -> void:
	if ref["looted"]:
		Game.say("Ya no le queda nada encima")
		return
	ref["looted"] = true
	var v: int = int(ref["loot"]) + randi_range(10, 70)
	if kind == "ped" and ref["role"] == "cajero":
		v += randi_range(100, 300)
	ref["loot"] = 0
	Game.add_money(v)
	Sfx.play("cash")
	crime(1, ("Le vacías los bolsillos: +$%d" if kind == "ped" and not ref["dead"] else "Saqueas el cuerpo: +$%d") % v, true)


func _wallet_result(p: Dictionary, ok: bool) -> void:
	p["frozen"] = false
	p["cd"] = 60.0
	if p["dead"]:
		return
	if ok:
		var v: int = int(randi_range(20, 90) * (1.0 + 0.3 * Game.effects.i("esteroides"))) + int(p["loot"])
		p["loot"] = 0
		Game.add_money(v)
		Sfx.play("steal")
		crime(1, "Cartera robada: +$%d" % v, true)
	else:
		p["flee"] = 6.0
		Sfx.play("alarm")
		crime(1, "¡Te ha pillado! «¡Al ladrón!»", true)


func _caja_result(h: Dictionary, ok: bool) -> void:
	h["cd"] = Game.time + 120.0
	if ok:
		var v := randi_range(150, 450)
		Game.add_money(v)
		Sfx.play("cash")
		crime(2, "Caja abierta: +$%d" % v, true)
	else:
		Game.add_wanted(2)
		Sfx.play("alarm")
		Game.say("¡Fallas la cerradura y SALTA LA ALARMA! ★ +2")
=======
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
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2


func try_bribe() -> void:
	if Game.wanted == 0:
		Game.say("Nadie te busca")
		return
<<<<<<< HEAD
	if Game.wanted >= 4:
		Game.say("Con el SWAT y el ejército detrás, nadie acepta sobornos")
		return
	var pp: Vector3 = Game.player.global_position
	for c in cops:
		if not c["dead"] and c["body"].global_position.distance_to(pp) < BRIBE_DIST:
			var cost := BRIBE_PER_STAR * Game.wanted
			if Game.money >= cost:
				Game.add_money(-cost)
				_bribed("El agente se guarda $%d y mira hacia otro lado" % cost)
			elif Game.money >= cost / 2 and randf() < 0.75:
				var all := Game.money
				Game.add_money(-all)
				_bribed("«Vale, con $%d me apaño»: te deja ir" % all)
			else:
				Sfx.play("deny")
				Game.say("«¿Solo eso? Ni lo sueñes» (necesitas $%d)" % cost)
			return
	Game.say("Acércate a un policía para sobornarlo")


func _bribed(msg: String) -> void:
	Game.clear_wanted()
	_prev_wanted = 0
	_react = 0.0
	Sfx.play("cash")
	Game.say(msg)
=======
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
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
