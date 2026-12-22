class_name Blackjack
extends Node3D
## Blackjack de 6 barajas. Apuestas con fichas (se ven en el tapete), mínimo/máximo por mesa,
## PEDIR / PLANTARSE / DOBLAR / RENDIRSE, el crupier se planta en 17, Blackjack paga 3:2,
## REPETIR vuelve a jugar la misma apuesta.

var min_bet := 10
var max_bet := 250
var shoe := []
var state := "bet"
var bet := 0
var last_bet := 0
var ph := []
var dh := []
var nodes := []
var hole: Node3D
var chip_node: Node3D
var status: Label3D
var ptot: Label3D
var dtot: Label3D
var bet_btns := []
var play_btns := []
var done_btns := []


func _init(mn := 10, mx := 250) -> void:
	min_bet = mn
	max_bet = mx


func _ready() -> void:
<<<<<<< HEAD
	add_to_group("juego")
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	Table.build(self, 3.2, 1.8, Color(0.04, 0.3, 0.15), "BLACKJACK", "Mín $%d · Máx $%d · Paga 3:2" % [min_bet, max_bet])
	B.label(self, "EL CRUPIER SE PLANTA EN 17", Vector3(0, 0.895, -0.05), 40, Color(1, 0.9, 0.5, 0.6), 0.002, 0).rotation.x = -PI / 2
	B.box(self, Vector3(0.25, 0.12, 0.3), Vector3(0.9, 0.95, -0.4), B.mat(Color(0.1, 0.1, 0.12)))
	B.cyl(self, 0.09, 0.09, 0.003, Vector3(0, 0.892, 0.5), B.mat(Color(0.9, 0.85, 0.5), 0.5), 24)
	status = B.label(self, "Haz tu apuesta", Vector3(0, 1.45, -0.6), 48, Color(1, 1, 1), 0.003, 8)
	ptot = B.label(self, "", Vector3(-0.55, 0.9, 0.2), 48, Color(1, 1, 0.6), 0.0025, 8)
	ptot.rotation.x = -PI / 2
	dtot = B.label(self, "", Vector3(-0.55, 0.9, -0.42), 48, Color(1, 1, 0.6), 0.0025, 8)
	dtot.rotation.x = -PI / 2
	var c1 := min_bet
	var c2 := min_bet * 5
	var c3 := min_bet * 10
	bet_btns = Table.buttons(self, 0.8, [
		[-1.2, "+$%d" % c1, Color(0.7, 0.1, 0.1), func() -> void: _add(c1)],
		[-0.8, "+$%d" % c2, Color(0.1, 0.5, 0.2), func() -> void: _add(c2)],
		[-0.4, "+$%d" % c3, Color(0.1, 0.1, 0.1), func() -> void: _add(c3)],
		[0.0, "BORRAR", Color(0.5, 0.35, 0.1), _clear_bet, "Recuperar las fichas"],
		[0.6, "REPARTIR", Color(0.1, 0.55, 0.25), _deal, "Empezar la mano"],
	])
	play_btns = Table.buttons(self, 0.8, [
		[-1.0, "PEDIR", Color(0.15, 0.3, 0.75), _hit, "Pedir otra carta"],
		[-0.5, "PLANTARSE", Color(0.6, 0.4, 0.1), _stand, "Plantarse con tu mano"],
		[0.0, "DOBLAR", Color(0.5, 0.1, 0.55), _double, "Doblar la apuesta y recibir solo 1 carta"],
		[0.5, "RENDIRSE", Color(0.45, 0.45, 0.45), _surrender, "Rendirse y recuperar la mitad"],
	])
	done_btns = Table.buttons(self, 0.8, [
		[-0.5, "REPETIR", Color(0.1, 0.55, 0.25), _rebet, "Jugar otra mano con la misma apuesta"],
		[0.1, "NUEVA APUESTA", Color(0.15, 0.3, 0.75), _new_bet],
	])
	_refresh()


func _refresh() -> void:
	for b in bet_btns:
		b.show_btn(state == "bet")
	for b in play_btns:
		b.show_btn(state == "play")
	for b in done_btns:
		b.show_btn(state == "done")
	if state == "play":
		play_btns[2].set_enabled(ph.size() == 2 and Game.money >= bet)
		play_btns[3].set_enabled(ph.size() == 2)
	if state == "done":
		done_btns[0].set_text("REPETIR $%d" % last_bet)
	if state == "bet":
		status.text = "Apuesta: $%d  (mín $%d)" % [bet, min_bet] if bet > 0 else "Haz tu apuesta"


func _show_chips() -> void:
	if chip_node:
		chip_node.queue_free()
		chip_node = null
	if bet > 0:
		chip_node = Table.chips(self, bet, Vector3(0, 0.893, 0.5))


func _add(v: int) -> void:
	if state != "bet":
		return
	if bet + v > max_bet:
		Game.say("Máximo de la mesa: $%d" % max_bet)
		Sfx.play("deny")
		return
	if not Game.pay(v):
		return
	bet += v
	Sfx.play("chip")
	_show_chips()
	_refresh()


