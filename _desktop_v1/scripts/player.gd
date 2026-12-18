class_name Player
extends CharacterBody3D
## Jugador para escritorio (teclado/ratón) y VR (Pico 4 / OpenXR) con el mismo nodo.
## VR: stick izq. mover (clic = correr), stick der. giro por pasos, gatillo der. pulsar,
##     A saltar, B consumir, agarre der. tirar objeto, X robar, Y sobornar.

signal steal_requested
signal bribe_requested

var origin: XROrigin3D
var cam: XRCamera3D
var lc: XRController3D
var rc: XRController3D
var xr := false
var yaw := 0.0
var pitch := 0.0
var roll := 0.0
var third := false
var locked := false
var avatar: Node3D
var hand: Node3D
var held_node: Node3D
var wrist: Label3D
var vr_toast: Label3D
var vision_mat: ShaderMaterial
var _snap_cd := 0.0
var _vel := Vector3.ZERO
var _walk_t := 0.0
var _jump := false
var _toast_t := 0.0
var _wrist_t := 0.0
var _consuming := false


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 0.3
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.7
	cs.shape = cap
	cs.position.y = 0.85
	add_child(cs)
	origin = XROrigin3D.new()
	add_child(origin)
	cam = XRCamera3D.new()
	cam.near = 0.05
	cam.far = 450.0
	cam.fov = 75.0
	origin.add_child(cam)
	cam.current = true
	lc = XRController3D.new()
	lc.tracker = &"left_hand"
	origin.add_child(lc)
	rc = XRController3D.new()
	rc.tracker = &"right_hand"
	origin.add_child(rc)
	for c in [lc, rc]:
		B.box(c, Vector3(0.05, 0.04, 0.12), Vector3(0, 0, 0.02), B.mat(Color(0.95, 0.8, 0.35), 0.3, 0.6, 0.3))
	B.box(rc, Vector3(0.004, 0.004, 4.0), Vector3(0, 0, -2.0), B.unlit(Color(1, 0.85, 0.4), 0.5))
	rc.button_pressed.connect(_on_rc)
	lc.button_pressed.connect(_on_lc)
	var xi := XRServer.find_interface("OpenXR")
	xr = xi != null and xi.is_initialized()
	if xr:
		get_viewport().use_xr = true
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		var hz: float = xi.get_display_refresh_rate()
		if hz > 0.0:
			Engine.physics_ticks_per_second = int(hz)
	else:
		cam.position.y = 1.7
	lc.visible = xr
	rc.visible = xr
	avatar = B.human(Color(0.08, 0.08, 0.25), Color(0.07, 0.07, 0.1), Color(0.15, 0.08, 0.02))
	add_child(avatar)
	avatar.visible = false
	hand = Node3D.new()
	if xr:
		rc.add_child(hand)
		hand.position = Vector3(0, -0.02, -0.07)
		wrist = B.label(lc, "", Vector3(0, 0.05, 0.05), 40, Color.WHITE, 0.0012, 8)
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
	else:
		cam.add_child(hand)
		hand.position = Vector3(0.26, -0.26, -0.5)
	Game.toast.connect(_on_toast)


func teleport(p: Vector3, new_yaw: float) -> void:
	global_position = p
	velocity = Vector3.ZERO
	_vel = Vector3.ZERO
	yaw = new_yaw
	rotation.y = new_yaw


## Rayo de apuntado: mando derecho en VR, centro de pantalla o ratón en escritorio.
func aim() -> Array:
	if xr:
		return [rc.global_position, -rc.global_basis.z]
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		return [cam.global_position, -cam.global_basis.z]
	var mp := get_viewport().get_mouse_position()
	return [cam.project_ray_origin(mp), cam.project_ray_normal(mp)]


func _unhandled_input(e: InputEvent) -> void:
	if Game.in_menu:
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not locked:
		var s: float = 0.0025 * Game.effects.look_mult()
		yaw -= e.relative.x * s
		pitch = clampf(pitch - e.relative.y * s, -1.4, 1.4)
	elif e is InputEventMouseButton and e.pressed:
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
	elif e.is_action_pressed("camera"):
		third = not third
	elif e.is_action_pressed("jump"):
		_jump = true
	elif e.is_action_pressed("steal"):
		steal_requested.emit()
	elif e.is_action_pressed("bribe"):
		bribe_requested.emit()


func _on_rc(n: String) -> void:
	if Game.in_menu:
		return
	match n:
		"trigger_click": activate()
		"by_button": consume()
		"grip_click": drop()


func _on_lc(n: String) -> void:
	if Game.in_menu:
		return
	match n:
		"ax_button": steal_requested.emit()
		"by_button": bribe_requested.emit()


func activate() -> void:
	if Game.hover and is_instance_valid(Game.hover):
		Game.hover.activate()


