class_name Weapons
extends Node3D
## Armas de la Armería y todo lo que dispara, golpea o explota.
##
## Pico 4 (armas FÍSICAS, ver agarre.gd y arma_fisica.gd): cógelas por la empuñadura con el grip,
##   las largas también por delante con la otra mano (con una sola mano disparan fatal). Gatillo de
##   la mano que empuña = disparar (mantén para automáticas). Granada: gatillo quita la anilla y la
##   lanzas soltando el grip. Armas blancas: golpea moviendo la mano. B recarga.
##   Suelta el arma junto a la cadera derecha o el hombro derecho para guardarla.
## PC: clic dispara / golpea / lanza; Q recarga; G guarda; 1-4 saca de las fundas.
##
## Silenciador (Armería): se monta en pistola, revólver, subfusil, rifle o francotirador. Con él,
## los disparos casi no se oyen (la policía solo los oye a pocos metros).
## Coches, tanques y helicópteros también reciben daño y explotan.

const DATA := {
	"bate": {"name": "Bate de béisbol", "price": 40, "type": "melee", "rate": 0.55, "reach": 1.7, "len": 0.8, "dmg": 40.0},
	"cuchillo": {"name": "Cuchillo", "price": 60, "type": "melee", "rate": 0.35, "reach": 1.3, "len": 0.3, "dmg": 55.0},
	"katana": {"name": "Katana", "price": 350, "type": "melee", "rate": 0.45, "reach": 2.0, "len": 0.95, "dmg": 95.0, "gore": true},
	"taser": {"name": "Táser", "price": 150, "type": "taser", "rate": 1.4, "range": 8.0, "len": 0.2, "dmg": 5.0},
	"pistola": {"name": "Pistola", "price": 250, "type": "gun", "rate": 0.22, "mag": 12, "reload": 1.2, "range": 45.0, "spread": 0.012, "pellets": 1, "auto": false, "snd": "shot", "len": 0.22, "dmg": 35.0, "silencer": true},
	"revolver": {"name": "Revólver", "price": 400, "type": "gun", "rate": 0.55, "mag": 6, "reload": 2.0, "range": 55.0, "spread": 0.006, "pellets": 1, "auto": false, "snd": "magnum", "len": 0.3, "dmg": 70.0, "silencer": true},
	"escopeta": {"name": "Escopeta", "price": 650, "type": "gun", "rate": 0.85, "mag": 6, "reload": 2.4, "range": 20.0, "spread": 0.07, "pellets": 8, "auto": false, "snd": "shotgun", "len": 0.95, "dmg": 16.0, "gore": true},
	"subfusil": {"name": "Subfusil", "price": 900, "type": "gun", "rate": 0.08, "mag": 30, "reload": 1.8, "range": 35.0, "spread": 0.035, "pellets": 1, "auto": true, "snd": "smg", "len": 0.45, "dmg": 22.0, "silencer": true},
	"rifle": {"name": "Rifle de asalto", "price": 1500, "type": "gun", "rate": 0.11, "mag": 30, "reload": 2.2, "range": 70.0, "spread": 0.018, "pellets": 1, "auto": true, "snd": "shot", "len": 0.85, "dmg": 30.0, "silencer": true},
	"francotirador": {"name": "Rifle de francotirador", "price": 2500, "type": "gun", "rate": 1.3, "mag": 5, "reload": 2.8, "range": 160.0, "spread": 0.0, "pellets": 1, "auto": false, "snd": "magnum", "len": 1.1, "dmg": 220.0, "gore": true, "silencer": true},
	"granada": {"name": "Granada", "price": 120, "type": "throw", "rate": 1.0, "len": 0.1, "dmg": 250.0, "gore": true},
}
const ORDER := ["bate", "cuchillo", "katana", "taser", "pistola", "revolver", "escopeta", "subfusil", "rifle", "francotirador", "granada"]
const SILENCER_PRICE := 300
const HEAR_DIST := 35.0
const FIST_DMG := 22.0
const PUNCH_SPEED := 2.6

var npcs: Npcs
var info: Dictionary
var ammo := {}
var silenced := {}
var explosions := 0
var range_hits := 0
var pickups := []
var _cd := 0.0
var _reload_t := 0.0
var _reload_id := ""
var _trigger_prev := false
var _nades := []
var _body_cd := {}
var _fist_prev := [Vector3.INF, Vector3.INF]
var _fist_cd := [0.0, 0.0]
var _tracer_mesh := BoxMesh.new()


func _ready() -> void:
	_tracer_mesh.size = Vector3(0.012, 0.012, 1.0)


# ---------------------------------------------------------------- modelos

static func _bar(g: Node3D, size: Vector3, pos: Vector3, c: Color, metal := 0.7) -> MeshInstance3D:
	return B.box(g, size, pos, B.mat(c, 0.0, metal, 0.35))


static func _tube(g: Node3D, r: float, length: float, pos: Vector3, c: Color, metal := 0.8) -> MeshInstance3D:
	var m := B.cyl(g, r, r, length, pos, B.mat(c, 0.0, metal, 0.3), 10)
	m.rotation.x = PI / 2
	return m


