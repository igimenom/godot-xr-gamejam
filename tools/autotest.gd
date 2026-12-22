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
	# Textos: el aviso debe desaparecer del todo (relleno, contorno y nodo)
	Game.say("Prueba de aviso")
	await _wait(4.0)
	_ok("toast_clears", p._toast_t <= 0.0 and p.vr_toast.outline_modulate.a == 0.0 and not p.vr_toast.visible and p.vr_toast.text == "")
	_ok("ui_text_over_effects", p.vr_toast.render_priority > p.vision_mat.render_priority and p.wrist.outline_render_priority > p.vision_mat.render_priority)
	# Policía
	Game.effects.clear_illegal()
	var npcs: Npcs = main.npcs
	var cop: Dictionary = npcs.cops[0]
	var cb: CharacterBody3D = cop["body"]
	# 1) Alcohol en la mano o bebido: nunca persigue
	p.teleport(cb.global_position + Vector3(0, 0, 3), 0.0)
	p.give("whisky")
	Game.effects.consume("whisky")
	await _wait(2.5)
	_ok("alcohol_never_chased", Game.wanted == 0 and npcs._alert_t <= 0.0)
	# 2) Droga ya consumida (efecto activo, mano vacía): no persigue
	p.drop(true)
	Game.effects.consume("cocaina")
	Game.effects.consume("setas")
	p.teleport(cb.global_position + Vector3(0, 0, 3), 0.0)
	await _wait(3.5)
	_ok("consumed_drug_not_chased", Game.wanted == 0 and npcs._alert_t <= 0.0, "efectos=%s" % Game.effects.status_text())
	Game.effects.clear_illegal()
	Game.effects.alcohol = 0.0
	# 3) Droga en la mano: primero el alto, y si la tiras se olvida
	p.teleport(cb.global_position + Vector3(0, 0, 3), 0.0)
	p.give("cocaina")
	await _wait(0.6)
	_ok("police_warns_first", Game.wanted == 0 and npcs._alert_t > 0.0)
	p.drop(true)
	await _wait(2.0)
	_ok("drop_in_time_no_chase", Game.wanted == 0)
	# 4) Droga en la mano sin soltarla: persecución tras el alto
	p.teleport(cb.global_position + Vector3(0, 0, 3), 0.0)
	var before := Game.money
	p.give("cocaina")
	var waited := 0.0
	while Game.wanted < 2 and waited < 4.0:
		await _wait(0.05)
		waited += 0.05
	_ok("police_detects_drug", Game.wanted >= 2, "tras %.1fs" % waited)
	var cpos := cb.global_position
	await _wait(1.0)
	_ok("police_reaction_delay", cb.global_position.distance_to(cpos) < 0.3, "se movió %.2f m" % cb.global_position.distance_to(cpos))
	_ok("police_slower_than_sprint", npcs.chase_speed() < 3.0 * 1.8, "policía %.1f m/s vs jugador corriendo 5.4" % npcs.chase_speed())
	# 5) Soborno barato
	var mb := Game.money
	npcs.try_bribe()
	_ok("bribe_cheap", Game.wanted == 0 and mb - Game.money <= 100, "coste $%d" % (mb - Game.money))
	# 6) Arresto si no sobornas
	p.teleport(cb.global_position + Vector3(0, 0, 3), 0.0)
	before = Game.money
	waited = 0.0
	while Game.held_id != "" and waited < 9.0:
		await _wait(0.1)
		waited += 0.1
	_ok("police_arrest", Game.wanted == 0 and Game.held_id == "" and Game.money < before, "money %d -> %d en %.1fs pos=%s" % [before, Game.money, waited, p.global_position])
	# Minijuego de robo: acierto y fallo
	var robo: Robo = Game.robo
	var ped: Dictionary = _live(npcs, 0)
	p.teleport(ped["g"].global_position + Vector3(0.8, 0, 0), 0.0)
	await _wait(0.1)
	p.teleport(ped["g"].global_position + Vector3(0.8, 0, 0), 0.0)
	var mr := Game.money
	npcs.try_steal()
	_ok("robo_starts", robo.active and robo.visible)
	waited = 0.0
	while robo.active and not robo.in_zone() and waited < 4.0:
		await _wait(0.01)
		waited += 0.01
	robo.press()
	_ok("robo_success_pays", not robo.active and Game.money > mr, "+$%d" % (Game.money - mr))
	Game.clear_wanted()
	var ped2: Dictionary = _live(npcs, 2)
	p.teleport(ped2["g"].global_position + Vector3(0.8, 0, 0), 0.0)
	await _wait(0.1)
	p.teleport(ped2["g"].global_position + Vector3(0.8, 0, 0), 0.0)
	npcs.try_steal()
	waited = 0.0
	while robo.active and robo.in_zone() and waited < 4.0:
		await _wait(0.01)
		waited += 0.01
	var wc := _witness(npcs, p)
	robo.press()
	_unwitness(wc)
	_ok("robo_fail_alarm", not robo.active and Game.wanted >= 1, "wanted=%d" % Game.wanted)
	Game.clear_wanted()
	# --------- Armería
	var wp: Weapons = Game.weapons
	var arm: Node3D = main.info["armory"]
	Game.money = 5000
	var m_before := Game.money
	Shop.buy("pistola")
	_ok("weapon_buy", Game.held_id == "pistola" and Game.held_is_weapon() and not Game.held_is_illegal() and Game.money == m_before - 250)
	_ok("weapon_catalog", Weapons.ORDER.size() >= 10 and _find("Btn3D").filter(func(b): return str(b.hint).begins_with("Comprar Rifle")).size() >= 1)
	# Galería de tiro: apuntar a una diana desde el banco, no es delito
	var tg: Dictionary = main.info["targets"][1]
	var stand := arm.to_global(Vector3(3.2, 0, 3.0))
	var face: Vector3 = tg["node"].global_position
	var dv := face - (stand + Vector3(0, Game.eye_height(), 0))
	p.teleport(stand, atan2(-dv.x, -dv.z))
	p.pitch = atan2(dv.y, Vector2(dv.x, dv.z).length())
	await _wait(0.2)
	wp._cd = 0.0
	wp.use()
	await _wait(0.1)
	_ok("range_target_hit", not tg["up"] and wp.range_hits == 1 and Game.wanted == 0, "hits=%d wanted=%d" % [wp.range_hits, Game.wanted])
	_ok("ammo_used", wp.ammo_text() == "11/12", wp.ammo_text())
	# Vaciar el cargador recarga sola
	for k in 11:
		wp._cd = 0.0
		wp.use()
	await _wait(1.6)
	_ok("auto_reload", wp.ammo_text() == "12/12", wp.ammo_text())
	# Disparar a un peatón en la calle
	var vp: Dictionary = _live(npcs, 4)
	vp["frozen"] = true
	_isolate(npcs, vp)
	await _wait(0.1)
	var vpos: Vector3 = vp["g"].global_position
	p.teleport(vpos + Vector3(0, 0, 4), 0.0)
	p.pitch = -0.1
	await _wait(0.2)
	wp._cd = 0.0
	wp.use()
	await _wait(0.1)
	_ok("gun_wounds_ped", vp["down"] > 0.0 and not vp["dead"] and vp["hp"] < 100.0 and Game.wanted >= 1, "hp=%.0f wanted=%d" % [vp["hp"], Game.wanted])
	Game.clear_wanted()
	# Táser a un policía: lo deja fuera de combate
	p.drop(true)
	Shop.buy("taser")
	var tc: Dictionary = npcs.cops[1]
	var tcp: Vector3 = tc["body"].global_position
	p.teleport(tcp + Vector3(0, 0, 4), 0.0)
	p.pitch = -0.1
	await _wait(0.2)
	Game.clear_wanted()
	var cpos2: Vector3 = tc["body"].global_position
	var tstand := cpos2 + Vector3(0, 0, 2.2)
	var tdv := (cpos2 + Vector3(0, 1.2, 0)) - (tstand + Vector3(0, Game.eye_height(), 0))
	p.teleport(tstand, atan2(-tdv.x, -tdv.z))
	p.pitch = atan2(tdv.y, Vector2(tdv.x, tdv.z).length())
	main.npcs._react = 5.0
	await _wait(0.05)
	wp._cd = 0.0
	wp.use()
	await _wait(0.1)
	_ok("taser_stuns_cop", tc["down"] > 0.0 and Game.wanted == 1, "down=%.1f wanted=%d" % [tc["down"], Game.wanted])
	Game.clear_wanted()
	# Bate cuerpo a cuerpo
	p.drop(true)
	Shop.buy("bate")
	var mp: Dictionary = _live(npcs, 6)
	mp["frozen"] = true
	_isolate(npcs, mp)
	await _wait(0.1)
	p.teleport(mp["g"].global_position + Vector3(0, 0, 1.0), 0.0)
	await _wait(0.1)
	wp._cd = 0.0
	wp.use()
	_ok("melee_hits", mp["down"] > 0.0, "down=%.1f" % mp["down"])
	Game.clear_wanted()
	# Granada
	p.drop(true)
	Shop.buy("granada")
	_ok("grenade_to_chest", Game.grenades == 1 and Game.held_id == "", "granadas=%d mano=%s" % [Game.grenades, Game.held_id])
	p.draw_grenade()
	p.teleport(Vector3(-13.8, 0, 30), 0.0)
	await _wait(0.1)
	wp._cd = 0.0
	wp.use()
	_ok("grenade_thrown", Game.held_id == "" and wp._nades.size() == 1)
	await _wait(2.6)
	_ok("grenade_explodes", wp.explosions == 1 and wp._nades.is_empty())
	Game.clear_wanted()
	# Portero no deja entrar con un arma en la mano
	Shop.buy("pistola")
	var d0: Dictionary = main.info["doors"][0]
	p.teleport(d0["g"].to_global(Vector3(0, 0, d0["d"] / 2.0 + 4.0)), 0.0)
	await _wait(0.3)
	var bz = d0.get("bouncer")
	# La granada de antes lo ha podido tumbar: lo levantamos
	if bz != null and bz["dead"]:
		npcs._respawn_ped(bz)
		await _wait(0.1)
		bz = d0.get("bouncer")
	if bz != null and bz["down"] > 0.0:
		bz["down"] = 0.0
		bz["g"].rotation.x = 0.0
		await _wait(0.1)
	_ok("bouncer_blocks_armed", not d0["shape"].disabled, "armado=%s portero=%s wanted=%d" % [Game.held_is_weapon(), "nil" if bz == null else "dead=%s down=%.1f held=%s" % [bz["dead"], bz["down"], bz["held"]], Game.wanted])
	p.drop(true)
	await _wait(0.3)
	_ok("bouncer_lets_unarmed", d0["shape"].disabled)
	await _new_features(p, npcs, wp)
	await _round6(p, npcs, wp)
	await _round7(p, npcs, wp)
	await _round8(p, npcs, wp)
	# Portero con mínimo
	Game.money = 100
	var door: Dictionary = main.info["doors"][3]
	var g: Node3D = door["g"]
	p.teleport(g.to_global(Vector3(0, 0, door["d"] / 2.0 + 4.0)), 0.0)
	await _wait(0.3)
	_ok("bouncer_blocks_poor", not door["shape"].disabled)
	Game.money = 5000
	await _wait(0.3)
	_ok("bouncer_lets_rich", door["shape"].disabled, "wanted=%d armado=%s" % [Game.wanted, Game.held_is_weapon()])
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


