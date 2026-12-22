extends VehicleBody3D

@export var max_speed: float = 20.0
@export var acceleration: float = 5.0
@export var turn_speed: float = 1.5

var current_path: Array[Vector3] = []
var current_waypoint_index: int = 0
var is_active: bool = true

@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D

func _ready():
	# Configurar navegación
	navigation_agent.path_desired_distance = 2.0
	navigation_agent.target_desired_distance = 2.0

func set_path(waypoints: Array[Vector3]):
	current_path = waypoints
	current_waypoint_index = 0
	if current_path.size() > 0:
		navigation_agent.target_position = current_path[0]

func _physics_process(delta):
	if not is_active or current_path.is_empty():
		return
	
	# Verificar si llegamos al waypoint actual
	if navigation_agent.is_navigation_finished():
		current_waypoint_index += 1
		
		if current_waypoint_index >= current_path.size():
			# Fin del recorrido - destruir o reciclar vehículo
			_despawn_vehicle()
			return
		
		navigation_agent.target_position = current_path[current_waypoint_index]
	
	# Obtener dirección al siguiente punto
	var next_position = navigation_agent.get_next_path_position()
	var direction = (next_position - global_position).normalized()
	
	# Aplicar aceleración
	var target_velocity = direction * max_speed
	var current_velocity = linear_velocity
	linear_velocity = current_velocity.lerp(target_velocity, acceleration * delta)
	
	# Rotar el vehículo hacia la dirección de movimiento
	if direction.length() > 0.1:
		var target_transform = global_transform.looking_at(global_position + direction, Vector3.UP)
		global_transform = global_transform.interpolate_with(target_transform, turn_speed * delta)

func _despawn_vehicle():
	queue_free()

func _on_body_entered(body):
	# Colisión con otros objetos
	if body.is_in_group("player"):
		# Daño al jugador si es necesario
		pass
	elif body is VehicleBody3D:
		# Colisión con otro vehículo - reducir velocidad
		linear_velocity *= 0.5
