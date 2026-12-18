class_name Btn3D
extends StaticBody3D
## Botón 3D del casino. En las Pico 4 se pulsa con el láser de la mano derecha (gatillo)
## o tocándolo con la punta del índice (el "Poke" de la plantilla). En el PC, apuntando y con clic/E.
## Está en la capa 23 "UI Objects", que es la que miran el FunctionPointer y el Poke de XR Tools.

const UI_LAYER := 1 << 22

var hint := ""
var action: Callable
var enabled := true
var mesh: MeshInstance3D
var label: Label3D
var shape: CollisionShape3D
var _mat: StandardMaterial3D
var _color := Color.TRANSPARENT
var _cooldown := 0.0


## color.a == 0 crea una zona invisible (casillas de la ruleta, objetos de la tienda...)
static func make(parent: Node, size: Vector3, pos: Vector3, text: String, color: Color, cb: Callable, hint_text := "") -> Btn3D:
	var b := Btn3D.new()
	b.position = pos
	parent.add_child(b)
	b.setup(size, text, color, cb, hint_text)
	return b


func setup(size: Vector3, text: String, color: Color, cb: Callable, hint_text: String) -> void:
	collision_layer = UI_LAYER
	collision_mask = 0
	action = cb
	hint = hint_text if hint_text != "" else text
	shape = CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size + Vector3(0.02, 0.05, 0.02)
	shape.shape = bs
	add_child(shape)
	if color.a > 0.0:
		_color = color
		mesh = MeshInstance3D.new()
		mesh.mesh = B.box_mesh(size)
		_mat = StandardMaterial3D.new()
		_mat.albedo_color = color
		_mat.emission_enabled = true
		_mat.emission = color
		_mat.emission_energy_multiplier = 0.3
		_mat.roughness = 0.4
		mesh.material_override = _mat
		add_child(mesh)
	if text != "":
		label = B.label(self, text, Vector3(0, size.y / 2.0 + 0.003, 0), 40, Color.WHITE, 0.001, 6)
		label.rotation.x = -PI / 2
		label.width = size.x * 1000.0
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _process(dt: float) -> void:
	_cooldown -= dt


## Eventos de XR Tools (láser FunctionPointer y dedo Poke).
func pointer_event(e: XRToolsPointerEvent) -> void:
	match e.event_type:
		XRToolsPointerEvent.Type.ENTERED:
			Game.hover = self
			hover(true)
		XRToolsPointerEvent.Type.EXITED:
			if Game.hover == self:
				Game.hover = null
			hover(false)
		XRToolsPointerEvent.Type.PRESSED:
			activate()


func activate() -> void:
	if _cooldown > 0.0:
		return
	_cooldown = 0.25
	if not enabled or not visible:
		Sfx.play("deny")
		return
	if mesh:
		var tw := create_tween()
		tw.tween_property(mesh, "position:y", -0.02, 0.06)
		tw.tween_property(mesh, "position:y", 0.0, 0.1)
	Sfx.play("click")
	action.call()


func hover(on: bool) -> void:
	if _mat:
		_mat.emission_energy_multiplier = 1.2 if (on and enabled) else (0.3 if enabled else 0.0)


func set_text(t: String) -> void:
	if label:
		label.text = t
	hint = t


func set_enabled(v: bool) -> void:
	enabled = v
	if _mat:
		_mat.albedo_color = _color if v else _color.darkened(0.65)
		_mat.emission_energy_multiplier = 0.3 if v else 0.0


func show_btn(v: bool) -> void:
	visible = v
	shape.set_deferred("disabled", not v)
