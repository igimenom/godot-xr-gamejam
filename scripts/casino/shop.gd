class_name Shop
extends RefCounted
## Bebidas y sustancias: catálogo, modelos 3D y expositores comprables.

<<<<<<< HEAD
## Catálogo completo: bebidas, sustancias y las armas de la Armería (legales de llevar).
static var ITEMS: Dictionary = _merge()

const BASE := {
=======
const ITEMS := {
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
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
<<<<<<< HEAD
	"fajo": {"name": "Fajo de billetes", "price": 50, "illegal": false, "bills": 10},
	# Comida: recupera vida al comerla
	"hamburguesa": {"name": "Hamburguesa", "price": 8, "illegal": false, "heal": 45},
	"perrito": {"name": "Perrito caliente", "price": 5, "illegal": false, "heal": 25},
	"pizza": {"name": "Porción de pizza", "price": 6, "illegal": false, "heal": 30},
	# Explosivo para reventar cajas fuertes (sala de atracos). Llevarlo a la vista es ilegal.
	"c4": {"name": "C4", "price": 400, "illegal": true, "tool": true},
	# No se vende: es lo que arrancas de la gente. Comérsela da vida.
	"extremidad": {"name": "Extremidad", "price": 0, "illegal": false, "heal": 20},
	# Se pone al comprarlo (no va a la mano)
	"chaleco": {"name": "Chaleco antibalas", "price": 600, "illegal": false, "armor": 100},
}
const FOOD := ["hamburguesa", "perrito", "pizza"]
=======
}
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
const DRINKS := ["cerveza", "whisky", "coctel", "cafe", "batido"]
const DRUGS := ["marihuana", "cocaina", "esteroides", "mdma", "setas"]


<<<<<<< HEAD
static func _merge() -> Dictionary:
	var d := BASE.duplicate(true)
	for id in Weapons.DATA:
		var w: Dictionary = Weapons.DATA[id].duplicate()
		w["illegal"] = false
		w["weapon"] = true
		d[id] = w
	return d


