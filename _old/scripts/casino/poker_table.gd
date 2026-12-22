extends Node3D

# Texas Hold'em Poker mejorado

signal game_started
signal game_ended(won: bool, amount: float)

@export var min_bet: float = 20.0
@export var max_bet: float = 1000.0
@export var num_opponents: int = 3

# UI Nodes
@ontml var ui_panel: Control = $UI/PokerPanel
@ontml var community_cards_container: HBoxContainer = $UI/PokerPanel/CommunityCards
@ontml var player_cards_container: HBoxContainer = $UI/PokerPanel/PlayerCards
@ontml var pot_label: Label = $UI/PokerPanel/PotLabel
@ontml var bet_label: Label = $UI/PokerPanel/BetLabel
@ontml var message_label: Label = $UI/PokerPanel/MessageLabel
@ontml var current_bet_label: Label = $UI/PokerPanel/CurrentBetLabel

# Bet controls
@ontml var bet_slider: HSlider = $UI/PokerPanel/BetControls/BetSlider
@ontml var bet_amount_label: Label = $UI/PokerPanel/BetControls/BetAmountLabel
@ontml var btn_fold: Button = $UI/PokerPanel/ActionButtons/FoldButton
@ontml var btn_call: Button = $UI/PokerPanel/ActionButtons/CallButton
@ontml var btn_raise: Button = $UI/PokerPanel/ActionButtons/RaiseButton
@ontml var btn_all_in: Button = $UI/PokerPanel/ActionButtons/AllInButton
@ontml var btn_deal: Button = $UI/PokerPanel/ActionButtons/DealButton

enum GameState {
	WAITING,
	PRE_FLOP,
	FLOP,
	TURN,
	RIVER,
	SHOWDOWN
}

enum HandRank {
	HIGH_CARD,
	PAIR,
	TWO_PAIR,
	THREE_OF_KIND,
	STRAIGHT,
	FLUSH,
	FULL_HOUSE,
	FOUR_OF_KIND,
	STRAIGHT_FLUSH,
	ROYAL_FLUSH
}

class PokerPlayer:
	var name: String
	var chips: float
	var hand: Array[Dictionary]
	var current_bet: float
	var folded: bool
	var is_human: bool
	
	func _init(player_name: String, starting_chips: float, human: bool = false):
		name = player_name
		chips = starting_chips
		hand = []
		current_bet = 0.0
		folded = false
		is_human = human

var current_state: GameState = GameState.WAITING
var deck: Array[Dictionary] = []
var community_cards: Array[Dictionary] = []
var pot: float = 0.0
var current_bet_amount: float = 0.0
var players: Array[PokerPlayer] = []
var current_player_index: int = 0
var dealer_index: int = 0

func _ready():
	ui_panel.visible = false
	_setup_ui()

func _setup_ui():
	btn_deal.pressed.connect(_start_new_game)
	btn_fold.pressed.connect(_player_fold)
	btn_call.pressed.connect(_player_call)
	btn_raise.pressed.connect(_player_raise)
	btn_all_in.pressed.connect(_player_all_in)
	
	bet_slider.value_changed.connect(_on_bet_slider_changed)

func interact(player: Node):
	if PlayerData.money < min_bet:
		_show_message("Necesitas al menos $%.0f para jugar" % min_bet)
		return
	
	ui_panel.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_reset_game()

func _reset_game():
	current_state = GameState.WAITING
	community_cards.clear()
	pot = 0.0
	current_bet_amount = 0.0
	
	# Crear jugadores
	players.clear()
	players.append(PokerPlayer.new("Tú", PlayerData.money, true))
	
	for i in range(num_opponents):
		var ai_chips = randf_range(min_bet * 10, min_bet * 50)
		players.append(PokerPlayer.new("Oponente %d" % (i + 1), ai_chips, false))
	
	_update_ui()
	_show_message("Presiona DEAL para comenzar")

func _start_new_game():
	if current_state != GameState.WAITING:
		return
	
	# Crear y mezclar mazo
	deck = _create_deck()
	community_cards.clear()
	pot = 0.0
	current_bet_amount = min_bet
	
	# Resetear jugadores
	for player in players:
		player.hand.clear()
		player.current_bet = 0.0
		player.folded = false
	
	# Blinds
	_post_blinds()
	
	# Repartir cartas
	_deal_cards()
	
	current_state = GameState.PRE_FLOP
	current_player_index = (dealer_index + 3) % players.size()  # Después de las blinds
	
	_update_ui()
	_show_message("Pre-Flop - Tu turno")
	
	game_started.emit()