## Modelo con la empuñadura en el origen y el cañón/hoja hacia -Z. Marker "muzzle" en la punta.
static func model(id: String) -> Node3D:
	var g := Node3D.new()
	var black := Color(0.08, 0.08, 0.09)
	var steel := Color(0.55, 0.57, 0.6)
	var wood := Color(0.4, 0.22, 0.1)
	var tip := Vector3.ZERO
	match id:
		"bate":
			var b := B.cyl(g, 0.035, 0.018, 0.8, Vector3(0, 0, -0.32), B.mat(Color(0.75, 0.55, 0.3), 0.0, 0.0, 0.6), 10)
			b.rotation.x = -PI / 2
			_tube(g, 0.025, 0.05, Vector3(0, 0, 0.07), black, 0.0)
			tip = Vector3(0, 0, -0.7)
		"cuchillo":
			_bar(g, Vector3(0.025, 0.03, 0.11), Vector3(0, 0, 0.02), black, 0.0)
			_bar(g, Vector3(0.008, 0.035, 0.18), Vector3(0, 0.003, -0.12), steel, 0.95)
			tip = Vector3(0, 0, -0.21)
		"katana":
			_tube(g, 0.016, 0.25, Vector3(0, 0, 0.05), Color(0.1, 0.05, 0.05), 0.0)
			B.cyl(g, 0.045, 0.045, 0.01, Vector3(0, 0, -0.08), B.mat(Color(0.7, 0.6, 0.3), 0.0, 0.9, 0.3), 12).rotation.x = PI / 2
			_bar(g, Vector3(0.006, 0.03, 0.72), Vector3(0, 0, -0.45), Color(0.8, 0.82, 0.86), 1.0)
			tip = Vector3(0, 0, -0.8)
		"taser":
			_bar(g, Vector3(0.035, 0.1, 0.05), Vector3(0, -0.04, 0.02), black, 0.0).rotation.x = 0.25
			_bar(g, Vector3(0.045, 0.05, 0.16), Vector3(0, 0.02, -0.05), Color(1, 0.8, 0.05), 0.1)
			_bar(g, Vector3(0.04, 0.03, 0.01), Vector3(0, 0.02, -0.13), Color(0.2, 0.5, 1), 0.0)
			tip = Vector3(0, 0.02, -0.14)
		"pistola":
			_bar(g, Vector3(0.03, 0.11, 0.045), Vector3(0, -0.04, 0.02), black, 0.2).rotation.x = 0.25
			_bar(g, Vector3(0.032, 0.045, 0.19), Vector3(0, 0.025, -0.05), Color(0.2, 0.2, 0.22))
			tip = Vector3(0, 0.025, -0.15)
		"revolver":
			_bar(g, Vector3(0.03, 0.1, 0.045), Vector3(0, -0.04, 0.025), wood, 0.0).rotation.x = 0.3
			B.cyl(g, 0.028, 0.028, 0.05, Vector3(0, 0.025, -0.02), B.mat(steel, 0.0, 0.9, 0.25), 8).rotation.x = PI / 2
			_tube(g, 0.012, 0.2, Vector3(0, 0.035, -0.14), steel, 0.95)
			tip = Vector3(0, 0.035, -0.24)
		"escopeta":
			_bar(g, Vector3(0.035, 0.06, 0.3), Vector3(0, -0.01, 0.17), wood, 0.0)
			_bar(g, Vector3(0.04, 0.06, 0.18), Vector3(0, 0.02, -0.05), black)
			_tube(g, 0.016, 0.62, Vector3(0, 0.035, -0.45), black)
			_bar(g, Vector3(0.045, 0.045, 0.15), Vector3(0, 0.0, -0.32), wood, 0.0)
			tip = Vector3(0, 0.035, -0.76)
		"subfusil":
			_bar(g, Vector3(0.03, 0.1, 0.045), Vector3(0, -0.04, 0.02), black, 0.2).rotation.x = 0.2
			_bar(g, Vector3(0.045, 0.07, 0.3), Vector3(0, 0.03, -0.06), Color(0.15, 0.15, 0.17))
			_bar(g, Vector3(0.025, 0.16, 0.035), Vector3(0, -0.06, -0.1), black)
			_tube(g, 0.012, 0.1, Vector3(0, 0.04, -0.26), black)
			tip = Vector3(0, 0.04, -0.31)
		"rifle":
			_bar(g, Vector3(0.03, 0.1, 0.045), Vector3(0, -0.04, 0.02), black, 0.2).rotation.x = 0.2
			_bar(g, Vector3(0.045, 0.08, 0.34), Vector3(0, 0.03, -0.1), Color(0.25, 0.24, 0.2))
			_bar(g, Vector3(0.04, 0.09, 0.22), Vector3(0, 0.0, 0.2), Color(0.25, 0.24, 0.2))
			B.box(g, Vector3(0.028, 0.18, 0.05), Vector3(0, -0.07, -0.13), B.mat(black, 0.0, 0.3, 0.5)).rotation.x = -0.25
			_tube(g, 0.012, 0.3, Vector3(0, 0.045, -0.42), black)
			_bar(g, Vector3(0.02, 0.04, 0.06), Vector3(0, 0.09, -0.05), black)
			tip = Vector3(0, 0.045, -0.57)
		"francotirador":
			_bar(g, Vector3(0.03, 0.1, 0.045), Vector3(0, -0.04, 0.02), black, 0.2).rotation.x = 0.2
			_bar(g, Vector3(0.05, 0.08, 0.35), Vector3(0, 0.02, 0.22), Color(0.2, 0.3, 0.2), 0.1)
			_bar(g, Vector3(0.045, 0.06, 0.3), Vector3(0, 0.03, -0.1), Color(0.2, 0.3, 0.2), 0.1)
			_tube(g, 0.012, 0.6, Vector3(0, 0.045, -0.55), black)
			_tube(g, 0.022, 0.28, Vector3(0, 0.1, -0.08), black)
			B.cyl(g, 0.016, 0.016, 0.003, Vector3(0, 0.1, -0.222), B.mat(Color(0.3, 0.6, 1), 1.5), 10).rotation.x = PI / 2
			tip = Vector3(0, 0.045, -0.85)
		_:
			B.sphere(g, 0.04, Vector3.ZERO, B.mat(Color(0.2, 0.3, 0.15), 0.0, 0.3, 0.6))
			_bar(g, Vector3(0.012, 0.05, 0.015), Vector3(0.01, 0.04, 0.0), steel)
			B.cyl(g, 0.012, 0.012, 0.01, Vector3(-0.015, 0.045, 0), B.mat(steel, 0.0, 0.9, 0.3), 8).rotation.z = PI / 2
	var mz := Marker3D.new()
	mz.name = "muzzle"
	mz.position = tip
	g.add_child(mz)
	return g


