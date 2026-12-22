class_name Table
extends RefCounted
## Utilidades comunes de las mesas: mueble, crupier, cartel, fichas y botonera.

const CHIP_COLORS := {500: Color(0.5, 0.1, 0.6), 100: Color(0.08, 0.08, 0.08), 25: Color(0.1, 0.6, 0.2), 5: Color(0.8, 0.1, 0.1), 1: Color(0.92, 0.92, 0.92)}


## Mesa con el jugador en +Z. Devuelve la altura del tapete.
static func build(g: Node3D, w: float, d: float, felt: Color, title: String, limits: String) -> float:
	B.box(g, Vector3(w - 0.3, 0.75, d - 0.3), Vector3(0, 0.375, 0), B.mat(Color(0.25, 0.12, 0.05)), true)
	B.box(g, Vector3(w, 0.1, d), Vector3(0, 0.82, 0), B.mat(Color(0.35, 0.16, 0.06), 0.0, 0.2, 0.4))
	B.box(g, Vector3(w - 0.2, 0.02, d - 0.2), Vector3(0, 0.88, 0), B.mat(felt, 0.0, 0.0, 0.95))
	B.box(g, Vector3(w, 0.06, 0.12), Vector3(0, 0.9, d / 2 - 0.04), B.mat(Color(0.12, 0.06, 0.03), 0.0, 0.1, 0.3))
	var sign_node := Node3D.new()
	sign_node.position = Vector3(0, 2.25, -d / 2 - 0.6)
	g.add_child(sign_node)
	B.box(sign_node, Vector3(1.9, 0.5, 0.06), Vector3.ZERO, B.mat(Color(0.08, 0.04, 0.12)))
	B.label(sign_node, title, Vector3(0, 0.08, 0.04), 64, Color(1, 0.85, 0.4), 0.004, 8)
	B.label(sign_node, limits, Vector3(0, -0.13, 0.04), 40, Color(1, 1, 1), 0.0035, 6)
<<<<<<< HEAD
	var dealer := People.make("crupier")
	dealer.position = Vector3(0, 0, -d / 2 - 0.35)
	g.add_child(dealer)
	Npcs.register(dealer, "crupier", {"role": "crupier", "loot": 100})
=======
	var dealer := B.human(Color(0.45, 0.05, 0.1), Color(0.05, 0.05, 0.05), Color(0.15, 0.08, 0.03))
	dealer.position = Vector3(0, 0, -d / 2 - 0.35)
	g.add_child(dealer)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	for a in dealer.get_meta("arms"):
		a.rotation.x = -0.6
	return 0.89


## Pinta una pila de fichas que representa 'amount'.
static func chips(parent: Node3D, amount: int, pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	parent.add_child(n)
	var left := amount
	var h := 0
	for v in [500, 100, 25, 5, 1]:
		while left >= v and h < 14:
			B.cyl(n, 0.03, 0.03, 0.008, Vector3(0, 0.004 + h * 0.009, 0), B.mat(CHIP_COLORS[v], 0.15), 12)
			left -= v
			h += 1
	return n


## Botonera en el borde del jugador: devuelve los botones en el orden dado.
static func buttons(g: Node3D, z: float, specs: Array) -> Array:
	var out := []
	for s in specs:
		out.append(Btn3D.make(g, Vector3(0.36, 0.05, 0.16), Vector3(s[0], 0.93, z), s[1], s[2], s[3], s[4] if s.size() > 4 else ""))
	return out


static func place_card(g: Node3D, c: Dictionary, target: Vector3, face_up: bool, from := Vector3(0.9, 0.95, -0.4)) -> Node3D:
	var n := Cards.make(c, face_up)
	n.position = from
	n.rotation.y = randf_range(-0.06, 0.06)
	g.add_child(n)
	var tw := n.create_tween()
	tw.tween_property(n, "position", target, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	Sfx.play("card", randf_range(0.9, 1.15))
	return n
