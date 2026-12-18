extends CharacterBody3D

# Configuración de movimiento
@export var walk_speed: float = 5.0
@export var sprint_speed: float = 8.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.003

# Nodos
@onready var camera_pivot: Node3D = $CameraPivot
@onready var first_person_camera: Camera3D = $CameraPivot/FirstPersonCamera
@onready var third_person_camera: Camera3D = $CameraPivot/ThirdPersonCamera
@onready var interaction_ray: RayCast3D = $CameraPivot/InteractionRay
@onready var drug_effects_shader: ColorRect = $UI/DrugEffects
@onready var hud: Control = $UI/HUD
@onready var money_label: Label = $UI/HUD/MoneyLabel

# Estado
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var is_first_person: bool = true
var mouse_captured: bool = false

func _ready():
	# Configurar cámaras
	first_person_camera.current = true
	third_person_camera.current = false
	
	# Conectar señales
	PlayerData.money_changed.connect(_on_money_changed)
	PlayerData.substance_consumed.connect(_on_substance_consumed)
	
	_update_money_display()

func _input(event):
	# Captura del ratón
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			mouse_captured = true
	
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		mouse_captured = false
	
	# Rotación de cámara con ratón
	if event is InputEventMouseMotion and mouse_captured:
		_rotate_camera(event.relative)
	
	# Cambiar perspectiva
	if event.is_action_pressed("toggle_camera"):
		_toggle_camera_perspective()
	
	# Interacción
	if event.is_action_pressed("interact"):
		_try_interact()
	
	# Robar
	if event.is_action_pressed("steal"):
		_try_steal()
	
	# Sobornar policía
	if event.is_action_pressed("bribe_police"):
		_try_bribe_police()

func _physics_process(delta):
	# Gravedad
	if not is_on_floor():
		velocity.y -= gravity * delta
	
	# Salto
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	
	# Movimiento
	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	# Velocidad basada en sprint y efectos de drogas
	var current_speed = sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	
	# Efectos de drogas en el movimiento
	current_speed = _apply_drug_effects_to_movement(current_speed)
	
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)
	
	move_and_slide()
	
	# Actualizar efectos visuales de drogas
	_update_drug_visual_effects(delta)

func _rotate_camera(relative: Vector2):
	# Aplicar efectos de drogas a la rotación
	var sensitivity = mouse_sensitivity
	
	if PlayerData.is_drunk:
		sensitivity *= 0.7  # Movimiento más lento cuando está borracho
		relative += Vector2(randf_range(-0.5, 0.5), randf_range(-0.5, 0.5)) * PlayerData.drunk_level
	
	# Rotación horizontal (Y axis)
	rotate_y(-relative.x * sensitivity)
	
	# Rotación vertical (X axis) - limitada
	camera_pivot.rotate_x(-relative.y * sensitivity)
	camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, -PI/2, PI/2)

func _toggle_camera_perspective():
	is_first_person = !is_first_person
	first_person_camera.current = is_first_person
	third_person_camera.current = !is_first_person

func _try_interact():
	if interaction_ray.is_colliding():
		var collider = interaction_ray.get_collider()
		if collider.has_method("interact"):
			collider.interact(self)

func _try_steal():
	# Buscar NPCs cercanos
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsShapeQueryParameters3D.new()
	var sphere = SphereShape3D.new()
	sphere.radius = 2.0
	query.shape = sphere
	query.transform = global_transform
	query.collision_mask = 4  # Layer 3: NPC
	
	var results = space_state.intersect_shape(query)
	
	if results.size() > 0:
		var npc = results[0].collider
		if npc.has_method("get_robbed"):
			var stolen_amount = npc.get_robbed()
			if stolen_amount > 0:
				PlayerData.add_money(stolen_amount)
				PlayerData.increase_wanted_level()
				_show_notification("¡Has robado $%.0f!" % stolen_amount)

func _try_bribe_police():
	if PlayerData.wanted_level == 0:
		_show_notification("No tienes nivel de búsqueda")
		return
		
	if not PlayerData.has_money(150):
		_show_notification("Necesitas $150 para sobornar")
		return
	
	# Buscar policía cercana
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsShapeQueryParameters3D.new()
	var sphere = SphereShape3D.new()
	sphere.radius = 3.0
	query.shape = sphere
	query.transform = global_transform
	query.collision_mask = 4  # Layer 3: NPC
	
	var results = space_state.intersect_shape(query)
	
	for result in results:
		var npc = result.collider
		if npc.has_method("is_police") and npc.is_police():
			PlayerData.remove_money(150)
			PlayerData.clear_wanted_level()
			_show_notification("Policía sobornada")
			return
	
	_show_notification("No hay policía cerca")