func _clear_bet() -> void:
	Game.add_money(bet)
	bet = 0
	_show_chips()
	_refresh()


func _clear_cards() -> void:
	for n in nodes:
		n.queue_free()
	nodes.clear()
	ph.clear()
	dh.clear()
	hole = null
	ptot.text = ""
	dtot.text = ""


func _draw_card() -> Dictionary:
	if shoe.size() < 60:
		shoe = Cards.deck(6)
		Game.say("El crupier baraja el zapato")
	return shoe.pop_back()


func _give(to_player: bool, face_up := true) -> void:
	var c := _draw_card()
	var hand: Array = ph if to_player else dh
	hand.append(c)
	var n := hand.size() - 1
	var target := Vector3(-0.15 + n * 0.08, 0.893 + n * 0.002, 0.22 if to_player else -0.42)
	var node := Table.place_card(self, c, target, face_up)
	nodes.append(node)
	if not face_up:
		hole = node
	_totals()
	await get_tree().create_timer(0.35).timeout


func _totals() -> void:
	var p := Cards.bj_value(ph)
	ptot.text = "" if ph.is_empty() else ("%d%s" % [p[0], " (blanda)" if p[1] and p[0] < 21 else ""])
	if hole and dh.size() > 1:
		dtot.text = "%d + ?" % Cards.bj_value([dh[0]])[0]
	else:
		dtot.text = "" if dh.is_empty() else str(Cards.bj_value(dh)[0])


func _deal() -> void:
	if state != "bet":
		return
	if bet < min_bet:
		Game.say("La apuesta mínima en esta mesa es $%d" % min_bet)
		Sfx.play("deny")
		return
	last_bet = bet
	state = "dealing"
	_refresh()
	_clear_cards()
	status.text = "Repartiendo..."
	await _give(true)
	await _give(false)
	await _give(true)
	await _give(false, false)
	var pv: int = Cards.bj_value(ph)[0]
	var dv: int = Cards.bj_value(dh)[0]
	if dv == 21:
		_reveal()
		if pv == 21:
			_finish("Los dos tenéis Blackjack: empate", bet)
		else:
			_finish("El crupier tiene Blackjack", 0)
		return
	if pv == 21:
		_reveal()
		_finish("¡BLACKJACK! Paga 3:2", bet + bet * 3 / 2)
		return
	state = "play"
	status.text = "Tienes %d. ¿Qué haces?" % pv
	_refresh()


func _reveal() -> void:
	if hole:
		Cards.flip(hole)
		hole = null
	_totals()


func _hit() -> void:
	if state != "play":
		return
	state = "dealing"
	_refresh()
	await _give(true)
	var pv: int = Cards.bj_value(ph)[0]
	if pv > 21:
		_reveal()
		_finish("Te pasas con %d" % pv, 0)
	elif pv == 21:
		_stand()
	else:
		state = "play"
		status.text = "Tienes %d" % pv
		_refresh()


func _double() -> void:
	if state != "play" or ph.size() != 2 or not Game.pay(bet):
		return
	bet *= 2
	_show_chips()
	state = "dealing"
	_refresh()
	await _give(true)
	var pv: int = Cards.bj_value(ph)[0]
	if pv > 21:
		_reveal()
		_finish("Doblas y te pasas con %d" % pv, 0)
	else:
		_stand()


func _surrender() -> void:
	if state != "play" or ph.size() != 2:
		return
	_reveal()
	_finish("Te rindes: recuperas la mitad", bet / 2)


func _stand() -> void:
	if state != "play" and state != "dealing":
		return
	state = "dealer"
	_refresh()
	await get_tree().create_timer(0.3).timeout
	_reveal()
	await get_tree().create_timer(0.5).timeout
	while Cards.bj_value(dh)[0] < 17:
		await _give(false)
		await get_tree().create_timer(0.25).timeout
	var pv: int = Cards.bj_value(ph)[0]
	var dv: int = Cards.bj_value(dh)[0]
	if dv > 21:
		_finish("El crupier se pasa con %d. ¡Ganas!" % dv, bet * 2)
	elif pv > dv:
		_finish("%d contra %d. ¡Ganas!" % [pv, dv], bet * 2)
	elif pv == dv:
		_finish("Empate a %d" % pv, bet)
	else:
		_finish("%d contra %d. Gana la banca" % [pv, dv], 0)


func _finish(msg: String, payout: int) -> void:
	Game.add_money(payout)
	var net := payout - bet
	status.text = msg + ("  (+$%d)" % net if net > 0 else ("  (-$%d)" % -net if net < 0 else ""))
	Game.say("Blackjack: " + status.text)
	Sfx.play("win" if net > 0 else ("lose" if net < 0 else "chip"))
	bet = 0
	_show_chips()
	state = "done"
	_refresh()


func _new_bet() -> void:
	_clear_cards()
	state = "bet"
	_refresh()


func _rebet() -> void:
	_clear_cards()
	state = "bet"
	if last_bet > Game.money:
		Game.say("No tienes $%d para repetir" % last_bet)
		_refresh()
		return
	Game.pay(last_bet)
	bet = last_bet
	_show_chips()
	_refresh()
	_deal()
