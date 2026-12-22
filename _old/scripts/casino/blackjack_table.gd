extends Node3D

# Sistema de Blackjack mejorado con UI clara y sistema de apuestas

signal game_started
signal game_ended(won: bool, amount: float)

@export var min_bet: float = 10.0
@export var max_bet: float = 500.0

# Nodos UI
@onready var ui_panel: Control = $UI/BlackjackPanel
@onready var bet_label: Label = $UI/BlackjackPanel/BetLabel
@onready var player_hand_container: HBoxContainer = $UI/BlackjackPanel/PlayerHandContainer
@onready var dealer_hand_container: HBoxContainer = $UI/BlackjackPanel/DealerHandContainer
@onready var player_score_label: Label = $UI/BlackjackPanel/PlayerScoreLabel
@onready var dealer_score_label: Label = $UI/BlackjackPanel/DealerScoreLabel
@onready var message_label: Label = $UI/BlackjackPanel/MessageLabel
@onready var bet_input: SpinBox = $UI/BlackjackPanel/BetContainer/BetInput
@onready var btn_bet_10: Button = $UI/BlackjackPanel/BetContainer/Bet10
@onready var btn_bet_50: Button = $UI/BlackjackPanel/BetContainer/Bet50
@onready var btn_bet_100: Button = $UI/BlackjackPanel/BetContainer/Bet100
@onready var btn_bet_max: Button = $UI/BlackjackPanel/BetContainer/BetMax
@onready var btn_deal: Button = $UI/BlackjackPanel/ActionButtons/DealButton
@ontml var btn_hit: Button = $UI/BlackjackPanel/ActionButtons/HitButton
@onready var btn_stand: Button = $UI/BlackjackPanel/ActionButtons/StandButton
@onready var btn_double: Button = $UI/BlackjackPanel/ActionButtons/DoubleButton
@onready var btn_quit: Button = $UI/BlackjackPanel/ActionButtons/QuitButton

enum GameState {
	BETTING,
	DEALING,
	PLAYER_TURN,
	DEALER_TURN,
	GAME_OVER
}

var current_state: GameState = GameState.BETTING
var deck: Array[Dictionary] = []
var player_hand: Array[Dictionary] = []
var dealer_hand: Array[Dictionary] = []
var current_bet: float = 10.0
var can_double_down: bool = false

func _ready():
	_setup_ui()
	_reset_game()

func _setup_ui():
	ui_panel.visible = false
	
	# Conectar botones de apuesta rápida
	btn_bet_10.pressed.connect(func(): _quick_bet(10))
	btn_bet_50.pressed.connect(func(): _quick_bet(50))
	btn_bet_100.pressed.connect(func(): _quick_bet(100))
	btn_bet_max.pressed.connect(func(): _quick_bet(min(PlayerData.money, max_bet)))
	
	# Conectar botones de acción
	btn_deal.pressed.connect(_on_deal_pressed)
	btn_hit.pressed.connect(_on_hit_pressed)
	btn_stand.pressed.connect(_on_stand_pressed)
	btn_double.pressed.connect(_on_double_down_pressed)
	btn_quit.pressed.connect(_on_quit_pressed)
	
	# Configurar bet input
	bet_input.min_value = min_bet
	bet_input.max_value = max_bet
	bet_input.value = min_bet
	bet_input.step = 10
	bet_input.value_changed.connect(_on_bet_changed)

func interact(player: Node):
	# Verificar si el jugador puede entrar
	if PlayerData.money < min_bet:
		_show_message("Necesitas al menos $%.0f para jugar" % min_bet)
		return
	
	ui_panel.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_reset_game()

func _reset_game():
	current_state = GameState.BETTING
	player_hand.clear()
	dealer_hand.clear()
	can_double_down = false
	
	_update_ui()
	_show_message("Coloca tu apuesta")

