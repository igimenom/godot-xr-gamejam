class_name Heists
extends Node3D
## Atracos a la CAJA FUERTE del banco y de cada casino. Hay dos formas de abrirla:
##  1) CONTRASEÑA: amenaza a un cajero apuntándole con un arma de fuego (4 s sin dejar de apuntar).
##     Te dice la combinación; márcala en el teclado de la caja fuerte y pulsa OK.
##     Si nadie te ve (ni policía ni guardias), es un atraco en SIGILO: no viene la policía.
##     3 combinaciones mal = salta la alarma.
##  2) C4 (se compra en la sala de atracos, al fondo de la Armería): con el C4 en la mano pulsa
##     PONER C4 en la caja fuerte. Explota a los 5 s y la abre... pero suena la alarma.
## Con un PLAN comprado en la sala de atracos: +50 % de dinero y la policía tarda más en reaccionar.

const AIM_TIME := 4.0
const AIM_DIST := 9.0
const COOLDOWN := 300.0
const C4_FUSE := 5.0
const MAX_FAILS := 3

var info: Dictionary
var progress := 0.0
var current = null
var done := 0
var codes_given := 0
var _label: Label3D


func _ready() -> void:
	_label = B.label(self, "", Vector3.ZERO, 64, Color(1, 0.3, 0.2), 0.004, 10)
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.no_depth_test = true
	_label.render_priority = 121
	_label.visible = false
	for h in info.get("heists", []):
		_new_code(h)
		h["entry"] = ""
		h["fails"] = 0
		h["code_known"] = false
		h["c4_t"] = -1.0
		if h.has("safe_parent"):
			_build_safe(h)


func _new_code(h: Dictionary) -> void:
	h["code"] = "%04d" % randi_range(0, 9999)


# ---------------------------------------------------------------- caja fuerte

func _build_safe(h: Dictionary) -> void:
	var s := Node3D.new()
	s.position = h["safe_pos"]
	s.rotation.y = h.get("safe_yaw", 0.0)
	h["safe_parent"].add_child(s)
	h["safe"] = s
	var steel := B.tex("metal", Color(0.35, 0.37, 0.4), 1.0, 0.6, 0.4)
	B.box(s, Vector3(0.9, 1.1, 0.7), Vector3(0, 0.55, 0), steel, true)
	var door := Node3D.new()
	door.position = Vector3(-0.42, 0, 0.36)
	s.add_child(door)
	B.box(door, Vector3(0.84, 1.0, 0.05), Vector3(0.42, 0.55, 0), B.mat(Color(0.25, 0.27, 0.3), 0.0, 0.9, 0.3))
	var dial := B.cyl(door, 0.09, 0.09, 0.04, Vector3(0.42, 0.6, 0.04), B.mat(Color(0.8, 0.75, 0.5), 0.2, 1.0, 0.2), 16)
	dial.rotation.x = PI / 2
	h["door"] = door
	# Fajos de dinero dentro (se ven al abrirla)
	for k in 6:
		B.box(s, Vector3(0.16, 0.05, 0.08), Vector3(-0.2 + (k % 3) * 0.2, 0.25 + (k / 3) * 0.08, 0.05), B.mat(Color(0.35, 0.65, 0.3)))
	B.label(s, "CAJA FUERTE", Vector3(0, 1.72, 0.3), 48, Color(1, 0.85, 0.4), 0.004, 8)
	# Teclado encima: pantalla, 0-9, borrar y OK
	var pad := Node3D.new()
	pad.position = Vector3(-0.1, 1.12, 0.05)
	s.add_child(pad)
	B.box(pad, Vector3(0.36, 0.02, 0.46), Vector3(0, 0.0, 0), B.mat(Color(0.08, 0.08, 0.1)))
	var screen := B.label(pad, "____", Vector3(0, 0.03, -0.19), 64, Color(0.3, 1, 0.4), 0.0025, 4)
	screen.rotation.x = -PI / 2
	h["screen"] = screen
	var keys := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "B", "0", "OK"]
	for i in keys.size():
		var k: String = keys[i]
		var col := Color(0.25, 0.25, 0.3)
		if k == "OK":
			col = Color(0.1, 0.55, 0.2)
		elif k == "B":
			col = Color(0.55, 0.15, 0.1)
		var pos := Vector3(-0.11 + (i % 3) * 0.11, 0.02, -0.09 + (i / 3) * 0.09)
		Btn3D.make(pad, Vector3(0.09, 0.03, 0.075), pos, "←" if k == "B" else k, col, func() -> void: _key(h, k),
			"Borrar" if k == "B" else ("Comprobar la combinación" if k == "OK" else "Marcar %s" % k))
	# Botón del C4 encima, a la derecha del teclado (sin nada delante de la puerta)
	var c4b := Btn3D.make(s, Vector3(0.2, 0.04, 0.3), Vector3(0.32, 1.13, 0.05), "PONER C4", Color(0.75, 0.35, 0.05), func() -> void: _plant_c4(h),
		"Pegar el C4 a la caja fuerte (necesitas llevarlo en la mano)")
	c4b.label.rotation.y = PI / 2


