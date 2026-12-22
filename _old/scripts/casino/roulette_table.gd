extends Node3D

# Mesa de Ruleta con sistema de apuestas completo

signal spin_started
signal spin_completed(winning_number: int, payout: float)

@export var min_bet: float = 5.0
@export var max_bet: float = 500.0

# UI
@ontml var ui_panel: Control = $UI/RoulettePanel
@ontml var wheel_display: Label = $UI/RoulettePanel/WheelDisplay
@ontml var winning_number_label: Label = $UI/RoulettePanel/WinningNumberLabel
@ontml var bet_summary_label: Label = $UI/RoulettePanel/BetSummaryLabel
@ontml var message_label: Label = $UI/RoulettePanel/MessageLabel
@ontml var total_bet_label: Label = $UI/RoulettePanel/TotalBetLabel

# Betting UI
@ontml var bet_amount_input: SpinBox = $UI/RoulettePanel/BetControls/BetAmount
@ontml var btn_spin: Button = $UI/RoulettePanel/ActionButtons/SpinButton
@ontml var btn_clear_bets: Button = $UI/RoulettePanel/ActionButtons/ClearBetsButton
@ontml var btn_repeat_bet: Button = $UI/RoulettePanel/ActionButtons/RepeatBetButton

# Betting grids
@ontml var numbers_grid: GridContainer = $UI/RoulettePanel/NumbersGrid
@ontml var outside_bets_container: VBoxContainer = $UI/RoulettePanel/OutsideBets

var is_spinning: bool = false
var current_bets: Dictionary = {}  # {bet_type: amount}
var last_bets: Dictionary = {}
var total_bet: float = 0.0
var bet_amount: float = 5.0

# Números de la ruleta (Europea: 0-36)
var roulette_numbers = range(0, 37)
var red_numbers = [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36]
var black_numbers = [2, 4, 6, 8, 10, 11, 13, 15, 17, 20, 22, 24, 26, 28, 29, 31, 33, 35]

func _ready():
	ui_panel.visible = false
	_setup_ui()

func _setup_ui():
	# Botones de acción
	btn_spin.pressed.connect(_on_spin_pressed)
	btn_clear_bets.pressed.connect(_on_clear_bets_pressed)
	btn_repeat_bet.pressed.connect(_on_repeat_bet_pressed)
	
	bet_amount_input.value_changed.connect(_on_bet_amount_changed)
	bet_amount_input.min_value = min_bet
	bet_amount_input.max_value = max_bet
	bet_amount_input.value = min_bet
	
	# Crear botones de números
	_create_number_buttons()
	_create_outside_bet_buttons()

func _create_number_buttons():
	if not numbers_grid:
		return
	
	# Limpiar grid
	for child in numbers_grid.get_children():
		child.queue_free()
	
	# Crear botón para cada número
	for num in roulette_numbers:
		var btn = Button.new()
		btn.text = str(num)
		btn.custom_minimum_size = Vector2(50, 50)
		
		# Color según número
		if num == 0:
			btn.modulate = Color.GREEN
		elif num in red_numbers:
			btn.modulate = Color.RED
		else:
			btn.modulate = Color.BLACK
		
		btn.pressed.connect(_on_number_bet.bind(num))
		numbers_grid.add_child(btn)

func _create_outside_bet_buttons():
	if not outside_bets_container:
		return
	
	# Apuestas exteriores
	var outside_bets = [
		{"name": "Rojo", "type": "red"},
		{"name": "Negro", "type": "black"},
		{"name": "Par", "type": "even"},
		{"name": "Impar", "type": "odd"},
		{"name": "1-18", "type": "low"},
		{"name": "19-36", "type": "high"},
		{"name": "1ra Docena (1-12)", "type": "dozen_1"},
		{"name": "2da Docena (13-24)", "type": "dozen_2"},
		{"name": "3ra Docena (25-36)", "type": "dozen_3"},
		{"name": "1ra Columna", "type": "column_1"},
		{"name": "2da Columna", "type": "column_2"},
		{"name": "3ra Columna", "type": "column_3"}
	]
	
	for bet_data in outside_bets:
		var btn = Button.new()
		btn.text = bet_data["name"]
		btn.custom_minimum_size = Vector2(150, 40)
		btn.pressed.connect(_on_outside_bet.bind(bet_data["type"]))
		outside_bets_container.add_child(btn)

func interact(player: Node):
	if PlayerData.money < min_bet:
		_show_message("Necesitas al menos $%.0f para jugar" % min_bet)
		return
	
	ui_panel.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_update_ui()

func _on_bet_amount_changed(value: float):
	bet_amount = value

func _on_number_bet(number: int):
	if is_spinning:
		return
	
	var bet_key = "number_%d" % number
	_place_bet(bet_key, bet_amount)
	_show_message("Apostaste $%.0f al %d" % [bet_amount, number])

func _on_outside_bet(bet_type: String):
	if is_spinning:
		return
	
	_place_bet(bet_type, bet_amount)
	_show_message("Apostaste $%.0f a %s" % [bet_amount, bet_type])

func _place_bet(bet_key: String, amount: float):
	if PlayerData.money < amount:
		_show_message("No tienes suficiente dinero")
		return
	
	if not current_bets.has(bet_key):
		current_bets[bet_key] = 0.0
	
	current_bets[bet_key] += amount
	total_bet += amount
	PlayerData.remove_money(amount)
	
	_update_ui()

