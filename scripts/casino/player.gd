class_name Player
extends Node
## Envoltorio del jugador de la plantilla (XROrigin3D + PlayerBody de XR Tools).
## El movimiento lo hacen MovementDirect / MovementTurn / MovimientoCasino.
## Aquí: posición, teletransporte, objeto en la mano, apuntar y botones del mando.
##
## Pico 4: stick izq. andar (clic = correr) · stick der. girar · gatillo der. láser para pulsar
## · índice para tocar botones · grip para coger · A saltar · B consumir lo que llevas
## · X robar · Y sobornar.

signal steal_requested
signal bribe_requested

var origin: XROrigin3D
var body: XRToolsPlayerBody
var cam: XRCamera3D
var lc: XRController3D
var rc: XRController3D
var pointer: Node3D
var start_xr: Node
var pitch := 0.0
var roll := 0.0
var locked := false
var held_node: Node3D
var hand_l: Node3D
var hand_r: Node3D
var wrist: Label3D
var vr_toast: Label3D
var vision_mat: ShaderMaterial
var _toast_t := 0.0
var _wrist_t := 0.0
var _consuming := false

var xr: bool:
	get:
		return start_xr != null and start_xr.is_xr_active()
var global_position: Vector3:
	get:
		return body.global_position
var yaw: float:
	get:
		return body.global_rotation.y


func setup(main: Node3D) -> void:
	origin = main.get_node("XROrigin3D")
	body = origin.get_node("PlayerBody")
	cam = origin.get_node("XRCamera3D")
	lc = origin.get_node("ManoIzquierda")
	rc = origin.get_node("ManoDerecha")
	pointer = rc.get_node("FunctionPointer")
	start_xr = main.get_node("StartXR")
	pointer.collide_with_areas = false
	pointer.show_laser = 1
	hand_r = Node3D.new()
	rc.add_child(hand_r)
	hand_r.position = Vector3(0, -0.02, -0.07)
	hand_l = Node3D.new()
	cam.add_child(hand_l)
	hand_l.position = Vector3(0.26, -0.26, -0.5)
	wrist = B.label(lc, "", Vector3(0, 0.06, 0.08), 40, Color.WHITE, 0.0012, 8)
	wrist.rotation.x = -1.0
	vr_toast = B.label(cam, "", Vector3(0, -0.22, -0.9), 40, Color(1, 0.9, 0.5), 0.0016, 10)
	vr_toast.no_depth_test = true
	vr_toast.width = 700.0
	vr_toast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
<<<<<<< HEAD
	vr_toast.visible = false
	# Los textos de interfaz se dibujan DESPUÉS de la esfera de efectos (prioridad 100),
	# así no se tiñen del color de la droga ni quedan con un contorno raro.
	for l in [wrist, vr_toast]:
		l.render_priority = 121
		l.outline_render_priority = 120
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	var sph := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.3
	sm.height = 0.6
	sph.mesh = sm
	vision_mat = ShaderMaterial.new()
	vision_mat.shader = load("res://shaders/vision.gdshader")
	vision_mat.render_priority = 100
	sph.material_override = vision_mat
	cam.add_child(sph)
	rc.button_pressed.connect(_on_rc)
	lc.button_pressed.connect(_on_lc)
	Game.toast.connect(_on_toast)


<<<<<<< HEAD
var _hand_scale := 1.0


## Esteroides: las manos crecen.
func set_hand_scale(s: float) -> void:
	if absf(s - _hand_scale) < 0.01:
		return
	_hand_scale = s
	for path in ["LeftHand", "RightHand"]:
		var ctrl: XRController3D = lc if path == "LeftHand" else rc
		var h := ctrl.get_node_or_null(path) as Node3D
		if h:
			h.scale = Vector3.ONE * s


=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
func teleport(p: Vector3, new_yaw: float) -> void:
	body.teleport(Transform3D(Basis(Vector3.UP, new_yaw), p))
	body.velocity = Vector3.ZERO


## Rayo de apuntado para el modo PC (en VR apunta el FunctionPointer de la plantilla).
func aim() -> Array:
	if xr:
		return [rc.global_position, -rc.global_basis.z]
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		return [cam.global_position, -cam.global_basis.z]
	var mp := cam.get_viewport().get_mouse_position()
	return [cam.project_ray_origin(mp), cam.project_ray_normal(mp)]


