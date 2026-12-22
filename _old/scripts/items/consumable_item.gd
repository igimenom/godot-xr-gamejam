extends Node3D

# Item consumible (drogas, alcohol)

@export_enum("Alcohol", "Marijuana", "Cocaine", "LSD") var substance_type: int = 0
@export var item_name: String = "Sustancia"
@export var cost: float = 50.0
@export var is_illegal: bool = true

@ontml var mesh_instance: MeshInstance3D = $MeshInstance3D
@ontml var interaction_area: Area3D = $InteractionArea
@ontml var label: Label3D = $Label3D

var player_in_range: bool = false
var player: Node = null

func _ready():
	interaction_area.body_entered.connect(_on_body_entered)
	interaction_area.body_exited.connect(_on_body_exited)
	
	if label:
		label.text = "%s - $%.0f" % [item_name, cost]
		label.visible = false

func _on_body_entered(body):
	if body.is_in_group("player"):
		player = body
		player_in_range = true
		if label:
			label.visible = true

func _on_body_exited(body):
	if body == player:
		player_in_range = false
		player = null
		if label:
			label.visible = false

func _process(_delta):
	if player_in_range and Input.is_action_just_pressed("interact"):
		_try_purchase()

func _try_purchase():
	if not player:
		return
	
	if PlayerData.money < cost:
		_show_message("No tienes suficiente dinero")
		return
	
	# Comprar y consumir
	PlayerData.remove_money(cost)
	
	# Aplicar efecto
	PlayerData.consume_substance(substance_type, 1.0)
	
	_show_message("Has consumido %s" % item_name)
	
	# Si es ilegal, aumentar búsqueda si hay policía cerca
	if is_illegal:
		_check_for_police()
	
	# Respawnear después de un tiempo
	visible = false
	await get_tree().create_timer(randf_range(30.0, 60.0)).timeout
	visible = true

func _check_for_police():
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsShapeQueryParameters3D.new()
	var sphere = SphereShape3D.new()
	sphere.radius = 20.0
	query.shape = sphere
	query.transform = global_transform
	query.collision_mask = 4  # Layer 3: NPC
	
	var results = space_state.intersect_shape(query)
	
	for result in results:
		var npc = result.collider
		if npc.has_method("is_police") and npc.is_police():
			# Policía vio la compra
			PlayerData.increase_wanted_level()
			_show_message("¡La policía te vio!")
			break

func _show_message(text: String):
	if player and player.has_method("_show_notification"):
		player._show_notification(text)
	else:
		print(text)

func interact(_player: Node):
	# Método alternativo de interacción
	_try_purchase()