func _key(h: Dictionary, k: String) -> void:
	if h.get("open", false) or Game.time < h["cd"]:
		Game.say("La caja fuerte está vacía. Vuelve más tarde")
		return
	match k:
		"B":
			h["entry"] = ""
		"OK":
			_check_code(h)
		_:
			if h["entry"].length() < 4:
				h["entry"] += k
	Sfx.play("click", 1.4)
	h["screen"].text = (h["entry"] + "____").substr(0, 4)


func _check_code(h: Dictionary) -> void:
	if h["entry"] == h["code"]:
		Sfx.play("ding", 1.2)
		_open(h, false)
		return
	h["fails"] += 1
	h["entry"] = ""
	Sfx.play("deny")
	if h["fails"] >= MAX_FAILS:
		h["fails"] = 0
		_alarm(h, "¡Combinación incorrecta 3 veces: SALTA LA ALARMA!")
	else:
		Game.say("Combinación incorrecta (%d/%d)" % [h["fails"], MAX_FAILS])


func _plant_c4(h: Dictionary) -> void:
	if h.get("open", false) or Game.time < h["cd"]:
		Game.say("La caja fuerte está vacía. Vuelve más tarde")
		return
	if h["c4_t"] >= 0.0:
		return
	if Game.held_id != "c4":
		Sfx.play("deny")
		Game.say("Necesitas C4 en la mano. Se compra en la sala de atracos, al fondo de la Armería")
		return
	Game.player.drop(true)
	h["c4_t"] = C4_FUSE
	var c4 := Shop.model("c4")
	h["safe"].add_child(c4)
	c4.position = Vector3(0.2, 0.6, 0.4)
	c4.rotation.x = PI / 2
	h["c4_node"] = c4
	Sfx.play("reload", 0.6)
	Game.say("C4 colocado. ¡APÁRTATE! Explota en %d segundos" % int(C4_FUSE))


## Abre la caja fuerte y te llevas el dinero. loud = con C4 (salta la alarma).
func _open(h: Dictionary, loud: bool) -> void:
	h["open"] = true
	h["cd"] = Game.time + COOLDOWN
	h["entry"] = ""
	h["screen"].text = "OPEN"
	done += 1
	var tw: Tween = h["door"].create_tween()
	tw.tween_property(h["door"], "rotation:y", -1.9, 0.8)
	var plan: bool = Game.plans.get(h["kind"], false)
	var v := randi_range(h["money"][0], h["money"][1])
	if plan:
		v = int(v * 1.5)
		Game.plans.erase(h["kind"])
	Game.add_money(v)
	Sfx.play("cash")
	if loud:
		_alarm(h, "¡Caja fuerte de %s reventada: +$%d!" % [h["name"], v])
	elif Game.npcs and Game.npcs.witnessed():
		_alarm(h, "Abres la caja fuerte de %s (+$%d)... ¡pero te han visto!" % [h["name"], v])
	else:
		Game.say("Atraco en SIGILO a %s: +$%d. Nadie se ha enterado" % [h["name"], v])
	if Game.npcs:
		Game.npcs._react = 8.0 if plan else 2.0
	# Se vuelve a cerrar más tarde, con otra combinación
	get_tree().create_timer(COOLDOWN).timeout.connect(func() -> void:
		h["open"] = false
		h["code_known"] = false
		_new_code(h)
		h["screen"].text = "____"
		h["door"].rotation.y = 0.0)