func give(id: String) -> void:
	drop(true)
	Game.held_id = id
	held_node = Shop.model(id)
	held_node.scale = Vector3.ONE * (1.2 if xr else 1.6)
	hand.add_child(held_node)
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
	if Game.held_id == "" or _consuming:
		return
	_consuming = true
	var id := Game.held_id
	var n := held_node
	var tw := create_tween()
	var mouth := hand.to_local(cam.global_position + cam.global_basis * Vector3(0, -0.08, -0.12))
	tw.tween_property(n, "position", mouth, 0.5)
	tw.parallel().tween_property(n, "rotation:x", 1.0 if not Shop.ITEMS[id]["illegal"] else 0.4, 0.5)
	tw.tween_interval(0.4)
	await tw.finished
	Sfx.play("sniff" if id == "cocaina" or id == "marihuana" else "drink")
	drop(true)
	Game.effects.consume(id)
	_consuming = false


## Bloquea al jugador frente a un punto (minijuegos como fregar).
func lock_at(stand: Vector3, look: Vector3) -> void:
	locked = true
	global_position = stand
	_vel = Vector3.ZERO
	var d := look - (stand + Vector3(0, 1.7, 0))
	yaw = atan2(-d.x, -d.z)
	pitch = atan2(d.y, Vector2(d.x, d.z).length())
	if not xr:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func unlock() -> void:
	locked = false
	if not xr and not Game.in_menu:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(dt: float) -> void:
	if Game.in_menu:
		return
	var fx: Effects = Game.effects
	var inp := Vector2.ZERO
	var sprint := Input.is_action_pressed("sprint")
	if not locked:
		inp = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		if xr:
			var v := lc.get_vector2("primary")
			if v.length() > 0.15:
				inp = Vector2(v.x, -v.y)
			if lc.is_button_pressed("primary_click"):
				sprint = true
			var tx := rc.get_vector2("primary").x
			_snap_cd -= dt
			if absf(tx) > 0.7 and _snap_cd <= 0.0:
				_snap_turn(-signf(tx) * PI / 6.0)
				_snap_cd = 0.35
			if absf(tx) < 0.3:
				_snap_cd = 0.0
			if rc.is_button_pressed("ax_button"):
				_jump = true
	if not xr:
		rotation.y = yaw
		cam.rotation = Vector3(pitch, 0, roll)
		cam.position = Vector3(0, 2.6, 3.4) if third else Vector3(0, 1.7, 0)
	var bas := cam.global_basis
	var fwd := -bas.z
	fwd.y = 0
	fwd = fwd.normalized()
	var right := bas.x
	right.y = 0
	right = right.normalized()
	var wish := right * inp.x - fwd * inp.y
	if wish.length() > 1.0:
		wish = wish.normalized()
	var dr := fx.drift()
	if dr > 0.0 and wish.length() > 0.1:
		wish += right * sin(Time.get_ticks_msec() / 700.0) * dr * 0.6
	var spd := (8.0 if sprint else 4.3) * fx.speed_mult()
	_vel = _vel.lerp(wish * spd, clampf(lerpf(14.0, 2.5, fx.clumsy()) * dt, 0.0, 1.0))
	velocity.x = _vel.x
	velocity.z = _vel.z
	if not is_on_floor():
		velocity.y -= 14.0 * dt
	elif _jump:
		velocity.y = 5.2 * fx.jump_mult()
	_jump = false
	move_and_slide()
	var moving := _vel.length() > 0.5
	if moving:
		_walk_t += dt * (14.0 if sprint else 8.0)
		avatar.rotation.y = atan2(_vel.x, _vel.z) - rotation.y
	B.walk(avatar, _walk_t, 0.8 if moving else 0.0)
	avatar.visible = third and not xr


func _snap_turn(a: float) -> void:
	var pivot := cam.global_position
	var t := Transform3D(Basis(Vector3.UP, a), Vector3.ZERO)
	global_transform = Transform3D.IDENTITY.translated(pivot) * t * Transform3D.IDENTITY.translated(-pivot) * global_transform
	yaw = rotation.y


func _process(dt: float) -> void:
	if Game.in_menu:
		return
	_update_hover()
	if xr:
		_toast_t -= dt
		vr_toast.modulate.a = clampf(_toast_t, 0.0, 1.0)
		_wrist_t -= dt
		if _wrist_t <= 0.0:
			_wrist_t = 0.25
			var held: String = "" if Game.held_id == "" else "\nMano: " + Shop.ITEMS[Game.held_id]["name"]
			var h := "" if Game.hover == null or not is_instance_valid(Game.hover) else "\n> " + str(Game.hover.hint)
			wrist.text = "$%d  %s%s\n%s%s" % [Game.money, "★".repeat(Game.wanted), held, Game.effects.status_text(), h]


func _update_hover() -> void:
	var r := aim()
	var q := PhysicsRayQueryParameters3D.create(r[0], r[0] + r[1] * (10.5 if third else 7.0), 1 | 8)
	q.collide_with_areas = true
	q.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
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
	if vr_toast:
		vr_toast.text = t
		_toast_t = 3.5
