class_name Agarre
extends Node3D
## Las dos manos en VR (grip = agarrar):
##  - Armas: solo por la empuñadura (aro dorado). Las largas también por la delantera (aro azul) con
##    la otra mano; con una sola mano disparan mucho peor. Gatillo de la mano que la empuña = disparar.
##    Al soltar el grip junto a la cadera derecha o el hombro derecho se guarda; si no, cae con física
##    (o sale lanzada si la tiras).
##  - Granada: gatillo = quitar la anilla (3 s), suelta el grip para lanzarla.
##  - Gente: agarra a cualquiera (vivo, tumbado o muerto). Con la otra mano agarra una extremidad y
##    tira para arrancarla. A un cuerpo tumbado se le puede arrancar de un tirón fuerte.

const GRIP_REACH := 0.13
const HOLSTER_REACH := 0.2
const FORE_REACH := 0.16
const CHEST_REACH := 0.2
const LIMB_REACH := 0.35
const FLOOR_REACH := 0.3
const LIMP_REACH := 0.5
const MOUTH_REACH := 0.14
const NPC_REACH := 0.3
const RIP_PULL := 0.35
const RIP_SPEED := 3.2
const ONE_HAND_SPREAD := 4.0

var hands := []


func _ready() -> void:
	var p: Player = Game.player
	for c in [p.lc, p.rc]:
		hands.append({"ctrl": c, "grip": false, "trig": false, "item": null, "role": "", "npc": null, "limb": null,
			"pos": c.global_position, "vel": Vector3.ZERO, "start_gap": 0.0, "tip": Vector3.INF})


func hand_of(ctrl: XRController3D) -> Dictionary:
	for h in hands:
		if h["ctrl"] == ctrl:
			return h
	return {}


func is_free(ctrl: XRController3D) -> bool:
	var h := hand_of(ctrl)
	return h.is_empty() or (h["item"] == null and h["npc"] == null and h["limb"] == null)


## Armas que llevas ahora mismo en las manos (como empuñadura principal).
func held_weapons() -> Array:
	var out := []
	for h in hands:
		if h["item"] != null and h["role"] == "main":
			out.append(h["item"])
	return out


func drop_all_weapons() -> int:
	var n := 0
	for h in hands:
		if h["item"] != null:
			if h["role"] == "main":
				n += 1
				h["item"].queue_free()
			h["item"] = null
			h["role"] = ""
	return n


func _process(dt: float) -> void:
	var p = Game.player
	if p == null or not p.xr or Game.in_menu:
		return
	for h in hands:
		var c: XRController3D = h["ctrl"]
		var pos := c.global_position
		if dt > 0.0:
			h["vel"] = h["vel"].lerp((pos - h["pos"]) / dt, 0.5)
		h["pos"] = pos
		var grip: bool = c.is_button_pressed("grip_click")
		if grip and not h["grip"]:
			_try_grab(h, p)
		elif not grip and h["grip"]:
			_release(h)
		h["grip"] = grip
		var trig: bool = c.is_button_pressed("trigger_click")
		if h["item"] != null and h["role"] == "main" and is_instance_valid(h["item"]):
			Game.weapons.vr_trigger(h["item"], c, trig, trig and not h["trig"], _two_handed(h["item"]))
		h["trig"] = trig
	_follow(dt)


## Centro de una extremidad suelta (su forma de colisión).
func _limb_center(rb: RigidBody3D) -> Vector3:
	for ch in rb.get_children():
		if ch is CollisionShape3D:
			return ch.global_position
	return rb.global_position


## Comerse una extremidad: asqueroso, pero da vida.
func eat_limb(rb: RigidBody3D) -> void:
	if is_instance_valid(rb):
		rb.queue_free()
	Sfx.play("splat", 0.8)
	Game.effects.consume("extremidad")


func _two_handed(item: ArmaFisica) -> bool:
	return item.second != null


func _other(h: Dictionary) -> Dictionary:
	return hands[1] if h == hands[0] else hands[0]