func _create_deck() -> Array[Dictionary]:
	var suits = ["♠", "♥", "♦", "♣"]
	var ranks = ["A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K"]
	var new_deck: Array[Dictionary] = []
	
	for suit in suits:
		for rank in ranks:
			var value = 0
			if rank == "A":
				value = 11  # El As vale 11 por defecto, se ajusta después si es necesario
			elif rank in ["J", "Q", "K"]:
				value = 10
			else:
				value = int(rank)
			
			new_deck.append({
				"suit": suit,
				"rank": rank,
				"value": value
			})
	
	# Mezclar
	new_deck.shuffle()
	return new_deck

func _deal_card(hand: Array[Dictionary]) -> Dictionary:
	if deck.is_empty():
		deck = _create_deck()
	
	var card = deck.pop_front()
	hand.append(card)
	return card

func _calculate_hand_value(hand: Array[Dictionary]) -> int:
	var total = 0
	var aces = 0
	
	for card in hand:
		total += card["value"]
		if card["rank"] == "A":
			aces += 1
	
	# Ajustar ases si es necesario
	while total > 21 and aces > 0:
		total -= 10
		aces -= 1
	
	return total

func _quick_bet(amount: float):
	if current_state != GameState.BETTING:
		return
	
	var actual_bet = min(amount, min(PlayerData.money, max_bet))
	bet_input.value = actual_bet
	current_bet = actual_bet
	_update_ui()

func _on_bet_changed(value: float):
	current_bet = value

func _on_deal_pressed():
	if current_state != GameState.BETTING:
		return
	
	if current_bet > PlayerData.money:
		_show_message("No tienes suficiente dinero")
		return
	
	if current_bet < min_bet:
		_show_message("Apuesta mínima: $%.0f" % min_bet)
		return
	
	# Deducir apuesta
	PlayerData.remove_money(current_bet)
	
	# Crear nuevo mazo y repartir cartas
	deck = _create_deck()
	player_hand.clear()
	dealer_hand.clear()
	
	_deal_card(player_hand)
	_deal_card(dealer_hand)
	_deal_card(player_hand)
	_deal_card(dealer_hand)
	
	current_state = GameState.PLAYER_TURN
	can_double_down = player_hand.size() == 2 and PlayerData.money >= current_bet
	
	_update_ui()
	
	# Verificar blackjack natural
	var player_value = _calculate_hand_value(player_hand)
	var dealer_value = _calculate_hand_value(dealer_hand)
	
	if player_value == 21:
		if dealer_value == 21:
			_end_game(false, 0)  # Empate
			_show_message("Empate - Blackjack ambos")
		else:
			_end_game(true, current_bet * 2.5)  # Blackjack paga 3:2
			_show_message("¡BLACKJACK! Ganas $%.0f" % (current_bet * 2.5))
	elif dealer_value == 21:
		_end_game(false, 0)
		_show_message("El dealer tiene Blackjack")

func _on_hit_pressed():
	if current_state != GameState.PLAYER_TURN:
		return
	
	_deal_card(player_hand)
	can_double_down = false
	_update_ui()
	
	var player_value = _calculate_hand_value(player_hand)
	if player_value > 21:
		_end_game(false, 0)
		_show_message("Te pasaste! Pierdes $%.0f" % current_bet)
	elif player_value == 21:
		_on_stand_pressed()

func _on_stand_pressed():
	if current_state != GameState.PLAYER_TURN:
		return
	
	current_state = GameState.DEALER_TURN
	_dealer_play()

func _on_double_down_pressed():
	if current_state != GameState.PLAYER_TURN or not can_double_down:
		return
	
	if PlayerData.money < current_bet:
		_show_message("No tienes suficiente para doblar")
		return
	
	# Doblar apuesta
	PlayerData.remove_money(current_bet)
	current_bet *= 2
	
	# Dar una carta más y terminar turno
	_deal_card(player_hand)
	_update_ui()
	
	var player_value = _calculate_hand_value(player_hand)
	if player_value > 21:
		_end_game(false, 0)
		_show_message("Te pasaste! Pierdes $%.0f" % current_bet)
	else:
		_on_stand_pressed()

