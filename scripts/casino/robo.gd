class_name Robo
extends Node3D
## Minijuego de robo: una aguja oscila en un dial delante de tus ojos.
## Pulsa cuando esté dentro de la zona VERDE.
##   Cartera: 1 acierto.  Caja del casino: 3 aciertos seguidos (cada uno más difícil).
## Pico 4: X o gatillo derecho · PC: F, E o clic.
## Fallar, tardar más de 5 s o alejarte = te pillan.
## Los esteroides y la cocaína agrandan la zona verde; el alcohol la encoge.

const TIMEOUT := 5.0
const SWING := 1.3

var active := false
var hits_needed := 1
var hits := 0
var zone_c := 0.0
var zone_w := 0.5
var speed := 2.0
var angle := 0.0
var anchor := Vector3.ZERO
var _t := 0.0
var _left := 0.0
var _cb: Callable
var _kind := ""
var _vp: SubViewport
var _needle: Node3D
var _label: Label3D


func _ready() -> void:
	visible = false
	_vp = Painter.make(self, Vector2i(256, 160), _draw_dial, true)
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.36, 0.225)
	q.mesh = qm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.no_depth_test = true
	m.render_priority = 120
	m.albedo_texture = _vp.get_texture()
	q.material_override = m
	add_child(q)
	_needle = Node3D.new()
	_needle.position = Vector3(0, -0.084, 0.002)
	add_child(_needle)
	var nm := StandardMaterial3D.new()
	nm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	nm.albedo_color = Color(1, 1, 1)
	nm.no_depth_test = true
	nm.render_priority = 122
	B.box(_needle, Vector3(0.008, 0.15, 0.004), Vector3(0, 0.075, 0), nm)
	_label = B.label(self, "", Vector3(0, 0.155, 0), 40, Color.WHITE, 0.0011, 8)
	_label.no_depth_test = true
	_label.render_priority = 123
	_label.outline_render_priority = 122


## kind: "cartera" o "caja". cb(ok: bool) se llama al terminar.
func start(kind: String, cb: Callable) -> bool:
	if active:
		return false
	hits_needed = 3 if kind == "caja" else (2 if kind == "defensa" else 1)
	_kind = kind
	hits = 0
	anchor = Game.player.global_position
	_cb = cb
	active = true
	visible = true
	_new_round()
	_follow_camera()
	Sfx.play("whoosh")
	return true


func _new_round() -> void:
	var fx: Effects = Game.effects
	var base := (0.6 if hits_needed == 1 else 0.5) - hits * 0.08
	zone_w = clampf(base * (1.0 + fx.steal_bonus()), 0.2, 0.9)
	zone_c = randf_range(-SWING + zone_w / 2.0, SWING - zone_w / 2.0)
	speed = (1.8 if hits_needed == 1 else 2.1) + hits * 0.5
	_left = TIMEOUT
	_t = randf() * TAU
	Painter.redraw(_vp)


func in_zone() -> bool:
	return absf(angle - zone_c) <= zone_w / 2.0


func press() -> void:
	if not active:
		return
	if in_zone():
		hits += 1
		Sfx.play("coin", 1.0 + hits * 0.15)
		if hits >= hits_needed:
			_end(true)
		else:
			_new_round()
	else:
		Sfx.play("deny")
		_end(false)


func _end(ok: bool) -> void:
	active = false
	visible = false
	var cb := _cb
	_cb = Callable()
	if cb.is_valid():
		cb.call(ok)


func _follow_camera() -> void:
	var cam: XRCamera3D = Game.player.cam
	global_transform = cam.global_transform * Transform3D(Basis(), Vector3(0, -0.06, -0.55))


func _process(dt: float) -> void:
	if not active:
		return
	_t += dt * speed
	angle = sin(_t) * SWING
	_needle.rotation.z = -angle
	_left -= dt
	_follow_camera()
	var keys := "X o gatillo" if Game.player.xr else "F, E o clic"
	var what := "¡DEFIÉNDETE! " if _kind == "defensa" else ""
	_label.text = "%s¡Pulsa %s en la VERDE!  %d/%d · %ds" % [what, keys, hits, hits_needed, ceili(_left)]
	if _left <= 0.0:
		Game.say("Has dudado demasiado...")
		_end(false)
	elif _kind != "defensa" and Game.player.global_position.distance_to(anchor) > 2.5:
		Game.say("Te has alejado")
		_end(false)


func _draw_dial(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, 0, 256, 160), Color(0.05, 0.03, 0.1, 0.85))
	var c := Vector2(128, 140)
	ci.draw_arc(c, 110, -PI / 2 - SWING, -PI / 2 + SWING, 48, Color(0.5, 0.1, 0.1), 22.0)
	ci.draw_arc(c, 110, -PI / 2 + zone_c - zone_w / 2.0, -PI / 2 + zone_c + zone_w / 2.0, 16, Color(0.1, 0.95, 0.35), 26.0)
	ci.draw_circle(c, 10, Color(0.9, 0.9, 0.9))
