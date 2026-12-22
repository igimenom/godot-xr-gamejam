class_name Poker
extends Node3D
## Texas Hold'em mano a mano contra "Pedro", que decide con probabilidades reales (Monte Carlo).
## Rondas de apuestas completas: PASAR / IGUALAR / APOSTAR-SUBIR (tamaño ajustable) / ALL-IN / RETIRARSE.

var blind := 10
var deck := []
var ph := []
var ah := []
var board := []
var pot := 0
<<<<<<< HEAD
var my_in := 0
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
var to_call := 0
var raise_amt := 20
var street := 0
var state := "idle"
var ai_stack := 2000
var ai_raised := false
var allin := false
var nodes := []
var ai_nodes := []
var status: Label3D
var pot_lbl: Label3D
var ai_lbl: Label3D
var hand_lbl: Label3D
var pot_chips: Node3D
var idle_btns := []
var play_btns := []


func _init(b := 10) -> void:
	blind = b
	raise_amt = b * 2


func _ready() -> void:
<<<<<<< HEAD
	add_to_group("juego")
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	Table.build(self, 3.4, 2.0, Color(0.05, 0.25, 0.4), "TEXAS HOLD'EM", "Ciega $%d · Contra la banca" % blind)
	status = B.label(self, "Pulsa REPARTIR", Vector3(0, 1.45, -0.7), 48, Color(1, 1, 1), 0.003, 8)
	ai_lbl = B.label(self, "Pedro: $%d" % ai_stack, Vector3(0, 1.75, -1.25), 44, Color(0.7, 0.9, 1), 0.003, 8)
	pot_lbl = B.label(self, "", Vector3(0.75, 0.9, -0.1), 48, Color(1, 0.9, 0.4), 0.0025, 8)
	pot_lbl.rotation.x = -PI / 2
	hand_lbl = B.label(self, "", Vector3(0, 0.9, 0.62), 44, Color(1, 1, 0.6), 0.0022, 8)
	hand_lbl.rotation.x = -PI / 2
	idle_btns = Table.buttons(self, 0.88, [[0.0, "REPARTIR", Color(0.1, 0.55, 0.25), _deal, "Repartir mano (pones $%d de ciega)" % blind]])
	play_btns = Table.buttons(self, 0.88, [
		[-1.3, "RETIRARSE", Color(0.45, 0.45, 0.45), _fold],
		[-0.88, "PASAR", Color(0.15, 0.3, 0.75), _call],
		[-0.46, "−", Color(0.3, 0.3, 0.35), func() -> void: _adjust(-1), "Apostar menos"],
		[-0.04, "APOSTAR", Color(0.6, 0.4, 0.1), _raise],
		[0.38, "+", Color(0.3, 0.3, 0.35), func() -> void: _adjust(1), "Apostar más"],
		[0.8, "BOTE", Color(0.4, 0.2, 0.5), _pot_size, "Ajustar la apuesta al tamaño del bote"],
		[1.22, "ALL-IN", Color(0.7, 0.1, 0.1), _allin_btn, "Apostarlo todo"],
	])
	_refresh()


func _refresh() -> void:
	for b in idle_btns:
		b.show_btn(state == "idle")
	for b in play_btns:
		b.show_btn(state == "player")
	if state == "player":
		var max_r := maxi(blind, Game.money - to_call)
		raise_amt = clampi(raise_amt, mini(blind, max_r), max_r)
		play_btns[1].set_text("IGUALAR $%d" % to_call if to_call > 0 else "PASAR")
		play_btns[3].set_text(("SUBIR $%d" if to_call > 0 else "APOSTAR $%d") % raise_amt)
		play_btns[3].set_enabled(Game.money > to_call and not allin)
		play_btns[6].set_enabled(Game.money > 0)
		var all := ph + board
		hand_lbl.text = "Tienes: " + (Cards.hand_name(Cards.eval(all)) if all.size() >= 5 else _pre_name())
	pot_lbl.text = "Bote $%d" % pot if pot > 0 else ""
	ai_lbl.text = "Pedro: $%d" % ai_stack
	if pot_chips:
		pot_chips.queue_free()
		pot_chips = null
	if pot > 0:
