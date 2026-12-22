extends XROrigin3D

# Controlador de jugador VR con soporte para todos los controles

@ontml var xr_camera: XRCamera3D = $XRCamera3D
@ontml var left_controller: XRController3D = $LeftController
@ontml var right_controller: XRController3D = $RightController
@ontml var movement_provider: Node = $MovementProvider
@ontml var character_body: CharacterBody3D = $CharacterBody3D

# UI VR
@ontml var left_wrist_ui: Control = $LeftController/WristUI
@ontml var money_label_vr: Label = $LeftController/WristUI/MoneyLabel
@ontml var wanted_label_vr: Label = $LeftController/WristUI/WantedLabel
@ontml var effects_label_vr: Label = $LeftController/WristUI/EffectsLabel

# Configuración
@export var walk_speed: float = 3.0
@export var turn_speed: float = 90.0

var xr_interface: XRInterface
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready():
	# Inicializar XR
	xr_interface = XRServer.find_interface("OpenXR")
	if xr_interface and xr_interface.is_initialized():
		print("OpenXR inicializado")
		get_viewport().use_xr = true
	else:
		push_warning("OpenXR no disponible, usando modo desktop")
	
	# Conectar señales de controladores
	if left_controller:
		left_controller.button_pressed.connect(_on_left_button_pressed)
		left_controller.button_released.connect(_on_left_button_released)
	
	if right_controller:
		right_controller.button_pressed.connect(_on_right_button_pressed)
		right_controller.button_released.connect(_on_right_button_released)
	
	# Conectar señales de PlayerData
	PlayerData.money_changed.connect(_update_vr_ui)
	PlayerData.wanted_level_changed.connect(_update_vr_ui)
	PlayerData.substance_consumed.connect(_update_vr_ui)
	
	_update_vr_ui()

func _process(delta):
	_update_vr_ui()
	_handle_vr_effects(delta)

func _physics_process(delta):
	if not xr_interface or not xr_interface.is_initialized():
		return
	
	# Movimiento con joystick izquierdo
	if left_controller:
		var input_vector = Vector2.ZERO
		input_vector.x = left_controller.get_vector2("primary").x
		input_vector.y = -left_controller.get_vector2("primary").y
		
		if input_vector.length() > 0.1:
			_move_player(input_vector, delta)
	
	# Rotación con joystick derecho
	if right_controller:
		var turn_input = right_controller.get_vector2("primary").x
		if abs(turn_input) > 0.1:
			rotate_y(deg_to_rad(-turn_input * turn_speed * delta))

func _move_player(input_vector: Vector2, delta: float):
	if not character_body:
		return
	
	# Obtener dirección de la cámara
	var camera_basis = xr_camera.global_transform.basis if xr_camera else global_transform.basis
	var forward = -camera_basis.z
	var right = camera_basis.x
	
	forward.y = 0
	right.y = 0
	forward = forward.normalized()
	right = right.normalized()
	
	# Calcular dirección de movimiento
	var direction = (forward * input_vector.y + right * input_vector.x).normalized()
	
	# Aplicar velocidad (modificada por efectos de drogas)
	var current_speed = walk_speed * _get_speed_multiplier()
	
	var velocity = character_body.velocity
	velocity.x = direction.x * current_speed
	velocity.z = direction.z * current_speed
	
	# Gravedad
	if not character_body.is_on_floor():
		velocity.y -= gravity * delta
	
	character_body.velocity = velocity
	character_body.move_and_slide()

func _get_speed_multiplier() -> float:
	var multiplier = 1.0
	
	if PlayerData.drug_effects.has("alcohol"):
		multiplier *= 0.7
	if PlayerData.drug_effects.has("cocaine"):
		multiplier *= 1.5
	if PlayerData.drug_effects.has("marijuana"):
		multiplier *= 0.8
	
	return multiplier

func _on_left_button_pressed(button_name: String):
	match button_name:
		"ax_button":  # Botón A
			_jump()
		"by_button":  # Botón B
			_toggle_wrist_ui()
		"grip_click":
			# Agarrar objetos
			_try_grab_object(left_controller)
		"trigger_click":
			# Interactuar
			_try_interact(left_controller)

func _on_right_button_pressed(button_name: String):
	match button_name:
		"ax_button":  # Botón A
			_toggle_camera_view()
		"grip_click":
			_try_grab_object(right_controller)
		"trigger_click":
			# Interactuar / tirar palanca
			_try_interact(right_controller)

func _on_left_button_released(_button_name: String):
	pass

func _on_right_button_released(_button_name: String):
	pass

func _jump():
	if character_body and character_body.is_on_floor():
		character_body.velocity.y = 4.5

func _toggle_wrist_ui():
	if left_wrist_ui:
		left_wrist_ui.visible = !left_wrist_ui.visible

func _toggle_camera_view():
	# En VR no tiene sentido, pero mantener compatibilidad
	pass

func _try_grab_object(controller: XRController3D):
	# Raycast desde el controlador
	var space_state = get_world_3d().direct_space_state
	var from = controller.global_position
	var to = from + (-controller.global_transform.basis.z * 2.0)
	
	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.collision_mask = 4  # Layer 4: Interactive
	
	var result = space_state.intersect_ray(query)
	
	if result:
		var object = result.collider
		if object.has_method("grab"):
			object.grab(controller)

func _try_interact(controller: XRController3D):
	# Raycast desde el controlador
	var space_state = get_world_3d().direct_space_state
	var from = controller.global_position
	var to = from + (-controller.global_transform.basis.z * 3.0)
	
	var query = PhysicsRayQueryParameters3D.create(from, to)
	var result = space_state.intersect_ray(query)
	
	if result:
		var object = result.collider
		if object.has_method("interact"):
			object.interact(self)

func _update_vr_ui(_value = null):
	if money_label_vr:
		money_label_vr.text = "💰 $%.0f" % PlayerData.money
	
	if wanted_label_vr:
		if PlayerData.wanted_level > 0:
			wanted_label_vr.text = "⭐ Búsqueda: %d" % PlayerData.wanted_level
			wanted_label_vr.visible = true
		else:
			wanted_label_vr.visible = false
	
	if effects_label_vr:
		if PlayerData.drug_effects.size() > 0:
			var effects_text = "Efectos:\n"
			for effect_name in PlayerData.drug_effects.keys():
				var intensity = PlayerData.drug_effects[effect_name]["intensity"]
				effects_text += "- %s (%.0f%%)\n" % [effect_name, intensity * 100]
			effects_label_vr.text = effects_text
			effects_label_vr.visible = true
		else:
			effects_label_vr.visible = false

func _handle_vr_effects(delta: float):
	# Efectos visuales de drogas en VR
	if not xr_camera:
		return
	
	# Aplicar efectos visuales directamente a la cámara VR
	# (Los efectos de shader se aplicarán automáticamente al viewport)
	
	# Movimiento de cabeza adicional por alcohol
	if PlayerData.drug_effects.has("alcohol"):
		var intensity = PlayerData.drug_effects["alcohol"]["intensity"]
		var sway = sin(Time.get_ticks_msec() / 500.0) * intensity * 0.02
		# Aplicar pequeño movimiento de balanceo
		if xr_camera:
			var current_pos = xr_camera.position
			xr_camera.position.x = current_pos.x + sway

func get_camera_position() -> Vector3:
	if xr_camera:
		return xr_camera.global_position
	return global_position

# Métodos de compatibilidad con scripts que esperan player normal
func _show_notification(text: String):
	# Mostrar en el UI de muñeca
	print("VR Notification: ", text)
	# Aquí podrías agregar un sistema de notificaciones flotantes
