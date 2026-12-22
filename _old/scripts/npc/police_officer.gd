extends CharacterBody3D

@export var patrol_speed: float = 3.0
@export var chase_speed: float = 6.0
@export var detection_range: float = 15.0
@export var arrest_range: float = 2.0

enum State {
	PATROL,
	INVESTIGATE,
	CHASE,
	ARREST
}

var current_state: State = State.PATROL
var player: CharacterBody3D = null
var patrol_points: Array = []
var current_patrol_index: int = 0
var last_known_player_position: Vector3
var detection_timer: float = 0.0

@onready var detection_area: Area3D = $DetectionArea
@onready var vision_ray: RayCast3D = $VisionRay
@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D

func _ready():
	# Configurar área de detección
	var collision_shape = detection_area.get_node("CollisionShape3D")
	var sphere = SphereShape3D.new()
	sphere.radius = detection_range
	collision_shape.shape = sphere
	
	detection_area.body_entered.connect(_on_detection_area_entered)
	detection_area.body_exited.connect(_on_detection_area_exited)
	
	# Buscar puntos de patrulla
	_setup_patrol_points()

func _setup_patrol_points():
	var patrol_parent = get_parent().get_node_or_null("PatrolPoints")
	if patrol_parent:
		for child in patrol_parent.get_children():
			if child is Marker3D:
				patrol_points.append(child.global_position)
	
	if patrol_points.is_empty():
		# Crear puntos de patrulla por defecto
		var pos = global_position
		patrol_points = [
			pos,
			pos + Vector3(10, 0, 0),
			pos + Vector3(10, 0, 10),
			pos + Vector3(0, 0, 10)
		]

func _physics_process(delta):
	match current_state:
		State.PATROL:
			_patrol(delta)
		State.INVESTIGATE:
			_investigate(delta)
		State.CHASE:
			_chase(delta)
		State.ARREST:
			_arrest(delta)
	
	move_and_slide()

func _patrol(delta):
	if patrol_points.is_empty():
		return
	
	var target = patrol_points[current_patrol_index]
	navigation_agent.target_position = target
	
	if navigation_agent.is_navigation_finished():
		current_patrol_index = (current_patrol_index + 1) % patrol_points.size()
		return
	
	var next_position = navigation_agent.get_next_path_position()
	var direction = (next_position - global_position).normalized()
	
	velocity = direction * patrol_speed
	
	# Rotar hacia la dirección de movimiento
	if direction.length() > 0.1:
		look_at(global_position + direction, Vector3.UP)

func _investigate(delta):
	detection_timer += delta
	
	# Ir hacia la última posición conocida del jugador
	navigation_agent.target_position = last_known_player_position
	
	if navigation_agent.is_navigation_finished() or detection_timer > 10.0:
		# Volver a patrullar si no encontramos nada
		current_state = State.PATROL
		detection_timer = 0.0
		return
	
	var next_position = navigation_agent.get_next_path_position()
	var direction = (next_position - global_position).normalized()
	velocity = direction * patrol_speed
	
	if direction.length() > 0.1:
		look_at(global_position + direction, Vector3.UP)
	
	# Verificar si vemos al jugador
	if player and _can_see_player():
		if _player_has_drugs_visible():
			current_state = State.CHASE

func _chase(delta):
	if not player or not is_instance_valid(player):
		current_state = State.PATROL
		return
	
	var distance_to_player = global_position.distance_to(player.global_position)
	
	# Si el jugador está cerca, arrestar
	if distance_to_player < arrest_range:
		current_state = State.ARREST
		return
	
	# Si el jugador está muy lejos, perder persecución
	if distance_to_player > detection_range * 2:
		last_known_player_position = player.global_position
		current_state = State.INVESTIGATE
		return
	
	# Perseguir al jugador
	navigation_agent.target_position = player.global_position
	var next_position = navigation_agent.get_next_path_position()
	var direction = (next_position - global_position).normalized()
	
	velocity = direction * chase_speed
	
	if direction.length() > 0.1:
		look_at(global_position + direction, Vector3.UP)

func _arrest(delta):
	velocity = Vector3.ZERO
	
	if player and is_instance_valid(player):
		# Mirar al jugador
		look_at(player.global_position, Vector3.UP)
		
		# Arrestar al jugador
		if PlayerData.wanted_level > 0:
			# Cobrar multa basada en el nivel de búsqueda
			var fine = PlayerData.wanted_level * 100
			if PlayerData.has_money(fine):
				PlayerData.remove_money(fine)
			else:
				# Si no puede pagar, tomar todo el dinero
				PlayerData.money = 0
			
			PlayerData.clear_wanted_level()
			
			# Remover drogas
			PlayerData.drug_effects.clear()
			PlayerData.drunk_level = 0.0
			PlayerData.is_drunk = false
			
			# Teletransportar al jugador a la comisaría o fuera del casino
			_teleport_player_to_station()
	
	current_state = State.PATROL

func _teleport_player_to_station():
	# Buscar punto de respawn de comisaría
	var spawn_point = get_tree().get_first_node_in_group("police_station_spawn")
	if spawn_point:
		player.global_position = spawn_point.global_position
	else:
		# Si no hay punto, simplemente alejarlo
		player.global_position = global_position + Vector3(0, 0, 10)

func _on_detection_area_entered(body):
	if body.is_in_group("player"):
		player = body

func _on_detection_area_exited(body):
	if body == player:
		if current_state == State.PATROL:
			player = null

func _can_see_player() -> bool:
	if not player or not is_instance_valid(player):
		return false
	
	# Raycast hacia el jugador
	vision_ray.target_position = to_local(player.global_position + Vector3(0, 1, 0))
	vision_ray.force_raycast_update()
	
	if vision_ray.is_colliding():
		var collider = vision_ray.get_collider()
		return collider == player or collider.is_in_group("player")
	
	return false

func _player_has_drugs_visible() -> bool:
	# Verificar si el jugador tiene drogas visibles
	# El jugador tiene drogas visibles si tiene efectos activos o nivel de búsqueda
	if PlayerData.wanted_level > 0:
		return true
	
	# Probabilidad de detectar drogas basada en la distancia y efectos
	if PlayerData.drug_effects.size() > 0:
		var distance_to_player = global_position.distance_to(player.global_position)
		var detection_chance = 1.0 - (distance_to_player / detection_range)
		detection_chance *= PlayerData.get_total_effect_intensity()
		
		return randf() < detection_chance
	
	return false

func is_police() -> bool:
	return true
