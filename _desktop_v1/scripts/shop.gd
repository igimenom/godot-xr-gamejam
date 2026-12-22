class_name Shop
extends RefCounted
## Bebidas y sustancias: catálogo, modelos 3D y expositores comprables.

const ITEMS := {
	"cerveza": {"name": "Cerveza", "price": 5, "illegal": false},
	"whisky": {"name": "Whisky", "price": 12, "illegal": false},
	"coctel": {"name": "Cóctel", "price": 15, "illegal": false},
	"cafe": {"name": "Café", "price": 3, "illegal": false},
	"batido": {"name": "Batido", "price": 6, "illegal": false},
	"marihuana": {"name": "Porro", "price": 40, "illegal": true},
	"cocaina": {"name": "Cocaína", "price": 120, "illegal": true},
	"esteroides": {"name": "Esteroides", "price": 80, "illegal": true},
	"mdma": {"name": "MDMA", "price": 60, "illegal": true},
	"setas": {"name": "Setas", "price": 50, "illegal": true},
}
const DRINKS := ["cerveza", "whisky", "coctel", "cafe", "batido"]
const DRUGS := ["marihuana", "cocaina", "esteroides", "mdma", "setas"]


static func model(id: String) -> Node3D:
	var g := Node3D.new()
	var glass := B.unlit(Color(0.8, 0.9, 1.0), 0.35)
	match id:
		"cerveza":
			B.cyl(g, 0.032, 0.032, 0.14, Vector3(0, 0.07, 0), B.mat(Color(0.45, 0.25, 0.05), 0.2, 0.2, 0.2), 10)
			B.cyl(g, 0.012, 0.028, 0.07, Vector3(0, 0.175, 0), B.mat(Color(0.45, 0.25, 0.05), 0.2, 0.2, 0.2), 10)
			B.cyl(g, 0.033, 0.033, 0.05, Vector3(0, 0.07, 0), B.mat(Color(0.9, 0.8, 0.3)), 10)
		"whisky":
			B.cyl(g, 0.038, 0.034, 0.08, Vector3(0, 0.04, 0), glass, 10)
			B.cyl(g, 0.033, 0.031, 0.045, Vector3(0, 0.025, 0), B.mat(Color(0.7, 0.35, 0.05), 0.4), 10)
			B.box(g, Vector3(0.025, 0.025, 0.025), Vector3(0.005, 0.05, 0), B.unlit(Color(0.9, 0.95, 1.0), 0.6))
		"coctel":
			B.cyl(g, 0.005, 0.005, 0.08, Vector3(0, 0.04, 0), glass, 6)
			B.cyl(g, 0.006, 0.035, 0.012, Vector3(0, 0.006, 0), glass, 10)
			var c := B.cyl(g, 0.065, 0.004, 0.07, Vector3(0, 0.115, 0), B.mat(Color(0.7, 0.2, 0.9), 0.8), 12)
			c.name = "cone"
			B.sphere(g, 0.012, Vector3(0.02, 0.15, 0), B.mat(Color(0.3, 0.6, 0.1)))
		"cafe":
			B.cyl(g, 0.04, 0.032, 0.075, Vector3(0, 0.037, 0), B.mat(Color(0.95, 0.95, 0.95)), 12)
			B.cyl(g, 0.036, 0.036, 0.004, Vector3(0, 0.072, 0), B.mat(Color(0.2, 0.1, 0.05)), 12)
		"batido":
			B.cyl(g, 0.038, 0.03, 0.16, Vector3(0, 0.08, 0), B.mat(Color(0.95, 0.55, 0.7)), 12)
			var s := B.cyl(g, 0.005, 0.005, 0.12, Vector3(0.01, 0.19, 0), B.mat(Color(1, 1, 1)), 6)
			s.rotation.z = 0.2
			B.sphere(g, 0.035, Vector3(0, 0.165, 0), B.mat(Color(1, 0.97, 0.9)), true)
		"marihuana":
			var j := B.cyl(g, 0.008, 0.006, 0.1, Vector3(0, 0.01, 0), B.mat(Color(0.95, 0.95, 0.9)), 8)
			j.rotation.z = PI / 2
			B.sphere(g, 0.008, Vector3(0.05, 0.01, 0), B.mat(Color(1, 0.4, 0.05), 6.0))
		"cocaina":
			B.box(g, Vector3(0.06, 0.012, 0.07), Vector3(0, 0.006, 0), B.unlit(Color(0.95, 0.95, 1.0), 0.8))
			B.box(g, Vector3(0.045, 0.01, 0.05), Vector3(0, 0.006, 0), B.mat(Color(1, 1, 1), 0.5))
		"esteroides":
			B.cyl(g, 0.016, 0.016, 0.07, Vector3(0, 0.035, 0), B.unlit(Color(0.6, 0.85, 1.0), 0.7), 10)
			B.cyl(g, 0.017, 0.017, 0.015, Vector3(0, 0.075, 0), B.mat(Color(0.5, 0.5, 0.55), 0.0, 0.8), 10)
		"mdma":
			var p := B.sphere(g, 0.024, Vector3(0, 0.012, 0), B.mat(Color(1, 0.45, 0.75), 1.5))
			p.scale = Vector3(1.3, 0.55, 1.3)
		_:
			B.cyl(g, 0.01, 0.013, 0.05, Vector3(0, 0.025, 0), B.mat(Color(0.95, 0.92, 0.85)), 8)
			B.sphere(g, 0.035, Vector3(0, 0.048, 0), B.mat(Color(0.8, 0.1, 0.1), 0.3), true)
			B.sphere(g, 0.007, Vector3(0.015, 0.075, 0.01), B.mat(Color(1, 1, 1)))
	return g


## Coloca expositores comprables en fila. step = separación entre objetos.
static func place(parent: Node3D, ids: Array, start: Vector3, step: Vector3) -> void:
	for i in ids.size():
		var id: String = ids[i]
		var it: Dictionary = ITEMS[id]
		var o := Node3D.new()
		o.position = start + step * i
		parent.add_child(o)
		var m := model(id)
		m.scale = Vector3.ONE * 1.6
		o.add_child(m)
		var lb := B.label(o, "%s\n$%d" % [it["name"], it["price"]], Vector3(0, 0.38, 0), 48, Color(1, 0.9, 0.5), 0.0035, 8)
		lb.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		var hint := "Comprar %s ($%d)%s" % [it["name"], it["price"], " · ILEGAL: que no te vea la policía" if it["illegal"] else ""]
		Btn3D.make(o, Vector3(0.3, 0.42, 0.3), Vector3(0, 0.2, 0), "", Color.TRANSPARENT, func() -> void: buy(id), hint)


static func buy(id: String) -> void:
	var it: Dictionary = ITEMS[id]
	if not Game.pay(it["price"]):
		return
	Sfx.play("coin")
	Game.player.give(id)
	Game.say("%s en la mano · Q o clic derecho para consumir · G para tirar%s" % [it["name"], ". ¡Escóndelo de la policía!" if it["illegal"] else ""])