func _create_deck() -> Array[Dictionary]:
	var suits = ["♠", "♥", "♦", "♣"]
	var ranks = ["2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K", "A"]
	var new_deck: Array[Dictionary] = []
	
	for suit in suits:
		for i in range(ranks.size()):
			new_deck.append({
				"suit": suit,
				"rank": ranks[i],
				"value": i + 2  # 2-14 (As = 14)
			})
	
	new_deck.shuffle()
	return new_deck

func _post_blinds():
	# Small blind
	var small_blind_idx = (dealer_index + 1) % players.size()
	var small_blind = min_bet / 2.0
	_player_bet(players[small_blind_idx], small_blind)
	
	# Big blind
	var big_blind_idx = (dealer_index + 2) % players.size()
	_player_bet(players[big_blind_idx], min_bet)
	
	current_bet_amount = min_bet

func _deal_cards():
	# 2 cartas para cada jugador
	for _i in range(2):
		for player in players:
			if not player.folded:
				player.hand.append(deck.pop_front())

func _player_bet(player: PokerPlayer, amount: float):
	var actual_bet = min(amount, player.chips)
	player.chips -= actual_bet
	player.current_bet += actual_bet
	pot += actual_bet
	
	if player.is_human:
		PlayerData.money = player.chips

func _player_fold():
	var player = players[current_player_index]
	if not player.is_human:
		return
	
	player.folded = true
	_show_message("Te retiraste")
	
	# Verificar si quedan jugadores
	if _count_active_players() == 1:
		_end_game_early()
	else:
		_next_player()

func _player_call():
	var player = players[current_player_index]
	if not player.is_human:
		return
	
	var call_amount = current_bet_amount - player.current_bet
	if call_amount > 0:
		_player_bet(player, call_amount)
		_show_message("Igualaste $%.0f" % call_amount)
	
	_next_player()

func _player_raise():
	var player = players[current_player_index]
	if not player.is_human:
		return
	
	var raise_amount = bet_slider.value
	var total_bet = current_bet_amount + raise_amount
	var amount_to_bet = total_bet - player.current_bet
	
	if amount_to_bet > player.chips:
		_show_message("No tienes suficientes fichas")
		return
	
	_player_bet(player, amount_to_bet)
	current_bet_amount = total_bet
	_show_message("Subiste a $%.0f" % total_bet)
	
	_next_player()

func _player_all_in():
	var player = players[current_player_index]
	if not player.is_human:
		return
	
	var all_in_amount = player.chips
	_player_bet(player, all_in_amount)
	_show_message("¡ALL IN! $%.0f" % all_in_amount)
	
	_next_player()

func _next_player():
	# Buscar siguiente jugador activo
	var starting_index = current_player_index
	
	repeat:
		current_player_index = (current_player_index + 1) % players.size()
		
		# Si volvimos al inicio, avanzar fase
		if current_player_index == starting_index or _all_players_acted():
			_advance_game_state()
			return
		
		# Saltar jugadores retirados
		if players[current_player_index].folded:
			goto repeat
	
	# Si es jugador humano, esperar acción
	if players[current_player_index].is_human:
		_update_ui()
		_show_message("Tu turno")
	else:
		# AI toma decisión
		await get_tree().create_timer(1.0).timeout
		_ai_make_decision()

func _all_players_acted() -> bool:
	for player in players:
		if not player.folded and player.current_bet < current_bet_amount:
			return false
	return true

func _count_active_players() -> int:
	var count = 0
	for player in players:
		if not player.folded:
			count += 1
	return count

func _advance_game_state():
	match current_state:
		GameState.PRE_FLOP:
			_deal_flop()
		GameState.FLOP:
			_deal_turn()
		GameState.TURN:
			_deal_river()
		GameState.RIVER:
			_showdown()

func _deal_flop():
	# Quemar carta y repartir 3
	deck.pop_front()
	for _i in range(3):
		community_cards.append(deck.pop_front())
	
	current_state = GameState.FLOP
	_reset_betting_round()
	_show_message("Flop")
	_update_ui()

func _deal_turn():
	deck.pop_front()
	community_cards.append(deck.pop_front())
	
	current_state = GameState.TURN
	_reset_betting_round()
	_show_message("Turn")
	_update_ui()

func _deal_river():
	deck.pop_front()
	community_cards.append(deck.pop_front())
	
	current_state = GameState.RIVER
	_reset_betting_round()
	_show_message("River")
	_update_ui()

func _reset_betting_round():
	current_bet_amount = 0.0
	for player in players:
		player.current_bet = 0.0
	
	current_player_index = (dealer_index + 1) % players.size()
	
	# Saltar jugadores retirados
	while players[current_player_index].folded:
		current_player_index = (current_player_index + 1) % players.size()