func _hand() -> Node3D:
	return hand_r if xr else hand_l


<<<<<<< HEAD
func _robbing() -> bool:
	return Game.robo != null and Game.robo.active


func _on_rc(n: String) -> void:
	if Game.in_menu:
		return
	if _robbing() and n == "trigger_click":
		Game.robo.press()
		return
	match n:
		"by_button":
			if Game.hands and not Game.hands.held_weapons().is_empty():
				Game.weapons.reload()
			else:
				consume()
		"primary_click": stash()
=======
func _on_rc(n: String) -> void:
	if Game.in_menu:
		return
	if n == "by_button":
		consume()
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2


func _on_lc(n: String) -> void:
	if Game.in_menu:
		return
<<<<<<< HEAD
	if _robbing() and n == "ax_button":
		Game.robo.press()
		return
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	match n:
		"ax_button": steal_requested.emit()
		"by_button": bribe_requested.emit()


func handle_input(e: InputEvent) -> void:
	if Game.in_menu or xr:
		return
<<<<<<< HEAD
	if _robbing():
		var click: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
		if click or e.is_action_pressed("interact") or e.is_action_pressed("steal"):
			Game.robo.press()
		return
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_LEFT:
			if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not locked:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
<<<<<<< HEAD
			elif Game.hover and is_instance_valid(Game.hover):
				activate()
			elif grabbed != null:
				rip_grabbed()
			elif Game.held_id == "" and Game.weapons:
				Game.weapons.desktop_punch()
=======
			else:
				activate()
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			consume()
	elif e.is_action_pressed("interact"):
		activate()
	elif e.is_action_pressed("consume"):
		consume()
	elif e.is_action_pressed("drop"):
<<<<<<< HEAD
		stash()
	elif e.is_action_pressed("grab"):
		toggle_grab()
	elif e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_5:
		draw_grenade()
	elif e is InputEventKey and e.pressed and not e.echo and e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_4 and Game.holsters:
		Game.holsters.draw(Holsters.SLOTS[e.physical_keycode - KEY_1])
=======
		drop()
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	elif e.is_action_pressed("steal"):
		steal_requested.emit()
	elif e.is_action_pressed("bribe"):
		bribe_requested.emit()


<<<<<<< HEAD
## PC: saca una granada de la bandolera del pecho (tecla 5). Lo que llevabas va a su funda.
func draw_grenade() -> void:
	if Game.held_id == "granada":
		return
	if Game.grenades <= 0:
		Game.say("No te quedan granadas en la bandolera")
		return
	Game.grenades -= 1
	give("granada")
	Game.say("Granada en la mano (quedan %d) · clic para lanzarla" % Game.grenades)


=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
func activate() -> void:
	if Game.hover and is_instance_valid(Game.hover):
		Game.hover.activate()


## Al comprar, el objeto aparece en la mano derecha (en el PC, abajo a la derecha de la vista).
<<<<<<< HEAD
## Si ya llevas un arma, se guarda sola en su funda (o cae al suelo si no cabe).
## En VR las armas no van "a la mano": aparecen flotando delante para que las cojas por la empuñadura.
func give(id: String) -> void:
	if xr and Weapons.DATA.has(id):
		Game.weapons.spawn_display(id)
		Game.say("%s delante de ti: cógela por la empuñadura (aro dorado) con el grip" % Shop.ITEMS[id]["name"])
		return
	if Game.held_is_weapon() and Game.holsters:
		var old := Game.held_id
		drop(true)
		var slot: String = Game.holsters.store(old)
		if slot == "":
			Game.weapons.spawn_pickup(old, global_position + Vector3(0.5, 0, 0))
			Game.say("No te caben más armas: dejas %s en el suelo" % Shop.ITEMS[old]["name"])
	give_raw(id)


## Pone el objeto en la mano sin pasar por las fundas.
func give_raw(id: String) -> void:
	drop(true)
	_sip = 0.0
	Game.held_id = id
	held_node = Shop.model(id)
	if Weapons.DATA.has(id):
		held_node.scale = Vector3.ONE
	else:
		held_node.scale = Vector3.ONE * (1.2 if xr else 1.6)