static func model(id: String) -> Node3D:
	if Weapons.DATA.has(id):
		return Weapons.model(id)
	var g := Node3D.new()
	if id == "fajo":
		for k in 4:
			var b := B.box(g, Vector3(0.07, 0.006, 0.035), Vector3(0, 0.003 + k * 0.007, 0), B.mat(Color(0.35, 0.65, 0.3)))
			b.rotation.y = k * 0.15
		B.box(g, Vector3(0.015, 0.032, 0.037), Vector3(0, 0.015, 0), B.mat(Color(0.9, 0.8, 0.3)))
		return g
	var glass := B.unlit(Color(0.8, 0.9, 1.0), 0.35)
	match id:
		"c4":
			B.box(g, Vector3(0.14, 0.05, 0.09), Vector3(0, 0.025, 0), B.mat(Color(0.85, 0.8, 0.6), 0.0, 0.0, 0.8))
			B.box(g, Vector3(0.06, 0.02, 0.04), Vector3(0.02, 0.06, 0), B.mat(Color(0.1, 0.1, 0.1)))
			B.sphere(g, 0.006, Vector3(0.04, 0.072, 0), B.mat(Color(1, 0.1, 0.1), 3.0))
			for k in 2:
				var w := B.cyl(g, 0.003, 0.003, 0.1, Vector3(-0.02 + k * 0.012, 0.055, 0.0), B.mat([Color(1, 0, 0), Color(0.1, 0.3, 1)][k]), 4)
				w.rotation.z = PI / 2
			return g
		"extremidad":
			var sk := B.mat(Color(0.9, 0.7, 0.55), 0.0, 0.0, 0.6)
			B.box(g, Vector3(0.05, 0.16, 0.05), Vector3(0, 0.08, 0), sk)
			B.sphere(g, 0.03, Vector3(0, 0.0, 0), sk)
			B.box(g, Vector3(0.055, 0.02, 0.055), Vector3(0, 0.165, 0), Gore.blood_mat())
			return g
		"hamburguesa":
			var bun := B.mat(Color(0.85, 0.55, 0.2), 0.0, 0.0, 0.6)
			B.cyl(g, 0.045, 0.045, 0.02, Vector3(0, 0.01, 0), bun, 12)
			B.cyl(g, 0.048, 0.048, 0.018, Vector3(0, 0.028, 0), B.mat(Color(0.35, 0.18, 0.08)), 12)
			B.cyl(g, 0.05, 0.05, 0.006, Vector3(0, 0.04, 0), B.mat(Color(0.3, 0.75, 0.2)), 12)
			B.cyl(g, 0.047, 0.047, 0.006, Vector3(0, 0.046, 0), B.mat(Color(1, 0.8, 0.1)), 12)
			B.sphere(g, 0.046, Vector3(0, 0.055, 0), bun, true).scale = Vector3(1, 0.55, 1)
			return g
		"perrito":
			var pan := B.box(g, Vector3(0.13, 0.03, 0.045), Vector3(0, 0.015, 0), B.mat(Color(0.9, 0.65, 0.3)))
			pan.name = "pan"
			var s := B.cyl(g, 0.014, 0.014, 0.15, Vector3(0, 0.035, 0), B.mat(Color(0.7, 0.25, 0.12)), 8)
			s.rotation.z = PI / 2
			B.box(g, Vector3(0.11, 0.004, 0.01), Vector3(0, 0.05, 0), B.mat(Color(1, 0.85, 0.1), 0.2))
			return g
		"pizza":
			var tri := B.box(g, Vector3(0.1, 0.012, 0.13), Vector3(0, 0.006, 0), B.mat(Color(1, 0.75, 0.2)))
			tri.scale = Vector3(1, 1, 1)
			B.box(g, Vector3(0.11, 0.02, 0.025), Vector3(0, 0.01, 0.065), B.mat(Color(0.8, 0.5, 0.2)))
			for k in 3:
				B.cyl(g, 0.012, 0.012, 0.005, Vector3(-0.025 + k * 0.025, 0.014, -0.02 + (k % 2) * 0.03), B.mat(Color(0.7, 0.1, 0.08)), 8)
			return g
		"chaleco":
			# Tamaño de expositor (en la repisa se ve a escala 1,6)
			var vm := B.mat(Color(0.15, 0.17, 0.12), 0.0, 0.1, 0.8)
			B.box(g, Vector3(0.14, 0.15, 0.04), Vector3(0, 0.075, 0), vm)
			for s in [-1.0, 1.0]:
				B.box(g, Vector3(0.03, 0.04, 0.04), Vector3(s * 0.05, 0.17, 0), vm)
			B.box(g, Vector3(0.07, 0.03, 0.01), Vector3(0, 0.11, 0.022), B.mat(Color(0.9, 0.9, 0.9), 0.3))
			return g
=======
static func model(id: String) -> Node3D:
	var g := Node3D.new()
	var glass := B.unlit(Color(0.8, 0.9, 1.0), 0.35)
	match id:
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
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


<<<<<<< HEAD
## Vendedores cuya mercancía es gratis hasta cierto momento (p. ej. cuando matas al camello).
static var _free := {}
static var _labels := {}


static func set_free(seller: String, until: float) -> void:
	_free[seller] = until
	for lb in _labels.get(seller, []):
		if is_instance_valid(lb):
			lb.text = _price_text(lb.get_meta("id"), seller)


static func is_free(seller: String) -> bool:
	return seller != "" and Game.time < _free.get(seller, 0.0)


static func _price_text(id: String, seller: String) -> String:
	var it: Dictionary = ITEMS[id]
	return "%s\n%s" % [it["name"], "GRATIS" if is_free(seller) else "$%d" % it["price"]]


