extends Node3D

@export var spawn_interval: float = 5.0
@export var max_vehicles: int = 10
@export var vehicle_scene: PackedScene

var spawn_points: Array[Marker3D] = []
var vehicle_paths: Dictionary = {}  # spawn_point -> Array[Vector3]
var active_vehicles: Array[VehicleBody3D] = []
var spawn_timer: float = 0.0

func _ready():
	# Buscar puntos de spawn
	_setup_spawn_points()
	_setup_vehicle_paths()

func _setup_spawn_points():
	var spawn_parent = get_node_or_null("SpawnPoints")
	if spawn_parent:
		for child in spawn_parent.get_children():
			if child is Marker3D:
				spawn_points.append(child)

func _setup_vehicle_paths():
	# Configurar rutas para cada punto de spawn
	# Las rutas deben seguir curvas y evitar edificios
	
	for i in range(spawn_points.size()):
		var spawn = spawn_points[i]
		var path: Array[Vector3] = []
		
		# Buscar waypoints asociados a este spawn point
		var waypoints_parent = spawn.get_node_or_null("Waypoints")
		if waypoints_parent:
			for waypoint in waypoints_parent.get_children():
				if waypoint is Marker3D:
					path.append(waypoint.global_position)
		else:
			# Crear ruta por defecto (curva simple)
			path = _generate_curved_path(spawn.global_position)
		
		vehicle_paths[spawn] = path

func _generate_curved_path(start_pos: Vector3) -> Array[Vector3]:
	# Generar una ruta curva para evitar que los coches vayan en línea recta
	var path: Array[Vector3] = []
	var current_pos = start_pos
	
	# Crear curva con múltiples puntos
	for i in range(8):
		var angle = (i / 8.0) * PI * 0.5  # Curva de 90 grados
		var radius = 50.0
		var offset = Vector3(
			cos(angle) * radius,
			0,
			sin(angle) * radius
		)
		path.append(current_pos + offset)
	
	# Punto final alejado
	path.append(current_pos + Vector3(100, 0, 100))
	
	return path

func _process(delta):
	spawn_timer += delta
	
	if spawn_timer >= spawn_interval and active_vehicles.size() < max_vehicles:
		_spawn_vehicle()
		spawn_timer = 0.0
	
	# Limpiar vehículos destruidos
	active_vehicles = active_vehicles.filter(func(v): return is_instance_valid(v))

func _spawn_vehicle():
	if spawn_points.is_empty() or not vehicle_scene:
		return
	
	# Elegir punto de spawn aleatorio
	var spawn_point = spawn_points[randi() % spawn_points.size()]
	
	# Crear vehículo
	var vehicle = vehicle_scene.instantiate()
	add_child(vehicle)
	
	vehicle.global_position = spawn_point.global_position
	vehicle.global_rotation = spawn_point.global_rotation
	
	# Asignar ruta
	if vehicle_paths.has(spawn_point):
		vehicle.set_path(vehicle_paths[spawn_point])
	
	active_vehicles.append(vehicle)
