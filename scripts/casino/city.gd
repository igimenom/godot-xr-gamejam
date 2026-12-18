class_name City
extends RefCounted
## Construye el Strip: calle, aceras, farolas, palmeras, fuentes, skyline y todos los edificios.
## Devuelve info con puertas (porteros), cajas (atracos) y animaciones.

const CASINOS := [
	{"name": "EL SÓTANO OXIDADO", "pos": Vector3(-26, 0, 20), "yaw": PI / 2, "w": 16.0, "d": 16.0, "h": 8.0, "col": Color(1, 0.55, 0.1), "wall": Color(0.3, 0.17, 0.12), "style": "rust", "min": 0,
		"games": [["roul", Vector3(2.0, 0, -1.5), [1, 5, 25], 300]], "slots": 3, "slot_max": 10},
	{"name": "NEÓN TRÉBOL", "pos": Vector3(27, 0, 20), "yaw": -PI / 2, "w": 18.0, "d": 18.0, "h": 26.0, "col": Color(0, 0.95, 1), "wall": Color(0.07, 0.07, 0.2), "style": "neon", "min": 0,
		"games": [["bj", Vector3(2.5, 0, -3.5), 10, 250], ["poker", Vector3(2.5, 0, 2.5), 10]], "slots": 4, "slot_max": 25},
	{"name": "CLUB DORADO ROYALE", "pos": Vector3(-28, 0, -22), "yaw": PI / 2, "w": 20.0, "d": 20.0, "h": 16.0, "col": Color(1, 0.78, 0.25), "wall": Color(0.3, 0.22, 0.12), "style": "deco", "min": 500,
		"games": [["roul", Vector3(2.5, 0, -4.0), [25, 100, 500], 2000], ["bj", Vector3(2.5, 0, 3.0), 25, 500]], "slots": 4, "slot_max": 50},
	{"name": "GRAN PALACIO IMPERIAL", "pos": Vector3(0, 0, -68), "yaw": 0.0, "w": 34.0, "d": 30.0, "h": 18.0, "col": Color(1, 0.9, 0.6), "wall": Color(0.9, 0.9, 0.94), "style": "palace", "min": 1000,
		"games": [["bj", Vector3(-8, 0, -3), 50, 2000], ["roul", Vector3(8, 0, -3), [25, 100, 500], 5000], ["poker", Vector3(0, 0, -9), 50]], "slots": 6, "slot_max": 50},
]


static func build(root: Node3D) -> Dictionary:
	var info := {"doors": [], "cashiers": [], "anim": [], "bulbs": []}
	_ground(root)
	_street(root, info)
	_skyline(root, info)
	for s in CASINOS:
		_casino(root, s, info)
	_diner(root, info)
	_lounge(root, info)
	_alley(root)
	_station(root, info)
	_console(root)
	_bounds(root)
	return info


static func _ground(root: Node3D) -> void:
	var g := StaticBody3D.new()
	g.collision_layer = 1
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(400, 1, 400)
	cs.shape = bs
	cs.position.y = -0.5
	g.add_child(cs)
	root.add_child(g)
	var m := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(400, 400)
	m.mesh = pm
	m.material_override = B.mat(Color(0.09, 0.09, 0.14), 0.0, 0.0, 0.9)
	g.add_child(m)


static func _bounds(root: Node3D) -> void:
	for b in [[Vector3(0, 3, 92), Vector3(200, 6, 1)], [Vector3(0, 3, -96), Vector3(200, 6, 1)], [Vector3(96, 3, 0), Vector3(1, 6, 200)], [Vector3(-96, 3, 0), Vector3(1, 6, 200)]]:
		var n := Node3D.new()
		n.position = b[0]
		root.add_child(n)
		B.collider(n, b[1])