## Expositor en pared: armas en fila, cada una comprable apuntando y pulsando.
## Las largas arriba, colgadas en horizontal en la pared; las cortas abajo, en la repisa.
const WALL_LONG := ["bate", "katana", "escopeta", "subfusil", "rifle", "francotirador"]
const WALL_SHORT := ["cuchillo", "taser", "pistola", "revolver", "granada"]
const WALL_GAP := 0.45


## Expositor de pared (la pared está en -X local del padre; se colocan a lo largo de Z desde z0
## hacia -Z). Cada arma, paralela a la pared, con su cartel encima; apunta y pulsa para comprar.
## Devuelve la z donde acaba la fila de las cortas (para poner detrás los accesorios).
static func place(parent: Node3D, x: float, z0: float, long_y: float, short_y: float) -> float:
	var z := z0
	for id in WALL_LONG:
		z = _wall_item(parent, id, Vector3(x, long_y, z), 0) - WALL_GAP
	z = z0
	for i in WALL_SHORT.size():
		z = _wall_item(parent, WALL_SHORT[i], Vector3(x, short_y, z), i) - WALL_GAP
	return z


static func _wall_item(parent: Node3D, id: String, at: Vector3, i: int) -> float:
	var d: Dictionary = DATA[id]
	var length: float = maxf(d["len"], 0.2)
	var o := Node3D.new()
	o.position = at
	parent.add_child(o)
	# El modelo nace en la empuñadura y el cañón va hacia -Z: así queda tumbado a lo largo de la pared
	var m := model(id)
	o.add_child(m)
	var mid := Vector3(0, 0, -length / 2.0)
	var lb := B.label(o, "%s\n$%d" % [d["name"], d["price"]], mid + Vector3(0.05, 0.2 + (i % 2) * 0.12, 0), 40, Color(1, 0.85, 0.4), 0.0028, 8)
	lb.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	var kind: String = {"melee": "arma blanca", "taser": "aturde", "gun": "arma de fuego", "throw": "explosivo"}[d["type"]]
	var hint := "Comprar %s ($%d) · %s" % [d["name"], d["price"], kind]
	Btn3D.make_buy(o, Vector3(0.3, 0.3, length + 0.1), mid, "", Color.TRANSPARENT, func() -> void: Shop.buy(id), hint)
	return at.z - length

## Silenciador a la venta en la Armería: se monta en el arma que lleves o en la primera compatible guardada.
static func place_silencer(parent: Node3D, pos: Vector3) -> void:
	var o := Node3D.new()
	o.position = pos
	parent.add_child(o)
	var m := B.cyl(o, 0.025, 0.025, 0.18, Vector3.ZERO, B.mat(Color(0.08, 0.08, 0.09), 0.0, 0.7, 0.3), 10)
	m.rotation.x = PI / 2
	B.label(o, "Silenciador\n$%d" % SILENCER_PRICE, Vector3(0, 0.2, 0), 44, Color(1, 0.85, 0.4), 0.003, 8).billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	Btn3D.make_buy(o, Vector3(0.3, 0.2, 0.3), Vector3.ZERO, "", Color.TRANSPARENT, func() -> void: Game.weapons.buy_silencer(), "Comprar silenciador ($%d): se monta en el arma de fuego que lleves" % SILENCER_PRICE)


func buy_silencer() -> void:
	var target := ""
	var held := current_ids()
	for id in held:
		if DATA[id].get("silencer", false) and not silenced.get(id, false):
			target = id
			break
	if target == "" and Game.holsters:
		for s in Holsters.SLOTS:
			var id: String = Game.holsters.slots[s]
			if id != "" and DATA[id].get("silencer", false) and not silenced.get(id, false):
				target = id
				break
	if target == "":
		Sfx.play("deny")
		Game.say("Necesitas llevar una pistola, revólver, subfusil o rifle para montarle el silenciador")
		return
	if not Game.pay(SILENCER_PRICE):
		return
	silenced[target] = true
	for a in get_tree().get_nodes_in_group(ArmaFisica.GROUP):
		if a.id == target:
			a.add_silencer()
	Sfx.play("reload")
	Game.say("Silenciador montado en %s: ahora casi no se oye" % DATA[target]["name"])


# ---------------------------------------------------------------- estado

