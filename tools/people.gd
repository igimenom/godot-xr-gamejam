extends Node
## Captura de prueba de todas las clases de personaje: godot --path . -- --people

var main: Node


func run() -> void:
	main.hud.open_menu(false)
	var classes := ["turista", "rico", "punk", "fiestero", "ejecutivo", "vagabundo", "macarra", "camarera", "bailarina", "bailarin", "portero", "crupier", "policia", "swat", "soldado"]
	var root := Node3D.new()
	main.add_child(root)
	root.global_position = Vector3(-13.8, 0, 30)
	for i in classes.size():
		var p := People.make(classes[i], 1 if i % 2 == 0 else 0)
		p.position = Vector3(-5.6 + i * 0.8, 0, 0)
		root.add_child(p)
		var l := B.label(root, classes[i], Vector3(-5.6 + i * 0.8, 2.05, 0), 32, Color.WHITE, 0.003, 6)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 3, 3)
	light.light_energy = 2.0
	light.omni_range = 10.0
	root.add_child(light)
	var p: Player = Game.player
	p.teleport(Vector3(-13.8, 0, 35.2), 0.0)
	p.pitch = -0.12
	await get_tree().create_timer(1.0).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://tools/shots/people.png")
	p.teleport(Vector3(-15.2, 0, 31.6), 0.0)
	p.pitch = -0.05
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://tools/shots/people_close.png")
	print("SHOT people")
	get_tree().quit()