static func _street(root: Node3D, info: Dictionary) -> void:
	var asphalt := B.mat(Color(0.16, 0.16, 0.2), 0.0, 0.1, 0.8)
	B.box(root, Vector3(24, 0.02, 88), Vector3(0, 0.01, 16), asphalt)
	var side := B.mat(Color(0.35, 0.33, 0.42), 0.0, 0.0, 0.9)
	for s in [-1.0, 1.0]:
		B.box(root, Vector3(4, 0.1, 104), Vector3(s * 14, 0.05, 6), side)
		B.box(root, Vector3(0.12, 0.13, 104), Vector3(s * 12, 0.065, 6), B.mat(Color(0, 0.9, 1) if s < 0 else Color(1, 0.25, 0.65), 2.5))
	var dash := []
	for z in range(-26, 60, 4):
		dash.append(Transform3D(Basis(), Vector3(0, 0.03, z)))
	B.multi(root, B.box_mesh(Vector3(0.18, 0.02, 2.0)), B.mat(Color(1, 0.85, 0.1), 1.2), dash)
	var zebra := []
	for zc in [35.0, 2.0]:
		for x in range(-10, 11, 2):
			zebra.append(Transform3D(Basis(), Vector3(x, 0.03, zc)))
	B.multi(root, B.box_mesh(Vector3(1.0, 0.02, 3.0)), B.mat(Color(0.9, 0.9, 0.9), 0.3), zebra)
	B.box(root, Vector3(40, 0.05, 6), Vector3(0, 0.025, -48), B.checker(Color(0.55, 0.5, 0.45), Color(0.4, 0.36, 0.33), 0.5))
	var poles := []
	var bulbs := []
	var trunks := []
	var leaves := []
	for z in range(-40, 56, 12):
		for s in [-1.0, 1.0]:
			poles.append(Transform3D(Basis(), Vector3(s * 12.6, 3.0, z)))
			poles.append(Transform3D(Basis(Vector3.FORWARD, s * PI / 2), Vector3(s * 12.0, 6.0, z)))
			bulbs.append(Transform3D(Basis(), Vector3(s * 11.3, 5.85, z)))
			var pz: float = z + 6.0
			for k in 4:
				trunks.append(Transform3D(Basis(Vector3.FORWARD, 0.05 * k * s), Vector3(s * 12.7 + 0.05 * k * s, 0.6 + k * 1.2, pz)))
			for k in 7:
				var a := TAU * k / 7.0
				var bas := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.45)
				leaves.append(Transform3D(bas, Vector3(s * 12.9 + cos(a) * 0.9, 5.0, pz - sin(a) * 0.9)))
	B.multi(root, B.box_mesh(Vector3(0.14, 6.0, 0.14)), B.mat(Color(0.2, 0.2, 0.25), 0.0, 0.7, 0.4), poles.filter(func(t): return t.basis.is_equal_approx(Basis())))
	B.multi(root, B.box_mesh(Vector3(0.1, 1.3, 0.1)), B.mat(Color(0.2, 0.2, 0.25), 0.0, 0.7, 0.4), poles.filter(func(t): return not t.basis.is_equal_approx(Basis())))
	B.multi(root, B.box_mesh(Vector3(0.5, 0.15, 0.3)), B.mat(Color(1, 0.92, 0.7), 6.0), bulbs)
	var tm := CylinderMesh.new()
	tm.top_radius = 0.16
	tm.bottom_radius = 0.22
	tm.height = 1.25
	tm.radial_segments = 8
	B.multi(root, tm, B.mat(Color(0.42, 0.3, 0.18), 0.0, 0.0, 0.9), trunks)
	B.multi(root, B.box_mesh(Vector3(0.45, 0.05, 2.0)), B.mat(Color(0.1, 0.55, 0.25), 0.15), leaves)
	for fz in [-6.0, -34.0]:
		_fountain(root, Vector3(0, 0, fz), info)


static func _fountain(root: Node3D, p: Vector3, info: Dictionary) -> void:
	var g := Node3D.new()
	g.position = p
	root.add_child(g)
	B.cyl(g, 3.0, 3.2, 0.7, Vector3(0, 0.35, 0), B.mat(Color(0.6, 0.6, 0.75), 0.0, 0.3, 0.4), 24)
	B.cyl(g, 2.75, 2.75, 0.08, Vector3(0, 0.72, 0), B.mat(Color(0.1, 0.6, 1.0), 1.5, 0.3, 0.1), 24)
	B.cyl(g, 0.3, 0.45, 1.6, Vector3(0, 1.3, 0), B.mat(Color(0.8, 0.8, 0.9), 0.0, 0.5, 0.3), 12)
	B.collider(g, Vector3(6.2, 1.4, 6.2), Vector3(0, 0.7, 0))
	var drops := []
	for i in 14:
		drops.append(B.sphere(g, 0.12, Vector3.ZERO, B.mat(Color(0.6, 0.95, 1.0), 2.0)))
	info["anim"].append(func(t: float) -> void:
		for i in drops.size():
			var a := TAU * i / drops.size()
			var u := fmod(t * 1.1 + i * 0.37, 2.0)
			var r := 0.4 + u * 0.55
			drops[i].position = Vector3(cos(a) * r, 2.1 + sin(u * PI / 2.0) * 1.8 - u * u * 0.6, sin(a) * r)
	)


static func _skyline(root: Node3D, info: Dictionary) -> void:
	var tints := [Color(0.6, 0.6, 1.0), Color(1.0, 0.7, 0.9), Color(0.7, 1.0, 0.9), Color(1.0, 0.9, 0.6)]
	var tips := []
	for i in 46:
		var a := TAU * i / 46.0 + randf() * 0.05
		var r := randf_range(135.0, 160.0)
		var h := randf_range(40.0, 120.0)
		var w := randf_range(14.0, 24.0)
		var p := Vector3(cos(a) * r, h / 2.0, sin(a) * r - 10.0)
		var m := B.box(root, Vector3(w, h, w), p, B.windows(tints[i % tints.size()]))
		m.rotation.y = -a
		if i % 3 == 0:
			tips.append(B.sphere(root, 0.8, p + Vector3(0, h / 2.0 + 3.0, 0), B.mat(Color(1, 0.1, 0.1), 5.0)))
			B.box(root, Vector3(0.3, 6, 0.3), p + Vector3(0, h / 2.0 + 0.0, 0), B.mat(Color(0.3, 0.3, 0.3)))
	info["anim"].append(func(t: float) -> void:
		var on := fmod(t, 1.5) < 0.4
		for s in tips:
			s.visible = on
	)