## Armas que llevas en la mano ahora mismo (PC: la de la mano; VR: las físicas empuñadas).
func current_ids() -> Array:
	var p = Game.player
	if p and p.xr and Game.hands:
		return Game.hands.held_weapons().map(func(a): return a.id)
	return [Game.held_id] if DATA.has(Game.held_id) else []


func _data() -> Dictionary:
	return DATA.get(Game.held_id, {})


func ammo_text() -> String:
	var ids := current_ids()
	if ids.is_empty():
		return ""
	var id: String = ids[0]
	var d: Dictionary = DATA[id]
	if d["type"] != "gun":
		return ""
	if _reload_t > 0.0 and _reload_id == id:
		return "recargando..."
	return "%d/%d%s" % [ammo.get(id, d["mag"]), d["mag"], " (silenciada)" if silenced.get(id, false) else ""]


func reload(id := "") -> void:
	if id == "":
		var ids := current_ids()
		if ids.is_empty():
			return
		id = ids[0]
	var d: Dictionary = DATA[id]
	if d["type"] != "gun" or _reload_t > 0.0 or ammo.get(id, d["mag"]) >= d["mag"]:
		return
	_reload_t = d["reload"]
	_reload_id = id
	Sfx.play("reload")


func in_armory(pos: Vector3) -> bool:
	if not info.has("armory"):
		return false
	var lp: Vector3 = info["armory"].to_local(pos)
	return absf(lp.x) < 6.0 and absf(lp.z) < 6.0


func _aim_mult() -> float:
	var fx: Effects = Game.effects
	return 1.0 + 4.0 * minf(fx.alcohol, 1.0) + 1.5 * fx.n("setas") + 0.5 * fx.n("cocaina") - 0.4 * fx.n("esteroides")


## Fuente de disparo en PC: desde el centro de la vista; el fogonazo sale del arma en la mano.
func _desktop_src() -> Dictionary:
	var p: Player = Game.player
	var mz: Vector3 = p.cam.global_position
	if p.held_node:
		var m := p.held_node.get_node_or_null("muzzle")
		if m:
			mz = m.global_position
	return {"id": Game.held_id, "origin": p.cam.global_position, "dir": -p.cam.global_basis.z.normalized(), "muzzle": mz, "node": p.held_node, "ctrl": null, "two": true}


func _process(dt: float) -> void:
	_cd -= dt
	for k in _body_cd.keys():
		_body_cd[k] -= dt
	_update_nades(dt)
	var p: Player = Game.player
	if p == null:
		return
	if _reload_t > 0.0:
		_reload_t -= dt
		if _reload_t <= 0.0 and DATA.has(_reload_id):
			ammo[_reload_id] = DATA[_reload_id].get("mag", 0)
			Sfx.play("reload", 1.3)
	if Game.in_menu:
		return
	_update_pickups(dt)
	if p.xr:
		_vr_punches(dt, p)
		return
	# --- PC
	if not DATA.has(Game.held_id):
		_trigger_prev = false
		return
	var d := _data()
	var pressed := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if (Game.hover != null and is_instance_valid(Game.hover)) or p.locked or (Game.robo and Game.robo.active):
		pressed = false
	var just := pressed and not _trigger_prev
	_trigger_prev = pressed
	if pressed and (just or d.get("auto", false)):
		use()


## PC: usa el arma de la mano.
func use() -> void:
	if _cd > 0.0 or not DATA.has(Game.held_id):
		return
	var d := _data()
	_cd = d["rate"]
	var src := _desktop_src()
	match d["type"]:
		"gun": _fire(d, src)
		"melee": _desktop_melee(d)
		"taser": _taser(d, src)
		"throw": _desktop_throw()


## VR: lo llama agarre.gd cada fotograma para el arma empuñada.
func vr_trigger(item: ArmaFisica, ctrl: XRController3D, pressed: bool, just: bool, two: bool) -> void:
	var d: Dictionary = DATA[item.id]
	if Game.hover != null and is_instance_valid(Game.hover) and ctrl == Game.player.rc:
		return
	if d["type"] == "throw":
		if just and not item.armed:
			item.armed = true
			item.fuse = 3.0
			Sfx.play("empty", 0.6)
			Game.say("¡Anilla fuera! Lánzala soltando el grip (3 s)")
		return
	if d["type"] == "melee" or not pressed:
		return
	if not (just or d.get("auto", false)):
		return
	var key := item.get_instance_id()
	if _body_cd.get(key, 0.0) > 0.0:
		return
	_body_cd[key] = d["rate"]
	var src := {"id": item.id, "origin": item.muzzle(), "dir": item.forward(), "muzzle": item.muzzle(), "node": item.model, "ctrl": ctrl, "two": two or not item.two_hand}
	if d["type"] == "taser":
		_taser(d, src)
	else:
		_fire(d, src)


# ---------------------------------------------------------------- disparo

