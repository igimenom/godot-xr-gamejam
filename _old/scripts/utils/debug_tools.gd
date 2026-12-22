extends Node

# Herramientas de debug para desarrollo

var debug_panel: Control
var fps_label: Label
var money_label: Label
var position_label: Label
var wanted_label: Label
var effects_label: Label

var god_mode: bool = false
var infinite_money: bool = false
var no_police: bool = false

func _ready():
	_create_debug_panel()

func _create_debug_panel():
	debug_panel = Control.new()
	debug_panel.name = "DebugPanel"
	debug_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	debug_panel.position = Vector2(10, 10)
	debug_panel.visible = false
	
	var panel_bg = Panel.new()
	panel_bg.custom_minimum_size = Vector2(300, 400)
	debug_panel.add_child(panel_bg)
	
	var vbox = VBoxContainer.new()
	vbox.position = Vector2(10, 10)
	panel_bg.add_child(vbox)
	
	# Labels
	var title = Label.new()
	title.text = "=== DEBUG PANEL ==="
	vbox.add_child(title)
	
	fps_label = Label.new()
	vbox.add_child(fps_label)
	
	money_label = Label.new()
	vbox.add_child(money_label)
	
	position_label = Label.new()
	vbox.add_child(position_label)
	
	wanted_label = Label.new()
	vbox.add_child(wanted_label)
	
	effects_label = Label.new()
	vbox.add_child(effects_label)
	
	# Separador
	var separator1 = HSeparator.new()
	vbox.add_child(separator1)
	
	# Botones
	var btn_add_money = Button.new()
	btn_add_money.text = "Agregar $1000"
	btn_add_money.pressed.connect(_add_money)
	vbox.add_child(btn_add_money)
	
	var btn_clear_wanted = Button.new()
	btn_clear_wanted.text = "Limpiar Búsqueda"
	btn_clear_wanted.pressed.connect(_clear_wanted)
	vbox.add_child(btn_clear_wanted)
	
	var btn_clear_effects = Button.new()
	btn_clear_effects.text = "Limpiar Efectos"
	btn_clear_effects.pressed.connect(_clear_effects)
	vbox.add_child(btn_clear_effects)
	
	var btn_teleport_casino = Button.new()
	btn_teleport_casino.text = "Teleport: Casino"
	btn_teleport_casino.pressed.connect(_teleport_casino)
	vbox.add_child(btn_teleport_casino)
	
	var separator2 = HSeparator.new()
	vbox.add_child(separator2)
	
	# Toggles
	var toggle_god = CheckBox.new()
	toggle_god.text = "God Mode"
	toggle_god.toggled.connect(_toggle_god_mode)
	vbox.add_child(toggle_god)
	
	var toggle_infinite_money = CheckBox.new()
	toggle_infinite_money.text = "Dinero Infinito"
	toggle_infinite_money.toggled.connect(_toggle_infinite_money)
	vbox.add_child(toggle_infinite_money)
	
	var toggle_no_police = CheckBox.new()
	toggle_no_police.text = "Sin Policía"
	toggle_no_police.toggled.connect(_toggle_no_police)
	vbox.add_child(toggle_no_police)
	
	# Agregar al árbol de escenas
	get_tree().root.add_child(debug_panel)

func _process(_delta):
	if Input.is_action_just_pressed("ui_text_completion_replace"):  # F12
		_toggle_debug_panel()
	
	if debug_panel and debug_panel.visible:
		_update_debug_info()

func _toggle_debug_panel():
	if debug_panel:
		debug_panel.visible = !debug_panel.visible