## Carcasa con puerta doble en +Z local. Devuelve el grupo.
static func _shell(root: Node3D, pos: Vector3, yaw: float, w: float, d: float, h: float, wall: Material, inner_h: float) -> Node3D:
	var g := Node3D.new()
	g.position = pos
	g.rotation.y = yaw
	root.add_child(g)
	B.box(g, Vector3(w, h, 0.6), Vector3(0, h / 2, -d / 2), wall, true)
	B.box(g, Vector3(0.6, h, d), Vector3(-w / 2, h / 2, 0), wall, true)
	B.box(g, Vector3(0.6, h, d), Vector3(w / 2, h / 2, 0), wall, true)
	var side := (w - 4.0) / 2.0
	B.box(g, Vector3(side, h, 0.6), Vector3(-(w + 4.0) / 4.0, h / 2, d / 2), wall, true)
	B.box(g, Vector3(side, h, 0.6), Vector3((w + 4.0) / 4.0, h / 2, d / 2), wall, true)
	B.box(g, Vector3(4.2, h - 3.6, 0.6), Vector3(0, 3.6 + (h - 3.6) / 2, d / 2), wall)
	B.box(g, Vector3(w, 0.3, d), Vector3(0, inner_h + 0.15, 0), B.mat(Color(0.08, 0.06, 0.1)))
	if h > inner_h + 0.5:
		B.box(g, Vector3(w, 0.3, d), Vector3(0, h + 0.15, 0), B.mat(Color(0.12, 0.12, 0.16)))
	for k in [-1.0, 1.0]:
		var door := B.box(g, Vector3(1.9, 3.4, 0.1), Vector3(k * 2.6, 1.7, d / 2 + 0.8), B.mat(Color(0.2, 0.12, 0.06), 0.0, 0.4, 0.3))
		door.rotation.y = -k * 1.1
	return g