func _fire(d: Dictionary, src: Dictionary) -> void:
	var id: String = src["id"]
	if _reload_t > 0.0 and _reload_id == id:
		return
	var a: int = ammo.get(id, d["mag"])
	if a <= 0:
		Sfx.play("empty")
		reload(id)
		return
	ammo[id] = a - 1
	var spread: float = d["spread"] * maxf(0.2, _aim_mult())
	if not src["two"]:
		spread = maxf(spread, 0.02) * Agarre.ONE_HAND_SPREAD
	var mz: Vector3 = src["muzzle"]
	# Impactos agrupados por objetivo (por identidad: los diccionarios cambian al recibir daño)
	var hits: Array = []
	for k in d["pellets"]:
		var dir: Vector3 = (src["dir"] + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * spread).normalized()
		var h := _ray(src["origin"], dir, d["range"])
		_tracer(mz, h["pos"], Color(1, 0.85, 0.4))
		_spark(h["pos"], Color(1, 0.6, 0.2))
		if h["kind"] != "none" and h["kind"] != "world":
			var found := false
			for e in hits:
				if is_same(e[0]["ref"], h["ref"]):
					e[1] += 1
					e[2] = e[2] or h.get("head", false)
					found = true
					break
			if not found:
				hits.append([h, 1, h.get("head", false)])
	# El ruido va antes que el daño: si un policía oye el disparo, también "ve" el crimen
	var quiet: bool = silenced.get(id, false)
	_gunfire_noise(quiet)
	for e in hits:
		var n: int = e[1]
		var gore: bool = d.get("gore", false) and (d["pellets"] == 1 or n >= 6)
		var amount: float = d["dmg"] * n
		var hh: Dictionary = e[0]
		if e[2] and (hh["kind"] == "ped" or hh["kind"] == "cop"):
			amount = head_damage(hh["ref"], amount)
		_on_hit(hh, "gun", amount, src["dir"], gore)
	if not quiet:
		_flash(mz)
	Sfx.play(d["snd"], randf_range(0.95, 1.05), -14.0 if quiet else 0.0)
	_recoil(src["node"], 0.05 if d["pellets"] > 1 or d["snd"] == "magnum" else 0.025)
	_haptic(src["ctrl"], 0.9 if d["pellets"] > 1 else 0.6, 0.06)
	if ammo[id] == 0:
		reload(id)


func _taser(d: Dictionary, src: Dictionary) -> void:
	var h := _ray(src["origin"], src["dir"], d["range"])
	_tracer(src["muzzle"], h["pos"], Color(0.4, 0.7, 1))
	Sfx.play("zap")
	_haptic(src["ctrl"], 0.4, 0.2)
	if h["kind"] != "none" and h["kind"] != "world":
		_on_hit(h, "taser", d["dmg"], src["dir"], false)


func _desktop_melee(d: Dictionary) -> void:
	Sfx.play("swing", randf_range(0.9, 1.2))
	var p: Player = Game.player
	if p.held_node:
		var tw := p.held_node.create_tween()
		tw.tween_property(p.held_node, "rotation:x", -1.3, 0.1)
		tw.tween_property(p.held_node, "rotation:x", 0.0, 0.2)
	var best = _front_target(d["reach"])
	if best:
		_hit_feedback(best["base"] + Vector3(0, 1.1, 0), null)
		_melee_hit(best, d, _flat_forward())


func _flat_forward() -> Vector3:
	var fwd: Vector3 = -Game.player.cam.global_basis.z
	fwd.y = 0.0
	return fwd.normalized()


func _front_target(reach: float):
	var o: Vector3 = Game.player.cam.global_position
	var fwd := _flat_forward()
	var best = null
	var bd := reach
	for c in _candidates():
		if c["kind"] == "target" or c["kind"] == "car" or c["kind"] == "mil":
			continue
		var to: Vector3 = c["base"] + Vector3(0, 1.0, 0) - o
		to.y = 0.0
		if to.length() < bd and fwd.dot(to.normalized()) > 0.5:
			bd = to.length()
			best = c
	return best


## Arma blanca: el daño se multiplica por la fuerza (esteroides). Con mucha fuerza, desmiembra y lanza.
func _melee_hit(c: Dictionary, d: Dictionary, dir: Vector3) -> void:
	var s: float = Game.effects.strength()
	var gore: bool = d.get("gore", false) or s >= 9.0
	_on_hit(c, "melee", d["dmg"] * s, dir, gore, 0.0 if s < 3.0 else minf(s * 0.8, 12.0))


## VR: golpe con un arma blanca empuñada (lo llama agarre.gd con la punta anterior y la actual).
func vr_melee(item: ArmaFisica, prev_tip: Vector3, tip: Vector3, dt: float) -> void:
	var key := item.get_instance_id()
	if dt <= 0.0 or _body_cd.get(key, 0.0) > 0.0:
		return
	if (tip - prev_tip).length() / dt < 2.5:
		return
	for c in _candidates():
		if c["kind"] == "target" or c["kind"] == "car" or c["kind"] == "mil":
			continue
		var base: Vector3 = c["base"]
		var pts := Geometry3D.get_closest_points_between_segments(prev_tip, tip, base + Vector3(0, 0.3, 0), base + Vector3(0, 1.8, 0))
		if pts[0].distance_to(pts[1]) < 0.35:
			_body_cd[key] = DATA[item.id]["rate"]
			Sfx.play("swing")
			_hit_feedback(pts[1], item.hand)
			_melee_hit(c, DATA[item.id], (tip - prev_tip).normalized())
			return


func _hit_feedback(at: Vector3, ctrl) -> void:
	Sfx.play("thud")
	_spark(at, Color(1, 1, 1))
	_haptic(ctrl, 0.8, 0.1)


# ---------------------------------------------------------------- puñetazos