## Aparta a los demás peatones y policías para que nadie se cruce en la línea de tiro.
func _isolate(npcs: Npcs, keep: Dictionary) -> void:
	var kp: Vector3 = keep["g"].global_position
	for p in npcs.peds:
		if is_same(p, keep) or p["dealer"] or p["dead"]:
			continue
		var g: Node3D = p["g"]
		if g.global_position.distance_to(kp) < 8.0:
			g.position.z = kp.z + (20.0 if g.position.z >= kp.z else -20.0)
	for c in npcs.cops:
		if not c["dead"] and c["body"].global_position.distance_to(kp) < 8.0:
			c["body"].global_position += Vector3(0, 0, 20)


## Primer peatón vivo (no el camello) a partir de un índice.
func _live(npcs: Npcs, i: int) -> Dictionary:
	for k in npcs.peds.size():
		var p: Dictionary = npcs.peds[(i + k) % npcs.peds.size()]
		if not p["dead"] and not p["dealer"] and p["down"] <= 0.0:
			return p
	return npcs.peds[i]


func _calm(npcs: Npcs) -> void:
	Game.clear_wanted()
	npcs._prev_wanted = 0
	npcs._react = 5.0


func _face(p: Player, stand: Vector3, target: Vector3) -> void:
	var dv := target - (stand + Vector3(0, Game.eye_height(), 0))
	p.teleport(stand, atan2(-dv.x, -dv.z))
	p.pitch = atan2(dv.y, Vector2(dv.x, dv.z).length())