<<<<<<< HEAD
		# En la mesa solo se ven TUS fichas (delante de ti); el bote total va en el letrero
		if my_in > 0:
			pot_chips = Table.chips(self, my_in, Vector3(0.45, 0.893, 0.38))
=======
		pot_chips = Table.chips(self, pot, Vector3(0.75, 0.893, -0.25))
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2


func _pre_name() -> String:
	if ph.size() < 2:
		return ""
	if ph[0]["r"] == ph[1]["r"]:
		return "Pareja de " + Cards.RANK_PL[ph[0]["r"]]
	return "%s-%s%s" % [Cards.RANK[ph[0]["r"]], Cards.RANK[ph[1]["r"]], " del mismo palo" if ph[0]["s"] == ph[1]["s"] else ""]


func _adjust(d: int) -> void:
	raise_amt += d * blind
	_refresh()


func _pot_size() -> void:
	raise_amt = maxi(blind, pot)
	_refresh()


func _log(t: String) -> void:
	status.text = t


func _card(c: Dictionary, pos: Vector3, up: bool) -> Node3D:
	var n := Table.place_card(self, c, pos, up)
	nodes.append(n)
	await get_tree().create_timer(0.2).timeout
	return n


func _deal() -> void:
	if state != "idle":
		return
	if Game.money < blind * 2:
		Game.say("Necesitas al menos $%d para jugar" % (blind * 2))
		Sfx.play("deny")
		return
	for n in nodes:
		n.queue_free()
	nodes.clear()
	ai_nodes.clear()
	if ai_stack < blind * 20:
		ai_stack = 2000
		Game.say("Pedro recompra fichas")
	deck = Cards.deck()
	ph = [deck.pop_back(), deck.pop_back()]
	ah = [deck.pop_back(), deck.pop_back()]
	board = []
	Game.pay(blind)
	ai_stack -= blind
	pot = blind * 2
<<<<<<< HEAD
	my_in = blind
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	to_call = 0
	street = 0
	allin = false
	ai_raised = false
	state = "dealing"
	_refresh()
	await _card(ph[0], Vector3(-0.08, 0.893, 0.4), true)
	ai_nodes.append(await _card(ah[0], Vector3(-0.08, 0.893, -0.6), false))
	await _card(ph[1], Vector3(0.05, 0.895, 0.4), true)
	ai_nodes.append(await _card(ah[1], Vector3(0.05, 0.895, -0.6), false))
	_player_turn("Tu turno (antes del flop)")


func _player_turn(msg: String) -> void:
	state = "player"
	_log(msg)
	_refresh()


func _put_player(amt: int) -> int:
	amt = mini(amt, Game.money)
	Game.add_money(-amt)
	pot += amt
<<<<<<< HEAD
	my_in += amt
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	Sfx.play("chip")
	if Game.money == 0:
		allin = true
	return amt


func _put_ai(amt: int) -> int:
	amt = mini(amt, ai_stack)
	ai_stack -= amt
	pot += amt
	Sfx.play("chip", 0.9)
	return amt


func _fold() -> void:
	if state != "player":
		return
	ai_stack += pot
	_end("Te retiras. Pedro se lleva $%d" % pot, false)


func _call() -> void:
	if state != "player":
		return
	if to_call > 0:
		var paid := _put_player(to_call)
		if paid < to_call:
			var back := to_call - paid
			ai_stack += back
			pot -= back
		to_call = 0
		_log("Igualas")
		_next_street()
	else:
		_log("Pasas")
		_ai_act()