## VR: puño cerrado (grip sin agarrar nada) + golpe rápido contra alguien. Con las dos manos.
func _vr_punches(dt: float, p: Player) -> void:
	var hands := [p.lc, p.rc]
	for k in 2:
		var ctrl: XRController3D = hands[k]
		_fist_cd[k] -= dt
		var pos := ctrl.global_position
		var prev: Vector3 = _fist_prev[k]
		_fist_prev[k] = pos
		if prev == Vector3.INF or dt <= 0.0:
			continue
		if Game.hands and not Game.hands.is_free(ctrl):
			continue
		if k == 1 and Game.held_id != "":
			continue
		if not ctrl.is_button_pressed("grip_click") or _fist_cd[k] > 0.0:
			continue
		var v := (pos - prev) / dt
		if v.length() < PUNCH_SPEED:
			continue
		for c in _candidates():
			if c["kind"] == "target" or c["kind"] == "car" or c["kind"] == "mil":
				continue
			var base: Vector3 = c["base"]
			# Tumbados: el cuerpo está pegado al suelo
			var lying: bool = c["ref"].get("down", 0.0) > 0.0
			var lo := base + Vector3(0, 0.5, 0)
			var hi := base + Vector3(0, 1.8, 0)
			if lying:
				var rn: Node3D = c["ref"]["g"] if c["kind"] == "ped" else c["ref"]["model"]
				lo = base + Vector3(0, 0.15, 0)
				hi = lo + rn.global_basis.y.normalized() * 1.6
			var pts := Geometry3D.get_closest_points_between_segments(prev, pos, lo, hi)
			if pts[0].distance_to(pts[1]) < (0.45 if lying else 0.32):
				_fist_cd[k] = 0.35
				_punch(c, v.normalized(), v.length() / PUNCH_SPEED)
				ctrl.trigger_haptic_pulse("haptic", 0.0, 1.0, 0.12, 0.0)
				return


## PC: clic con la mano vacía = puñetazo al que tengas delante.
func desktop_punch() -> void:
	if _cd > 0.0:
		return
	_cd = 0.4
	Sfx.play("swing", 1.3)
	var best = _front_target(1.4)
	if best:
		_punch(best, _flat_forward(), 1.2)


func _punch(c: Dictionary, dir: Vector3, force: float) -> void:
	var s: float = Game.effects.strength()
	Sfx.play("punch", randf_range(0.9, 1.1))
	_spark(c["base"] + Vector3(0, 1.3, 0), Color(1, 1, 1))
	dir.y = 0.0
	var launch := 0.0 if s < 3.0 else minf(s * 0.9 * clampf(force, 0.8, 2.0), 14.0)
	# Pegar a alguien que ya está en el suelo hace más daño: a puñetazos también se mata
	var ground := 1.5 if c.has("ref") and c["ref"] is Dictionary and c["ref"].get("down", 0.0) > 0.0 else 1.0
	_on_hit(c, "punch", FIST_DMG * s * clampf(force, 0.8, 2.0) * ground, dir.normalized(), s >= 9.0, launch)
	if s >= 3.0:
		Game.say("¡PUÑETAZO DE BESTIA! Sale volando %d metros" % int(launch))


# ---------------------------------------------------------------- granadas

func _desktop_throw() -> void:
	var p: Player = Game.player
	var from: Vector3 = p.cam.global_position + (-p.cam.global_basis.z) * 0.4
	var n := model("granada")
	add_child(n)
	n.global_position = from
	_nades.append({"node": n, "vel": -p.cam.global_basis.z * 11.0 + Vector3(0, 3.0, 0), "t": 0.0})
	p.drop(true)
	Sfx.play("swing")
	Game.say("¡Granada lanzada! Explota en 2 segundos")


func _update_nades(dt: float) -> void:
	for g in _nades.duplicate():
		var n: Node3D = g["node"]
		g["t"] += dt
		g["vel"].y -= 9.8 * dt
		var step: Vector3 = g["vel"] * dt
		var q := PhysicsRayQueryParameters3D.create(n.global_position, n.global_position + step, 1)
		var hit := get_world_3d().direct_space_state.intersect_ray(q)
		if hit:
			n.global_position = hit.position + hit.normal * 0.05
			g["vel"] = g["vel"].bounce(hit.normal) * 0.4
			if g["vel"].length() > 1.0:
				Sfx.play("tick", 0.6)
		else:
			n.global_position += step
		if g["t"] >= 2.2:
			_nades.erase(g)
			explode(n.global_position)
			n.queue_free()


## Granada física (VR): explota donde esté, aunque la lleves en la mano.
func explode_grenade(a: ArmaFisica) -> void:
	var at := a.global_position
	if Game.hands:
		for h in Game.hands.hands:
			if h["item"] == a:
				h["item"] = null
				h["role"] = ""
	a.queue_free()
	explode(at)


## Explosión: daña a gente, coches, militares y al jugador. power 1 = granada.
func explode(at: Vector3, power := 1.0, radius := 5.0) -> void:
	explosions += 1
	Sfx.play("boom")
	_haptic(Game.player.rc if Game.player.xr else null, 1.0, 0.4)
	var ball := B.sphere(self, 0.5, Vector3.ZERO, B.unlit(Color(1, 0.6, 0.15), 0.8).duplicate())
	ball.global_position = at
	var light := OmniLight3D.new()
	light.light_color = Color(1, 0.6, 0.2)
	light.light_energy = 10.0
	light.omni_range = 14.0 * power
	add_child(light)
	light.global_position = at + Vector3(0, 0.5, 0)
	var tw := create_tween()
	tw.tween_property(ball, "scale", Vector3.ONE * 8.0 * power, 0.35)
	tw.parallel().tween_property(light, "light_energy", 0.0, 0.5)
	tw.tween_callback(ball.queue_free)
	tw.tween_callback(light.queue_free)
	for c in _candidates():
		var dist: float = c["base"].distance_to(at)
		if dist < radius:
			var away: Vector3 = (c["base"] - at).normalized()
			var k := 1.0 - dist / radius
			_on_hit(c, "boom", (250.0 * k + 20.0) * power, away, dist < radius * 0.6, 4.0 * k)
	var pd: float = Game.player.global_position.distance_to(at)
	if pd < radius:
		Game.hurt(90.0 * (1.0 - pd / radius) * power, at)
	if npcs:
		npcs.gunfire(at, false)