static func _casino(root: Node3D, s: Dictionary, info: Dictionary) -> void:
	var w: float = s["w"]
	var d: float = s["d"]
	var h: float = s["h"]
	var col: Color = s["col"]
	var ih := minf(h, 7.0)
	var g := _shell(root, s["pos"], s["yaw"], w, d, h, B.mat(s["wall"], 0.0, 0.2, 0.6), ih)
	var interior := Node3D.new()
	g.add_child(interior)
	B.box(interior, Vector3(w - 0.6, 0.03, d - 0.6), Vector3(0, 0.015, 0), B.carpet(Color(col.r * 0.25, col.g * 0.1, col.b * 0.2 + 0.05), col.darkened(0.3)))
	var neon := B.mat(col, 3.0)
	var fz := d / 2 + 0.33
	for x in [-w / 2, w / 2]:
		B.box(g, Vector3(0.18, h, 0.18), Vector3(x, h / 2, fz), neon)
	B.box(g, Vector3(w, 0.18, 0.18), Vector3(0, ih + 0.5, fz), neon)
	B.box(g, Vector3(w, 0.18, 0.18), Vector3(0, h, fz), neon)
	B.box(g, Vector3(6.2, 0.3, 2.6), Vector3(0, 3.8, d / 2 + 1.3), B.mat(Color(0.1, 0.08, 0.12), 0.0, 0.5, 0.4))
	var b1 := []
	var b2 := []
	for i in 24:
		var t := float(i) / 24.0
		var p := Vector3(-3.0 + 6.0 * t, 3.62, d / 2 + 2.6) if t < 1.0 else Vector3.ZERO
		(b1 if i % 2 == 0 else b2).append(Transform3D(Basis(), p))
	for i in 10:
		var z := d / 2 + 0.1 + i * 0.25
		(b1 if i % 2 == 0 else b2).append(Transform3D(Basis(), Vector3(-3.0, 3.62, z)))
		(b2 if i % 2 == 0 else b1).append(Transform3D(Basis(), Vector3(3.0, 3.62, z)))
	var bm := SphereMesh.new()
	bm.radius = 0.07
	bm.height = 0.14
	bm.radial_segments = 6
	bm.rings = 3
	var m1 := B.mat(Color(1, 0.95, 0.7), 4.0).duplicate()
	var m2 := m1.duplicate()
	B.multi(g, bm, m1, b1)
	B.multi(g, bm, m2, b2)
	info["bulbs"].append([m1, m2])
	if h > ih + 2.0 and s["style"] != "palace":
		var wm := B.windows(col)
		B.box(g, Vector3(w - 1.0, h - ih - 2.0, 0.05), Vector3(0, ih + 1.0 + (h - ih - 2.0) / 2.0, fz), wm)
		B.box(g, Vector3(0.05, h - ih - 2.0, d - 1.0), Vector3(-w / 2 - 0.32, ih + 1.0 + (h - ih - 2.0) / 2.0, 0), wm)
		B.box(g, Vector3(0.05, h - ih - 2.0, d - 1.0), Vector3(w / 2 + 0.32, ih + 1.0 + (h - ih - 2.0) / 2.0, 0), wm)
	var sign_y := 5.2 if h < 10.0 else ih + 2.5
	var sign_lbl := B.label(g, s["name"], Vector3(0, sign_y, fz + 0.1), 200, Color(col.r * 2.2, col.g * 2.2, col.b * 2.2), 0.01, 24)
	_style(g, s, info, sign_lbl)
	var light := OmniLight3D.new()
	light.light_color = col.lerp(Color(1, 0.9, 0.75), 0.6)
	light.light_energy = 1.6
	light.omni_range = maxf(w, d) * 0.9
	light.position = Vector3(0, ih - 1.0, 0)
	interior.add_child(light)
	# Barra con bebidas (fondo izquierda) y barman
	var bar_x := -w / 4.0
	var bar_z := -d / 2 + 2.4
	B.box(interior, Vector3(6.0, 1.1, 0.9), Vector3(bar_x, 0.55, bar_z), B.mat(Color(0.15, 0.07, 0.1), 0.0, 0.3, 0.4), true)
	B.box(interior, Vector3(6.1, 0.06, 1.0), Vector3(bar_x, 1.12, bar_z), B.mat(col, 1.5))
	var bottles := []
	for i in 22:
		bottles.append(Transform3D(Basis(), Vector3(bar_x - 2.7 + i * 0.26, 1.6 + (i % 2) * 0.55, -d / 2 + 0.45)))
	B.box(interior, Vector3(6.0, 0.05, 0.3), Vector3(bar_x, 1.45, -d / 2 + 0.45), B.mat(Color(0.3, 0.2, 0.1)))
	B.box(interior, Vector3(6.0, 0.05, 0.3), Vector3(bar_x, 2.0, -d / 2 + 0.45), B.mat(Color(0.3, 0.2, 0.1)))
	var bcm := CylinderMesh.new()
	bcm.top_radius = 0.03
	bcm.bottom_radius = 0.05
	bcm.height = 0.3
	bcm.radial_segments = 6
	B.multi(interior, bcm, B.mat(Color(0.3, 0.8, 0.5), 1.2, 0.3, 0.1), bottles)
	var bt := B.human(Color(0.1, 0.1, 0.1), Color(0.05, 0.05, 0.05), Color(0.2, 0.1, 0.05))
	bt.position = Vector3(bar_x, 0, bar_z - 0.9)
	interior.add_child(bt)
	Shop.place(interior, Shop.DRINKS, Vector3(bar_x - 1.4, 1.15, bar_z + 0.15), Vector3(0.7, 0, 0))
	# Caja (fondo derecha): se puede atracar con F
	var cx := w / 4.0 + 1.0
	var cz := -d / 2 + 2.2
	B.box(interior, Vector3(3.0, 1.1, 0.8), Vector3(cx, 0.55, cz), B.mat(Color(0.2, 0.2, 0.22), 0.0, 0.7, 0.3), true)
	var bars := []
	for i in 12:
		bars.append(Transform3D(Basis(), Vector3(cx - 1.4 + i * 0.25, 1.75, cz + 0.35)))
	B.multi(interior, B.box_mesh(Vector3(0.03, 1.3, 0.03)), B.mat(Color(0.8, 0.7, 0.3), 0.3, 0.9, 0.2), bars)
	B.label(interior, "CAJA", Vector3(cx, 2.55, cz + 0.36), 64, Color(1, 0.9, 0.4), 0.005, 8)
	var cashier := B.human(Color(0.2, 0.3, 0.5), Color(0.1, 0.1, 0.15), Color(0.6, 0.5, 0.3))
	cashier.position = Vector3(cx, 0, cz - 0.8)
	interior.add_child(cashier)
	info["cashiers"].append({"node": interior, "local": Vector3(cx, 0, cz + 1.0), "cd": 0.0})
	# Juegos
	for gm in s["games"]:
		var node: Node3D
		match gm[0]:
			"bj": node = Blackjack.new(gm[2], gm[3])
			"roul": node = Roulette.new(gm[2], gm[3])
			"poker": node = Poker.new(gm[2])
		node.position = gm[1]
		interior.add_child(node)
	var n_slots: int = s["slots"]
	for i in n_slots:
		var sl := SlotMachine.new(col, s["slot_max"])
		var left: bool = i < (n_slots + 1) / 2 or s["style"] != "palace"
		var row := i if left else i - (n_slots + 1) / 2
		var x := -w / 2 + 1.2 if left else w / 2 - 1.2
		sl.position = Vector3(x, 0, -d / 2 + 5.5 + row * 1.9)
		sl.rotation.y = PI / 2 if left else -PI / 2
		interior.add_child(sl)
	# Portero, cordón y bloqueo por dinero mínimo
	var bouncer := B.human(Color(0.05, 0.05, 0.05), Color(0.03, 0.03, 0.03), Color(0.05, 0.05, 0.05), Color(0.55, 0.38, 0.25))
	bouncer.position = Vector3(2.7, 0, d / 2 + 2.0)
	bouncer.scale = Vector3(1.15, 1.08, 1.15)
	g.add_child(bouncer)
	var rope_node := Node3D.new()
	rope_node.position = Vector3(0, 0, d / 2 + 2.3)
	g.add_child(rope_node)
	var gold := B.mat(Color(0.9, 0.75, 0.3), 0.5, 0.9, 0.2)
	for x in [-2.0, 2.0]:
		B.cyl(rope_node, 0.05, 0.08, 1.0, Vector3(x, 0.5, 0), gold, 8)
	var rope := B.box(rope_node, Vector3(4.0, 0.06, 0.06), Vector3(0, 0.85, 0), B.mat(Color(0.7, 0.05, 0.1), 0.4))
	var block := B.collider(rope_node, Vector3(4.4, 3.0, 0.4), Vector3(0, 1.5, 0))
	block.disabled = true
	rope.visible = false
	if s["min"] > 0:
		B.label(g, "ENTRADA MÍNIMA $%d" % s["min"], Vector3(0, 3.2, d / 2 + 2.62), 64, Color(1, 0.9, 0.5), 0.006, 10)
	info["doors"].append({"g": g, "d": d, "min": s["min"], "name": s["name"], "shape": block, "rope": rope, "warned": false})
	B.cull(interior, 30.0)


