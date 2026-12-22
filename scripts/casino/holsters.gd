class_name Holsters
extends Node3D
## Fundas del jugador, todas en el LADO DERECHO:
##   "espalda" y "espalda2": armas largas, con la empuñadura asomando por encima del hombro derecho.
##   "cadera" y "muslo": armas cortas, en la cadera derecha (delante y detrás).
## Pico 4: para GUARDAR, suelta el arma (deja de apretar el grip) junto a la cadera derecha o por
##   encima del hombro derecho; para SACARLA, agárrala ahí de la empuñadura. Clic del stick derecho:
##   guarda lo que llevas en el primer hueco libre.
## PC: G guarda, teclas 1-2 (espalda) y 3-4 (cadera) para sacar o cambiar.

const SLOTS := ["espalda", "espalda2", "cadera", "muslo"]
const NAMES := {"espalda": "espalda (hombro derecho)", "espalda2": "espalda", "cadera": "cadera derecha", "muslo": "cadera derecha (atrás)"}
const RELEASE_REACH := 0.25

var slots := {"espalda": "", "espalda2": "", "cadera": "", "muslo": ""}
var bodies := {}
var _nodes := {}
var _anchors := {}


func _ready() -> void:
	top_level = true
	for s in SLOTS:
		var a := Node3D.new()
		add_child(a)
		_anchors[s] = a
	_build_chest()


static func size_of(id: String) -> String:
	return "espalda" if Weapons.DATA[id]["len"] >= 0.5 else "cadera"


## Las largas solo caben a la espalda; las cortas caben en cualquier funda (puedes moverlas
## de la cadera a la espalda y al revés).
func fits(slot: String, id: String) -> bool:
	if id == "granada":
		return false
	if size_of(id) == "espalda":
		return slot.begins_with("espalda")
	return true


## Primero el hueco de su tamaño (cortas a la cadera); si está lleno, cualquiera en el que quepa.
func free_slot_for(id: String) -> String:
	var order: Array = SLOTS if size_of(id) == "espalda" else ["cadera", "muslo", "espalda", "espalda2"]
	for s in order:
		if slots[s] == "" and fits(s, id):
			return s
	return ""


## Modo PC: guarda solo el nombre y un modelo de adorno.
func put(slot: String, id: String) -> void:
	slots[slot] = id
	if _nodes.has(slot):
		_nodes[slot].queue_free()
		_nodes.erase(slot)
	if bodies.has(slot):
		bodies.erase(slot)
	if id != "":
		var m := Weapons.model(id)
		_anchors[slot].add_child(m)
		_nodes[slot] = m


func store(id: String) -> String:
	var s := free_slot_for(id)
	if s != "":
		put(s, id)
	return s


func take(slot: String) -> String:
	var id: String = slots[slot]
	put(slot, "")
	return id


func clear_all() -> int:
	var n := 0
	for s in SLOTS:
		if slots[s] != "":
			n += 1
		if bodies.has(s) and is_instance_valid(bodies[s]):
			bodies[s].queue_free()
		put(s, "")
	return n


func summary() -> String:
	var parts := []
	for s in SLOTS:
		if slots[s] != "":
			parts.append("%d:%s" % [SLOTS.find(s) + 1, Shop.ITEMS[slots[s]]["name"]])
	return " ".join(parts)


## Dónde queda la empuñadura de cada funda (para soltar ahí el arma en VR).
func slot_point(slot: String) -> Vector3:
	return _anchors[slot].global_position


# ---------------------------------------------------------------- VR (armas físicas)

## Hueco libre cercano a la mano en el que cabe esta arma (o "").
func slot_near(id: String, hand_pos: Vector3) -> String:
	# Armas largas: basta con soltarlas con la mano por encima del hombro o detrás de la cabeza
	if size_of(id) == "espalda":
		var lp := to_local(hand_pos)
		if lp.y > _h * 0.72 and lp.z > -0.12 and absf(lp.x) < 0.45:
			for s in ["espalda", "espalda2"]:
				if slots[s] == "":
					return s
	var best := ""
	var bd := RELEASE_REACH
	for s in SLOTS:
		if slots[s] != "" or not fits(s, id):
			continue
		var d := hand_pos.distance_to(slot_point(s))
		if d < bd:
			bd = d
			best = s
	return best


