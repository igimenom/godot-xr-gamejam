extends Node
## Capturas de pantalla: godot --path . -- --shots  (guarda en tools/shots/)
var main: Node


func _shot(name: String) -> void:
	await get_tree().create_timer(1.2).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://tools/shots/%s.png" % name)
	print("SHOT ", name)


## Mirar hacia -Z local de un nodo, de pie en un punto local suyo.
func _at(p: Player, n: Node3D, local: Vector3, pitch := -0.05, turn := 0.0) -> void:
	p.teleport(n.to_global(local), n.global_rotation.y + turn)
	p.pitch = pitch


func _all(root: Node) -> Array:
	var out := []
	var st: Array = [root]
	while st.size() > 0:
		var n: Node = st.pop_back()
		out.append(n)
		st.append_array(n.get_children())
	return out


func run() -> void:
	main.hud.open_menu(false)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tools/shots"))
	var p: Player = Game.player
	var info: Dictionary = main.info
	# Interiores de cada casino desde la entrada (alfombra, luces, carteles de límites)
	for d in info["doors"].slice(0, 0):
		var g: Node3D = d["g"]
		_at(p, g, Vector3(0, 0, d["d"] / 2.0 - 1.2))
		await _shot("casino_" + String(d["name"]).to_lower().replace(" ", "_").replace("é", "e").replace("ó", "o"))
	# Club, reservado con baile privado y Sala Arcoíris
	var club: Node3D = info["club"]
	_at(p, club, Vector3(0, 0, 4.5))
	await _shot("club_dentro")
	Game.money = 5000
	var booth: Dictionary = info["booths"][0]
	Game.private_dance(booth)
	_at(p, booth["node"], Vector3(0, 0, 2.6), -0.15)
	await _shot("baile_privado")
	_at(p, club, Vector3(0, 0, -7.0))
	await _shot("sala_arcoiris")
	# Armería desde la entrada y hacia la pared de armas
	_at(p, info["armory"], Vector3(0, 0, 5.0))
	await _shot("armeria_dentro")
	_at(p, info["armory"], Vector3(-2.5, 0, 1.0), -0.1, PI / 2)
	await _shot("armeria_pared")
	# Diner (fregadero) y caja fuerte del banco
	var diner: Node3D = null
	for n in _all(main):
		if n is DishStation:
			diner = n.get_parent()
	if diner:
		_at(p, diner, Vector3(1.0, 0, 3.5), -0.15, 0.4)
		await _shot("diner")
	_at(p, info["bank"], Vector3(2.4, 0, -2.6), -0.25)
	await _shot("caja_fuerte_banco")
	# Caras de cerca
	var ped: Dictionary = main.npcs.peds[2]
	ped["frozen"] = true
	var pg: Node3D = ped["g"]
	p.teleport(pg.global_position + pg.global_basis.z * 1.1, pg.global_rotation.y)
	p.pitch = -0.05
	await _shot("cara")
	# Calle frente a La Casa Roja y la consola (ahora al final de la acera)
	p.teleport(Vector3(-11.0, 0, 40.0), PI / 2)
	p.pitch = 0.0
	await _shot("calle_club")
	p.teleport(Vector3(-11.0, 0, 51.5), PI / 2)
	await _shot("consola")
	# Banco y sala de planificación de la armería
	_at(p, info["bank"], Vector3(0, 0, 4.5))
	await _shot("banco")
	_at(p, info["armory"], Vector3(0, 0, -7.0))
	await _shot("sala_atracos")
	# Callejón trasero con escondites y valla del límite del mapa
	p.teleport(Vector3(36.0, 0, 3.0), -PI / 2)
	p.pitch = 0.0
	await _shot("callejon_trasero")
	# Coche ardiendo
	var tr: Traffic = Game.traffic
	var car: Dictionary = tr.cars[0]
	tr.damage_car(car, 75.0, "gun")
	var cp: Vector3 = car["f"].global_position
	p.teleport(cp + Vector3(6, 0, 0), PI / 2)
	p.pitch = -0.1
	await _shot("coche_ardiendo")
	Game.clear_wanted()
	get_tree().quit()