func _on_clear_bets_pressed():
	if is_spinning:
		return
	
	# Devolver todo el dinero apostado
	PlayerData.add_money(total_bet)
	current_bets.clear()
	total_bet = 0.0
	_update_ui()
	_show_message("Apuestas borradas")

func _on_repeat_bet_pressed():
	if is_spinning or last_bets.is_empty():
		return
	
	# Repetir apuestas anteriores
	var total_needed = 0.0
	for amount in last_bets.values():
		total_needed += amount
	
	if PlayerData.money < total_needed:
		_show_message("No tienes suficiente dinero")
		return
	
	current_bets = last_bets.duplicate()
	total_bet = total_needed
	PlayerData.remove_money(total_bet)
	_update_ui()
	_show_message("Apuestas repetidas")

func _on_spin_pressed():
	if is_spinning:
		return
	
	if current_bets.is_empty():
		_show_message("Coloca al menos una apuesta")
		return
	
	_spin_wheel()

func _spin_wheel():
	is_spinning = true
	btn_spin.disabled = true
	spin_started.emit()
	
	_show_message("Girando...")
	
	# Animación de giro (mostrar números aleatorios)
	for i in range(20):
		var temp_number = randi() % 37
		wheel_display.text = str(temp_number)
		await get_tree().create_timer(0.1).timeout
	
	# Resultado final
	var winning_number = randi() % 37
	wheel_display.text = str(winning_number)
	winning_number_label.text = "¡Número ganador: %d!" % winning_number
	
	# Colorear según resultado
	if winning_number == 0:
		winning_number_label.add_theme_color_override("font_color", Color.GREEN)
	elif winning_number in red_numbers:
		winning_number_label.add_theme_color_override("font_color", Color.RED)
	else:
		winning_number_label.add_theme_color_override("font_color", Color.BLACK)
	
	# Calcular pagos
	var total_payout = _calculate_payouts(winning_number)
	
	if total_payout > 0:
		PlayerData.add_money(total_payout)
		_show_message("¡Ganaste $%.0f!" % total_payout)
	else:
		_show_message("Perdiste - Intenta de nuevo")
	
	spin_completed.emit(winning_number, total_payout)
	
	# Guardar apuestas para repetir
	last_bets = current_bets.duplicate()
	
	# Limpiar apuestas actuales
	current_bets.clear()
	total_bet = 0.0
	
	is_spinning = false
	btn_spin.disabled = false
	_update_ui()

func _calculate_payouts(winning_number: int) -> float:
	var total_payout = 0.0
	
	for bet_key in current_bets.keys():
		var bet_amount_placed = current_bets[bet_key]
		var multiplier = 0
		
		# Número directo (paga 35:1)
		if bet_key.begins_with("number_"):
			var bet_number = int(bet_key.replace("number_", ""))
			if bet_number == winning_number:
				multiplier = 35
		
		# Rojo/Negro (paga 1:1)
		elif bet_key == "red":
			if winning_number in red_numbers:
				multiplier = 1
		elif bet_key == "black":
			if winning_number in black_numbers:
				multiplier = 1
		
		# Par/Impar (paga 1:1)
		elif bet_key == "even":
			if winning_number != 0 and winning_number % 2 == 0:
				multiplier = 1
		elif bet_key == "odd":
			if winning_number != 0 and winning_number % 2 == 1:
				multiplier = 1
		
		# 1-18 / 19-36 (paga 1:1)
		elif bet_key == "low":
			if winning_number >= 1 and winning_number <= 18:
				multiplier = 1
		elif bet_key == "high":
			if winning_number >= 19 and winning_number <= 36:
				multiplier = 1
		
		# Docenas (paga 2:1)
		elif bet_key == "dozen_1":
			if winning_number >= 1 and winning_number <= 12:
				multiplier = 2
		elif bet_key == "dozen_2":
			if winning_number >= 13 and winning_number <= 24:
				multiplier = 2
		elif bet_key == "dozen_3":
			if winning_number >= 25 and winning_number <= 36:
				multiplier = 2
		
		# Columnas (paga 2:1)
		elif bet_key == "column_1":
			if winning_number % 3 == 1 and winning_number != 0:
				multiplier = 2
		elif bet_key == "column_2":
			if winning_number % 3 == 2:
				multiplier = 2
		elif bet_key == "column_3":
			if winning_number % 3 == 0 and winning_number != 0:
				multiplier = 2
		
		if multiplier > 0:
			total_payout += bet_amount_placed * (multiplier + 1)  # +1 para devolver la apuesta
	
	return total_payout

func _update_ui():
	total_bet_label.text = "Total apostado: $%.0f" % total_bet
	
	# Resumen de apuestas
	var bet_summary = ""
	for bet_key in current_bets.keys():
		bet_summary += "%s: $%.0f\n" % [bet_key, current_bets[bet_key]]
	
	if bet_summary.is_empty():
		bet_summary = "Sin apuestas"
	
	bet_summary_label.text = bet_summary
	
	btn_spin.disabled = current_bets.is_empty() or is_spinning
	btn_repeat_bet.disabled = last_bets.is_empty() or is_spinning

func _show_message(text: String):
	message_label.text = text
