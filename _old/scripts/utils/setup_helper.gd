@tool
extends EditorScript

# Script de ayuda para configurar el proyecto automáticamente
# Ejecutar desde: File → Run (en Godot Editor)

func _run():
	print("=== Setup Helper - Gran Casino Imperial ===")
	print("")
	
	_check_project_structure()
	_check_autoloads()
	_check_input_map()
	_check_layer_names()
	_provide_recommendations()
	
	print("")
	print("=== Setup Complete ===")

func _check_project_structure():
	print("📁 Verificando estructura de carpetas...")
	
	var required_folders = [
		"res://scenes/",
		"res://scripts/",
		"res://shaders/",
		"res://assets/",
		"res://assets/models/",
		"res://assets/textures/",
		"res://assets/audio/",
		"res://assets/fonts/"
	]
	
	for folder in required_folders:
		if not DirAccess.dir_exists_absolute(folder):
			print("  ⚠️  Falta: ", folder)
			DirAccess.make_dir_recursive_absolute(folder)
			print("  ✅ Creado: ", folder)
		else:
			print("  ✅ Existe: ", folder)

func _check_autoloads():
	print("")
	print("🔧 Verificando AutoLoads...")
	
	var required_autoloads = {
		"GameManager": "res://scripts/singletons/game_manager.gd",
		"PlayerData": "res://scripts/singletons/player_data.gd"
	}
	
	for autoload_name in required_autoloads.keys():
		var path = required_autoloads[autoload_name]
		if FileAccess.file_exists(path):
			print("  ✅ Script existe: ", autoload_name, " (", path, ")")
		else:
			print("  ❌ Falta script: ", autoload_name, " (", path, ")")

func _check_input_map():
	print("")
	print("🎮 Verificando Input Map...")
	
	var required_actions = [
		"move_forward",
		"move_back",
		"move_left",
		"move_right",
		"sprint",
		"jump",
		"toggle_camera",
		"interact",
		"steal",
		"bribe_police"
	]
	
	for action in required_actions:
		if InputMap.has_action(action):
			print("  ✅ Acción configurada: ", action)
		else:
			print("  ⚠️  Falta acción: ", action)

func _check_layer_names():
	print("")
	print("🏷️  Verificando Collision Layers...")
	
	var required_layers = {
		1: "World",
		2: "Player",
		3: "NPC",
		4: "Interactive",
		5: "Vehicle"
	}
	
	print("  ℹ️  Verifica manualmente en Project Settings → Layer Names → 3D Physics")
	for layer_num in required_layers.keys():
		print("    Layer ", layer_num, " debería ser: ", required_layers[layer_num])

func _provide_recommendations():
	print("")
	print("💡 Recomendaciones:")
	print("")
	print("1. 📐 CREAR ESCENAS BÁSICAS:")
	print("   - main_menu.tscn")
	print("   - casino_world.tscn con:")
	print("     * NavigationRegion3D")
	print("     * Suelo con colisión")
	print("     * Player (CharacterBody3D)")
	print("     * DirectionalLight3D")
	print("     * WorldEnvironment")
	print("")
	
	print("2. 🎨 DESCARGAR ASSETS PLACEHOLDER:")
	print("   - Kenney.nl → Buscar 'Casino' o 'City'")
	print("   - Importar modelos .glb a assets/models/")
	print("   - Importar texturas a assets/textures/")
	print("")
	
	print("3. 🗺️  CONFIGURAR NAVEGACIÓN:")
	print("   - En NavigationRegion3D:")
	print("   - Create Navigation Mesh")
	print("   - Bake NavigationMesh")
	print("")
	
	print("4. ▶️  TESTING:")
	print("   - Configurar main_menu.tscn como escena principal")
	print("   - Presionar F5")
	print("   - Verificar movimiento")
	print("   - Testear interacciones (E, F, H)")
	print("")
	
	print("5. 🐛 DEBUG:")
	print("   - Presiona F12 en juego para Debug Panel")
	print("   - Usa comandos de consola (ver GUIA_RAPIDA.md)")
	print("")
	
	print("6. 📚 DOCUMENTACIÓN:")
	print("   - Lee README.md para overview completo")
	print("   - Lee GUIA_RAPIDA.md para setup detallado")
	print("   - Lee ARQUITECTURA.md para entender el código")
	print("   - Lee TODO.md para ver qué falta")