func _new_features(p: Player, npcs: Npcs, wp: Weapons) -> void:
	Game.money = 5000
	p.drop(true)
	# ---- Tragaperras: pulsar otra vez para antes, y palanca física
	var slot: SlotMachine = _find("SlotMachine")[1]
	slot.spin()
	await _wait(0.2)
	slot.spin()
	await _wait(1.1)
	_ok("slot_hurry_stops_faster", not slot.spinning, "aún girando=%s" % slot.spinning)
	slot.pull_to(1.1)
	_ok("slot_lever_pull_spins", slot.spinning)
	slot.pull_to(1.1)
	await _wait(0.1)
	slot.pull_to(0.1)
	_ok("slot_lever_rearms", slot._armed)
	await _wait(2.5)
	# ---- Matar con francotirador: muere, se desmiembra, suelta su arma y da estrellas
	_calm(npcs)
	var vic: Dictionary = _live(npcs, 8)
	vic["frozen"] = true
	vic["weapon"] = "pistola"
	_isolate(npcs, vic)
	await _wait(0.1)
	Shop.buy("francotirador")
	var vpos: Vector3 = vic["g"].global_position
	_face(p, vpos + Vector3(0, 0, 5), vpos + Vector3(0, 1.2, 0))
	await _wait(0.1)
	var picks0 := wp.pickups.size()
	var wc := _witness(npcs, p)
	wp._cd = 0.0
	wp.use()
	await _wait(0.4)
	_unwitness(wc)
	_ok("people_can_die", vic["dead"] and npcs.kills >= 1, "hp=%.0f" % vic["hp"])
	_ok("kill_gives_stars", Game.wanted >= 2, "wanted=%d" % Game.wanted)
	_ok("dismember", vic["g"].get_meta("dismembered", false) and vic["trash"].size() >= 5, "piezas=%d" % vic["trash"].size())
	_ok("dead_drop_weapon", wp.pickups.size() == picks0 + 1)
	_calm(npcs)
	# ---- Coger el arma del muerto: el francotirador va a la espalda solo
	if wp.pickups.is_empty():
		wp.spawn_pickup("pistola", p.global_position)
	wp.take_pickup(wp.pickups[-1])
	_ok("pickup_weapon", Game.held_id == "pistola" and Game.holsters.slots["espalda"] == "francotirador", str(Game.holsters.slots))
	# ---- Fundas: al comprar otra, la pistola va a la cadera; sacar del hueco cambia
	Shop.buy("cuchillo")
	_ok("holster_small_on_hip", Game.holsters.slots["cadera"] == "pistola" and Game.held_id == "cuchillo", str(Game.holsters.slots))
	Game.holsters.draw("espalda")
	_ok("holster_draw_swap", Game.held_id == "francotirador" and Game.holsters.slots["espalda"] == "cuchillo", str(Game.holsters.slots))
	p.stash()
	_ok("holster_stash_back", Game.held_id == "" and "francotirador" in Game.holsters.slots.values())
	_ok("holster_size_rule", Holsters.size_of("katana") == "espalda" and Holsters.size_of("revolver") == "cadera")
	# ---- Matar al camello: su mercancía gratis
	var dealer = npcs.alive_dealer()
	_ok("dealer_exists", dealer != null)
	if dealer:
		npcs.damage("ped", dealer, 500.0, "gun", Vector3.FORWARD, false)
		_ok("dealer_killed_free_stuff", dealer["dead"] and Shop.is_free("camello"))
		var mf := Game.money
		Shop.buy("cocaina", "camello")
		_ok("free_drugs", Game.money == mf and Game.held_id == "cocaina", "money %d -> %d" % [mf, Game.money])
		p.drop(true)
	_calm(npcs)
	# ---- Matar a un policía: +4 estrellas
	var cop: Dictionary = npcs.cops[2]
	npcs.damage("cop", cop, 400.0, "gun", Vector3.FORWARD, false)
	_ok("kill_cop_stars", cop["dead"] and Game.wanted >= 4, "wanted=%d" % Game.wanted)
	_calm(npcs)
	# ---- Bono diario: una vez por día de juego
	var mb := Game.money
	Game.claim_bonus("NEÓN TRÉBOL", 100)
	Game.claim_bonus("NEÓN TRÉBOL", 100)
	_ok("daily_bonus_once", Game.money == mb + 100, "+%d" % (Game.money - mb))
	Game.time += Game.HOUR_SECONDS * 24.0
	Game.claim_bonus("NEÓN TRÉBOL", 100)
	_ok("daily_bonus_next_day", Game.money == mb + 200, Game.clock_text())
	_ok("bonus_buttons", _find("Btn3D").filter(func(b): return str(b.hint).begins_with("Cobrar el bono")).size() == 4)
	# ---- Drogas acumulables y más fuertes
	var fx: Effects = Game.effects
	fx.consume("cocaina")
	await _wait(3.2)
	var s1 := fx.speed_mult()
	fx.consume("cocaina")
	await _wait(0.2)
	_ok("drugs_stack", fx.lvl("cocaina") == 2 and fx.speed_mult() > s1 and "x2" in fx.status_text(), "%.2f -> %.2f %s" % [s1, fx.speed_mult(), fx.status_text()])
	fx.clear_illegal()
	fx.consume("marihuana")
	await _wait(3.2)
	_ok("weed_half_closes_eyes", float(p.vision_mat.get_shader_parameter("lids")) > 0.2 and Engine.time_scale < 1.0, "lids=%.2f escala=%.2f" % [float(p.vision_mat.get_shader_parameter("lids")), Engine.time_scale])
	fx.clear_illegal()
	await _wait(0.1)
	fx.consume("setas")
	fx.consume("setas")
	await _wait(2.5)
	var vis: Visions = _find("Visions")[0]
	_ok("mushroom_figures", vis.figs.size() >= 5, "figuras=%d" % vis.figs.size())
	_ok("mushroom_ghost", vis.ghost.visible)
	p.teleport(main.info["doors"][1]["g"].to_global(Vector3(2.5, 0, -1.5)), 0.0)
	await _wait(0.1)
	var adv := vis.advice()
	_ok("ghost_gives_bet_advice", adv.length() > 5, adv)
	fx.clear_illegal()
	# ---- Esteroides: puñetazo de bestia
	fx.consume("esteroides")
	fx.consume("esteroides")
	fx.consume("esteroides")
	await _wait(3.3)
	_ok("steroids_super_strength", fx.strength() >= 9.0 and fx.jump_mult() > 3.0, "fuerza=%.1f salto=%.1f" % [fx.strength(), fx.jump_mult()])
	var pv: Dictionary = _live(npcs, 10)
	pv["frozen"] = true
	_isolate(npcs, pv)
	await _wait(0.1)
	var ppos: Vector3 = pv["g"].global_position
	p.teleport(ppos + Vector3(0, 0, 1.0), 0.0)
	p.pitch = 0.0
	await _wait(0.1)
	wp._cd = 0.0
	wp.desktop_punch()
	await _wait(0.8)
	_ok("steroid_punch_launches_kills", pv["dead"] and pv["g"].global_position.distance_to(ppos) > 2.0, "muerto=%s dist=%.1f" % [pv["dead"], pv["g"].global_position.distance_to(ppos)])
	fx.clear_illegal()
	_calm(npcs)
	# ---- Puñetazo normal (sin esteroides) solo tumba
	await _wait(0.2)
	var pn: Dictionary = _live(npcs, 12)
	pn["frozen"] = true
	pn["hp"] = 100.0
	_isolate(npcs, pn)
	await _wait(0.1)
	p.teleport(pn["g"].global_position + Vector3(0, 0, 1.0), 0.0)
	await _wait(0.1)
	wp._cd = 0.0
	wp.desktop_punch()
	_ok("normal_punch_knocks", pn["down"] > 0.0 and not pn["dead"], "hp=%.0f" % pn["hp"])
	_calm(npcs)
	# ---- Sobredosis
	var mo := Game.money
	for k in 3:
		fx.consume("cocaina")
		fx.consume("mdma")
	_ok("overdose_triggers", fx._blackout >= 0.0)
	await _wait(2.6)
	_ok("overdose_hospital", fx.fx.is_empty() and Game.money < mo, "money %d -> %d" % [mo, Game.money])
	await _wait(2.0)
	# ---- Club: billetes a las bailarinas
	Game.money = 5000
	Shop.buy("fajo")
	_ok("buy_bills", Game.held_id == "fajo" and Game.bills == 10)
	var club: Club = _find("Club")[0]
	var dz: Dictionary = main.info["dancers"][0]
	var dpos: Vector3 = dz["g"].global_position
	var cg: Node3D = main.info["club"]
	var stand: Vector3 = cg.to_global(Vector3(0, 0, 1.2))
	_face(p, stand, dpos + Vector3(0, 1.0, 0))
	await _wait(0.1)
	var to: Vector3 = (dpos + Vector3(0, 1.3, 0)) - (p.cam.global_position + (-p.cam.global_basis.z) * 0.4)
	club.throw_bill(to.normalized() * 4.0 - Vector3(0, 0.6, 0))
	await _wait(1.2)
	_ok("bill_hits_dancer", club.tips >= 1 and Game.bills == 9, "propinas=%d billetes=%d" % [club.tips, Game.bills])
	p.stash()
	# ---- Etiquetas del callejón separadas
	var labels := []
	for l in _find_type(main, "Label3D"):
		if l.has_meta("id") and Shop.DRUGS.has(l.get_meta("id")) and l.global_position.distance_to(Vector3(28.45, 1.3, -21)) < 2.5:
			labels.append(l)
	var mind := 99.0
	for a in labels.size():
		for b in range(a + 1, labels.size()):
			mind = minf(mind, labels[a].global_position.distance_to(labels[b].global_position))
	_ok("drug_labels_not_overlapping", labels.size() == 5 and mind > 0.45, "n=%d separación mínima=%.2f m" % [labels.size(), mind])
	_ok("drinks_to_mouth", Shop.consumable("coctel") and not Shop.consumable("pistola") and not Shop.consumable("fajo"))
	_calm(npcs)
	Game.money = 5000