## Se puede beber/tomar (no es un arma ni el fajo de billetes).
static func consumable(id: String) -> bool:
	return id != "" and not ITEMS[id].get("weapon", false) and not ITEMS[id].has("bills") and not ITEMS[id].get("tool", false)


## Coloca expositores comprables en fila. step = separación entre objetos.
## Las etiquetas se escalonan en dos alturas para que no se pisen aunque los objetos estén juntos.
static func place(parent: Node3D, ids: Array, start: Vector3, step: Vector3, seller := "") -> void:
=======
## Coloca expositores comprables en fila. step = separación entre objetos.
static func place(parent: Node3D, ids: Array, start: Vector3, step: Vector3) -> void:
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	for i in ids.size():
		var id: String = ids[i]
		var it: Dictionary = ITEMS[id]
		var o := Node3D.new()
		o.position = start + step * i
		parent.add_child(o)
		var m := model(id)
		m.scale = Vector3.ONE * 1.6
		o.add_child(m)
<<<<<<< HEAD
		var lb := B.label(o, _price_text(id, seller), Vector3(0, 0.34 + (i % 2) * 0.17, 0), 40, Color(1, 0.9, 0.5), 0.0028, 8)
		lb.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		lb.set_meta("id", id)
		if seller != "":
			if not _labels.has(seller):
				_labels[seller] = []
			_labels[seller].append(lb)
		var hint := "Comprar %s ($%d)%s" % [it["name"], it["price"], " · ILEGAL: que no te vea la policía" if it["illegal"] else ""]
		Btn3D.make_buy(o, Vector3(0.3, 0.42, 0.3), Vector3(0, 0.2, 0), "", Color.TRANSPARENT, func() -> void: buy(id, seller), hint)


static func buy(id: String, seller := "") -> void:
	var it: Dictionary = ITEMS[id]
	var free := is_free(seller)
	# Granadas: van a la bandolera del pecho (máx. 5)
	if id == "granada" and Game.grenades >= Game.MAX_GRENADES:
		Sfx.play("deny")
		Game.say("Tu bandolera ya lleva %d granadas: no caben más" % Game.MAX_GRENADES)
		return
	if it.has("armor") and Game.armor >= it["armor"]:
		Sfx.play("deny")
		Game.say("Ya llevas un chaleco antibalas entero")
		return
	if free:
		Sfx.play("steal")
	elif not Game.pay(it["price"]):
		return
	else:
		Sfx.play("coin")
	if id == "granada":
		Game.grenades += 1
		Game.changed.emit()
		Game.say("Granada a la bandolera del pecho (%d/%d) · %s" % [Game.grenades, Game.MAX_GRENADES,
			"cógela del pecho con el grip, gatillo = anilla, suelta para lanzar" if Game.player.xr else "pulsa 5 para sacarla, clic para lanzarla"])
		return
	if it.has("armor"):
		Game.armor = float(it["armor"])
		Game.changed.emit()
		Game.say("Te pones el chaleco antibalas: aguanta el 65 % del daño de balas y explosiones hasta romperse")
		return
	Game.player.give(id)
	if it.get("weapon", false):
		var how := "gatillo para usarla · B recargar · clic stick der. guardarla" if Game.player.xr else "clic para usarla · Q recargar · G guardarla · 1-4 sacar"
		Game.say("%s en la mano · %s. Llevarla es legal; usarla en la calle, no" % [it["name"], how])
		return
	if it.has("bills"):
		Game.bills = it["bills"]
		Game.say("Fajo de %d billetes · %s para lanzarlos a las bailarinas" % [it["bills"], "gatillo o gesto de lanzar" if Game.player.xr else "clic"])
		return
	var keys := "llévatelo a la boca o pulsa B para tomarlo · clic stick der. para tirarlo" if Game.player.xr else "Q o clic derecho para tomarlo · G para tirarlo"
	Game.say("%s%s en la mano · %s%s" % [it["name"], " (gratis)" if free else "", keys, ". ¡Que no te lo vea la policía!" if it["illegal"] else ""])


=======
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
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