# ---------------------------------------------------------------- impactos

## Todo lo que se puede alcanzar. base = posición de los pies (o el centro para coches/militares).
func _candidates() -> Array:
	var out := []
	if npcs:
		for p in npcs.peds:
			if not p["dead"]:
				out.append({"kind": "ped", "ref": p, "base": p["g"].global_position})
		for c in npcs.cops:
			if not c["dead"]:
				out.append({"kind": "cop", "ref": c, "base": c["body"].global_position})
	for t in info.get("targets", []):
		if t["up"]:
			out.append({"kind": "target", "ref": t, "base": t["node"].global_position - Vector3(0, 1.0, 0)})
	if Game.traffic:
		for car in Game.traffic.cars:
			if not car["wreck"]:
				out.append({"kind": "car", "ref": car, "base": car["f"].global_position})
	if Game.military:
		for m in Game.military.units:
			if not m["dead"]:
				out.append({"kind": "mil", "ref": m, "base": m["node"].global_position})
	return out


## Tiro en la cabeza: mata en el acto a quien no lleve casco (SWAT y soldados lo llevan:
## a ellos solo les hace un 50 % más).
const HEAD_FROM := 1.48
const HELMETS := ["swat", "soldado"]
var headshots := 0


func head_damage(ref: Dictionary, amount: float) -> float:
	headshots += 1
	if HELMETS.has(ref.get("cls", "")):
		Game.say("¡Tiro en la cabeza! El casco aguanta")
		return amount * 1.5
	Game.say("¡Tiro en la cabeza!")
	return maxf(amount, ref["hp"] + 1.0)


func _ray(o: Vector3, dir: Vector3, max_d: float) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(o, o + dir * max_d, 1)
	q.exclude = [Game.player.body.get_rid()]
	var w := get_world_3d().direct_space_state.intersect_ray(q)
	var best_t := max_d
	var res := {"pos": o + dir * max_d, "kind": "none", "ref": null}
	if w:
		best_t = o.distance_to(w.position)
		res = {"pos": w.position, "kind": "world", "ref": null}
	var e := o + dir * best_t
	var head := false
	for c in _candidates():
		var base: Vector3 = c["base"]
		var t := -1.0
		match c["kind"]:
			"target":
				var center := base + Vector3(0, 1.0, 0)
				var cp := Geometry3D.get_closest_point_to_segment(center, o, e)
				if cp.distance_to(center) < 0.32:
					t = o.distance_to(cp)
			"car":
				var cp := Geometry3D.get_closest_point_to_segment(base + Vector3(0, 0.8, 0), o, e)
				if cp.distance_to(base + Vector3(0, 0.8, 0)) < 1.3:
					t = o.distance_to(cp)
			"mil":
				var r: float = c["ref"]["radius"]
				var cp := Geometry3D.get_closest_point_to_segment(base, o, e)
				if cp.distance_to(base) < r:
					t = o.distance_to(cp)
			_:
				var top := 0.5 if c["ref"]["down"] > 0.0 or c["ref"].get("seated", false) else 1.8
				var pts := Geometry3D.get_closest_points_between_segments(o, e, base + Vector3(0, 0.1, 0), base + Vector3(0, top, 0))
				if pts[0].distance_to(pts[1]) < (0.4 if top < 1.0 else 0.3):
					t = o.distance_to(pts[0])
					# De pie, la cabeza va de 1,48 m hacia arriba
					head = top > 1.0 and pts[1].y - base.y > HEAD_FROM
		if t >= 0.0 and t < best_t:
			best_t = t
			res = {"pos": o + dir * t, "kind": c["kind"], "ref": c["ref"], "base": base, "head": head}
		head = false
	return res


func _on_hit(h: Dictionary, wtype: String, amount: float, dir: Vector3, gore := false, launch := 0.0) -> void:
	match h["kind"]:
		"target":
			_target_down(h["ref"])
		"ped", "cop":
			npcs.damage(h["kind"], h["ref"], amount, wtype, dir, gore, launch)
		"car":
			Game.traffic.damage_car(h["ref"], amount, wtype)
		"mil":
			Game.military.damage(h["ref"], amount, wtype)


func _target_down(t: Dictionary) -> void:
	t["up"] = false
	range_hits += 1
	Sfx.play("ding", randf_range(0.95, 1.1))
	if Game.tutorial_armory:
		Game.tutorial_armory.event("diana")
	var n: Node3D = t.get("pivot", t["node"])
	var tw := n.create_tween()
	tw.tween_property(n, "rotation:x", -PI / 2, 0.15)
	tw.tween_interval(2.0)
	tw.tween_property(n, "rotation:x", 0.0, 0.25)
	tw.tween_callback(func() -> void: t["up"] = true)
	if info.has("range_label"):
		info["range_label"].text = "GALERÍA DE TIRO\nDianas: %d" % range_hits