## Pone un policía a 2 m del jugador (a un lado, fuera de la línea de tiro) como testigo.
func _witness(npcs: Npcs, p: Player) -> Dictionary:
	for c in npcs.cops:
		if not c["dead"] and c["down"] <= 0.0 and not c["held"]:
			var side: Vector3 = p.cam.global_basis.x
			side.y = 0.0
			c["body"].global_position = p.global_position + side.normalized() * 2.0
			return c
	return {}


func _unwitness(c: Dictionary) -> void:
	if not c.is_empty() and not c["dead"]:
		c["body"].global_position = c["route"][0]


## Ciega a todos los policías y guardias (para probar delitos sin testigos).
func _blind(npcs: Npcs, on: bool) -> void:
	for c in npcs.cops:
		if not c["dead"]:
			c["held"] = on
	for q in npcs.peds:
		if q["guard"] and not q["dead"]:
			q["held"] = on
	npcs._heard_until = -1.0


func _round6(p: Player, npcs: Npcs, wp: Weapons) -> void:
	Game.money = 5000
	p.drop(true)
	_calm(npcs)
	# ---- Sin testigos: matar no da estrellas y saquear el cadáver no tiene consecuencias
	_blind(npcs, true)
	var v1: Dictionary = _live(npcs, 5)
	v1["frozen"] = true
	npcs.damage("ped", v1, 500.0, "melee", Vector3.FORWARD, false)
	_ok("kill_no_witness_no_stars", v1["dead"] and Game.wanted == 0, "muerto=%s wanted=%d" % [v1["dead"], Game.wanted])
	var ml := Game.money
	npcs.loot("ped", v1)
	_ok("loot_corpse_silently", Game.money > ml and Game.wanted == 0, "+%d wanted=%d" % [Game.money - ml, Game.wanted])
	# ---- Atracador: te roba con el minijuego y lo recuperas saqueándole
	Game.money = 1000
	var mg: Dictionary = _live(npcs, 7)
	_isolate(npcs, mg)
	npcs.start_mugging(mg)
	mg["g"].global_position = p.global_position + Vector3(0.8, 0, 0)
	await _wait(0.3)
	_ok("mugger_starts_minigame", mg["mug"] == "robbing" and Game.robo.active, "mug=%s robo=%s" % [mg["mug"], Game.robo.active])
	Game.robo._end(false)
	var stolen := 1000 - Game.money
	_ok("mugger_steals", stolen > 0 and mg["loot"] >= stolen, "robado=%d" % stolen)
	npcs.damage("ped", mg, 500.0, "melee", Vector3.FORWARD, false)
	var mr := Game.money
	npcs.loot("ped", mg)
	_ok("mugger_money_recovered", Game.money - mr >= stolen and Game.wanted == 0, "+%d" % (Game.money - mr))
	npcs._mugger = null
	_blind(npcs, false)
	_calm(npcs)
	# ---- Coger a alguien con la mano (PC: T) y arrancarle un brazo
	Game.money = 5000
	var gv: Dictionary = _live(npcs, 9)
	gv["frozen"] = true
	_isolate(npcs, gv)
	var gpos: Vector3 = gv["g"].global_position
	_face(p, gpos + Vector3(0, 0, 1.0), gpos + Vector3(0, 1.0, 0))
	await _wait(0.1)
	p.toggle_grab()
	_ok("grab_person", p.grabbed != null and gv["held"], "agarrado=%s" % [p.grabbed != null])
	var parts0: int = gv["trash"].size()
	p.rip_grabbed()
	_ok("rip_limb", gv["trash"].size() > parts0, "piezas %d -> %d" % [parts0, gv["trash"].size()])
	if p.grabbed != null:
		p.toggle_grab()
	_calm(npcs)
	# ---- Silenciador
	Shop.buy("pistola")
	wp.buy_silencer()
	_ok("silencer_bought", wp.silenced.get("pistola", false) and Game.money == 5000 - Shop.ITEMS["pistola"]["price"] - Weapons.SILENCER_PRICE, "dinero=%d" % Game.money)
	# ---- Atraco al banco: apuntar al cajero 4 s
	Game.money = 1000
	var hs: Heists = _find("Heists")[0]
	var bank: Dictionary = {}
	for h in main.info["heists"]:
		if h["kind"] == "banco":
			bank = h
	var zone: Node3D = bank["zone"]
	var teller: Node3D = bank["tellers"][0]
	# Sigilo: nadie mira (policías y guardias "ciegos")
	_blind(npcs, true)
	_face(p, zone.to_global(Vector3(-2, 0, 1.5)), teller.global_position + Vector3(0, 1.2, 0))
	await _wait(AIM_WAIT)
	_ok("threat_gives_code", bank["code_known"] and Game.money == 1000 and Game.wanted == 0, "contraseña=%s wanted=%d" % [bank["code_known"], Game.wanted])
	for ch in hs.code_of(bank):
		hs._key(bank, ch)
	hs._key(bank, "OK")
	_ok("stealth_heist_no_police", hs.done >= 1 and Game.money >= 3000 and Game.wanted == 0, "atracos=%d dinero=%d wanted=%d" % [hs.done, Game.money, Game.wanted])
	_blind(npcs, false)
	# Combinación mal 3 veces: alarma
	var cas: Dictionary = main.info["heists"][0]
	for k in 3:
		for ch in "0000" if cas["code"] != "0000" else "1111":
			hs._key(cas, ch)
		hs._key(cas, "OK")
	_ok("wrong_code_alarm", Game.wanted >= cas["stars"], "wanted=%d" % Game.wanted)
	_calm(npcs)
	# C4: con el C4 en la mano, pegarlo a la caja fuerte; explota y la abre (con alarma)
	Game.money = 1000
	Shop.buy("c4")
	_ok("c4_bought", Game.held_id == "c4" and not Shop.consumable("c4"))
	var cas_safe: Node3D = cas["safe"]
	p.teleport(cas_safe.to_global(Vector3(0, 0, 6.0)), 0.0)
	hs._plant_c4(cas)
	_ok("c4_planted", cas["c4_t"] > 0.0 and Game.held_id == "")
	await _wait(5.4)
	_ok("c4_opens_safe", cas.get("open", false) and Game.money > 1000 and Game.wanted >= cas["stars"], "abierta=%s dinero=%d wanted=%d" % [cas.get("open", false), Game.money, Game.wanted])
	for q in npcs.peds:
		if q["guard"]:
			q["hostile"] = false
	p.drop(true)
	_calm(npcs)
	# ---- Policía: disparan desde 3★ y vienen más por estrella
	Game.health = 100.0
	p.teleport(Vector3(-13.8, 0, 30), 0.0)
	await _wait(0.1)
	var alive0 := npcs.living_cops()
	Game.wanted = 3
	npcs._prev_wanted = 3
	var shooter: Dictionary = _witness(npcs, p)
	shooter["body"].global_position = p.global_position + Vector3(0, 0, -6)
	npcs._react = 0.0
	var shots0 := npcs.enemy_shots
	await _wait(3.0)
	_ok("cops_shoot_at_3_stars", npcs.enemy_shots > shots0, "disparos=%d salud=%.0f" % [npcs.enemy_shots - shots0, Game.health])
	_ok("more_cops_per_star", npcs.living_cops() > alive0, "%d -> %d" % [alive0, npcs.living_cops()])
	Game.health = 100.0
	Game.wanted = 4
	await _wait(2.5)
	var swat: int = npcs.cops.filter(func(c): return c["cls"] == "swat" and not c["dead"]).size()
	_ok("swat_at_4_stars", swat >= 1, "swat=%d" % swat)
	Game.health = 100.0
	Game.wanted = 5
	await _wait(0.5)
	var mil: Node = Game.military
	_ok("military_at_5_stars", mil._count("tank") == 1 and mil._count("heli") == 1, "tanques=%d helis=%d" % [mil._count("tank"), mil._count("heli")])
	Game.health = 100.0
	for u in mil.units:
		mil.damage(u, 5000.0, "boom")
	_ok("military_destroyable", mil.destroyed >= 2, "destruidos=%d" % mil.destroyed)
	Game.health = 100.0
	_calm(npcs)
	_unwitness(shooter)
	await _wait(0.5)
	# ---- La policía te pilla: te quitan las armas
	Shop.buy("pistola")
	Shop.buy("cuchillo")
	Game.wanted = 1
	npcs._arrest()
	var left: int = Game.holsters.slots.values().filter(func(s): return s != "").size()
	_ok("arrest_takes_weapons", Game.held_id == "" and left == 0, str(Game.holsters.slots))
	_calm(npcs)
	# ---- Coches: explotan y te atropellan (desmayo)
	var tr: Traffic = _find("Traffic")[0]
	p.teleport(Vector3(-13.8, 0, 30), 0.0)
	await _wait(0.1)
	var car: Dictionary = tr.cars[-1]
	tr.damage_car(car, 500.0, "gun")
	_ok("car_explodes", car["wreck"] and wp.explosions >= 2, "explosiones=%d" % wp.explosions)
	_calm(npcs)
	Game.health = 100.0
	tr._run_over(tr.cars[-2], Vector3(1.5, 0, 0))
	_ok("run_over_faints", tr.faints >= 1 and Game.effects._blackout >= 0.0 and Game.health < 100.0, "salud=%.0f" % Game.health)
	await _wait(4.3)
	Game.health = 100.0
	# ---- Fundas VR: soltar cerca de la cadera derecha o del hombro derecho
	var hl: Holsters = Game.holsters
	hl.clear_all()
	var right: Vector3 = p.cam.global_basis.x
	var hip_r: bool = (hl.slot_point("cadera") - p.cam.global_position).dot(right) > 0.0
	var back_r: bool = (hl.slot_point("espalda") - p.cam.global_position).dot(right) > 0.0
	_ok("holsters_right_side", hip_r and back_r)
	_ok("holster_release_hip", hl.slot_near("pistola", hl.slot_point("cadera")) == "cadera")
	_ok("holster_long_on_back", hl.slot_near("francotirador", hl.slot_point("espalda")) == "espalda" and hl.slot_near("francotirador", hl.slot_point("cadera")) == "")
	_ok("holster_far_nothing", hl.slot_near("pistola", hl.slot_point("cadera") + Vector3(0, 0, 1.0)) == "")
	# ---- Club: baile privado y Sala Arcoíris
	Game.money = 5000
	var booths: Array = main.info["booths"]
	Game.private_dance(booths[0])
	_ok("private_dance", booths[0]["g"] != null and Game.money == 4900, "dinero=%d" % Game.money)
	_ok("rainbow_room", booths.any(func(b): return b["cls"] == "bailarin"), "reservados=%d" % booths.size())
	# ---- Setas: premios falsos
	var fx: Effects = Game.effects
	fx.consume("setas")
	fx.consume("setas")
	await _wait(3.0)
	for k in 30:
		if Game.fake_t > 0.0:
			break
		fx._fake_cd = 0.0
		await _wait(0.05)
	_ok("fake_win_hallucination", Game.fake_t > 0.0 and Game.shown_money() > Game.money, "mostrado=%d real=%d setas=%.2f efectos=%s" % [Game.shown_money(), Game.money, fx.n("setas"), fx.status_text()])
	fx.clear_illegal()
	Game.fake_t = 0.0
	# ---- Ruleta: tablero con los números que han salido
	var rl: Roulette = _find("Roulette")[0]
	_ok("roulette_history_board", rl.history.size() >= 1 and rl._board_lines[0].text == str(rl.history[0]), "historial=%s" % str(rl.history))
	# ---- Tragaperras: luces, como mucho 3 cambios por segundo
	var sl: SlotMachine = _find("SlotMachine")[2]
	sl.spin()
	var changes := 0
	var last := -1.0
	for k in 60:
		await _wait(1.0 / 30.0)
		var e: float = sl._light_mats[0].emission_energy_multiplier
		if last >= 0.0 and absf(e - last) > 0.5:
			changes += 1
		last = e
	_ok("slot_lights_safe_rate", sl._light_mats.size() >= 4 and changes >= 1 and changes <= 12, "encendidos+apagados en 2 s=%d (máx. 12 = 3 destellos/s)" % changes)
	await _wait(3.0)
	# ---- Tutorial inicial
	var tut: Node = Game.tutorial
	tut.start()
	_ok("tutorial_opens", tut.visible and tut.pages.size() >= 5, "páginas=%d" % tut.pages.size())
	tut.close()
	_ok("tutorial_closes", not tut.visible)
	# ---- Carteles de límites y de drogas
	var signs: Array = _find_type(main, "Label3D").filter(func(l): return "Tragaperras: de $1" in l.text)
	_ok("casino_limit_signs", signs.size() >= 4, "carteles=%d" % signs.size())
	_calm(npcs)
	Game.money = 5000