func vr_put(slot: String, body: ArmaFisica) -> void:
	put(slot, "")
	slots[slot] = body.id
	bodies[slot] = body
	body.park(_anchors[slot], slot)
	Sfx.play("reload", 0.7)
	Game.say("Guardas %s en la %s" % [Shop.ITEMS[body.id]["name"], NAMES[slot]])


func vr_take(body: ArmaFisica) -> void:
	for s in SLOTS:
		if bodies.get(s) == body:
			bodies.erase(s)
			slots[s] = ""
			Sfx.play("reload", 1.4)


# ---------------------------------------------------------------- PC

## Saca el arma del hueco a la mano. Si ya llevas un arma, la guarda primero (o la cambia de sitio).
func draw(slot: String) -> void:
	var p: Player = Game.player
	var id: String = slots[slot]
	if id == "":
		if Game.held_is_weapon() and fits(slot, Game.held_id):
			var held := Game.held_id
			p.drop(true)
			put(slot, held)
			Sfx.play("reload", 0.7)
			Game.say("Guardas %s en la %s" % [Shop.ITEMS[held]["name"], NAMES[slot]])
		else:
			Game.say("No tienes nada en la %s" % NAMES[slot])
		return
	take(slot)
	if Game.held_is_weapon():
		var held := Game.held_id
		p.drop(true)
		if fits(slot, held):
			put(slot, held)
		elif store(held) == "":
			Game.say("No te cabe %s: lo dejas en el suelo" % Shop.ITEMS[held]["name"])
			Game.weapons.spawn_pickup(held, p.global_position + Vector3(0.5, 0, 0))
	p.give_raw(id)
	Sfx.play("reload", 1.4)
	Game.say("Sacas %s de la %s" % [Shop.ITEMS[id]["name"], NAMES[slot]])


var _yaw := 0.0
var _h := 1.6
var _dt := 0.0


func _process(dt: float) -> void:
	_dt = dt
	var p = Game.player
	if p == null:
		return
	var cam: XRCamera3D = p.cam
	var floor_y: float = p.body.global_position.y
	# Altura de los ojos: la que hayas puesto en el menú de altura (si te agachas, bajan contigo)
	var h: float = minf(clampf(cam.global_position.y - floor_y, 0.8, 2.1), Game.eye_height())
	# El cuerpo no gira con cada movimiento de la cabeza: las fundas siguen la mirada solo si te
	# giras de verdad (más de ~30°), así las armas guardadas no bailan cuando miras alrededor.
	var cam_yaw: float = cam.global_rotation.y
	var diff := wrapf(cam_yaw - _yaw, -PI, PI)
	if absf(diff) > 0.5:
		_yaw = wrapf(_yaw + diff - signf(diff) * 0.5, -PI, PI)
	_yaw = lerp_angle(_yaw, cam_yaw, minf(1.0, _dt * 1.5))
	_h = h
	global_transform = Transform3D(Basis(Vector3.UP, _yaw), Vector3(cam.global_position.x, floor_y, cam.global_position.z))
	# Todo en el lado derecho. Cadera: cañón hacia abajo. Espalda: empuñadura junto al hombro
	# derecho y cañón hacia abajo cruzando la espalda.
	_anchors["cadera"].transform = Transform3D(Basis.from_euler(Vector3(-PI / 2, 0, 0)), Vector3(0.21, h * 0.55, -0.04))
	_anchors["muslo"].transform = Transform3D(Basis.from_euler(Vector3(-PI / 2 + 0.2, 0, 0)), Vector3(0.24, h * 0.55, 0.1))
	_anchors["espalda"].transform = Transform3D(Basis.from_euler(Vector3(-PI / 2 + 0.15, 0, -0.45)), Vector3(0.17, h * 0.8, 0.14))
	_anchors["espalda2"].transform = Transform3D(Basis.from_euler(Vector3(-PI / 2 + 0.15, 0, -0.25)), Vector3(0.05, h * 0.82, 0.17))
	# Bandolera de granadas cruzada en el pecho
	_chest.transform = Transform3D(Basis.from_euler(Vector3(0, 0, 0.5)), Vector3(0.0, h * 0.76, -0.17))
	# La bandolera es invisible: solo existe el punto del pecho para coger y devolver granadas


## Punto del pecho donde se cogen y se devuelven las granadas.
func chest_point() -> Vector3:
	return _chest.global_position


var _chest: Node3D


func _build_chest() -> void:
	_chest = Node3D.new()
	add_child(_chest)
