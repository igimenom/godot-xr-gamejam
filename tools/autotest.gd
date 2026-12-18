extends Node
## Prueba automática: godot --headless --path . -- --autotest
## Recorre los sistemas principales y escribe "AUTOTEST ..." en la salida.

var main: Node


func _find(cls: String) -> Array:
	var out := []
	var stack: Array = [main]
	while stack.size() > 0:
		var n: Node = stack.pop_back()
		if n.get_script() and n.get_script().get_global_name() == cls:
			out.append(n)
		stack.append_array(n.get_children())
	return out


func _ok(name: String, cond: bool, extra := "") -> void:
	print("AUTOTEST %s %s %s" % ["PASS" if cond else "FAIL", name, extra])


func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout


func run() -> void:
	await _wait(0.5)
	main.hud.open_menu(false)
	Game.money = 5000
	var p: Player = Game.player
	_ok("player_ready", p != null and p.body.is_inside_tree() and p.body.on_ground, "pos=%s" % p.global_position)
	# Movimiento con el PlayerBody de la plantilla
	var z0 := p.global_position.z
	Input.action_press("move_forward")
	await _wait(1.0)
	Input.action_release("move_forward")
	_ok("player_walks", z0 - p.global_position.z > 1.0, "z %.1f -> %.1f" % [z0, p.global_position.z])
	# Botón con el láser de XR Tools (evento PRESSED como el que manda FunctionPointer)
	var btn: Btn3D = _find("Btn3D")[0]
	var fired := [false]
	var old_action := btn.action
	btn.action = func() -> void: fired[0] = true
	XRToolsPointerEvent.pressed(p.pointer, btn, btn.global_position)
	await _wait(0.1)
	_ok("xrtools_pointer_presses_btn", fired[0])
	btn.action = old_action
	# Tragaperras: debe pararse sola
	var slot: SlotMachine = _find("SlotMachine")[0]
	var m0 := Game.money
	slot.spin()
	_ok("slot_started", slot.spinning)
	await _wait(3.2)
	_ok("slot_auto_stop", not slot.spinning, "money %d -> %d" % [m0, Game.money])
	# Blackjack
	var bj: Blackjack = _find("Blackjack")[0]
	bj._add(bj.min_bet)
	bj._deal()
	await _wait(2.0)
	_ok("bj_dealt", bj.ph.size() >= 2 and bj.dh.size() >= 2, "state=%s" % bj.state)
	if bj.state == "play":
		bj._stand()
		await _wait(4.0)
	_ok("bj_finished", bj.state == "done", bj.status.text)
	# Póker
	var pk: Poker = _find("Poker")[0]
	pk._deal()
	await _wait(1.5)
	_ok("poker_dealt", pk.state == "player", pk.status.text)
	for i in 12:
		if pk.state == "idle":
			break
		if pk.state == "player":
			pk._call()
		await _wait(1.6)
	_ok("poker_hand_done", pk.state == "idle", pk.status.text)
	# Ruleta
	var rl: Roulette = _find("Roulette")[0]
	var cell: Btn3D = rl.cells[5]
	cell.activate()
	rl._go()
	_ok("roulette_spinning", rl.spinning)
	await _wait(6.5)
	_ok("roulette_resolved", not rl.spinning, rl.status.text.replace("\n", " | "))
	# Efectos
	Game.effects.consume("whisky")
	Game.effects.consume("cocaina")
	await _wait(3.5)
	_ok("effects_speed", Game.effects.speed_mult() > 1.0, "speed=%.2f alc=%.2f" % [Game.effects.speed_mult(), Game.effects.alcohol])
	_ok("effects_env", main.env.adjustment_contrast > 1.05, "contrast=%.2f" % main.env.adjustment_contrast)
	# Policía: droga en la mano delante de un agente
	Game.effects.clear_illegal()
	var cop: Dictionary = main.npcs.cops[0]
	var cb: CharacterBody3D = cop["body"]
	p.teleport(cb.global_position + Vector3(0, 0, 3), 0.0)
	cop["model"].rotation.y = 0.0
	var before := Game.money
	p.give("cocaina")
	var max_w := 0
	for k in 60:
		max_w = maxi(max_w, Game.wanted)
		await _wait(0.05)
	_ok("police_detects_drug", max_w >= 2, "max_wanted=%d" % max_w)
	await _wait(2.0)
	_ok("police_arrest", Game.wanted == 0 and Game.held_id == "" and Game.money <= before - 350, "money %d -> %d pos=%s" % [before, Game.money, p.global_position])
	# Portero con mínimo
	Game.money = 100
	var door: Dictionary = main.info["doors"][3]
	var g: Node3D = door["g"]
	p.teleport(g.to_global(Vector3(0, 0, door["d"] / 2.0 + 4.0)), 0.0)
	await _wait(0.3)
	_ok("bouncer_blocks_poor", not door["shape"].disabled)
	Game.money = 5000
	await _wait(0.3)
	_ok("bouncer_lets_rich", door["shape"].disabled)
	# Tráfico: ningún coche dentro del Palacio ni de los casinos
	var tr: Traffic = _find("Traffic")[0]
	var inside := 0
	for i in 400:
		var pt := tr.curve.sample_baked(tr.length * i / 400.0)
		for d in main.info["doors"]:
			var lp: Vector3 = d["g"].to_local(pt)
			if absf(lp.x) < d["g"].get_child(0).mesh.size.x / 2.0 + 1.0 and absf(lp.z) < d["d"] / 2.0 + 1.0:
				inside += 1
	_ok("traffic_avoids_buildings", inside == 0, "samples_inside=%d len=%.0f" % [inside, tr.length])
	var moved: float = tr.cars[0]["f"].progress
	await _wait(1.0)
	_ok("traffic_moves", absf(tr.cars[0]["f"].progress - moved) > 0.5)
	# Fregar
	var dish: DishStation = _find("DishStation")[0]
	dish.toggle()
	for s in dish.stains:
		s["hp"] = 0.0
	dish._last = Vector3.INF
	await _wait(0.2)
	dish.phase = "rinse"
	var mm := Game.money
	dish._rinse()
	await _wait(1.5)
	_ok("dish_pays", Game.money > mm, "+%d" % (Game.money - mm))
	dish.toggle()
	print("AUTOTEST DONE")
	get_tree().quit()
