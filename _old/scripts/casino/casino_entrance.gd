extends Area3D

# Sistema de entrada a casinos con verificación de dinero mínimo

@export var casino_id: String = "casino_low"
@export var required_money: float = 0.0
@export var casino_name: String = "Casino"

@onready var bouncer: Node3D = $Bouncer
@ontml var entrance_label: Label3D = $EntranceLabel
@ontml var interaction_prompt: Label3D = $InteractionPrompt

var player_in_range: bool = false
var player: CharacterBody3D = null

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	# Configurar label de entrada
	if entrance_label:
		entrance_label.text = casino_name
	
	if interaction_prompt:
		interaction_prompt.visible = false

func _on_body_entered(body):
	if body.is_in_group("player"):
		player = body
		player_in_range = true
		
		if interaction_prompt:
			interaction_prompt.visible = true

func _on_body_exited(body):
	if body == player:
		player_in_range = false
		player = null
		
		if interaction_prompt:
			interaction_prompt.visible = false

func _process(_delta):
	if player_in_range and Input.is_action_just_pressed("interact"):
		_try_enter_casino()

func _try_enter_casino():
	if not player:
		return
	
	# Verificar si puede entrar
	var check_result = GameManager.can_enter_casino(casino_id)
	
	if check_result["allowed"]:
		_allow_entry()
	else:
		_deny_entry(check_result["reason"])

func _allow_entry():
	# Animación del bouncer (asentir, moverse a un lado)
	if bouncer:
		_bouncer_allow_animation()
	
	_show_message("Bienvenido a %s" % casino_name)
	
	# Teletransportar al jugador al interior del casino
	var interior_spawn = get_node_or_null("../InteriorSpawn")
	if interior_spawn and player:
		player.global_position = interior_spawn.global_position

func _deny_entry(reason: String):
	# Animación del bouncer (negar con la cabeza)
	if bouncer:
		_bouncer_deny_animation()
	
	_show_message(reason)

func _bouncer_allow_animation():
	# Animación simple de asentimiento
	if not bouncer:
		return
	
	var original_rotation = bouncer.rotation
	
	var tween = create_tween()
	tween.tween_property(bouncer, "rotation:x", original_rotation.x - 0.3, 0.3)
	tween.tween_property(bouncer, "rotation:x", original_rotation.x, 0.3)

func _bouncer_deny_animation():
	# Animación simple de negación
	if not bouncer:
		return
	
	var original_rotation = bouncer.rotation
	
	var tween = create_tween()
	tween.tween_property(bouncer, "rotation:y", original_rotation.y - 0.4, 0.2)
	tween.tween_property(bouncer, "rotation:y", original_rotation.y + 0.4, 0.2)
	tween.tween_property(bouncer, "rotation:y", original_rotation.y, 0.2)

func _show_message(text: String):
	# Mostrar mensaje al jugador
	if player and player.has_method("_show_notification"):
		player._show_notification(text)
	else:
		print(text)

func interact(_player: Node):
	# Método alternativo de interacción
	_try_enter_casino()