func _try_grab(h: Dictionary, p: Player) -> void:
	var c: XRController3D = h["ctrl"]
	var pos := c.global_position
	# La mano derecha con una bebida/droga/fajo no agarra nada más
	if c == p.rc and Game.held_id != "":
		return
	# 1) Armas por la empuñadura (suelo, fundas o recién compradas) o por la delantera
	var best: ArmaFisica = null
	var bd := 99.0
	var fore := false
	for a in get_tree().get_nodes_in_group(ArmaFisica.GROUP):
		var arma := a as ArmaFisica
		if arma.state == "held":
			if arma.two_hand and arma.second == null and arma.hand != c:
				var df := pos.distance_to(arma.fore_point())
				if df < FORE_REACH and df < bd:
					bd = df
					best = arma
					fore = true
			continue
		# Del suelo basta con acercar la mano (no hace falta tocar la empuñadura exacta)
		var reach := HOLSTER_REACH if arma.state == "holster" else (FLOOR_REACH if arma.state == "free" else GRIP_REACH)
		var d := pos.distance_to(arma.grip_point())
		if d < reach and d < bd:
			bd = d
			best = arma
			fore = false
	if best:
		if fore:
			best.second = c
			h["item"] = best
			h["role"] = "second"
			c.trigger_haptic_pulse("haptic", 0.0, 0.3, 0.05, 0.0)
			return
		best.hold(c)
		h["item"] = best
		h["role"] = "main"
		c.trigger_haptic_pulse("haptic", 0.0, 0.4, 0.06, 0.0)
		if best.two_hand:
			Game.say("%s: agárrala también por delante (aro azul) con la otra mano para apuntar bien" % Shop.ITEMS[best.id]["name"])
		return
	# 1b) Granada de la bandolera del pecho
	if Game.grenades > 0 and Game.holsters and pos.distance_to(Game.holsters.chest_point()) < CHEST_REACH:
		Game.grenades -= 1
		var nade: ArmaFisica = Game.weapons.spawn_display("granada")
		nade.hold(c)
		h["item"] = nade
		h["role"] = "main"
		c.trigger_haptic_pulse("haptic", 0.0, 0.4, 0.06, 0.0)
		Game.say("Granada en la mano (quedan %d) · gatillo: quitar la anilla · suelta para lanzarla" % Game.grenades)
		return
	# 1c) Extremidades sueltas (del suelo o recién arrancadas)
	var limb: RigidBody3D = null
	var ld := LIMB_REACH
	for n in get_tree().get_nodes_in_group(Gore.LIMB_GROUP):
		var rb := n as RigidBody3D
		if rb == null or not is_instance_valid(rb) or rb.freeze:
			continue
		var d := _limb_center(rb).distance_to(pos)
		if d < ld:
			ld = d
			limb = rb
	if limb:
		limb.freeze = true
		h["limb"] = limb
		h["limb_off"] = limb.global_position - _limb_center(limb)
		c.trigger_haptic_pulse("haptic", 0.0, 0.4, 0.06, 0.0)
		return
	# 2) La palanca de las tragaperras la gestiona slot.gd (solo si esta mano está libre)
	for s in get_tree().get_nodes_in_group("juego"):
		if s is SlotMachine and s.lever.to_global(Vector3(0, 0.78, 0)).distance_to(pos) < 0.2:
			return
	# 3) Gente
	var npcs: Npcs = Game.weapons.npcs
	if npcs == null:
		return
	var other := _other(h)
	var target = null
	var part: Node3D = null
	var pd := NPC_REACH
	for g in npcs.grabbables():
		var root: Node3D = g["root"]
		if not is_instance_valid(root) or root.global_position.distance_to(pos) > 2.5:
			continue
		var np: Array = npcs.nearest_part(root, pos)
		# Un cuerpo en el suelo se coge con solo acercar la mano
		var limp: bool = g["ref"]["dead"] or g["ref"]["down"] > 0.0
		if np[1] < (LIMP_REACH if limp else pd):
			pd = np[1]
			target = g
			part = np[0]
	if target == null:
		return
	var o_npc = other["npc"]
	if o_npc != null and o_npc["ref"] == target["ref"]:
		# Segunda mano sobre alguien ya agarrado: tirar para arrancar
		h["npc"] = {"kind": target["kind"], "ref": target["ref"], "part": part, "rip": true}
		h["start_gap"] = pos.distance_to(other["ctrl"].global_position)
		c.trigger_haptic_pulse("haptic", 0.0, 0.5, 0.08, 0.0)
		return
	var mover: Node3D = target["ref"]["body"] if target["kind"] == "cop" else target["ref"]["g"]
	var tref: Dictionary = target["ref"]
	var offset: Vector3 = mover.global_position - pos
	if tref["dead"] or tref["down"] > 0.0:
		# Cuerpo inerte (también del suelo): cuelga de donde lo agarres, como un muñeco de trapo.
		# De una pierna, cabeza abajo; de un brazo, la cabeza o el torso, colgando de los hombros.
		var root_n: Node3D = mover if target["kind"] == "ped" else tref["model"]
		var by_leg: bool = part != null and root_n.get_meta("legs", []).has(part)
		tref["flip"] = by_leg
		offset = Vector3(0, 0.45, 0) if by_leg else Vector3(0, -1.35, 0)
	h["npc"] = {"kind": target["kind"], "ref": tref, "part": part, "rip": false, "offset": offset}
	npcs.set_held(target["kind"], target["ref"], true)
	c.trigger_haptic_pulse("haptic", 0.0, 0.6, 0.1, 0.0)


