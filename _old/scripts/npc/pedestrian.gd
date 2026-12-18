extends CharacterBody3D

# NPC peatón que puede ser robado

@export var walk_speed: float = 2.0
@export var wallet_min: float = 10.0
@export var wallet_max: float = 100.0

var wallet_amount: float = 0.0
var has_been_robbed: bool = false
var patrol_points: Array[Vector3] = []
var current_patrol_index: int = 0

@ontml var navigation_agent: NavigationAgent3D = $NavigationAgent3D
@ontml var animation_player: AnimationPlayer = $AnimationPlayer

func _ready():
	# Generar cantidad aleatoria en la cartera
	wallet_amount = randf_range(wallet_min, wallet_max)
	
	# Configurar puntos de patrulla
	_setup_patrol()

func _setup_patrol():
	var patrol_parent = get_parent().get_node_or_null("PedestrianPatrolPoints")
	if patrol_parent:
		for child in patrol_parent.get_children():
			if child is Marker3D:
				patrol_points.append(child.global_position)
	
	if patrol_points.is_empty():
		# Crear patrulla por defecto
		var pos = global_position
		patrol_points = [
			pos,
			pos + Vector3(randf_range(-10, 10), 0, randf_range(-10, 10)),
			pos + Vector3(randf_range(-10, 10), 0, randf_range(-10, 10))
		]
	
	if patrol_points.size() > 0:
		navigation_agent.target_position = patrol_points[0]

func _physics_process(delta):
	if patrol_points.is_empty():
		return
	
	# Ir al siguiente punto de patrulla
	if navigation_agent.is_navigation_finished():
		current_patrol_index = (current_patrol_index + 1) % patrol_points.size()
		navigation_agent.target_position = patrol_points[current_patrol_index]
		return
	
	var next_position = navigation_agent.get_next_path_position()
	var direction = (next_position - global_position).normalized()
	
	velocity = direction * walk_speed
	
	if direction.length() > 0.1:
		look_at(global_position + direction, Vector3.UP)
	
	move_and_slide()

func get_robbed() -> float:
	if has_been_robbed or wallet_amount <= 0:
		return 0.0
	
	has_been_robbed = true
	var stolen = wallet_amount
	wallet_amount = 0.0
	
	# Reacción del NPC
	_react_to_robbery()
	
	return stolen

func _react_to_robbery():
	# El NPC huye o grita
	walk_speed = 4.0  # Correr
	
	# Alertar a la policía cercana
	var nearby_police = get_tree().get_nodes_in_group("police")
	for cop in nearby_police:
		if cop.global_position.distance_to(global_position) < 20.0:
			if cop.has_method("report_crime"):
				cop.report_crime(global_position)
	
	# Volver a la velocidad normal después de un tiempo
	await get_tree().create_timer(10.0).timeout
	walk_speed = 2.0
	has_been_robbed = false
	wallet_amount = randf_range(wallet_min, wallet_max)
