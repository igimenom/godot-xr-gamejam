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


func _on_rc(n: String) -> void:
	if Game.in_menu:
		return
	if n == "by_button":
		consume()


func _on_lc(n: String) -> void:
	if Game.in_menu:
		return
	match n:
		"ax_button": steal_requested.emit()
		"by_button": bribe_requested.emit()


func handle_input(e: InputEvent) -> void:
	if Game.in_menu or xr:
		return
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_LEFT:
			if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not locked:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			else:
				activate()
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			consume()
	elif e.is_action_pressed("interact"):
		activate()
	elif e.is_action_pressed("consume"):
		consume()
	elif e.is_action_pressed("drop"):
		drop()
	elif e.is_action_pressed("steal"):
		steal_requested.emit()
	elif e.is_action_pressed("bribe"):
		bribe_requested.emit()


func activate() -> void:
	if Game.hover and is_instance_valid(Game.hover):
		Game.hover.activate()


## Al comprar, el objeto aparece en la mano derecha (en el PC, abajo a la derecha de la vista).
func give(id: String) -> void:
	drop(true)
	Game.held_id = id
	held_node = Shop.model(id)
	held_node.scale = Vector3.ONE * (1.2 if xr else 1.6)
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


func _finish_consume(id: String) -> void:
	Sfx.play("sniff" if id == "cocaina" or id == "marihuana" else "drink")
	drop(true)
	Game.effects.consume(id)
	_consuming = false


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


func _on_toast(t: String) -> void:
	vr_toast.text = t
	_toast_t = 3.5
