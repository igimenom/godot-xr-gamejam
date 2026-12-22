class_name Club
extends Node3D
## Lanzar billetes a las bailarinas de La Casa Roja.
## Compra un "Fajo de billetes" en la barra (10 billetes por $50).
## Pico 4: gatillo derecho, o haz el gesto de lanzar con la mano derecha. PC: clic.
## Si un billete le llega a una bailarina, baila más rápido y te da las gracias.

const THROW_SPEED := 2.6

var info: Dictionary
var bills_in_air := []
var tips := 0
var _trigger_prev := false
var _prev_hand := Vector3.INF
var _throw_cd := 0.0
var _mesh := BoxMesh.new()


func _ready() -> void:
	_mesh.size = Vector3(0.12, 0.003, 0.06)


func _process(dt: float) -> void:
	_throw_cd -= dt
	_update_bills(dt)
	for d in info.get("dancers", []):
		if d["happy"] > 0.0:
			d["happy"] -= dt
			if d["happy"] <= 0.0:
				d["label"].text = ""
	var p = Game.player
	if p == null or Game.in_menu or Game.held_id != "fajo":
		_trigger_prev = false
		_prev_hand = Vector3.INF
		return
	var pressed := false
	if p.xr:
		pressed = p.rc.is_button_pressed("trigger_click")
		# Velocidad de la mano RESPECTO A TU CUERPO (en el espacio del XROrigin): así andar,
		# esprintar o girar con el stick no cuenta como gesto y los billetes no se caen por el camino.
		var hp: Vector3 = p.origin.to_local(p.rc.global_position)
		if _prev_hand != Vector3.INF and dt > 0.0:
			var v: Vector3 = p.origin.global_basis * ((hp - _prev_hand) / dt)
			var fwd: Vector3 = -p.cam.global_basis.z
			if v.length() > THROW_SPEED and v.normalized().dot(fwd) > 0.6 and _throw_cd <= 0.0:
				throw_bill(v.normalized() * minf(v.length(), 6.0))
		_prev_hand = hp
	else:
		pressed = Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if Game.hover != null and is_instance_valid(Game.hover):
		pressed = false
	if pressed and not _trigger_prev:
		throw_bill()
	_trigger_prev = pressed


## Lanza un billete. vel vacío = hacia donde miras / apuntas.
func throw_bill(vel := Vector3.ZERO) -> void:
	if Game.bills <= 0 or _throw_cd > 0.0:
		return
	_throw_cd = 0.25
	var p: Player = Game.player
	var from: Vector3
	if p.xr:
		from = p.rc.global_position
		if vel == Vector3.ZERO:
			vel = -p.rc.global_basis.z * 4.5
	else:
		from = p.cam.global_position + (-p.cam.global_basis.z) * 0.4 - p.cam.global_basis.y * 0.15
		if vel == Vector3.ZERO:
			vel = -p.cam.global_basis.z * 5.0
	vel += Vector3(0, 1.2, 0)
	var m := MeshInstance3D.new()
	m.mesh = _mesh
	m.material_override = B.mat(Color(0.35, 0.7, 0.35), 0.3)
	add_child(m)
	m.global_position = from
	bills_in_air.append({"node": m, "vel": vel, "t": 0.0, "spin": randf_range(4.0, 9.0)})
	Game.bills -= 1
	Sfx.play("bill", randf_range(0.9, 1.2))
	if Game.bills <= 0:
		p.drop(true)
		Game.say("Te has quedado sin billetes. Compra otro fajo en la barra")


func _update_bills(dt: float) -> void:
	for b in bills_in_air.duplicate():
		var n: Node3D = b["node"]
		b["t"] += dt
		b["vel"].y -= 3.0 * dt
		b["vel"] *= 1.0 - 0.6 * dt
		n.global_position += b["vel"] * dt
		n.rotation += Vector3(b["spin"], b["spin"] * 0.7, 0) * dt
		var done: bool = n.global_position.y < 0.05 or b["t"] > 3.0
		for d in info.get("dancers", []):
			if d["g"] == null or not is_instance_valid(d["g"]) or d["g"].get_meta("dead", false):
				continue
			var dp: Vector3 = d["g"].global_position
			var flat := Vector2(n.global_position.x - dp.x, n.global_position.z - dp.z).length()
			if flat < 0.9 and n.global_position.y > dp.y and n.global_position.y < dp.y + 2.2:
				_tip(d)
				done = true
				break
		if done:
			bills_in_air.erase(b)
			n.queue_free()


func _tip(d: Dictionary) -> void:
	tips += 1
	d["tips"] += 1
	d["happy"] = 4.0
	Sfx.play("cash", 1.2, -4.0)
	var lines := ["♥ ¡Gracias, guapo!", "♥ ¡Así me gusta!", "♥ ¡Otro, otro!", "♥ ¡Qué generoso!"]
	d["label"].text = "♥ ¡Eres mi favorito! ♥" if d["tips"] % 5 == 0 else lines.pick_random()
