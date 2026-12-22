@tool
class_name MovimientoCasino
extends XRToolsMovementProvider
## Proveedor de movimiento propio (va después del MovementDirect de la plantilla):
## - En las gafas: aplica los efectos de bebidas/drogas a la velocidad, la deriva del borracho,
##   correr con clic del stick izquierdo y saltar con el botón A.
## - En el PC (sin gafas): WASD, ratón para mirar, Shift correr, Espacio saltar.

@export var order : int = 15
@export var desktop_speed : float = 3.2

var _mouse := Vector2.ZERO
<<<<<<< HEAD
var sprinting := false
var _click_prev := false
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
var _jump := false


func is_xr_class(xr_name: String) -> bool:
	return xr_name == "MovimientoCasino" or super(xr_name)


func _unhandled_input(e: InputEvent) -> void:
	if Engine.is_editor_hint() or Game.player == null or Game.player.xr:
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not Game.player.locked:
		_mouse += e.relative
	elif e.is_action_pressed("jump"):
		_jump = true


func physics_movement(delta: float, body: XRToolsPlayerBody, _disabled: bool):
	if Engine.is_editor_hint() or Game.player == null or Game.effects == null or Game.in_menu:
		return
	var p: Player = Game.player
	var fx: Effects = Game.effects
	if p.locked:
		body.ground_control_velocity = Vector2.ZERO
		return
<<<<<<< HEAD
	if p.seated:
		# Sentado: se puede mirar (y girar en VR), no andar. Te levantas al intentar moverte o saltar.
		var want_up := false
		if p.xr:
			want_up = p.lc.get_vector2("primary").length() > 0.6 or p.rc.is_button_pressed("ax_button")
		else:
			var look: float = 0.0025 * fx.look_mult()
			body.rotate_player(_mouse.x * look)
			p.pitch = clampf(p.pitch - _mouse.y * look, -1.4, 1.4)
			_mouse = Vector2.ZERO
			want_up = Input.get_vector("move_left", "move_right", "move_back", "move_forward").length() > 0.3 or _jump
			_jump = false
		body.ground_control_velocity = Vector2.ZERO
		if want_up:
			p.stand_up()
		return
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	if not p.xr:
		var look: float = 0.0025 * fx.look_mult()
		body.rotate_player(_mouse.x * look)
		p.pitch = clampf(p.pitch - _mouse.y * look, -1.4, 1.4)
		_mouse = Vector2.ZERO
		var inp := Input.get_vector("move_left", "move_right", "move_back", "move_forward")
		body.ground_control_velocity = inp * desktop_speed
		if Input.is_action_pressed("sprint"):
			body.ground_control_velocity *= 1.8
		if _jump:
<<<<<<< HEAD
			_do_jump(body, fx)
		_jump = false
	else:
		# Esprintar: un clic del stick izquierdo lo activa y dura mientras sigas moviéndote
		var click: bool = p.lc.is_button_pressed("primary_click")
		if click and not _click_prev:
			sprinting = not sprinting
			if sprinting:
				Game.say("Esprintando")
		_click_prev = click
		if p.lc.get_vector2("primary").length() < 0.2:
			sprinting = false
		if sprinting:
			body.ground_control_velocity *= 1.9
		if p.rc.is_button_pressed("ax_button"):
			_do_jump(body, fx)
=======
			body.request_jump()
		_jump = false
	else:
		if p.lc.is_button_pressed("primary_click"):
			body.ground_control_velocity *= 1.8
		if p.rc.is_button_pressed("ax_button"):
			body.request_jump()
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	body.ground_control_velocity *= fx.speed_mult()
	var dr := fx.drift()
	if dr > 0.0 and body.ground_control_velocity.length() > 0.2:
		body.ground_control_velocity.x += sin(Time.get_ticks_msec() / 700.0) * dr * 1.2
<<<<<<< HEAD


## Salto de XR Tools multiplicado por los esteroides (con 3 dosis saltas casi 4 veces más).
func _do_jump(body: XRToolsPlayerBody, fx: Effects) -> void:
	var vy := body.velocity.y
	body.request_jump()
	if body.velocity.y > vy + 0.1:
		body.velocity.y = vy + (body.velocity.y - vy) * fx.jump_mult()
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