func _apply_drug_effects_to_movement(base_speed: float) -> float:
	var speed_multiplier = 1.0
	
	# Alcohol: movimiento más lento y torpe
	if PlayerData.drug_effects.has("alcohol"):
		var intensity = PlayerData.drug_effects["alcohol"]["intensity"]
		speed_multiplier *= (1.0 - intensity * 0.3)  # Hasta 30% más lento
	
	# Cocaína: movimiento más rápido
	if PlayerData.drug_effects.has("cocaine"):
		var intensity = PlayerData.drug_effects["cocaine"]["intensity"]
		speed_multiplier *= (1.0 + intensity * 0.5)  # Hasta 50% más rápido
	
	# Marijuana: movimiento más lento
	if PlayerData.drug_effects.has("marijuana"):
		var intensity = PlayerData.drug_effects["marijuana"]["intensity"]
		speed_multiplier *= (1.0 - intensity * 0.2)  # Hasta 20% más lento
	
	return base_speed * speed_multiplier

func _update_drug_visual_effects(delta: float):
	if not drug_effects_shader:
		return
	
	var material: ShaderMaterial = drug_effects_shader.material
	if not material:
		return
	
	var total_intensity = 0.0
	var effect_color = Color.BLACK
	var distortion = 0.0
	
	# Alcohol: visión borrosa y ondulante
	if PlayerData.drug_effects.has("alcohol"):
		var intensity = PlayerData.drug_effects["alcohol"]["intensity"]
		total_intensity += intensity
		effect_color = Color(0.8, 0.8, 0.5, intensity * 0.3)
		distortion += intensity * 0.02
	
	# Marijuana: colores saturados, movimiento lento
	if PlayerData.drug_effects.has("marijuana"):
		var intensity = PlayerData.drug_effects["marijuana"]["intensity"]
		total_intensity += intensity
		effect_color += Color(0.3, 0.6, 0.3, intensity * 0.2)
		distortion += intensity * 0.01
	
	# Cocaína: visión aguda, contraste alto
	if PlayerData.drug_effects.has("cocaine"):
		var intensity = PlayerData.drug_effects["cocaine"]["intensity"]
		total_intensity += intensity
		effect_color += Color(0.9, 0.9, 1.0, intensity * 0.15)
	
	# LSD: colores intensos, distorsión fuerte
	if PlayerData.drug_effects.has("lsd"):
		var intensity = PlayerData.drug_effects["lsd"]["intensity"]
		total_intensity += intensity
		var time = Time.get_ticks_msec() / 1000.0
		effect_color += Color(
			sin(time * 2.0) * 0.5 + 0.5,
			sin(time * 3.0) * 0.5 + 0.5,
			sin(time * 5.0) * 0.5 + 0.5,
			intensity * 0.4
		)
		distortion += intensity * 0.05
	
	# Aplicar efectos al shader
	material.set_shader_parameter("effect_color", effect_color)
	material.set_shader_parameter("distortion", distortion)
	material.set_shader_parameter("intensity", total_intensity)
	material.set_shader_parameter("time", Time.get_ticks_msec() / 1000.0)
	
	drug_effects_shader.visible = total_intensity > 0.01

func _on_money_changed(new_amount: float):
	_update_money_display()

func _update_money_display():
	if money_label:
		money_label.text = "$%.0f" % PlayerData.money

func _on_substance_consumed(type, amount):
	var substance_names = {
		PlayerData.SubstanceType.ALCOHOL: "Alcohol",
		PlayerData.SubstanceType.MARIJUANA: "Marihuana",
		PlayerData.SubstanceType.COCAINE: "Cocaína",
		PlayerData.SubstanceType.LSD: "LSD"
	}
	_show_notification("Has consumido %s" % substance_names.get(type, "Sustancia"))

func _show_notification(text: String):
	# Implementar sistema de notificaciones (agregar después)
	print(text)