static func _style(g: Node3D, s: Dictionary, info: Dictionary, sign_lbl: Label3D) -> void:
	var w: float = s["w"]
	var d: float = s["d"]
	var h: float = s["h"]
	var col: Color = s["col"]
	match s["style"]:
		"rust":
			for i in 7:
				B.box(g, Vector3(0.25, h - 0.5, 0.1), Vector3(-w / 2 + 1.0 + i * 0.5, (h - 0.5) / 2, d / 2 + 0.36), B.mat(Color(0.45, 0.25, 0.12), 0.0, 0.6, 0.7))
			B.cyl(g, 1.8, 1.8, 3.0, Vector3(3, h + 1.8, -2), B.mat(Color(0.4, 0.28, 0.18), 0.0, 0.4, 0.8), 14)
			for k in 4:
				B.box(g, Vector3(0.15, 1.5, 0.15), Vector3(3 + cos(k * PI / 2) * 1.5, h + 0.6, -2 + sin(k * PI / 2) * 1.5), B.mat(Color(0.3, 0.3, 0.3)))
			for i in 3:
				B.cyl(g, 0.4, 0.4, 0.9, Vector3(w / 2 + 1.0, 0.45, d / 2 - 1.0 - i * 0.9), B.mat(Color(0.3, 0.4, 0.5), 0.0, 0.6, 0.6), 10)
			info["anim"].append(func(t: float) -> void:
				sign_lbl.modulate.a = 0.25 if fmod(t * 7.3, 5.0) < 0.35 else 1.0
			)
		"neon":
			var clover := Node3D.new()
			clover.position = Vector3(0, h + 4.0, 0)
			g.add_child(clover)
			var green := B.mat(Color(0.1, 1, 0.3), 4.0)
			for k in 3:
				var a := TAU * k / 3.0 + PI / 2.0
				B.sphere(clover, 1.3, Vector3(cos(a) * 1.2, sin(a) * 1.2, 0), green)
			B.box(clover, Vector3(0.4, 2.6, 0.4), Vector3(0, -2.0, 0), green)
			for i in 4:
				var ring := MeshInstance3D.new()
				var tm := TorusMesh.new()
				tm.inner_radius = 6.2
				tm.outer_radius = 6.6
				ring.mesh = tm
				ring.material_override = B.mat(Color(1, 0.2, 0.8) if i % 2 else col, 3.0)
				ring.position = Vector3(0, 10 + i * 4.0, 0)
				g.add_child(ring)
			info["anim"].append(func(t: float) -> void:
				clover.rotation.y = t * 0.8
			)
		"deco":
			var gold := B.mat(Color(0.85, 0.68, 0.25), 0.4, 0.85, 0.25)
			for i in range(-3, 4):
				if absi(i) == 0:
					continue
				B.box(g, Vector3(0.8, h - 3.0, 0.8), Vector3(i * 2.6, (h - 3.0) / 2, d / 2 + 1.0), gold)
			for k in 3:
				var tw := w - 4.0 - k * 4.0
				B.box(g, Vector3(tw, 1.5, d - 4.0 - k * 4.0), Vector3(0, h + 0.75 + k * 1.5, 0), gold)
				B.box(g, Vector3(tw + 0.1, 0.12, 0.12), Vector3(0, h + 1.5 + k * 1.5, (d - 4.0 - k * 4.0) / 2), B.mat(col, 3.0))
			B.box(g, Vector3(4.0, 0.03, 8.0), Vector3(0, 0.03, d / 2 + 4.0), B.mat(Color(0.6, 0.05, 0.12)))
		"palace":
			var white := B.mat(Color(0.96, 0.96, 0.96), 0.0, 0.1, 0.5)
			var gold := B.mat(Color(0.9, 0.72, 0.3), 0.5, 0.85, 0.25)
			B.box(g, Vector3(w - 2.0, 0.5, 6.0), Vector3(0, 0.25, d / 2 + 3.0), white)
			for i in 8:
				var cx := -w / 2 + 3.0 + i * (w - 6.0) / 7.0
				if absf(cx) < 2.5:
					continue
				B.cyl(g, 0.55, 0.6, h - 3.0, Vector3(cx, 0.5 + (h - 3.0) / 2, d / 2 + 3.5), white, 14)
				B.box(g, Vector3(1.5, 0.45, 1.5), Vector3(cx, h - 2.3, d / 2 + 3.5), gold)
			B.box(g, Vector3(w - 1.0, 0.8, 6.5), Vector3(0, h - 1.7, d / 2 + 3.2), white)
			var ped := MeshInstance3D.new()
			var pm := PrismMesh.new()
			pm.size = Vector3(w - 2.0, 3.0, 1.0)
			ped.mesh = pm
			ped.material_override = gold
			ped.position = Vector3(0, h, d / 2 + 4.0)
			g.add_child(ped)
			B.sphere(g, 8.0, Vector3(0, h, -2), B.mat(Color(1, 0.92, 0.6), 1.5, 0.6, 0.3), true)
			B.box(g, Vector3(6, 0.03, 10), Vector3(0, 0.52, d / 2 + 3), B.mat(Color(0.1, 0.2, 0.6)))
			var beams := []
			var bm := StandardMaterial3D.new()
			bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			bm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			bm.albedo_color = Color(0.5, 0.45, 0.3, 0.25)
			bm.cull_mode = BaseMaterial3D.CULL_DISABLED
			for k in 4:
				var piv := Node3D.new()
				piv.position = Vector3(-12 + k * 8, h + 0.5, d / 2 - 1.0)
				g.add_child(piv)
				var c := B.cyl(piv, 2.2, 0.25, 60.0, Vector3(0, 30.0, 0), bm, 12)
				c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				beams.append(piv)
			for k in 2:
				var ch := Node3D.new()
				ch.position = Vector3(-8 + k * 16, 6.2, -2)
				g.add_child(ch)
				B.sphere(ch, 0.6, Vector3.ZERO, B.mat(Color(1, 0.95, 0.75), 4.0))
				for j in 8:
					var a := TAU * j / 8.0
					B.sphere(ch, 0.15, Vector3(cos(a) * 1.0, -0.4, sin(a) * 1.0), B.mat(Color(1, 1, 0.9), 5.0))
			info["anim"].append(func(t: float) -> void:
				for k in beams.size():
					beams[k].rotation = Vector3(sin(t * 0.4 + k) * 0.5, 0, cos(t * 0.3 + k * 1.7) * 0.5)
			)