=======
func give(id: String) -> void:
	drop(true)
	Game.held_id = id
	held_node = Shop.model(id)
	held_node.scale = Vector3.ONE * (1.2 if xr else 1.6)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	_hand().add_child(held_node)
	Game.changed.emit()


func drop(silent := false) -> void:
	if held_node:
		held_node.queue_free()
		held_node = null
	if Game.held_id != "" and not silent:
		Game.say("Tiras %s" % Shop.ITEMS[Game.held_id]["name"])
	Game.held_id = ""
	Game.changed.emit()


func consume() -> void:
	if Game.held_id == "" or _consuming or held_node == null:
		return
<<<<<<< HEAD
	if Game.held_is_weapon():
		Game.weapons.reload()
		return
	if not Shop.consumable(Game.held_id):
		return
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	_consuming = true
	var id := Game.held_id
	var n := held_node
	if not xr:
		var tw := create_tween()
		tw.tween_property(n, "position", Vector3(-0.2, 0.18, 0.35), 0.5)
		tw.parallel().tween_property(n, "rotation:x", 1.0, 0.5)
		tw.tween_interval(0.3)
		await tw.finished
	_finish_consume(id)


<<<<<<< HEAD
var _sip := 0.0
const SIP_TIME := 0.6

## PC: persona agarrada con la T ({kind, ref}). Clic = arrancarle una extremidad.
var grabbed = null


func toggle_grab() -> void:
	var npcs: Npcs = Game.npcs
	if npcs == null:
		return
	if grabbed != null:
		npcs.set_held(grabbed["kind"], grabbed["ref"], false)
		grabbed = null
		Game.say("Lo sueltas")
		return
	var fwd: Vector3 = -cam.global_basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var best = null
	var bd := 1.6
	for g in npcs.grabbables():
		var root: Node3D = g["root"]
		var to: Vector3 = root.global_position - global_position
		to.y = 0.0
		if to.length() < bd and fwd.dot(to.normalized()) > 0.5:
			bd = to.length()
			best = g
	if best == null:
		Game.say("No hay nadie a tu alcance para agarrar")
		return
	grabbed = {"kind": best["kind"], "ref": best["ref"]}
	npcs.set_held(best["kind"], best["ref"], true)
	Game.say("Le tienes agarrado · Clic: arrancarle una extremidad · T: soltar")


func rip_grabbed() -> void:
	if grabbed == null:
		return
	var ref: Dictionary = grabbed["ref"]
	var root: Node3D = ref["model"] if grabbed["kind"] == "cop" else ref["g"]
	var parts: Array = []
	for list in [root.get_meta("arms"), root.get_meta("legs"), root.get_meta("head")]:
		for part in list:
			if is_instance_valid(part) and part.get_parent() == root:
				parts.append(part)
	if parts.is_empty():
		return
	var rb: RigidBody3D = Game.npcs.rip(grabbed["kind"], ref, parts.pick_random(), -cam.global_basis.z)
	# PC: la extremidad se te queda en la mano (Q para comértela, G para tirarla)
	if rb and Game.held_id == "":
		rb.queue_free()
		give_raw("extremidad")


func _update_grab() -> void:
	if grabbed == null or xr:
		return
	var ref: Dictionary = grabbed["ref"]
	if not ref["held"]:
		grabbed = null
		return
	var fwd: Vector3 = -cam.global_basis.z
	fwd.y = 0.0
	Game.npcs.move_held(grabbed["kind"], ref, global_position + fwd.normalized() * 0.9 + Vector3(0, 0.25, 0))


## Punto de la boca: un poco por debajo de los ojos y hacia delante.
func mouth_point() -> Vector3:
	return cam.global_position - cam.global_basis.y * 0.08 - cam.global_basis.z * 0.05