## Los disparos se oyen (salvo en la galería). Con silenciador, solo muy cerca.
func _gunfire_noise(quiet: bool) -> void:
	if npcs:
		npcs.gunfire(Game.player.global_position, quiet, in_armory(Game.player.global_position))


# ---------------------------------------------------------------- armas en el suelo

## Arma tirada (de alguien que ha muerto). VR: arma física, se coge por la empuñadura.
## PC: apuntar y pulsar.
const PICKUP_LIFE := 600.0


func spawn_pickup(id: String, at: Vector3) -> void:
	var a := ArmaFisica.make(id)
	add_child(a)
	a.global_position = Vector3(at.x, 0.25, at.z)
	a.rotation = Vector3(0, randf() * TAU, PI / 2)
	var pk := {"node": a, "id": id, "t": PICKUP_LIFE}
	var length: float = DATA[id]["len"]
	var btn := Btn3D.make(a, Vector3(0.35, 0.3, maxf(length, 0.3) + 0.1), Vector3(0, 0, -length / 2.0), "", Color.TRANSPARENT, func() -> void: take_pickup(pk), "Coger %s" % DATA[id]["name"])
	btn.top_level = false
	pickups.append(pk)


## Compra en VR: el arma aparece flotando delante de ti para que la cojas de la empuñadura.
func spawn_display(id: String) -> ArmaFisica:
	var p: Player = Game.player
	var a := ArmaFisica.make(id)
	add_child(a)
	var fwd: Vector3 = -p.cam.global_basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var at: Vector3 = p.cam.global_position + fwd * 0.45 + Vector3(0, -0.35, 0) + p.cam.global_basis.x * 0.15
	a.display_at(Transform3D(Basis.looking_at(fwd, Vector3.UP), at))
	return a


func take_pickup(pk: Dictionary) -> void:
	if not pickups.has(pk):
		return
	var a = pk["node"]
	pickups.erase(pk)
	var id: String = pk["id"]
	ammo[id] = DATA[id].get("mag", 0)
	if is_instance_valid(a):
		a.queue_free()
	Game.player.give(id)
	Sfx.play("reload")
	Game.say("Coges %s · G para guardarla, 1-4 para sacarla" % DATA[id]["name"])


func _update_pickups(dt: float) -> void:
	for pk in pickups.duplicate():
		pk["t"] -= dt
		var a = pk["node"]
		var gone: bool = not is_instance_valid(a) or a.state != "free"
		if gone:
			# En VR la ha cogido una mano: ya no es un arma del suelo
			pickups.erase(pk)
			if is_instance_valid(a):
				ammo[pk["id"]] = DATA[pk["id"]].get("mag", 0)
				for c in a.get_children():
					if c is Btn3D:
						c.queue_free()
			continue
		# Las armas del suelo duran mucho y nunca desaparecen si estás cerca
		if pk["t"] <= 0.0 and a.global_position.distance_to(Game.player.global_position) > 12.0:
			pickups.erase(pk)
			a.queue_free()


# ---------------------------------------------------------------- efectos

func enemy_tracer(from: Vector3, to: Vector3) -> void:
	_tracer(from, to, Color(1, 0.4, 0.3))
	_flash(from)


func _tracer(from: Vector3, to: Vector3, col: Color) -> void:
	var length := from.distance_to(to)
	if length < 0.05:
		return
	var t := MeshInstance3D.new()
	t.mesh = _tracer_mesh
	t.material_override = B.unlit(col, 0.7)
	t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(t)
	t.global_position = (from + to) / 2.0
	t.look_at(to, Vector3.UP if absf((to - from).normalized().y) < 0.99 else Vector3.RIGHT)
	t.scale = Vector3(1, 1, length)
	get_tree().create_timer(0.05).timeout.connect(t.queue_free)


func _spark(at: Vector3, col: Color) -> void:
	var s := B.sphere(self, 0.04, Vector3.ZERO, B.unlit(col, 0.9))
	s.global_position = at
	get_tree().create_timer(0.12).timeout.connect(s.queue_free)


func _flash(at: Vector3) -> void:
	var l := OmniLight3D.new()
	l.light_color = Color(1, 0.8, 0.4)
	l.light_energy = 3.0
	l.omni_range = 4.0
	add_child(l)
	l.global_position = at
	var s := B.sphere(self, 0.05, Vector3.ZERO, B.unlit(Color(1, 0.9, 0.5), 0.9))
	s.global_position = at
	get_tree().create_timer(0.05).timeout.connect(l.queue_free)
	get_tree().create_timer(0.05).timeout.connect(s.queue_free)


func _recoil(n, kick: float) -> void:
	if n == null or not is_instance_valid(n):
		return
	var tw: Tween = n.create_tween()
	tw.tween_property(n, "position:z", kick, 0.04)
	tw.parallel().tween_property(n, "rotation:x", kick * 4.0, 0.04)
	tw.tween_property(n, "position:z", 0.0, 0.1)
	tw.parallel().tween_property(n, "rotation:x", 0.0, 0.1)


func _haptic(ctrl, amp: float, secs: float) -> void:
	if ctrl != null and Game.player.xr:
		ctrl.trigger_haptic_pulse("haptic", 0.0, amp, secs, 0.0)