func _create_basic_scene_templates():
	print("")
	print("🎬 Creando templates de escenas básicas...")
	
	# Crear escena de menú principal
	if not FileAccess.file_exists("res://scenes/main_menu.tscn"):
		var menu_scene = Control.new()
		menu_scene.name = "MainMenu"
		
		var packed = PackedScene.new()
		packed.pack(menu_scene)
		ResourceSaver.save(packed, "res://scenes/main_menu.tscn")
		
		print("  ✅ Creado: main_menu.tscn")
	
	# Crear escena del mundo
	if not FileAccess.file_exists("res://scenes/casino_world.tscn"):
		var world_scene = Node3D.new()
		world_scene.name = "CasinoWorld"
		
		var packed = PackedScene.new()
		packed.pack(world_scene)
		ResourceSaver.save(packed, "res://scenes/casino_world.tscn")
		
		print("  ✅ Creado: casino_world.tscn")

# Comandos útiles que se pueden ejecutar desde este script
func create_placeholder_cube(name: String, size: Vector3, position: Vector3) -> MeshInstance3D:
	var mesh_instance = MeshInstance3D.new()
	mesh_instance.name = name
	
	var box_mesh = BoxMesh.new()
	box_mesh.size = size
	mesh_instance.mesh = box_mesh
	
	mesh_instance.position = position
	
	return mesh_instance

func create_basic_player() -> CharacterBody3D:
	var player = CharacterBody3D.new()
	player.name = "Player"
	
	# Colisión
	var collision = CollisionShape3D.new()
	var capsule = CapsuleShape3D.new()
	capsule.radius = 0.5
	capsule.height = 1.8
	collision.shape = capsule
	player.add_child(collision)
	collision.owner = player
	
	# Cámara pivot
	var cam_pivot = Node3D.new()
	cam_pivot.name = "CameraPivot"
	cam_pivot.position = Vector3(0, 1.6, 0)
	player.add_child(cam_pivot)
	cam_pivot.owner = player
	
	# Primera persona
	var fp_cam = Camera3D.new()
	fp_cam.name = "FirstPersonCamera"
	fp_cam.current = true
	cam_pivot.add_child(fp_cam)
	fp_cam.owner = player
	
	# Tercera persona
	var tp_cam = Camera3D.new()
	tp_cam.name = "ThirdPersonCamera"
	tp_cam.position = Vector3(0, 1, 5)
	tp_cam.current = false
	cam_pivot.add_child(tp_cam)
	tp_cam.owner = player
	
	# Interaction ray
	var ray = RayCast3D.new()
	ray.name = "InteractionRay"
	ray.target_position = Vector3(0, 0, -3)
	cam_pivot.add_child(ray)
	ray.owner = player
	
	# Script
	var script = load("res://scripts/player/player_controller.gd")
	if script:
		player.set_script(script)
	
	return player

func create_basic_ground(size: Vector2 = Vector2(100, 100)) -> StaticBody3D:
	var ground = StaticBody3D.new()
	ground.name = "Ground"
	
	# Mesh
	var mesh_instance = MeshInstance3D.new()
	var plane_mesh = PlaneMesh.new()
	plane_mesh.size = size
	mesh_instance.mesh = plane_mesh
	ground.add_child(mesh_instance)
	mesh_instance.owner = ground
	
	# Collision
	var collision = CollisionShape3D.new()
	var box_shape = BoxShape3D.new()
	box_shape.size = Vector3(size.x, 0.1, size.y)
	collision.shape = box_shape
	collision.position = Vector3(0, -0.05, 0)
	ground.add_child(collision)
	collision.owner = ground
	
	return ground