## Edificio pequeño con puerta hacia la calle (-X).
static func _small(root: Node3D, pos: Vector3, name: String, wall: Color, col: Color, inner: Color) -> Node3D:
	var g := _shell(root, pos, -PI / 2, 12.0, 12.0, 6.0, B.mat(wall), 5.8)
	B.label(g, name, Vector3(0, 4.7, 6.45), 160, Color(col.r * 2, col.g * 2, col.b * 2), 0.008, 20)
	B.box(g, Vector3(12.2, 0.15, 0.15), Vector3(0, 6.0, 6.35), B.mat(col, 3.0))
	var l := OmniLight3D.new()
	l.light_color = inner
	l.light_energy = 1.4
	l.omni_range = 12.0
	l.position = Vector3(0, 4.5, 0)
	g.add_child(l)
	return g


static func _diner(root: Node3D, info: Dictionary) -> void:
	var g := _small(root, Vector3(24, 0, -12), "STARLIGHT DINER", Color(0.85, 0.82, 0.75), Color(1, 0.3, 0.35), Color(1, 0.85, 0.7))
	B.box(g, Vector3(11.4, 0.03, 11.4), Vector3(0, 0.015, 0), B.checker(Color(0.92, 0.92, 0.92), Color(0.1, 0.1, 0.1), 1.0))
	var red := B.mat(Color(0.75, 0.05, 0.1), 0.0, 0.2, 0.5)
	for i in 3:
		var bx := -3.5 + i * 3.2
		B.box(g, Vector3(1.4, 0.08, 1.1), Vector3(bx, 0.8, -3.0), B.mat(Color(0.85, 0.85, 0.9), 0.0, 0.9, 0.2))
		for sz in [-1.0, 1.0]:
			B.box(g, Vector3(1.5, 0.5, 0.55), Vector3(bx, 0.25, -3.0 + sz * 0.9), red, true)
			B.box(g, Vector3(1.5, 0.9, 0.15), Vector3(bx, 0.75, -3.0 + sz * 1.2), red)
		var guest := B.human(Color(0.2 + i * 0.25, 0.3, 0.7 - i * 0.2), Color(0.15, 0.15, 0.25), Color(0.25, 0.15, 0.05))
		guest.position = Vector3(bx, 0, -3.9)
		B.seat(guest)
		g.add_child(guest)
		var bur := Shop.model("batido")
		bur.position = Vector3(bx + 0.3, 0.84, -3.0)
		g.add_child(bur)
	B.box(g, Vector3(6.0, 1.1, 0.8), Vector3(-1.0, 0.55, 2.0), red, true)
	B.box(g, Vector3(6.1, 0.06, 0.9), Vector3(-1.0, 1.12, 2.0), B.mat(Color(0.85, 0.85, 0.9), 0.0, 0.9, 0.2))
	var cook := B.human(Color(0.95, 0.95, 0.95), Color(0.2, 0.2, 0.25), Color(0.9, 0.9, 0.9))
	cook.position = Vector3(-1.0, 0, 3.0)
	cook.rotation.y = PI
	g.add_child(cook)
	Shop.place(g, ["cafe", "batido", "cerveza"], Vector3(-2.4, 1.15, 2.0), Vector3(0.9, 0, 0))
	var sink := DishStation.new()
	sink.position = Vector3(3.6, 0, -5.0)
	g.add_child(sink)
	B.label(g, "SE BUSCA FRIEGAPLATOS\n$6 por plato", Vector3(3.6, 2.4, -5.65), 64, Color(1, 1, 0.6), 0.005, 8)
	B.cull(g, 35.0)


