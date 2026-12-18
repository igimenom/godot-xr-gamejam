extends Node
## Capturas de pantalla: godot --path . -- --shots  (guarda en tools/shots/)

var main: Node

const VIEWS := [
	["calle", Vector3(-13.8, 0, 45), 0.0, -0.05],
	["neon", Vector3(4, 0, 22), -PI / 2, 0.15],
	["palacio", Vector3(0, 0, -20), 0.0, 0.12],
	["rotonda", Vector3(-10, 0, -28), -0.9, -0.15],
	["dentro_neon", Vector3(23.5, 0, 22.0), -PI / 2 + 0.3, -0.25],
	["callejon", Vector3(19.5, 0, -21), -PI / 2, -0.2],
]


func run() -> void:
	main.hud.open_menu(false)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tools/shots"))
	var p: Player = Game.player
	for v in VIEWS:
		p.teleport(v[1], v[2])
		p.pitch = v[3]
		await get_tree().create_timer(1.2).timeout
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		img.save_png("res://tools/shots/%s.png" % v[0])
		print("SHOT ", v[0])
	get_tree().quit()