const AIM_WAIT := 4.6


func _round7(p: Player, npcs: Npcs, wp: Weapons) -> void:
	Game.money = 5000
	p.drop(true)
	_calm(npcs)
	# ---- Comer recupera vida
	Game.health = 50.0
	Shop.buy("hamburguesa")
	_ok("food_in_hand", Game.held_id == "hamburguesa" and Shop.consumable("hamburguesa"))
	p.drop(true)
	Game.effects.consume("hamburguesa")
	_ok("food_heals", Game.health >= 94.0, "vida=%.0f" % Game.health)
	# ---- Chaleco antibalas
	Game.health = 100.0
	Shop.buy("chaleco")
	_ok("vest_bought", Game.armor == 100.0 and Game.held_id == "", "chaleco=%.0f" % Game.armor)
	Game.hurt(20.0)
	_ok("vest_absorbs", Game.health > 90.0 and Game.armor < 100.0, "vida=%.0f chaleco=%.0f" % [Game.health, Game.armor])
	Game.armor = 0.0
	Game.health = 100.0
	# ---- Bandolera: hasta 5 granadas en el pecho
	Game.grenades = 0
	var mg := Game.money
	for k in 6:
		Shop.buy("granada")
	_ok("grenades_max_5", Game.grenades == 5 and Game.money == mg - 5 * Shop.ITEMS["granada"]["price"], "granadas=%d" % Game.grenades)
	p.draw_grenade()
	_ok("grenade_from_chest", Game.held_id == "granada" and Game.grenades == 4)
	p.stash()
	_ok("grenade_back_to_chest", Game.held_id == "" and Game.grenades == 5)
	Game.grenades = 0
	# ---- Fundas: las cortas caben en cualquier funda; las largas solo a la espalda
	var hl: Holsters = Game.holsters
	_ok("holster_any_for_short", hl.fits("espalda", "pistola") and hl.fits("cadera", "pistola") and not hl.fits("cadera", "rifle"))
	hl.clear_all()
	Shop.buy("pistola")
	hl.draw("espalda2")
	_ok("holster_move_short_to_back", hl.slots["espalda2"] == "pistola" and Game.held_id == "", str(hl.slots))
	hl.clear_all()
	# ---- Tiro en la cabeza: mata a quien no lleva casco
	var hv: Dictionary = _live(npcs, 11)
	hv["frozen"] = true
	_isolate(npcs, hv)
	await _wait(0.1)
	var hpos: Vector3 = hv["g"].global_position
	Shop.buy("pistola")
	_face(p, hpos + Vector3(0, 0, 4.0), hpos + Vector3(0, 1.63, 0))
	await _wait(0.1)
	var hs0 := wp.headshots
	wp._cd = 0.0
	wp.use()
	await _wait(0.2)
	_ok("headshot_kills", hv["dead"] and wp.headshots > hs0, "muerto=%s hp=%.0f" % [hv["dead"], hv["hp"]])
	_ok("helmet_protects", wp.head_damage({"cls": "swat", "hp": 300.0}, 40.0) == 60.0 and wp.head_damage({"cls": "turista", "hp": 100.0}, 40.0) > 100.0)
	p.drop(true)
	_calm(npcs)
	# ---- Altura: la cámara del PC y las fundas se adaptan
	var h0 := Game.height
	var hip0: float = hl.slot_point("cadera").y
	Game.set_height(1.95, true)
	await _wait(0.1)
	var hip1: float = hl.slot_point("cadera").y
	_ok("height_moves_camera", absf(p.cam.position.y - Game.eye_height()) < 0.01 and Game.eye_height() > 1.8, "cam=%.2f" % p.cam.position.y)
	_ok("height_moves_holsters", hip1 > hip0 + 0.05, "cadera %.2f -> %.2f" % [hip0, hip1])
	Game.set_height(h0, true)
	# ---- Sentarse y levantarse
	var seats := _find("Btn3D").filter(func(b): return b.label != null and b.label.text == "SENTARSE")
	_ok("seat_buttons", seats.size() >= 5, "sentarse=%d" % seats.size())
	seats[0].activate()
	await _wait(0.2)
	var sp := p.global_position
	_ok("sit_down", p.seated and p.cam.position.y < 1.3)
	await _wait(0.7)
	p.stand_up()
	_ok("stand_up", not p.seated and absf(p.cam.position.y - Game.eye_height()) < 0.01 and sp.distance_to(p.global_position) < 0.5)
	# ---- Bailarinas en bikini (sin falda), chicas trans y bailarines en la Sala Arcoíris
	var skirts := 0
	var classes := {}
	for d in main.info["dancers"]:
		var dn: Node3D = d["g"]
		classes[dn.get_meta("cls")] = true
		if dn.get_meta("female") and dn.find_child("skirt", false, false) != null:
			skirts += 1
	_ok("dancers_bikini_no_skirt", skirts == 0)
	_ok("rainbow_trans_and_men", classes.has("bailarina_trans") and classes.has("bailarin") and classes.has("bailarina"), str(classes.keys()))
	# ---- Tantas mujeres como hombres
	var women := 0
	var men := 0
	for q in npcs.peds:
		if q["g"].get_meta("female", false):
			women += 1
		else:
			men += 1
	_ok("gender_balance", absi(women - men) <= maxi(4, (women + men) / 5), "mujeres=%d hombres=%d" % [women, men])
	# ---- Nada del PC ni de las fundas en la muñeca; ni pizarra en la armería
	await _wait(0.3)
	_ok("wrist_no_holsters", not "Fundas" in p.wrist.text, p.wrist.text.replace("\n", " | "))
	_ok("armory_board_removed", Game.tutorial_armory == null)
	_ok("vr_tutorial_has_height", Tutorial.VR.any(func(pg): return "ALTURA" in pg[1]))
	_calm(npcs)
	Game.money = 5000