static func _lounge(root: Node3D, info: Dictionary) -> void:
	var g := _small(root, Vector3(24, 0, -30), "VELVET LOUNGE", Color(0.16, 0.08, 0.28), Color(0.75, 0.4, 1), Color(0.75, 0.4, 1))
	B.box(g, Vector3(11.4, 0.03, 11.4), Vector3(0, 0.015, 0), B.mat(Color(0.07, 0.03, 0.12)))
	var tiles := []
	for i in 16:
		var m := B.mat(Color(1, 0.2, 0.8), 2.0).duplicate()
		B.box(g, Vector3(1.2, 0.03, 1.2), Vector3(-1.95 + (i % 4) * 1.3, 0.04, -1.95 + (i / 4) * 1.3), m)
		tiles.append(m)
	info["anim"].append(func(t: float) -> void:
		var beat := int(t * 2.0)
		for i in tiles.size():
			tiles[i].emission = Color.from_hsv(fmod(i * 0.13 + beat * 0.21, 1.0), 0.9, 1.0)
	)
	var ball := B.sphere(g, 0.35, Vector3(0, 5.0, 0), B.mat(Color(0.9, 0.9, 1), 1.0, 1.0, 0.1))
	info["anim"].append(func(t: float) -> void:
		ball.rotation.y = t
	)
	B.box(g, Vector3(0.9, 1.1, 7.0), Vector3(4.6, 0.55, 0), B.mat(Color(0.1, 0.05, 0.15)), true)
	B.box(g, Vector3(1.0, 0.06, 7.1), Vector3(4.6, 1.12, 0), B.mat(Color(0.75, 0.4, 1), 2.5))
	var bt := B.human(Color(0.1, 0.1, 0.1), Color(0.05, 0.05, 0.05), Color(0.3, 0.1, 0.1))
	bt.position = Vector3(5.4, 0, 0)
	bt.rotation.y = -PI / 2
	g.add_child(bt)
	Shop.place(g, Shop.DRINKS, Vector3(4.6, 1.15, -1.6), Vector3(0, 0, 0.8))
	for sz in [-4.0, 4.0]:
		B.box(g, Vector3(2.5, 0.5, 1.0), Vector3(-3.5, 0.25, sz), B.mat(Color(0.4, 0.15, 0.6)), true)
		var guest := B.human(Color(0.7, 0.2, 0.5), Color(0.2, 0.1, 0.3), Color(0.1, 0.05, 0.02))
		guest.position = Vector3(-3.5, 0, sz)
		B.seat(guest)
		g.add_child(guest)
	var dancers := []
	for k in 3:
		var dn := B.human(Color.from_hsv(k * 0.3, 0.7, 0.8), Color(0.1, 0.1, 0.15), Color(0.2, 0.1, 0.05))
		dn.position = Vector3(-1.5 + k * 1.4, 0, -1.0 + (k % 2) * 1.5)
		g.add_child(dn)
		dancers.append(dn)
	info["anim"].append(func(t: float) -> void:
		for k in dancers.size():
			var dn: Node3D = dancers[k]
			dn.position.y = absf(sin(t * 4.0 + k)) * 0.15
			dn.rotation.y = sin(t * 1.5 + k) * 1.2
			B.walk(dn, t * 4.0 + k, 1.4)
	)
	B.cull(g, 35.0)