func _showdown():
	current_state = GameState.SHOWDOWN
	
	# Evaluar manos y determinar ganador
	var best_rank = -1
	var winners: Array[PokerPlayer] = []
	
	for player in players:
		if player.folded:
			continue
		
		var hand_rank = _evaluate_hand(player.hand)
		if hand_rank > best_rank:
			best_rank = hand_rank
			winners.clear()
			winners.append(player)
		elif hand_rank == best_rank:
			winners.append(player)
	
	# Repartir pot
	var payout = pot / winners.size()
	for winner in winners:
		winner.chips += payout
		if winner.is_human:
			PlayerData.money = winner.chips
	
	# Mostrar resultado
	if winners.size() == 1:
		var winner_name = winners[0].name
		_show_message("%s gana $%.0f!" % [winner_name, payout])
		game_ended.emit(winners[0].is_human, payout)
	else:
		_show_message("Empate - Pot dividido")
	
	await get_tree().create_timer(3.0).timeout
	_reset_game()

func _evaluate_hand(player_hand: Array[Dictionary]) -> int:
	# Combinar mano del jugador con cartas comunitarias
	var all_cards = player_hand + community_cards
	
	# Simplificado: solo verificar parejas básicas
	var ranks = {}
	for card in all_cards:
		var rank = card["rank"]
		if not ranks.has(rank):
			ranks[rank] = 0
		ranks[rank] += 1
	
	# Buscar mejor combinación
	var has_pair = false
	var has_three = false
	var pairs_count = 0
	
	for count in ranks.values():
		if count == 2:
			has_pair = true
			pairs_count += 1
		elif count == 3:
			has_three = true
		elif count == 4:
			return HandRank.FOUR_OF_KIND
	
	if has_three and has_pair:
		return HandRank.FULL_HOUSE
	elif has_three:
		return HandRank.THREE_OF_KIND
	elif pairs_count == 2:
		return HandRank.TWO_PAIR
	elif has_pair:
		return HandRank.PAIR
	
	return HandRank.HIGH_CARD

func _ai_make_decision():
	var ai_player = players[current_player_index]
	
	# AI simple: 70% call, 20% raise, 10% fold
	var decision = randf()
	
	if decision < 0.1:
		ai_player.folded = true
		_show_message("%s se retira" % ai_player.name)
	elif decision < 0.8:
		var call_amount = current_bet_amount - ai_player.current_bet
		_player_bet(ai_player, call_amount)
		_show_message("%s iguala" % ai_player.name)
	else:
		var raise_amount = randf_range(min_bet, min_bet * 3)
		_player_bet(ai_player, current_bet_amount - ai_player.current_bet + raise_amount)
		current_bet_amount += raise_amount
		_show_message("%s sube $%.0f" % [ai_player.name, raise_amount])
	
	_next_player()

func _end_game_early():
	# Solo queda un jugador
	for player in players:
		if not player.folded:
			player.chips += pot
			if player.is_human:
				PlayerData.money = player.chips
			_show_message("%s gana $%.0f!" % [player.name, pot])
			game_ended.emit(player.is_human, pot)
			break
	
	await get_tree().create_timer(2.0).timeout
	_reset_game()

func _update_ui():
	pot_label.text = "Pot: $%.0f" % pot
	
	var human_player = players[0]
	bet_label.text = "Tus fichas: $%.0f" % human_player.chips
	current_bet_label.text = "Apuesta actual: $%.0f" % current_bet_amount
	
	# Mostrar cartas
	_display_cards(player_cards_container, human_player.hand)
	_display_cards(community_cards_container, community_cards)
	
	# Actualizar controles
	var is_human_turn = players[current_player_index].is_human
	btn_fold.disabled = not is_human_turn
	btn_call.disabled = not is_human_turn
	btn_raise.disabled = not is_human_turn
	btn_all_in.disabled = not is_human_turn
	
	btn_deal.visible = current_state == GameState.WAITING
	
	# Configurar slider
	bet_slider.min_value = min_bet
	bet_slider.max_value = min(human_player.chips, max_bet)
	bet_slider.value = min_bet

func _display_cards(container: HBoxContainer, cards: Array[Dictionary]):
	for child in container.get_children():
		child.queue_free()
	
	for card in cards:
		var card_label = Label.new()
		card_label.add_theme_font_size_override("font_size", 20)
		
		var color = Color.WHITE
		if card["suit"] in ["♥", "♦"]:
			color = Color.RED
		
		card_label.text = "%s%s" % [card["rank"], card["suit"]]
		card_label.add_theme_color_override("font_color", color)
		
		container.add_child(card_label)

func _on_bet_slider_changed(value: float):
	bet_amount_label.text = "$%.0f" % value

func _show_message(text: String):
	message_label.text = text