func _alarm(h: Dictionary, msg: String) -> void:
	Sfx.play("alarm")
	Game.add_wanted(h["stars"])
	if Game.npcs:
		for p in Game.npcs.peds:
			if p["guard"] and not p["dead"]:
				p["hostile"] = true
	Game.say("%s · SALTA LA ALARMA ★ +%d" % [msg, h["stars"]])


# ---------------------------------------------------------------- amenazar al cajero

## Rayo de apuntado del arma que llevas (VR: el cañón; PC: la vista).
func _aim_ray() -> Array:
	var p: Player = Game.player
	if p.xr and Game.hands:
		var ws: Array = Game.hands.held_weapons()
		for a in ws:
			if Weapons.DATA[a.id]["type"] == "gun":
				return [a.muzzle(), a.forward()]
		return []
	if not Game.held_is_weapon() or Weapons.DATA[Game.held_id]["type"] != "gun":
		return []
	return [p.cam.global_position, -p.cam.global_basis.z]


func _teller_aimed(h: Dictionary, ray: Array):
	for t in h["tellers"]:
		if not is_instance_valid(t) or t.get_meta("dead", false):
			continue
		var center: Vector3 = t.global_position + Vector3(0, 1.2, 0)
		var to: Vector3 = center - ray[0]
		if to.length() > AIM_DIST:
			continue
		var cp := Geometry3D.get_closest_point_to_segment(center, ray[0], ray[0] + ray[1] * AIM_DIST)
		if cp.distance_to(center) < 0.6:
			return t
	return null


func _process(dt: float) -> void:
	if Game.in_menu or Game.player == null:
		return
	_update_c4(dt)
	var ray := _aim_ray()
	var target = null
	var heist = null
	if not ray.is_empty():
		for h in info.get("heists", []):
			if Game.time < h["cd"] or h["code_known"]:
				continue
			var lp: Vector3 = h["zone"].to_local(Game.player.global_position)
			var half: Vector3 = h["half"]
			if absf(lp.x) > half.x or absf(lp.z) > half.z:
				continue
			target = _teller_aimed(h, ray)
			if target != null:
				heist = h
				break
	if target == null:
		if progress > 0.0:
			progress = maxf(0.0, progress - dt * 0.5)
			if progress == 0.0:
				_label.visible = false
				current = null
		return
	if current != heist:
		current = heist
		progress = 0.0
		Game.say("«¡Las manos donde pueda verlas! ¡La combinación de la caja fuerte!» Sigue apuntando...")
		# Amenazar es un delito: solo cuenta si te ve la policía o un guardia
		if Game.npcs:
			Game.npcs.crime(1, "Amenazas al cajero")
	progress += dt / AIM_TIME
	_label.visible = true
	_label.global_position = target.global_position + Vector3(0, 2.2, 0)
	_label.text = "AMENAZANDO %d%%" % int(progress * 100)
	for a in target.get_meta("arms"):
		if is_instance_valid(a) and a.get_parent() == target:
			a.rotation.x = -2.9
	if progress >= 1.0:
		progress = 0.0
		current = null
		_label.visible = false
		heist["code_known"] = true
		codes_given += 1
		Sfx.play("deny", 0.8)
		Game.say("Cajero: «¡No dispare! La combinación es %s»  · Márcala en la CAJA FUERTE" % heist["code"])


func _update_c4(dt: float) -> void:
	for h in info.get("heists", []):
		if h["c4_t"] < 0.0:
			continue
		var prev: float = h["c4_t"]
		h["c4_t"] -= dt
		if int(prev) != int(maxf(h["c4_t"], 0.0)):
			Sfx.play("click", 2.0)
		if h["c4_t"] <= 0.0:
			h["c4_t"] = -1.0
			if h.has("c4_node") and is_instance_valid(h["c4_node"]):
				h["c4_node"].queue_free()
			Game.weapons.explode(h["safe"].to_global(Vector3(0, 0.6, 0.5)), 1.2, 4.0)
			_open(h, true)


## Atajo para las pruebas: la combinación que te daría el cajero.
func code_of(h: Dictionary) -> String:
	return h["code"]