func _update_debug_info():
	# FPS
	fps_label.text = "FPS: %d" % Engine.get_frames_per_second()
	
	# Dinero
	money_label.text = "Dinero: $%.0f" % PlayerData.money
	
	# Posición del jugador
	var player = get_tree().get_first_node_in_group("player")
	if player:
		position_label.text = "Pos: %.1f, %.1f, %.1f" % [
			player.global_position.x,
			player.global_position.y,
			player.global_position.z
		]
	
	# Nivel de búsqueda
	wanted_label.text = "Búsqueda: %d" % PlayerData.wanted_level
	
	# Efectos activos
	var effects_text = "Efectos: "
	if PlayerData.drug_effects.size() == 0:
		effects_text += "Ninguno"
	else:
		for effect in PlayerData.drug_effects.keys():
			effects_text += "%s " % effect
	effects_label.text = effects_text

func _add_money():
	PlayerData.add_money(1000)

func _clear_wanted():
	PlayerData.clear_wanted_level()

func _clear_effects():
	PlayerData.drug_effects.clear()
	PlayerData.drunk_level = 0.0
	PlayerData.is_drunk = false

func _teleport_casino():
	var player = get_tree().get_first_node_in_group("player")
	if player:
		# Coordenadas de ejemplo - ajustar según tu mapa
		player.global_position = Vector3(0, 1, 0)

func _toggle_god_mode(enabled: bool):
	god_mode = enabled
	print("God Mode: ", "ON" if enabled else "OFF")

func _toggle_infinite_money(enabled: bool):
	infinite_money = enabled
	if enabled:
		PlayerData.money = 999999
	print("Infinite Money: ", "ON" if enabled else "OFF")

func _toggle_no_police(enabled: bool):
	no_police = enabled
	var police_officers = get_tree().get_nodes_in_group("police")
	for cop in police_officers:
		cop.set_process(!enabled)
		cop.set_physics_process(!enabled)
	print("No Police: ", "ON" if enabled else "OFF")

# Funciones que otros scripts pueden llamar
func is_god_mode() -> bool:
	return god_mode

func is_infinite_money() -> bool:
	return infinite_money

func is_no_police() -> bool:
	return no_police

# Comandos de consola
func execute_command(command: String, args: Array):
	match command:
		"money":
			if args.size() > 0:
				var amount = float(args[0])
				PlayerData.add_money(amount)
				print("Agregado $%.0f" % amount)
		
		"wanted":
			if args.size() > 0:
				var level = int(args[0])
				PlayerData.wanted_level = clamp(level, 0, 5)
				print("Nivel de búsqueda: %d" % level)
		
		"tp":
			if args.size() >= 3:
				var player = get_tree().get_first_node_in_group("player")
				if player:
					player.global_position = Vector3(
						float(args[0]),
						float(args[1]),
						float(args[2])
					)
					print("Teleportado a: ", player.global_position)
		
		"god":
			god_mode = !god_mode
			print("God Mode: ", "ON" if god_mode else "OFF")
		
		"give":
			if args.size() > 0:
				var item = args[0]
				match item:
					"alcohol":
						PlayerData.consume_substance(PlayerData.SubstanceType.ALCOHOL, 1.0)
					"marijuana":
						PlayerData.consume_substance(PlayerData.SubstanceType.MARIJUANA, 1.0)
					"cocaine":
						PlayerData.consume_substance(PlayerData.SubstanceType.COCAINE, 1.0)
					"lsd":
						PlayerData.consume_substance(PlayerData.SubstanceType.LSD, 1.0)
				print("Dada sustancia: ", item)
		
		"clear":
			_clear_effects()
			print("Efectos limpiados")
		
		"help":
			print("Comandos disponibles:")
			print("  money <cantidad> - Agregar dinero")
			print("  wanted <nivel> - Establecer nivel de búsqueda")
			print("  tp <x> <y> <z> - Teletransportar")
			print("  god - Toggle god mode")
			print("  give <item> - Dar sustancia (alcohol, marijuana, cocaine, lsd)")
			print("  clear - Limpiar efectos de drogas")
		
		_:
			print("Comando desconocido: ", command)
			print("Escribe 'help' para ver comandos disponibles")