func _round8(p: Player, npcs: Npcs, wp: Weapons) -> void:
	Game.money = 5000
	p.drop(true)
	_calm(npcs)
	_blind(npcs, true)
	# ---- Armas en la mano/funda no chocan con tu cuerpo; sueltas, tampoco te empujan
	var a := ArmaFisica.make("pistola")
	wp.add_child(a)
	a.hold(p.rc)
	var held_solid := a.collision_layer
	a.release(Vector3.ZERO)
	var mask_player: int = p.body.collision_mask
	_ok("held_weapon_no_collision", held_solid == 0 and (a.collision_layer & mask_player) == 0 and a.collision_layer != 0, "capa en mano=%d suelta=%d" % [held_solid, a.collision_layer])
	a.queue_free()
	# ---- A puñetazos se mata
	var pv: Dictionary = _live(npcs, 13)
	pv["frozen"] = true
	_isolate(npcs, pv)
	await _wait(0.1)
	p.teleport(pv["g"].global_position + Vector3(0, 0, 1.0), 0.0)
	p.pitch = 0.0
	await _wait(0.1)
	for k in 8:
		if pv["dead"]:
			break
		wp._cd = 0.0
		wp.desktop_punch()
		await _wait(0.05)
	_ok("punches_kill", pv["dead"], "hp=%.0f" % pv["hp"])
	# ---- Arrancar una extremidad: se desangra y muere; en el PC se te queda en la mano y te la comes
	var rv: Dictionary = _live(npcs, 15)
	rv["frozen"] = true
	_isolate(npcs, rv)
	var rpos: Vector3 = rv["g"].global_position
	_face(p, rpos + Vector3(0, 0, 1.0), rpos + Vector3(0, 1.0, 0))
	await _wait(0.1)
	p.toggle_grab()
	p.rip_grabbed()
	_ok("rip_puts_limb_in_hand", Game.held_id == "extremidad", "mano=%s" % Game.held_id)
	if p.grabbed != null:
		p.toggle_grab()
	await _wait(3.0)
	_ok("rip_bleeds_to_death", rv["dead"], "hp=%.0f" % rv["hp"])
	Game.health = 60.0
	Game.effects.consume("extremidad")
	_ok("eat_limb_heals", Game.health >= 79.0, "vida=%.0f" % Game.health)
	p.drop(true)
	# ---- Coger a alguien del suelo y soltarlo: cae como un muñeco y queda tumbado
	var dv: Dictionary = _live(npcs, 17)
	dv["frozen"] = true
	_isolate(npcs, dv)
	npcs.damage("ped", dv, 500.0, "melee", Vector3.FORWARD, false)
	await _wait(0.5)
	npcs.set_held("ped", dv, true)
	npcs.move_held("ped", dv, dv["g"].global_position + Vector3(0, 1.6, 0))
	await _wait(0.05)
	npcs.move_held("ped", dv, dv["g"].global_position + Vector3(0.1, 0.0, 0))
	var hung: float = dv["g"].rotation.x
	npcs.set_held("ped", dv, false, Vector3(1.5, 0, 0))
	var y0: float = dv["g"].global_position.y
	await _wait(1.2)
	_ok("ragdoll_hangs_upright", absf(hung) < 1.0, "rot=%.2f" % hung)
	_ok("ragdoll_falls_and_lies", y0 > 0.5 and dv["g"].global_position.y < 0.05 and absf(dv["g"].rotation.x + PI / 2) < 0.2, "y %.2f -> %.2f rot=%.2f" % [y0, dv["g"].global_position.y, dv["g"].rotation.x])
	# ---- Los peatones no atraviesan paredes
	var bank: Node3D = main.info["bank"]
	var wp_ped: Dictionary = _live(npcs, 19)
	var wg: Node3D = wp_ped["g"]
	var old_pos := wg.global_position
	wg.global_position = bank.to_global(Vector3(0, 0, -0.5))
	var toward: Vector3 = bank.global_basis * Vector3(0, 0, -0.3)
	_ok("peds_blocked_by_walls", npcs._blocked(wg, toward) and not npcs._blocked(wg, -toward))
	wg.global_position = old_pos
	_ok("cops_never_mug", Npcs.NO_MUGGERS.has("policia") and Npcs.NO_MUGGERS.has("seguridad"))
	# ---- Encargo del mafioso: matar al objetivo da dinero
	var ct: Contracts = _find("Contracts")[0]
	ct.accept()
	_ok("contract_target_marked", ct.target != null and ct.target["cls"] == "objetivo" and ct.target["g"].get_meta("cls") == "objetivo")
	var mm := Game.money
	var rew := ct.reward
	npcs.damage("ped", ct.target, 999.0, "gun", Vector3.FORWARD, false)
	await _wait(0.2)
	_ok("contract_pays", ct.target == null and ct.completed == 1 and Game.money >= mm + rew, "+%d" % (Game.money - mm))
	# ---- Sin testigos no sale ningún aviso de "nadie te ha visto"
	Game.last_toast = ""
	var v2: Dictionary = _live(npcs, 21)
	npcs.damage("ped", v2, 30.0, "melee", Vector3.FORWARD, false)
	_ok("no_unseen_spam", not "visto" in Game.last_toast and Game.wanted == 0, Game.last_toast)
	# ---- Ronda 9
	var buys := _find("Btn3D").filter(func(b): return b.laser_only)
	_ok("buy_needs_trigger", buys.size() >= 30, "botones de compra solo con láser=%d" % buys.size())
	var hl: Holsters = Game.holsters
	var vis_meshes := _find_type(hl._chest, "MeshInstance3D").filter(func(m): return m.visible)
	_ok("grenade_belt_invisible", vis_meshes.is_empty())
	hl.clear_all()
	await _wait(0.1)
	var behind_head: Vector3 = hl.to_global(Vector3(0.0, hl._h * 0.92, 0.12))
	_ok("long_gun_over_shoulder_holsters", hl.slot_near("rifle", behind_head) == "espalda" and hl.slot_near("rifle", hl.to_global(Vector3(0.0, hl._h * 0.5, -0.4))) == "", "pecho/espalda: %s" % hl.slot_near("rifle", behind_head))
	var fa := ArmaFisica.make("pistola")
	wp.add_child(fa)
	fa.global_position = Vector3(-13.8, -0.3, 30)
	await _wait(0.3)
	_ok("dropped_weapon_stays_on_floor", is_instance_valid(fa) and fa.global_position.y >= 0.0, "y=%.2f" % (fa.global_position.y if is_instance_valid(fa) else -99.0))
	if is_instance_valid(fa):
		fa.queue_free()
	var cop: Dictionary = {}
	for c in npcs.cops:
		if not c["dead"] and not c.get("gun_taken", false):
			cop = c
			break
	var picks0 := wp.pickups.size()
	cop["held"] = false
	var arm: Node3D = cop["model"].get_meta("arms")[1]
	npcs.rip("cop", cop, arm, Vector3.FORWARD)
	_ok("cop_arm_drops_real_gun", wp.pickups.size() == picks0 + 1 and cop["gun_taken"], "armas suelo %d -> %d" % [picks0, wp.pickups.size()])
	var club: Node3D = main.info["club"]
	var door_pos: Vector3 = club.to_global(Vector3(0, 0, 5.7))
	var spot: Node3D = main.info["contractor_spot"]
	_ok("console_away_from_club_door", spot.global_position.distance_to(door_pos) > 7.0, "%.1f m" % spot.global_position.distance_to(door_pos))
	_blind(npcs, false)
	_calm(npcs)
	Game.money = 5000


func _find_type(root: Node, cls: String) -> Array:
	var out := []
	var stack: Array = [root]
	while stack.size() > 0:
		var n: Node = stack.pop_back()
		if n.is_class(cls):
			out.append(n)
		stack.append_array(n.get_children())
	return out


func _unused() -> void:
	get_tree().quit()