func _release(h: Dictionary) -> void:
	var c: XRController3D = h["ctrl"]
	if h["item"] != null:
		var item: ArmaFisica = h["item"]
		if is_instance_valid(item):
			if h["role"] == "second":
				item.second = null
			else:
				var slot: String = Game.holsters.slot_near(item.id, c.global_position)
				var other := _other(h)
				if other["item"] == item:
					other["item"] = null
					other["role"] = ""
				var to_chest: bool = item.id == "granada" and not item.armed and Game.grenades < Game.MAX_GRENADES \
						and c.global_position.distance_to(Game.holsters.chest_point()) < CHEST_REACH
				if to_chest:
					Game.grenades += 1
					item.queue_free()
					Sfx.play("reload", 0.8)
					Game.say("Granada de vuelta a la bandolera (%d/%d)" % [Game.grenades, Game.MAX_GRENADES])
				elif slot != "" and not item.armed:
					Game.holsters.vr_put(slot, item)
				else:
					item.release(h["vel"] * 1.2, Vector3.ZERO)
		h["item"] = null
		h["role"] = ""
	if h["limb"] != null:
		var rb: RigidBody3D = h["limb"]
		if is_instance_valid(rb):
			rb.freeze = false
			rb.linear_velocity = h["vel"] * 1.3
		h["limb"] = null
	if h["npc"] != null:
		var n: Dictionary = h["npc"]
		var other := _other(h)
		if not n["rip"]:
			if other["npc"] != null and other["npc"]["ref"] == n["ref"]:
				# La otra mano pasa a sujetarlo
				other["npc"]["rip"] = false
				var mover: Node3D = n["ref"]["body"] if n["kind"] == "cop" else n["ref"]["g"]
				other["npc"]["offset"] = mover.global_position - other["ctrl"].global_position
			else:
				# Al soltarlo sale con la velocidad de tu mano: puedes lanzarlo
				Game.weapons.npcs.set_held(n["kind"], n["ref"], false, h["vel"] * 1.2)
		h["npc"] = null


func _follow(dt: float) -> void:
	var npcs: Npcs = Game.weapons.npcs
	for h in hands:
		var c: XRController3D = h["ctrl"]
		# Arma en la mano
		var item = h["item"]
		if item != null and h["role"] == "main":
			if not is_instance_valid(item) or item.state != "held":
				h["item"] = null
				h["role"] = ""
			else:
				var xf := c.global_transform * Transform3D(Basis(), Vector3(0, -0.01, -0.03))
				if item.second != null and is_instance_valid(item.second):
					var fwd: Vector3 = (item.second.global_position - c.global_position)
					if fwd.length() > 0.08:
						xf.basis = Basis.looking_at(fwd.normalized(), c.global_basis.y)
				item.global_transform = xf
				var tip: Vector3 = item.muzzle()
				if Weapons.DATA[item.id]["type"] == "melee" and h["tip"] != Vector3.INF:
					Game.weapons.vr_melee(item, h["tip"], tip, dt)
				h["tip"] = tip
		else:
			h["tip"] = Vector3.INF
		# Extremidad en la mano: si te la acercas a la boca, te la comes (da vida)
		if h["limb"] != null and is_instance_valid(h["limb"]):
			var rb: RigidBody3D = h["limb"]
			rb.global_position = c.global_position + h.get("limb_off", Vector3.ZERO)
			if c.global_position.distance_to(Game.player.mouth_point()) < MOUTH_REACH:
				h["limb"] = null
				eat_limb(rb)
		elif h["limb"] != null:
			h["limb"] = null
		# Persona agarrada
		var n = h["npc"]
		if n == null:
			continue
		var ref: Dictionary = n["ref"]
		if n["rip"]:
			var other := _other(h)
			var gap := c.global_position.distance_to(other["ctrl"].global_position)
			if gap - h["start_gap"] > RIP_PULL:
				var rb := npcs.rip(n["kind"], ref, n["part"], h["vel"].normalized())
				h["npc"] = null
				if rb:
					rb.freeze = true
					h["limb"] = rb
				c.trigger_haptic_pulse("haptic", 0.0, 1.0, 0.2, 0.0)
			continue
		npcs.move_held(n["kind"], ref, c.global_position + n["offset"])
		# Un tirón fuerte a alguien tumbado o muerto le arranca la parte que tienes cogida
		if (ref["dead"] or ref["down"] > 0.0) and n["part"] != null and h["vel"].length() > RIP_SPEED:
			npcs.set_held(n["kind"], ref, false)
			var rb := npcs.rip(n["kind"], ref, n["part"], h["vel"].normalized())
			h["npc"] = null
			if rb:
				rb.freeze = true
				h["limb"] = rb