func _dealer_play():
	_update_ui()
	
	# El dealer debe pedir hasta 17
	var dealer_value = _calculate_hand_value(dealer_hand)
	while dealer_value < 17:
		await get_tree().create_timer(1.0).timeout
		_deal_card(dealer_hand)
		_update_ui()
		dealer_value = _calculate_hand_value(dealer_hand)
	
	# Determinar ganador
	var player_value = _calculate_hand_value(player_hand)
	
	if dealer_value > 21:
		_end_game(true, current_bet * 2)
		_show_message("Dealer se pasa! Ganas $%.0f" % (current_bet * 2))
	elif dealer_value > player_value:
		_end_game(false, 0)
		_show_message("Dealer gana con %d" % dealer_value)
	elif dealer_value < player_value:
		_end_game(true, current_bet * 2)
		_show_message("¡Ganas! $%.0f" % (current_bet * 2))
	else:
		_end_game(false, current_bet)  # Empate, devolver apuesta
		_show_message("Empate - Te devolvemos tu apuesta")

func _end_game(won: bool, payout: float):
	current_state = GameState.GAME_OVER
	
	if payout > 0:
		PlayerData.add_money(payout)
	
	game_ended.emit(won, payout)
	
	# Resetear después de unos segundos
	await get_tree().create_timer(3.0).timeout
	_reset_game()

func _update_ui():
	# Actualizar labels
	bet_label.text = "Apuesta: $%.0f" % current_bet
	player_score_label.text = "Tu mano: %d" % _calculate_hand_value(player_hand)
	
	# Ocultar primera carta del dealer si es su turno del jugador
	if current_state == GameState.PLAYER_TURN:
		dealer_score_label.text = "Dealer: ?"
	else:
		dealer_score_label.text = "Dealer: %d" % _calculate_hand_value(dealer_hand)
	
	# Actualizar cartas
	_display_hand(player_hand_container, player_hand, false)
	_display_hand(dealer_hand_container, dealer_hand, current_state == GameState.PLAYER_TURN)
	
	# Actualizar botones
	btn_deal.visible = current_state == GameState.BETTING
	btn_deal.disabled = PlayerData.money < current_bet
	
	btn_hit.visible = current_state == GameState.PLAYER_TURN
	btn_stand.visible = current_state == GameState.PLAYER_TURN
	btn_double.visible = current_state == GameState.PLAYER_TURN and can_double_down
	btn_double.disabled = PlayerData.money < current_bet
	
	# Controles de apuesta solo en estado BETTING
	bet_input.visible = current_state == GameState.BETTING
	btn_bet_10.visible = current_state == GameState.BETTING
	btn_bet_50.visible = current_state == GameState.BETTING
	btn_bet_100.visible = current_state == GameState.BETTING
	btn_bet_max.visible = current_state == GameState.BETTING

func _display_hand(container: HBoxContainer, hand: Array[Dictionary], hide_first: bool):
	# Limpiar contenedor
	for child in container.get_children():
		child.queue_free()
	
	# Mostrar cartas
	for i in range(hand.size()):
		var card_label = Label.new()
		card_label.add_theme_font_size_override("font_size", 24)
		
		if hide_first and i == 0:
			card_label.text = "🂠"  # Carta boca abajo
		else:
			var card = hand[i]
			var color = Color.WHITE
			if card["suit"] in ["♥", "♦"]:
				color = Color.RED
			
			card_label.text = "%s%s" % [card["rank"], card["suit"]]
			card_label.add_theme_color_override("font_color", color)
		
		container.add_child(card_label)

func _show_message(text: String):
	message_label.text = text

func _on_quit_pressed():
	ui_panel.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