## VR: acerca el vaso, el porro o la pastilla a la boca. Se inclina y en SIP_TIME s se consume.
func _mouth(dt: float) -> void:
	if held_node == null or _consuming or not Shop.consumable(Game.held_id):
		_sip = 0.0
		return
	var top := held_node.global_position + held_node.global_basis.y * 0.1
	var near := top.distance_to(mouth_point()) < 0.14 or rc.global_position.distance_to(mouth_point()) < 0.2
	if near:
		_sip += dt
		held_node.rotation.x = lerpf(held_node.rotation.x, 1.0, clampf(dt * 6.0, 0.0, 1.0))
		if _sip >= SIP_TIME:
			_consuming = true
			_finish_consume(Game.held_id)
	else:
		_sip = maxf(0.0, _sip - dt * 2.0)
		held_node.rotation.x = lerpf(held_node.rotation.x, 0.0, clampf(dt * 6.0, 0.0, 1.0))


## G / clic del stick derecho: un arma se guarda en su funda; lo demás se tira.
func stash() -> void:
	if xr and Game.hands:
		for h in Game.hands.hands:
			var item = h["item"]
			if item != null and h["role"] == "main" and item.id == "granada" and not item.armed and Game.grenades < Game.MAX_GRENADES:
				h["item"] = null
				h["role"] = ""
				item.queue_free()
				Game.grenades += 1
				Game.say("Granada de vuelta a la bandolera (%d/%d)" % [Game.grenades, Game.MAX_GRENADES])
				return
			if item != null and h["role"] == "main":
				var slot: String = Game.holsters.free_slot_for(item.id)
				if slot != "":
					h["item"] = null
					h["role"] = ""
					Game.holsters.vr_put(slot, item)
				else:
					Game.say("No te quedan fundas libres para %s" % Shop.ITEMS[item.id]["name"])
				return
	if Game.held_id == "granada" and Game.grenades < Game.MAX_GRENADES:
		drop(true)
		Game.grenades += 1
		Game.say("Granada de vuelta a la bandolera (%d/%d)" % [Game.grenades, Game.MAX_GRENADES])
		return
	if Game.held_is_weapon() and Game.holsters:
		var id := Game.held_id
		var slot: String = Game.holsters.free_slot_for(id)
		if slot != "":
			drop(true)
			Game.holsters.put(slot, id)
			Sfx.play("reload", 0.7)
			Game.say("Guardas %s en la %s" % [Shop.ITEMS[id]["name"], Holsters.NAMES[slot]])
			return
		Game.say("No te quedan fundas libres para %s: la sueltas" % Shop.ITEMS[id]["name"])
		drop(true)
		Game.weapons.spawn_pickup(id, global_position + Vector3(0.5, 0, 0))
		return
	if Game.held_id == "fajo":
		Game.bills = 0
	drop()


=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
func _finish_consume(id: String) -> void:
	Sfx.play("sniff" if id == "cocaina" or id == "marihuana" else "drink")
	drop(true)
	Game.effects.consume(id)
	_consuming = false


<<<<<<< HEAD
## Sentarse: te quedas quieto en el sofá (puedes seguir mirando y usando las manos).
## Levántate cuando quieras: VR, botón A o empujar el stick izquierdo; PC, WASD o Espacio.
var seated := false
var _seat_t := 0.0


func sit(at: Vector3, new_yaw: float) -> void:
	if seated:
		return
	teleport(at, new_yaw)
	seated = true
	_seat_t = 0.6
	if not xr:
		cam.position.y = 1.15
	Game.say("Te sientas · %s para levantarte" % ("botón A o mueve el stick izquierdo" if xr else "WASD o Espacio"))


func stand_up() -> void:
	if not seated or _seat_t > 0.0:
		return
	seated = false
	if not xr:
		cam.position.y = Game.eye_height()
	Game.say("Te levantas")


=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
## Bloquea al jugador frente a un punto (minijuego de fregar).
func lock_at(stand: Vector3, look: Vector3) -> void:
	locked = true
	var d := look - stand
	teleport(stand, atan2(-d.x, -d.z))
	pitch = -0.75
	if not xr:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func unlock() -> void:
	locked = false
	pitch = 0.0
	if not xr and not Game.in_menu:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func process(dt: float) -> void:
	if Game.in_menu:
		return
