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
			body.request_jump()
		_jump = false
	else:
		if p.lc.is_button_pressed("primary_click"):
			body.ground_control_velocity *= 1.8
		if p.rc.is_button_pressed("ax_button"):
			body.request_jump()
	body.ground_control_velocity *= fx.speed_mult()
	var dr := fx.drift()
	if dr > 0.0 and body.ground_control_velocity.length() > 0.2:
		body.ground_control_velocity.x += sin(Time.get_ticks_msec() / 700.0) * dr * 1.2