func _raise() -> void:
	if state != "player" or Game.money <= to_call:
		return
	var paid := _put_player(to_call + raise_amt)
	var raised := paid - to_call
	to_call = 0
	_log("%s $%d" % ["Subes" if raised > 0 else "Apuestas", paid])
	_ai_respond(raised)


func _allin_btn() -> void:
	if state != "player":
		return
	raise_amt = maxi(0, Game.money - to_call)
	if raise_amt == 0:
		_call()
	else:
		_raise()


func _ai_equity() -> float:
	return Cards.equity(ah, board, 140)


## Pedro actúa después de que pases.
func _ai_act() -> void:
	state = "ai"
	_refresh()
	await get_tree().create_timer(0.7).timeout
	var eq := _ai_equity()
	var bluff := eq < 0.3 and randf() < 0.15
	if (eq > 0.62 or bluff) and ai_stack > 0:
		var b := clampi(int(pot * randf_range(0.5, 0.8)), blind, ai_stack)
		_put_ai(b)
		to_call = b
		_player_turn("Pedro apuesta $%d" % b)
	else:
		_log("Pedro pasa")
		await get_tree().create_timer(0.4).timeout
		_next_street()


## Pedro responde a tu apuesta/subida de 'r'.
func _ai_respond(r: int) -> void:
	state = "ai"
	_refresh()
	await get_tree().create_timer(0.8).timeout
	if r <= 0:
		_next_street()
		return
	var eq := _ai_equity()
	var odds := float(r) / float(pot + r)
	if eq < odds - 0.05 and randf() > 0.1:
		Game.add_money(pot)
		_end("Pedro se retira. Te llevas $%d" % pot, true)
		return
	if eq > 0.75 and not ai_raised and ai_stack > r * 2 and not allin:
		ai_raised = true
		var extra := clampi(int(pot * 0.7), blind * 2, ai_stack - r)
		_put_ai(r + extra)
		to_call = extra
		_player_turn("Pedro iguala y RESUBE $%d" % extra)
		return
	var paid := _put_ai(r)
	if paid < r:
		Game.add_money(r - paid)
		pot -= r - paid
	_log("Pedro iguala")
	await get_tree().create_timer(0.4).timeout
	_next_street()


func _next_street() -> void:
	state = "dealing"
	ai_raised = false
	to_call = 0
	_refresh()
	street += 1
	if street == 1:
		for k in 3:
			board.append(deck.pop_back())
			await _card(board[-1], Vector3(-0.45 + (board.size() - 1) * 0.15, 0.893, -0.1), true)
	elif street <= 3:
		board.append(deck.pop_back())
		await _card(board[-1], Vector3(-0.45 + (board.size() - 1) * 0.15, 0.893, -0.1), true)
	if street >= 4:
		_showdown()
		return
	if allin or ai_stack == 0:
		await get_tree().create_timer(0.5).timeout
		_next_street()
		return
	_player_turn(["", "Flop", "Turn", "River"][street] + " · Tu turno")


func _showdown() -> void:
	for n in ai_nodes:
		Cards.flip(n)
	await get_tree().create_timer(0.5).timeout
	var a := Cards.eval(ph + board)
	var b := Cards.eval(ah + board)
	var an := Cards.hand_name(a)
	var bn := Cards.hand_name(b)
	if a > b:
		Game.add_money(pot)
		_end("¡Ganas $%d con %s! (Pedro: %s)" % [pot, an, bn], true)
	elif a == b:
		Game.add_money(pot / 2)
		ai_stack += pot - pot / 2
		_end("Empate con %s. Bote repartido" % an, true)
	else:
		ai_stack += pot
		_end("Pedro gana con %s (tú: %s)" % [bn, an], false)


func _end(msg: String, good: bool) -> void:
	_log(msg)
	Game.say("Póker: " + msg)
	Sfx.play("win" if good else "lose")
	pot = 0
<<<<<<< HEAD
	my_in = 0
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	state = "idle"
	_refresh()