<<<<<<< HEAD
	_seat_t -= dt
	if not xr:
		cam.rotation = Vector3(pitch, 0, roll)
		_update_hover()
		_update_grab()
	else:
		_mouth(dt)
	_update_toast(dt)
	_wrist_t -= dt
	if _wrist_t <= 0.0:
		_wrist_t = 0.25
		var held: String = "" if Game.held_id == "" else "\nMano: " + Shop.ITEMS[Game.held_id]["name"] + " " + Game.weapons.ammo_text()
		if Game.held_id == "fajo":
			held += " (%d)" % Game.bills
		var h: String = "" if Game.hover == null or not is_instance_valid(Game.hover) else "\n> " + str(Game.hover.hint)
		if Game.hands and not Game.hands.held_weapons().is_empty():
			held = "\nMano: " + Shop.ITEMS[Game.hands.held_weapons()[0].id]["name"] + " " + Game.weapons.ammo_text()
		# Lo que llevas en las fundas no sale en la muñeca: se ve en tu cuerpo
		var gear := ""
		if Game.armor > 0.0:
			gear += "  Chaleco %d" % int(Game.armor)
		if Game.grenades > 0:
			gear += "  Granadas %d" % Game.grenades
		wrist.text = "$%d  %s  ♥%d%s  %s%s\n%s%s" % [Game.shown_money(), "★".repeat(Game.wanted), int(Game.health), gear, Game.clock_text(), held, Game.effects.status_text(), h]
	wrist.visible = xr
	for h in [lc.get_node_or_null("LeftHand"), rc.get_node_or_null("RightHand"), lc.get_node_or_null("DedoIndice"), rc.get_node_or_null("DedoIndice")]:
		if h:
			h.visible = xr
=======
	if not xr:
		cam.rotation = Vector3(pitch, 0, roll)
		_update_hover()
	else:
		# En VR: acercar el objeto a la boca lo consume
		if held_node and not _consuming and rc.global_position.distance_to(cam.global_position + cam.global_basis.y * -0.1) < 0.16:
			_consuming = true
			_finish_consume(Game.held_id)
		_toast_t -= dt
		vr_toast.modulate.a = clampf(_toast_t, 0.0, 1.0)
	_wrist_t -= dt
	if _wrist_t <= 0.0:
		_wrist_t = 0.25
		var held: String = "" if Game.held_id == "" else "\nMano: " + Shop.ITEMS[Game.held_id]["name"]
		var h: String = "" if Game.hover == null or not is_instance_valid(Game.hover) else "\n> " + str(Game.hover.hint)
		wrist.text = "$%d  %s%s\n%s%s" % [Game.money, "★".repeat(Game.wanted), held, Game.effects.status_text(), h]
	wrist.visible = xr
	vr_toast.visible = xr
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	pointer.visible = xr
	pointer.enabled = xr


func _update_hover() -> void:
	var r := aim()
	var q := PhysicsRayQueryParameters3D.create(r[0], r[0] + r[1] * 7.0, 1 | Btn3D.UI_LAYER)
	q.exclude = [body.get_rid()]
	var hit := body.get_world_3d().direct_space_state.intersect_ray(q)
	var target: Object = null
	if hit and hit.collider.has_method("activate"):
		target = hit.collider
	if target != Game.hover:
		if Game.hover and is_instance_valid(Game.hover) and Game.hover.has_method("hover"):
			Game.hover.hover(false)
		Game.hover = target
		if target and target.has_method("hover"):
			target.hover(true)


<<<<<<< HEAD
## Fundido del aviso. Label3D NO aplica la transparencia de "modulate" al contorno
## (usa solo outline_modulate), por eso hay que bajar los dos y ocultarlo al terminar.
func _update_toast(dt: float) -> void:
	if _toast_t <= 0.0:
		return
	_toast_t -= dt
	var a := clampf(_toast_t, 0.0, 1.0)
	if _toast_t <= 0.0:
		vr_toast.visible = false
		vr_toast.text = ""
		a = 0.0
	if not is_equal_approx(vr_toast.modulate.a, a):
		vr_toast.modulate.a = a
		vr_toast.outline_modulate.a = a * 0.85


func _on_toast(t: String) -> void:
	vr_toast.text = t
	vr_toast.modulate.a = 1.0
	vr_toast.outline_modulate.a = 0.85
	vr_toast.visible = xr
=======
func _on_toast(t: String) -> void:
	vr_toast.text = t
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	_toast_t = 3.5