## Callejón entre el diner y el lounge: el camello vende sustancias.
static func _alley(root: Node3D) -> void:
	var g := Node3D.new()
	g.position = Vector3(26, 0, -21)
	root.add_child(g)
	B.box(g, Vector3(1.0, 6, 6.0), Vector3(5.5, 3, 0), B.mat(Color(0.12, 0.12, 0.15)), true)
	B.box(g, Vector3(1.6, 1.0, 1.4), Vector3(2.5, 0.5, 0), B.mat(Color(0.25, 0.25, 0.28)), true)
	for p in [Vector3(1.0, 0.45, -2.2), Vector3(4.0, 0.45, 2.0), Vector3(3.6, 0.45, -2.3)]:
		B.cyl(g, 0.3, 0.27, 0.9, p, B.mat(Color(0.25, 0.3, 0.28), 0.0, 0.6, 0.6), 10)
	var dealer := B.human(Color(0.15, 0.15, 0.15), Color(0.1, 0.1, 0.12), Color(0.05, 0.05, 0.05), Color(0.7, 0.5, 0.35))
	dealer.position = Vector3(3.6, 0, 0)
	dealer.rotation.y = -PI / 2
	g.add_child(dealer)
	B.box(g, Vector3(0.36, 0.2, 0.36), Vector3(3.6, 1.6, 0), B.mat(Color(0.1, 0.1, 0.1)))
	Shop.place(g, Shop.DRUGS, Vector3(2.5, 1.02, -0.56), Vector3(0, 0, 0.28))
	var l := OmniLight3D.new()
	l.light_color = Color(1, 0.6, 0.25)
	l.light_energy = 1.0
	l.omni_range = 7.0
	l.position = Vector3(3, 3.5, 0)
	g.add_child(l)
	B.label(g, "psst...", Vector3(3.6, 2.2, 0), 64, Color(0.8, 0.8, 0.8), 0.005, 8).billboard = BaseMaterial3D.BILLBOARD_ENABLED
	B.cull(g, 40.0)


static func _station(root: Node3D, info: Dictionary) -> void:
	var g := _small(root, Vector3(26, 0, 44), "POLICÍA", Color(0.85, 0.88, 0.95), Color(0.2, 0.45, 1), Color(0.8, 0.85, 1))
	B.box(g, Vector3(11.4, 0.03, 11.4), Vector3(0, 0.015, 0), B.mat(Color(0.5, 0.5, 0.55)))
	B.box(g, Vector3(4.0, 1.1, 0.8), Vector3(0, 0.55, -3.0), B.mat(Color(0.2, 0.25, 0.4)), true)
	var cop := B.human(Color(0.1, 0.2, 0.5), Color(0.08, 0.1, 0.25), Color(0.05, 0.05, 0.08))
	cop.position = Vector3(0, 0, -3.8)
	g.add_child(cop)
	var car := B.car(Color(0.95, 0.95, 0.95))
	car.position = Vector3(18, 0, 37)
	root.add_child(car)
	var red := B.box(car, Vector3(0.5, 0.15, 0.3), Vector3(-0.35, 1.47, 0.25), B.mat(Color(1, 0, 0), 5.0))
	var blue := B.box(car, Vector3(0.5, 0.15, 0.3), Vector3(0.35, 1.47, 0.25), B.mat(Color(0, 0.3, 1), 5.0))
	B.collider(car, Vector3(2.0, 1.4, 4.4), Vector3(0, 0.7, 0))
	info["anim"].append(func(t: float) -> void:
		var on := fmod(t, 0.6) < 0.3
		red.visible = on
		blue.visible = not on
	)
	B.cull(g, 35.0)


## Consola junto al inicio (útil en VR, donde no se ve el menú 2D).
static func _console(root: Node3D) -> void:
	var g := Node3D.new()
	g.position = Vector3(-15.2, 0, 42.5)
	g.rotation.y = PI / 2
	root.add_child(g)
	B.box(g, Vector3(1.9, 1.0, 0.6), Vector3(0, 0.5, 0), B.mat(Color(0.12, 0.12, 0.22)), true)
	B.label(g, "PARTIDA", Vector3(0, 1.45, 0), 64, Color(1, 0.85, 0.4), 0.005, 8)
	Btn3D.make(g, Vector3(0.5, 0.06, 0.25), Vector3(-0.6, 1.04, 0), "GUARDAR", Color(0.1, 0.45, 0.15), func() -> void: Game.save_game())
	Btn3D.make(g, Vector3(0.5, 0.06, 0.25), Vector3(0.0, 1.04, 0), "CARGAR", Color(0.15, 0.3, 0.7), func() -> void: Game.load_game())
	Btn3D.make(g, Vector3(0.5, 0.06, 0.25), Vector3(0.6, 1.04, 0), "SONIDO", Color(0.5, 0.35, 0.1), func() -> void:
		var m := not AudioServer.is_bus_mute(0)
		Sfx.set_muted(m)
		Game.say("Sonido desactivado" if m else "Sonido activado"))
