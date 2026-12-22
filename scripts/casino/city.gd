class_name City
extends RefCounted
## Construye el Strip: calle, aceras, farolas, palmeras, fuentes, skyline y todos los edificios.
<<<<<<< HEAD
## Cada local tiene su gente (personal y clientela del "calibre" del sitio) registrada en Npcs.
## Detrás de los edificios hay un callejón trasero estrecho con contenedores, cajas y furgonetas
## para esconderse de la policía, y una valla que marca el límite del mapa.
## Devuelve info con puertas (porteros), cajas, atracos, dianas y animaciones.

const CASINOS := [
	{"name": "EL SÓTANO OXIDADO", "pos": Vector3(-26, 0, 20), "yaw": PI / 2, "w": 16.0, "d": 16.0, "h": 8.0, "col": Color(1, 0.55, 0.1), "wall": Color(0.3, 0.17, 0.12), "style": "rust", "min": 0,
		"games": [["roul", Vector3(2.0, 0, -1.5), [1, 5, 25], 300]], "slots": 3, "slot_max": 10, "crowd": ["punk", "vagabundo", "macarra", "turista"]},
	{"name": "NEÓN TRÉBOL", "pos": Vector3(27, 0, 20), "yaw": -PI / 2, "w": 18.0, "d": 18.0, "h": 26.0, "col": Color(0, 0.95, 1), "wall": Color(0.07, 0.07, 0.2), "style": "neon", "min": 0,
		"games": [["bj", Vector3(2.5, 0, -3.5), 10, 250], ["poker", Vector3(2.5, 0, 2.5), 10]], "slots": 4, "slot_max": 25, "crowd": ["fiestero", "fiestero", "turista"]},
	{"name": "CLUB DORADO ROYALE", "pos": Vector3(-28, 0, -22), "yaw": PI / 2, "w": 20.0, "d": 20.0, "h": 16.0, "col": Color(1, 0.78, 0.25), "wall": Color(0.3, 0.22, 0.12), "style": "deco", "min": 500,
		"games": [["roul", Vector3(2.5, 0, -4.0), [25, 100, 500], 2000], ["bj", Vector3(2.5, 0, 3.0), 25, 500]], "slots": 4, "slot_max": 50, "crowd": ["rico", "ejecutivo", "rico"]},
	{"name": "GRAN PALACIO IMPERIAL", "pos": Vector3(0, 0, -68), "yaw": 0.0, "w": 34.0, "d": 30.0, "h": 18.0, "col": Color(1, 0.9, 0.6), "wall": Color(0.9, 0.9, 0.94), "style": "palace", "min": 1000,
		"games": [["bj", Vector3(-8, 0, -3), 50, 2000], ["roul", Vector3(8, 0, -3), [25, 100, 500], 5000], ["poker", Vector3(0, 0, -9), 50]], "slots": 6, "slot_max": 50, "crowd": ["rico", "rico", "ejecutivo"]},
]
## Límite del mapa (valla). Dentro queda la calle, los edificios y un callejón trasero.
const LIMIT_X := [-44.0, 42.0]
const LIMIT_Z := [-89.0, 59.0]
const SKIN_DANCER := Color(0.92, 0.72, 0.6)


static func build(root: Node3D) -> Dictionary:
	var info := {"doors": [], "cashiers": [], "anim": [], "bulbs": [], "heists": [], "dancers": [], "booths": []}
=======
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
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	_ground(root)
	_street(root, info)
	_skyline(root, info)
	for s in CASINOS:
		_casino(root, s, info)
	_diner(root, info)
	_lounge(root, info)
<<<<<<< HEAD
	_alley(root, info)
	_armory(root, info)
	_club(root, info)
	_bank(root, info)
	_station(root, info)
	_console(root, info)
	_backlots(root)
=======
	_alley(root)
	_station(root, info)
	_console(root)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	_bounds(root)
	return info


<<<<<<< HEAD
static func _person(parent: Node3D, cls: String, pos: Vector3, yaw: float, opts := {}, female := -1) -> Node3D:
	var g := People.make(cls, female)
	g.position = pos
	g.rotation.y = yaw
	parent.add_child(g)
	if opts.get("seated", false):
		B.seat(g)
	Npcs.register(g, cls, opts)
	return g


=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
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
<<<<<<< HEAD
	m.material_override = B.tex("suelo_baldosas", Color(0.14, 0.14, 0.2), 0.12, 0.9)
	g.add_child(m)


## Valla del límite: se ve (vallas y focos) y no se puede atravesar. Los coches pasan por las aberturas.
static func _bounds(root: Node3D) -> void:
	var x0: float = LIMIT_X[0]
	var x1: float = LIMIT_X[1]
	var z0: float = LIMIT_Z[0]
	var z1: float = LIMIT_Z[1]
	var walls := [
		[Vector3((x0 + x1) / 2.0, 2.0, z1), Vector3(x1 - x0, 4, 0.4)],
		[Vector3((x0 + x1) / 2.0, 2.0, z0), Vector3(x1 - x0, 4, 0.4)],
		[Vector3(x0, 2.0, (z0 + z1) / 2.0), Vector3(0.4, 4, z1 - z0)],
		[Vector3(x1, 2.0, (z0 + z1) / 2.0), Vector3(0.4, 4, z1 - z0)],
	]
	var fence := B.tex("metal", Color(0.35, 0.36, 0.4), 0.8, 0.5, 0.6)
	var stripe := B.mat(Color(1, 0.75, 0.1), 0.8)
	for wdef in walls:
		var n := Node3D.new()
		n.position = wdef[0]
		root.add_child(n)
		B.collider(n, wdef[1] + Vector3(0, 4, 0), Vector3(0, 2, 0))
		var size: Vector3 = wdef[1]
		var along_x := size.x > size.z
		var length := size.x if along_x else size.z
		var posts := []
		for k in int(length / 3.0) + 1:
			var off := -length / 2.0 + k * 3.0
			# Hueco visual donde pasa la carretera (los coches entran/salen por ahí)
			if along_x and wdef[0].z > 0.0 and absf((wdef[0].x + off)) < 24.0 and absf(wdef[0].x + off) > 3.0:
				continue
			posts.append(Transform3D(Basis(), Vector3(off, 0, 0) if along_x else Vector3(0, 0, off)))
		B.multi(n, B.box_mesh(Vector3(0.12, 3.0, 0.12)), fence, posts)
		var rail := B.box(n, Vector3(length, 0.1, 0.1) if along_x else Vector3(0.1, 0.1, length), Vector3(0, 2.6, 0), fence)
		rail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		B.box(n, Vector3(length, 0.25, 0.05) if along_x else Vector3(0.05, 0.25, length), Vector3(0, 1.2, 0), stripe)
	B.label(root, "LÍMITE DE LA CIUDAD", Vector3(0, 3.4, z1 - 0.3), 96, Color(1, 0.8, 0.2), 0.008, 10).rotation.y = PI


static func _street(root: Node3D, info: Dictionary) -> void:
	var asphalt := B.tex("suelo_baldosas", Color(0.2, 0.2, 0.25), 0.15, 0.85)
	B.box(root, Vector3(24, 0.02, 88), Vector3(0, 0.01, 16), asphalt)
	var side := B.tex("suelo_baldosas", Color(0.55, 0.52, 0.62), 0.5, 0.8)
=======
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
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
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
<<<<<<< HEAD
	B.multi(root, tm, B.tex("madera", Color(0.6, 0.45, 0.3), 1.0, 0.9), trunks)
=======
	B.multi(root, tm, B.mat(Color(0.42, 0.3, 0.18), 0.0, 0.0, 0.9), trunks)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	B.multi(root, B.box_mesh(Vector3(0.45, 0.05, 2.0)), B.mat(Color(0.1, 0.55, 0.25), 0.15), leaves)
	for fz in [-6.0, -34.0]:
		_fountain(root, Vector3(0, 0, fz), info)


static func _fountain(root: Node3D, p: Vector3, info: Dictionary) -> void:
	var g := Node3D.new()
	g.position = p
	root.add_child(g)
<<<<<<< HEAD
	B.cyl(g, 3.0, 3.2, 0.7, Vector3(0, 0.35, 0), B.tex("pared", Color(0.8, 0.8, 0.95), 0.6, 0.6), 24)
=======
	B.cyl(g, 3.0, 3.2, 0.7, Vector3(0, 0.35, 0), B.mat(Color(0.6, 0.6, 0.75), 0.0, 0.3, 0.4), 24)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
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


<<<<<<< HEAD
## Carcasa con puerta doble en +Z local. back_door abre un paso en la pared del fondo.
static func _shell(root: Node3D, pos: Vector3, yaw: float, w: float, d: float, h: float, wall: Material, inner_h: float, back_door := false) -> Node3D:
=======
## Carcasa con puerta doble en +Z local. Devuelve el grupo.
static func _shell(root: Node3D, pos: Vector3, yaw: float, w: float, d: float, h: float, wall: Material, inner_h: float) -> Node3D:
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	var g := Node3D.new()
	g.position = pos
	g.rotation.y = yaw
	root.add_child(g)
<<<<<<< HEAD
	if back_door:
		var seg := (w - 2.6) / 2.0
		B.box(g, Vector3(seg, h, 0.6), Vector3(-(w + 2.6) / 4.0, h / 2, -d / 2), wall, true)
		B.box(g, Vector3(seg, h, 0.6), Vector3((w + 2.6) / 4.0, h / 2, -d / 2), wall, true)
		B.box(g, Vector3(2.8, h - 3.0, 0.6), Vector3(0, 3.0 + (h - 3.0) / 2, -d / 2), wall)
	else:
		B.box(g, Vector3(w, h, 0.6), Vector3(0, h / 2, -d / 2), wall, true)
=======
	B.box(g, Vector3(w, h, 0.6), Vector3(0, h / 2, -d / 2), wall, true)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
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
<<<<<<< HEAD
		var door := B.box(g, Vector3(1.9, 3.4, 0.1), Vector3(k * 2.6, 1.7, d / 2 + 0.8), B.tex("madera", Color(0.55, 0.35, 0.2), 1.0, 0.5))
=======
		var door := B.box(g, Vector3(1.9, 3.4, 0.1), Vector3(k * 2.6, 1.7, d / 2 + 0.8), B.mat(Color(0.2, 0.12, 0.06), 0.0, 0.4, 0.3))
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
		door.rotation.y = -k * 1.1
	return g


<<<<<<< HEAD
## Cartel con texto en un panel (para límites de la casa, efectos de drogas, planes...).
static func _board(parent: Node3D, pos: Vector3, yaw: float, title: String, body: String, col: Color, size := Vector2(1.8, 1.6)) -> Label3D:
	var n := Node3D.new()
	n.position = pos
	n.rotation.y = yaw
	parent.add_child(n)
	B.box(n, Vector3(size.x, size.y, 0.05), Vector3.ZERO, B.mat(Color(0.05, 0.04, 0.08), 0.0, 0.3, 0.6))
	B.box(n, Vector3(size.x + 0.06, 0.04, 0.06), Vector3(0, size.y / 2, 0), B.mat(col, 2.0))
	B.box(n, Vector3(size.x + 0.06, 0.04, 0.06), Vector3(0, -size.y / 2, 0), B.mat(col, 2.0))
	B.label(n, title, Vector3(0, size.y / 2 - 0.12, 0.03), 56, col, 0.003, 6)
	var lb := B.label(n, body, Vector3(0, -0.06, 0.03), 32, Color(1, 1, 1), 0.0022, 4)
	lb.width = size.x / 0.0022 * 0.92
	lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return lb


=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
static func _casino(root: Node3D, s: Dictionary, info: Dictionary) -> void:
	var w: float = s["w"]
	var d: float = s["d"]
	var h: float = s["h"]
	var col: Color = s["col"]
	var ih := minf(h, 7.0)
<<<<<<< HEAD
	var wall_mat := B.tex("pared", s["wall"].lightened(0.3), 0.35, 0.7)
	var g := _shell(root, s["pos"], s["yaw"], w, d, h, wall_mat, ih)
	var interior := Node3D.new()
	g.add_child(interior)
	B.box(interior, Vector3(w - 0.6, 0.03, d - 0.6), Vector3(0, 0.015, 0), B.carpet(Color(col.r * 0.22, col.g * 0.08, col.b * 0.15 + 0.06), col.darkened(0.15)))
=======
	var g := _shell(root, s["pos"], s["yaw"], w, d, h, B.mat(s["wall"], 0.0, 0.2, 0.6), ih)
	var interior := Node3D.new()
	g.add_child(interior)
	B.box(interior, Vector3(w - 0.6, 0.03, d - 0.6), Vector3(0, 0.015, 0), B.carpet(Color(col.r * 0.25, col.g * 0.1, col.b * 0.2 + 0.05), col.darkened(0.3)))
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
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
<<<<<<< HEAD
		(b1 if i % 2 == 0 else b2).append(Transform3D(Basis(), Vector3(-3.0 + 6.0 * t, 3.62, d / 2 + 2.6)))
=======
		var p := Vector3(-3.0 + 6.0 * t, 3.62, d / 2 + 2.6) if t < 1.0 else Vector3.ZERO
		(b1 if i % 2 == 0 else b2).append(Transform3D(Basis(), p))
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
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
<<<<<<< HEAD
	B.box(interior, Vector3(6.0, 1.1, 0.9), Vector3(bar_x, 0.55, bar_z), B.tex("madera", Color(0.45, 0.25, 0.2), 1.0, 0.5), true)
=======
	B.box(interior, Vector3(6.0, 1.1, 0.9), Vector3(bar_x, 0.55, bar_z), B.mat(Color(0.15, 0.07, 0.1), 0.0, 0.3, 0.4), true)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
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
<<<<<<< HEAD
	_person(interior, "barman", Vector3(bar_x, 0, bar_z - 0.9), 0.0, {"role": "barman"})
	Shop.place(interior, Shop.DRINKS, Vector3(bar_x - 1.4, 1.15, bar_z + 0.15), Vector3(0.7, 0, 0))
	# Caja (fondo derecha): se fuerza con X/F o se atraca apuntando con un arma al cajero
	var cx := w / 4.0 + 1.0
	var cz := -d / 2 + 2.2
	B.box(interior, Vector3(3.0, 1.1, 0.8), Vector3(cx, 0.55, cz), B.tex("metal", Color(0.4, 0.4, 0.45), 1.0, 0.4, 0.6), true)
=======
	var bt := B.human(Color(0.1, 0.1, 0.1), Color(0.05, 0.05, 0.05), Color(0.2, 0.1, 0.05))
	bt.position = Vector3(bar_x, 0, bar_z - 0.9)
	interior.add_child(bt)
	Shop.place(interior, Shop.DRINKS, Vector3(bar_x - 1.4, 1.15, bar_z + 0.15), Vector3(0.7, 0, 0))
	# Caja (fondo derecha): se puede atracar con F
	var cx := w / 4.0 + 1.0
	var cz := -d / 2 + 2.2
	B.box(interior, Vector3(3.0, 1.1, 0.8), Vector3(cx, 0.55, cz), B.mat(Color(0.2, 0.2, 0.22), 0.0, 0.7, 0.3), true)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	var bars := []
	for i in 12:
		bars.append(Transform3D(Basis(), Vector3(cx - 1.4 + i * 0.25, 1.75, cz + 0.35)))
	B.multi(interior, B.box_mesh(Vector3(0.03, 1.3, 0.03)), B.mat(Color(0.8, 0.7, 0.3), 0.3, 0.9, 0.2), bars)
	B.label(interior, "CAJA", Vector3(cx, 2.55, cz + 0.36), 64, Color(1, 0.9, 0.4), 0.005, 8)
<<<<<<< HEAD
	var cashier := _person(interior, "cajero", Vector3(cx, 0, cz - 0.8), 0.0, {"role": "cajero", "loot": 150})
	info["cashiers"].append({"node": interior, "local": Vector3(cx, 0, cz + 1.0), "cd": 0.0})
	# Caja fuerte a la izquierda de la caja (la construye heists.gd)
	info["heists"].append({"name": "el " + s["name"], "kind": "casino", "tellers": [cashier], "zone": interior, "half": Vector3(w / 2, 3, d / 2), "cd": 0.0, "money": [600, 1500], "stars": 2,
		"safe_parent": interior, "safe_pos": Vector3(cx - 2.2, 0, cz - 0.1)})
=======
	var cashier := B.human(Color(0.2, 0.3, 0.5), Color(0.1, 0.1, 0.15), Color(0.6, 0.5, 0.3))
	cashier.position = Vector3(cx, 0, cz - 0.8)
	interior.add_child(cashier)
	info["cashiers"].append({"node": interior, "local": Vector3(cx, 0, cz + 1.0), "cd": 0.0})
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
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
<<<<<<< HEAD
		# Clientela jugando en una de cada dos máquinas (las otras quedan libres para ti)
		if i % 2 == 1:
			var dirx := 1.0 if left else -1.0
			_person(interior, s["crowd"].pick_random(), sl.position + Vector3(dirx * 0.95, 0, 0), -dirx * PI / 2, {"role": "cliente", "loot": randi_range(20, 200)})
	# Clientes alrededor de las mesas (a los lados, no en tu sitio)
	for gm in s["games"]:
		var tp: Vector3 = gm[1]
		var half := 2.4 if gm[0] == "roul" else 1.9
		_person(interior, s["crowd"].pick_random(), tp + Vector3(-half - 0.4, 0, 0.2), PI / 2, {"role": "cliente", "loot": randi_range(30, 300)})
		if randf() < 0.6:
			_person(interior, s["crowd"].pick_random(), tp + Vector3(half + 0.4, 0, 0.2), -PI / 2, {"role": "cliente", "loot": randi_range(30, 300)})
	# Portero, cordón y bloqueo por dinero mínimo
=======
	# Portero, cordón y bloqueo por dinero mínimo
	var bouncer := B.human(Color(0.05, 0.05, 0.05), Color(0.03, 0.03, 0.03), Color(0.05, 0.05, 0.05), Color(0.55, 0.38, 0.25))
	bouncer.position = Vector3(2.7, 0, d / 2 + 2.0)
	bouncer.scale = Vector3(1.15, 1.08, 1.15)
	g.add_child(bouncer)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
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
<<<<<<< HEAD
	var door := {"g": g, "d": d, "min": s["min"], "name": s["name"], "shape": block, "rope": rope, "warned": false}
	info["doors"].append(door)
	var bouncer := _person(g, "portero", Vector3(2.7, 0, d / 2 + 2.0), 0.0, {"role": "portero", "door": door, "weapon": "pistola", "loot": 80})
	bouncer.scale = Vector3(1.12, 1.06, 1.12)
	# Bono diario: atril dorado nada más entrar, a la derecha. Una vez por día de juego.
	var amount: int = {"rust": 50, "neon": 100, "deco": 250, "palace": 500}[s["style"]]
	var podium := Node3D.new()
	podium.position = Vector3(w / 2 - 2.0, 0, d / 2 - 2.0)
	interior.add_child(podium)
	B.box(podium, Vector3(0.6, 1.0, 0.5), Vector3(0, 0.5, 0), B.mat(Color(0.85, 0.68, 0.25), 0.5, 0.9, 0.25), true)
	B.label(podium, "BONO DIARIO\n$%d" % amount, Vector3(0, 1.55, 0), 64, Color(1, 0.9, 0.4), 0.004, 10).billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	var cname: String = s["name"]
	Btn3D.make(podium, Vector3(0.36, 0.06, 0.2), Vector3(0, 1.03, 0), "COBRAR", Color(0.1, 0.6, 0.25), func() -> void: Game.claim_bonus(cname, amount), "Cobrar el bono diario de $%d (1 vez por día de juego)" % amount)
	# Cartel con los límites de la casa (a la izquierda de la entrada)
	_board(interior, Vector3(-w / 2 + 2.2, 2.0, d / 2 - 0.45), PI, "LÍMITES DE LA CASA", _limits_text(s), col, Vector2(2.4, 1.7))
	B.cull(interior, 32.0)


static func _limits_text(s: Dictionary) -> String:
	var lines := ["Entrada: " + ("libre" if s["min"] == 0 else "mínimo $%d en el bolsillo" % s["min"])]
	lines.append("Tragaperras: de $1 a $%d por tirada" % s["slot_max"])
	for gm in s["games"]:
		match gm[0]:
			"bj": lines.append("Blackjack: apuesta de $%d a $%d · paga 3:2" % [gm[2], gm[3]])
			"roul": lines.append("Ruleta: fichas de $%d a $%d · máx. $%d en mesa" % [gm[2][0], gm[2][-1], gm[3]])
			"poker": lines.append("Póker: ciega de $%d · sin límite" % gm[2])
	lines.append("Bono diario: atril dorado a la derecha")
	return "\n".join(lines)
=======
	info["doors"].append({"g": g, "d": d, "min": s["min"], "name": s["name"], "shape": block, "rope": rope, "warned": false})
	B.cull(interior, 30.0)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2


static func _style(g: Node3D, s: Dictionary, info: Dictionary, sign_lbl: Label3D) -> void:
	var w: float = s["w"]
	var d: float = s["d"]
	var h: float = s["h"]
	var col: Color = s["col"]
	match s["style"]:
		"rust":
			for i in 7:
<<<<<<< HEAD
				B.box(g, Vector3(0.25, h - 0.5, 0.1), Vector3(-w / 2 + 1.0 + i * 0.5, (h - 0.5) / 2, d / 2 + 0.36), B.tex("metal", Color(0.6, 0.35, 0.18), 1.0, 0.7, 0.6))
			B.cyl(g, 1.8, 1.8, 3.0, Vector3(3, h + 1.8, -2), B.tex("metal", Color(0.55, 0.38, 0.25), 0.8, 0.8, 0.4), 14)
			for k in 4:
				B.box(g, Vector3(0.15, 1.5, 0.15), Vector3(3 + cos(k * PI / 2) * 1.5, h + 0.6, -2 + sin(k * PI / 2) * 1.5), B.mat(Color(0.3, 0.3, 0.3)))
			for i in 3:
				B.cyl(g, 0.4, 0.4, 0.9, Vector3(w / 2 + 1.0, 0.45, d / 2 - 1.0 - i * 0.9), B.tex("metal", Color(0.4, 0.5, 0.6), 1.0, 0.6, 0.6), 10)
=======
				B.box(g, Vector3(0.25, h - 0.5, 0.1), Vector3(-w / 2 + 1.0 + i * 0.5, (h - 0.5) / 2, d / 2 + 0.36), B.mat(Color(0.45, 0.25, 0.12), 0.0, 0.6, 0.7))
			B.cyl(g, 1.8, 1.8, 3.0, Vector3(3, h + 1.8, -2), B.mat(Color(0.4, 0.28, 0.18), 0.0, 0.4, 0.8), 14)
			for k in 4:
				B.box(g, Vector3(0.15, 1.5, 0.15), Vector3(3 + cos(k * PI / 2) * 1.5, h + 0.6, -2 + sin(k * PI / 2) * 1.5), B.mat(Color(0.3, 0.3, 0.3)))
			for i in 3:
				B.cyl(g, 0.4, 0.4, 0.9, Vector3(w / 2 + 1.0, 0.45, d / 2 - 1.0 - i * 0.9), B.mat(Color(0.3, 0.4, 0.5), 0.0, 0.6, 0.6), 10)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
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
<<<<<<< HEAD
			var white := B.tex("pared", Color(1, 1, 1), 0.4, 0.5)
=======
			var white := B.mat(Color(0.96, 0.96, 0.96), 0.0, 0.1, 0.5)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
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
<<<<<<< HEAD
			# Lámparas de araña colgando del techo (antes quedaban a la altura de los ojos y se veían
			# como un punto negro en medio de la pantalla al pasar por debajo)
			for k in 2:
				var ch := Node3D.new()
				ch.position = Vector3(-8 + k * 16, 6.4, -2)
				g.add_child(ch)
				B.cyl(ch, 0.02, 0.02, 0.6, Vector3(0, 0.3, 0), B.mat(Color(0.7, 0.6, 0.3), 0.0, 0.9, 0.3), 6)
				B.sphere(ch, 0.45, Vector3.ZERO, B.mat(Color(1, 0.95, 0.75), 4.0))
				for j in 8:
					var a := TAU * j / 8.0
					B.sphere(ch, 0.12, Vector3(cos(a) * 0.9, -0.3, sin(a) * 0.9), B.mat(Color(1, 1, 0.9), 5.0))
=======
			for k in 2:
				var ch := Node3D.new()
				ch.position = Vector3(-8 + k * 16, 6.2, -2)
				g.add_child(ch)
				B.sphere(ch, 0.6, Vector3.ZERO, B.mat(Color(1, 0.95, 0.75), 4.0))
				for j in 8:
					var a := TAU * j / 8.0
					B.sphere(ch, 0.15, Vector3(cos(a) * 1.0, -0.4, sin(a) * 1.0), B.mat(Color(1, 1, 0.9), 5.0))
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
			info["anim"].append(func(t: float) -> void:
				for k in beams.size():
					beams[k].rotation = Vector3(sin(t * 0.4 + k) * 0.5, 0, cos(t * 0.3 + k * 1.7) * 0.5)
			)


## Edificio pequeño con puerta hacia la calle (-X).
<<<<<<< HEAD
static func _small(root: Node3D, pos: Vector3, name: String, wall: Color, col: Color, inner: Color, yaw := -PI / 2, back_door := false) -> Node3D:
	var g := _shell(root, pos, yaw, 12.0, 12.0, 6.0, B.tex("pared", wall.lightened(0.2), 0.4, 0.75), 5.8, back_door)
=======
static func _small(root: Node3D, pos: Vector3, name: String, wall: Color, col: Color, inner: Color) -> Node3D:
	var g := _shell(root, pos, -PI / 2, 12.0, 12.0, 6.0, B.mat(wall), 5.8)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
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
<<<<<<< HEAD
	# Dos mesas (la tercera tapaba el paso al fregadero)
	for i in 2:
=======
	for i in 3:
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
		var bx := -3.5 + i * 3.2
		B.box(g, Vector3(1.4, 0.08, 1.1), Vector3(bx, 0.8, -3.0), B.mat(Color(0.85, 0.85, 0.9), 0.0, 0.9, 0.2))
		for sz in [-1.0, 1.0]:
			B.box(g, Vector3(1.5, 0.5, 0.55), Vector3(bx, 0.25, -3.0 + sz * 0.9), red, true)
			B.box(g, Vector3(1.5, 0.9, 0.15), Vector3(bx, 0.75, -3.0 + sz * 1.2), red)
<<<<<<< HEAD
		_person(g, ["turista", "ejecutivo", "vagabundo"][i], Vector3(bx, 0, -3.9), 0.0, {"role": "cliente", "seated": true})
=======
		var guest := B.human(Color(0.2 + i * 0.25, 0.3, 0.7 - i * 0.2), Color(0.15, 0.15, 0.25), Color(0.25, 0.15, 0.05))
		guest.position = Vector3(bx, 0, -3.9)
		B.seat(guest)
		g.add_child(guest)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
		var bur := Shop.model("batido")
		bur.position = Vector3(bx + 0.3, 0.84, -3.0)
		g.add_child(bur)
	B.box(g, Vector3(6.0, 1.1, 0.8), Vector3(-1.0, 0.55, 2.0), red, true)
	B.box(g, Vector3(6.1, 0.06, 0.9), Vector3(-1.0, 1.12, 2.0), B.mat(Color(0.85, 0.85, 0.9), 0.0, 0.9, 0.2))
<<<<<<< HEAD
	_person(g, "cocinero", Vector3(-1.0, 0, 3.0), PI, {"role": "cocinero"})
	_person(g, "camarera", Vector3(1.5, 0, -1.0), -PI / 2, {"role": "camarera"})
	Shop.place(g, Shop.FOOD + ["cafe", "batido", "cerveza"], Vector3(-3.6, 1.15, 2.0), Vector3(0.85, 0, 0))
	B.label(g, "COMIDA · recupera vida", Vector3(-2.5, 2.3, 2.0), 56, Color(1, 0.9, 0.6), 0.005, 8).billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
=======
	var cook := B.human(Color(0.95, 0.95, 0.95), Color(0.2, 0.2, 0.25), Color(0.9, 0.9, 0.9))
	cook.position = Vector3(-1.0, 0, 3.0)
	cook.rotation.y = PI
	g.add_child(cook)
	Shop.place(g, ["cafe", "batido", "cerveza"], Vector3(-2.4, 1.15, 2.0), Vector3(0.9, 0, 0))
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	var sink := DishStation.new()
	sink.position = Vector3(3.6, 0, -5.0)
	g.add_child(sink)
	B.label(g, "SE BUSCA FRIEGAPLATOS\n$6 por plato", Vector3(3.6, 2.4, -5.65), 64, Color(1, 1, 0.6), 0.005, 8)
	B.cull(g, 35.0)


static func _lounge(root: Node3D, info: Dictionary) -> void:
	var g := _small(root, Vector3(24, 0, -30), "VELVET LOUNGE", Color(0.16, 0.08, 0.28), Color(0.75, 0.4, 1), Color(0.75, 0.4, 1))
<<<<<<< HEAD
	B.box(g, Vector3(11.4, 0.03, 11.4), Vector3(0, 0.015, 0), B.carpet(Color(0.08, 0.03, 0.14), Color(0.45, 0.2, 0.7)))
=======
	B.box(g, Vector3(11.4, 0.03, 11.4), Vector3(0, 0.015, 0), B.mat(Color(0.07, 0.03, 0.12)))
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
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
<<<<<<< HEAD
	_person(g, "barman", Vector3(5.4, 0, 0), -PI / 2, {"role": "barman"})
	Shop.place(g, Shop.DRINKS, Vector3(4.6, 1.15, -1.6), Vector3(0, 0, 0.8))
	for sz in [-4.0, 4.0]:
		B.box(g, Vector3(2.5, 0.5, 1.0), Vector3(-3.5, 0.25, sz), B.mat(Color(0.4, 0.15, 0.6)), true)
		_person(g, "fiestero", Vector3(-3.5, 0, sz), PI / 2, {"role": "cliente", "seated": true})
	var dancers := []
	for k in 3:
		var tag := {"g": null, "phase": float(k)}
		_person(g, "fiestero", Vector3(-1.5 + k * 1.4, 0, -1.0 + (k % 2) * 1.5), 0.0, {"role": "cliente", "tag": tag})
		dancers.append(tag)
	info["anim"].append(func(t: float) -> void:
		for d in dancers:
			var dn = d["g"]
			if dn == null or not is_instance_valid(dn) or dn.get_meta("dead", false) or dn.get_meta("held", false):
				continue
			var k: float = d["phase"]
=======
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
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
			dn.position.y = absf(sin(t * 4.0 + k)) * 0.15
			dn.rotation.y = sin(t * 1.5 + k) * 1.2
			B.walk(dn, t * 4.0 + k, 1.4)
	)
	B.cull(g, 35.0)


<<<<<<< HEAD
## Callejón entre el diner y el lounge. El camello (npcs.gd, se puede matar) se pone en
## info["dealer_spot"]. Mostrador largo y cartel con lo que hace cada droga.
static func _alley(root: Node3D, info: Dictionary) -> void:
	var g := Node3D.new()
	g.position = Vector3(26, 0, -21)
	root.add_child(g)
	B.box(g, Vector3(1.0, 6, 6.0), Vector3(5.5, 3, 0), B.tex("pared", Color(0.35, 0.33, 0.38), 0.5, 0.9), true)
	B.box(g, Vector3(1.0, 1.0, 2.8), Vector3(2.5, 0.5, 0), B.tex("madera", Color(0.4, 0.35, 0.3), 1.0, 0.9), true)
	for p in [Vector3(1.0, 0.45, -2.4), Vector3(4.2, 0.45, 2.3), Vector3(4.0, 0.45, -2.4)]:
		B.cyl(g, 0.3, 0.27, 0.9, p, B.tex("metal", Color(0.4, 0.45, 0.42), 1.0, 0.6, 0.6), 10)
	var spot := Node3D.new()
	spot.position = Vector3(3.6, 0, 0)
	g.add_child(spot)
	info["dealer_spot"] = spot
	Shop.place(g, Shop.DRUGS, Vector3(2.45, 1.02, -1.1), Vector3(0, 0, 0.55), "camello")
=======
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
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	var l := OmniLight3D.new()
	l.light_color = Color(1, 0.6, 0.25)
	l.light_energy = 1.0
	l.omni_range = 7.0
	l.position = Vector3(3, 3.5, 0)
	g.add_child(l)
<<<<<<< HEAD
	_board(g, Vector3(4.9, 2.1, -1.8), -PI / 2, "¿QUÉ HACE CADA UNA?", _drug_text(), Color(0.6, 1, 0.5), Vector2(1.9, 1.7))
	B.cull(g, 40.0)


static func _drug_text() -> String:
	return "\n".join([
		"PORRO: ojos entrecerrados, cámara lenta, hambre",
		"COCAÍNA: rapidísimo, corazón a mil, túnel; luego bajón",
		"ESTEROIDES: fuerza bruta, saltos enormes, puñetazos que lanzan",
		"MDMA: colores que laten, la gente baila; luego resaca",
		"SETAS: el mundo ondula, figuras, un fantasma te aconseja",
		"Se acumulan (x3). Demasiado = SOBREDOSIS",
		"¡Que no te vea la policía con ella en la mano!",
	])


## Armería (acera oeste, puerta hacia la calle). Izquierda: armas en la pared y el silenciador.
## Derecha: galería de tiro con 3 dianas (disparar aquí no es delito). Junto a la entrada, el
## TUTORIAL de armas. Al fondo, la SALA DE PLANIFICACIÓN de atracos.
static func _armory(root: Node3D, info: Dictionary) -> void:
	var g := _small(root, Vector3(-24, 0, 0), "ARMERÍA", Color(0.22, 0.22, 0.2), Color(1, 0.35, 0.1), Color(1, 0.9, 0.8), PI / 2, true)
	info["armory"] = g
	B.box(g, Vector3(11.4, 0.03, 11.4), Vector3(0, 0.015, 0), B.checker(Color(0.35, 0.35, 0.33), Color(0.3, 0.3, 0.28), 0.5))
	B.box(g, Vector3(0.1, 1.6, 10.0), Vector3(-5.6, 1.4, -0.5), B.tex("madera", Color(0.9, 0.7, 0.5), 1.0, 0.7))
	B.box(g, Vector3(0.5, 0.06, 10.0), Vector3(-5.35, 1.15, -0.5), B.tex("madera", Color(0.6, 0.4, 0.25), 1.0, 0.7))
	# Pared de armas: largas colgadas arriba, cortas en la repisa y al final los accesorios
	var acc_z := Weapons.place(g, -5.45, 4.2, 1.9, 1.24)
	Weapons.place_silencer(g, Vector3(-5.35, 1.22, acc_z - 0.2))
	Shop.place(g, ["chaleco"], Vector3(-5.35, 1.18, acc_z - 1.4), Vector3.ZERO)
	B.label(g, "ACCESORIOS", Vector3(-5.55, 1.72, acc_z - 0.8), 40, Color(0.6, 0.9, 1.0), 0.003, 8).rotation.y = PI / 2
	var rack_light := OmniLight3D.new()
	rack_light.light_color = Color(1, 0.9, 0.75)
	rack_light.light_energy = 2.0
	rack_light.omni_range = 7.0
	rack_light.position = Vector3(-4.2, 2.6, -0.5)
	g.add_child(rack_light)
	B.label(g, "ARMAS", Vector3(-5.5, 2.5, 0.6), 64, Color(1, 0.6, 0.3), 0.005, 8).rotation.y = PI / 2
	_person(g, "cajero", Vector3(-2.5, 0, -3.0), -PI / 4, {"role": "armero", "weapon": "escopeta", "guard": true, "loot": 200})
	B.box(g, Vector3(1.6, 1.0, 0.7), Vector3(-2.5, 0.5, -4.0), B.tex("metal", Color(0.4, 0.4, 0.45), 1.0, 0.5, 0.6), true)

	# Separación con la galería
	B.box(g, Vector3(0.2, 2.8, 7.5), Vector3(0.4, 1.4, -2.2), B.mat(Color(0.18, 0.18, 0.18)), true)
	B.box(g, Vector3(5.2, 1.0, 0.5), Vector3(3.2, 0.5, 1.8), B.tex("metal", Color(0.45, 0.45, 0.5), 1.0, 0.5, 0.5), true)
	B.box(g, Vector3(5.6, 0.05, 0.05), Vector3(3.2, 0.05, 1.2), B.mat(Color(1, 0.8, 0.1), 1.5))
	B.box(g, Vector3(5.4, 3.0, 0.3), Vector3(3.2, 1.5, -5.6), B.tex("madera", Color(0.55, 0.4, 0.25), 0.8, 0.9))
	info["targets"] = []
	for k in 3:
		var post := Node3D.new()
		post.position = Vector3(1.6 + k * 1.6, 0, -4.6 + k * 0.4)
		g.add_child(post)
		B.box(post, Vector3(0.06, 0.45, 0.06), Vector3(0, 0.22, 0), B.mat(Color(0.2, 0.2, 0.2)))
		var t := Node3D.new()
		t.position = Vector3(0, 0.45, 0)
		post.add_child(t)
		var face := Node3D.new()
		face.position = Vector3(0, 1.0, 0)
		t.add_child(face)
		for ring in 4:
			var r := 0.32 - ring * 0.08
			var c := B.cyl(face, r, r, 0.02 + ring * 0.004, Vector3.ZERO, B.mat(Color(0.9, 0.1, 0.1) if ring % 2 == 0 else Color(0.95, 0.95, 0.95)), 20)
			c.rotation.x = PI / 2
		B.box(t, Vector3(0.05, 0.75, 0.03), Vector3(0, 0.37, -0.02), B.mat(Color(0.2, 0.2, 0.2)))
		info["targets"].append({"node": face, "pivot": t, "up": true})
	info["range_label"] = B.label(g, "GALERÍA DE TIRO\nDianas: 0", Vector3(3.2, 3.6, -5.4), 64, Color(1, 0.9, 0.5), 0.005, 8)
	# Sala de planificación de atracos (anexo detrás, se entra por el fondo)
	_planning_room(g, info)
	B.cull(g, 35.0)


## Anexo trasero de la armería: mesa con el plano del banco y del casino. Comprar un plan
## hace que el siguiente atraco dé más dinero y que la policía tarde más en llegar.
static func _planning_room(g: Node3D, info: Dictionary) -> void:
	var a := Node3D.new()
	a.position = Vector3(0, 0, -9.0)
	g.add_child(a)
	var wall := B.tex("pared", Color(0.35, 0.33, 0.3), 0.5, 0.9)
	B.box(a, Vector3(8.0, 3.2, 0.4), Vector3(0, 1.6, -3.0), wall, true)
	B.box(a, Vector3(0.4, 3.2, 6.0), Vector3(-4.0, 1.6, 0), wall, true)
	B.box(a, Vector3(0.4, 3.2, 6.0), Vector3(4.0, 1.6, 0), wall, true)
	B.box(a, Vector3(8.4, 0.2, 6.4), Vector3(0, 3.3, 0), B.mat(Color(0.1, 0.1, 0.1)))
	B.box(a, Vector3(7.6, 0.03, 5.6), Vector3(0, 0.015, 0), B.tex("madera", Color(0.5, 0.4, 0.3), 0.6, 0.9))
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1, 0.85, 0.6)
	lamp.light_energy = 1.6
	lamp.omni_range = 7.0
	lamp.position = Vector3(0, 2.8, 0)
	a.add_child(lamp)
	B.box(a, Vector3(2.6, 0.9, 1.6), Vector3(0, 0.45, -0.5), B.tex("madera", Color(0.5, 0.35, 0.2), 1.0, 0.7), true)
	var plan_vp := Painter.make(a, Vector2i(512, 320), _draw_plan)
	var sheet := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(2.4, 1.5)
	sheet.mesh = pm
	var sm := StandardMaterial3D.new()
	sm.albedo_texture = plan_vp.get_texture()
	sm.roughness = 0.9
	sheet.material_override = sm
	sheet.position = Vector3(0, 0.91, -0.5)
	a.add_child(sheet)
	B.label(a, "SALA DE PLANIFICACIÓN", Vector3(0, 2.7, -2.75), 72, Color(1, 0.4, 0.2), 0.005, 8)
	_board(a, Vector3(-2.6, 1.8, -2.75), 0.0, "CÓMO SE ATRACA", "\n".join([
		"CON CONTRASEÑA (en sigilo):",
		"1. Apunta a un cajero con un arma de fuego 4 s",
		"2. Te dice la combinación de la CAJA FUERTE",
		"3. Márcala en el teclado de la caja y pulsa OK",
		"Si nadie te ve (usa SILENCIADOR con los guardias),",
		"no viene la policía. 3 fallos = alarma",
		"CON C4: llévalo en la mano y pulsa PONER C4.",
		"Explota a los 5 s y la abre, pero salta la alarma",
		"Un PLAN da +50% de dinero",
	]), Color(1, 0.5, 0.2), Vector2(2.4, 1.6))
	# Mostrador de C4
	B.box(a, Vector3(1.2, 0.9, 0.6), Vector3(2.6, 0.45, -2.2), B.tex("metal", Color(0.4, 0.4, 0.45), 1.0, 0.5, 0.6), true)
	Shop.place(a, ["c4"], Vector3(2.6, 0.92, -2.2), Vector3.ZERO)
	B.label(a, "C4 · revienta cajas fuertes", Vector3(2.6, 2.0, -2.75), 48, Color(1, 0.7, 0.3), 0.004, 8)
	Btn3D.make_buy(a, Vector3(0.5, 0.06, 0.22), Vector3(-0.7, 0.93, 0.5), "PLAN BANCO $250", Color(0.15, 0.35, 0.7), func() -> void: Game.buy_plan("banco", 250), "Planear el atraco al banco ($250)")
	Btn3D.make_buy(a, Vector3(0.5, 0.06, 0.22), Vector3(0.7, 0.93, 0.5), "PLAN CASINO $120", Color(0.6, 0.35, 0.1), func() -> void: Game.buy_plan("casino", 120), "Planear el atraco a la caja de un casino ($120)")


static func _draw_plan(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, 0, 512, 320), Color(0.12, 0.25, 0.5))
	for x in range(0, 512, 32):
		ci.draw_line(Vector2(x, 0), Vector2(x, 320), Color(0.3, 0.45, 0.75, 0.6), 1.0)
	for y in range(0, 320, 32):
		ci.draw_line(Vector2(0, y), Vector2(512, y), Color(0.3, 0.45, 0.75, 0.6), 1.0)
	var w := Color(0.9, 0.95, 1)
	ci.draw_rect(Rect2(40, 40, 260, 220), w, false, 4.0)
	ci.draw_rect(Rect2(60, 60, 220, 30), w, false, 2.0)
	ci.draw_rect(Rect2(200, 170, 80, 70), Color(1, 0.8, 0.2), false, 3.0)
	Painter.text(ci, "BANCO", Vector2(170, 130), 36, w)
	Painter.text(ci, "CAJAS", Vector2(170, 76), 20, w)
	Painter.text(ci, "CÁMARA", Vector2(240, 205), 18, Color(1, 0.8, 0.2))
	ci.draw_circle(Vector2(80, 230), 10, Color(1, 0.3, 0.3))
	ci.draw_circle(Vector2(260, 120), 10, Color(1, 0.3, 0.3))
	Painter.text(ci, "guardias", Vector2(90, 205), 16, Color(1, 0.5, 0.5))
	ci.draw_line(Vector2(170, 260), Vector2(170, 300), Color(0.4, 1, 0.4), 4.0)
	Painter.text(ci, "SALIDA → callejón trasero", Vector2(400, 290), 18, Color(0.4, 1, 0.4))
	ci.draw_rect(Rect2(330, 60, 150, 120), w, false, 3.0)
	Painter.text(ci, "CASINO", Vector2(405, 110), 24, w)
	Painter.text(ci, "caja al fondo", Vector2(405, 150), 16, w)


## "La Casa Roja": bailarinas en barras, barra de copas y billetes, un camello en el reservado,
## un reservado para BAILES PRIVADOS y, al fondo, la SALA ARCOÍRIS con bailarines.
static func _club(root: Node3D, info: Dictionary) -> void:
	var g := _small(root, Vector3(-24, 0, 40), "LA CASA ROJA", Color(0.25, 0.04, 0.08), Color(1, 0.15, 0.3), Color(1, 0.3, 0.45), PI / 2, true)
	info["club"] = g
	B.label(g, "Bailarinas · Copas · Reservados · Sala Arcoíris", Vector3(0, 3.95, 6.45), 64, Color(1, 0.7, 0.8), 0.006, 10)
	B.box(g, Vector3(11.4, 0.03, 11.4), Vector3(0, 0.015, 0), B.carpet(Color(0.25, 0.02, 0.06), Color(0.6, 0.1, 0.2)))
	var stage_mat := B.mat(Color(0.12, 0.05, 0.08), 0.0, 0.7, 0.2)
	B.cyl(g, 1.9, 2.0, 0.4, Vector3(0, 0.2, -2.2), stage_mat, 24)
	B.cyl(g, 2.0, 2.0, 0.05, Vector3(0, 0.42, -2.2), B.mat(Color(1, 0.2, 0.5), 2.5), 24)
	B.collider(g, Vector3(3.6, 0.4, 3.6), Vector3(0, 0.2, -2.2))
	B.cyl(g, 1.0, 1.1, 0.4, Vector3(-3.8, 0.2, -3.8), stage_mat, 18)
	B.collider(g, Vector3(2.0, 0.4, 2.0), Vector3(-3.8, 0.2, -3.8))
	var chrome := B.mat(Color(0.9, 0.9, 0.95), 0.3, 1.0, 0.1)
	var poles := [Vector3(-0.8, 0.4, -2.2), Vector3(0.8, 0.4, -2.2), Vector3(-3.8, 0.4, -3.8)]
	for k in poles.size():
		_pole_dancer(g, poles[k], "bailarina", k * 2.1, info, chrome)
	_dance_anim(info)
	# Barra (derecha) con copas y fajos de billetes
	B.box(g, Vector3(0.9, 1.1, 7.0), Vector3(4.6, 0.55, 0.5), B.mat(Color(0.1, 0.02, 0.05)), true)
	B.box(g, Vector3(1.0, 0.06, 7.1), Vector3(4.6, 1.12, 0.5), B.mat(Color(1, 0.2, 0.4), 2.0))
	_person(g, "camarera", Vector3(5.4, 0, 0.5), -PI / 2, {"role": "barman"})
	Shop.place(g, Shop.DRINKS + ["fajo"], Vector3(4.6, 1.15, -2.2), Vector3(0, 0, 0.9))
	B.label(g, "COPAS · BILLETES", Vector3(5.7, 2.6, 0.5), 64, Color(1, 0.6, 0.8), 0.005, 8).rotation.y = -PI / 2
	# Rincón del camello (izquierda, junto a la entrada) con cartel de efectos
	B.box(g, Vector3(1.0, 0.8, 2.8), Vector3(-4.6, 0.4, 3.2), B.mat(Color(0.2, 0.05, 0.1)), true)
	_person(g, "camello", Vector3(-5.4, 0, 3.2), PI / 2, {"role": "camello_club", "weapon": "pistola", "loot": 120})
	Shop.place(g, Shop.DRUGS, Vector3(-4.6, 0.82, 2.1), Vector3(0, 0, 0.55))
	_board(g, Vector3(-5.65, 2.2, 3.2), PI / 2, "EFECTOS", _drug_text(), Color(1, 0.4, 0.7), Vector2(1.9, 1.5))
	# Reservado de bailes privados (izquierda, al fondo)
	_private_booth(g, Vector3(-4.2, 0, -0.6), PI / 2, "bailarina", info)
	# Sofás contra los lados (el pasillo central de la puerta al escenario queda libre):
	# uno libre para ti a la derecha, junto a la barra, y otro con clientes sentados
	_sofa(g, Vector3(2.7, 0, 3.4), 1.8, Color(0.5, 0.05, 0.15))
	B.box(g, Vector3(1.8, 0.45, 0.8), Vector3(2.7, 0.22, 1.85), B.mat(Color(0.5, 0.05, 0.15)), true)
	B.box(g, Vector3(1.8, 0.8, 0.2), Vector3(2.7, 0.6, 2.25), B.mat(Color(0.5, 0.05, 0.15)))
	_person(g, "fiestero", Vector3(2.7, 0, 1.85), PI, {"role": "cliente", "seated": true})
	# Clientela de pie alrededor del escenario, a los lados
	for k in 2:
		_person(g, ["rico", "ejecutivo"][k], Vector3(-1.9 + k * 3.8, 0, 0.1), PI + (0.4 if k == 0 else -0.4), {"role": "cliente", "loot": randi_range(40, 250)}, 0)
	var spin := OmniLight3D.new()
	spin.light_color = Color(1, 0.2, 0.4)
	spin.light_energy = 2.0
	spin.omni_range = 9.0
	g.add_child(spin)
	info["anim"].append(func(t: float) -> void:
		spin.position = Vector3(sin(t * 1.3) * 3.0, 4.5, -2.2 + cos(t * 1.3) * 3.0)
		spin.light_color = Color.from_hsv(0.92 + 0.08 * sin(t), 0.8, 1.0)
	)
	_rainbow_room(g, info)
	B.cull(g, 35.0)


static func _pole_dancer(g: Node3D, pole: Vector3, cls: String, phase: float, info: Dictionary, chrome: Material) -> void:
	B.cyl(g, 0.03, 0.03, 5.4, pole + Vector3(0, 2.7, 0), chrome, 8)
	var tag := {"g": null, "pole": pole, "happy": 0.0, "tips": 0, "phase": phase, "label": null}
	var dancer := _person(g, cls, pole + Vector3(0, 0, 0.35), 0.0, {"role": cls, "tag": tag, "loot": randi_range(50, 300)}, 1 if cls.begins_with("bailarina") else 0)
	var lb := B.label(g, "", pole + Vector3(0, 2.3, 0), 56, Color(1, 0.5, 0.7), 0.004, 8)
	lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag["label"] = lb
	tag["g"] = dancer
	info["dancers"].append(tag)


## Una sola animación para todos los que bailan en barra (si los matan o agarras, se paran).
static func _dance_anim(info: Dictionary) -> void:
	if info.has("dance_anim"):
		return
	info["dance_anim"] = true
	var dancers: Array = info["dancers"]
	info["anim"].append(func(t: float) -> void:
		for d in dancers:
			var dn = d["g"]
			if dn == null or not is_instance_valid(dn) or dn.get_meta("dead", false) or dn.get_meta("held", false):
				continue
			var fast: float = 2.5 if d["happy"] > 0.0 else 1.0
			var a: float = t * 0.8 * fast + d["phase"]
			dn.position = d["pole"] + Vector3(sin(a) * 0.38, absf(sin(t * 2.0 + d["phase"])) * 0.08, cos(a) * 0.38)
			dn.rotation = Vector3(0, a + PI, sin(t * 1.6 + d["phase"]) * 0.12)
			var arms: Array = dn.get_meta("arms")
			arms[0].rotation.x = -2.8 + sin(t * 2.0 + d["phase"]) * 0.3
			arms[1].rotation.x = -1.2 + sin(t * 2.5) * 0.6 * fast
			var legs: Array = dn.get_meta("legs")
			legs[0].rotation.x = sin(t * 2.0 + d["phase"]) * 0.25
			legs[1].rotation.x = -sin(t * 2.0 + d["phase"]) * 0.25
	)


## Botón SENTARSE: te sienta en stand (local a parent) mirando hacia -Z local girado look_yaw.
static func _seat_button(parent: Node3D, btn_pos: Vector3, stand: Vector3, look_yaw: float) -> void:
	Btn3D.make(parent, Vector3(0.36, 0.06, 0.2), btn_pos, "SENTARSE", Color(0.35, 0.1, 0.45), func() -> void:
		Game.player.sit(parent.to_global(stand), parent.global_rotation.y + look_yaw), "Sentarte aquí (levántate cuando quieras)")


## Sofá libre para el jugador. pos = donde te quedas sentado; el sofá queda detrás (+Z local),
## mirando a -Z.
static func _sofa(parent: Node3D, pos: Vector3, width: float, col: Color) -> void:
	var m := B.mat(col, 0.0, 0.1, 0.8)
	B.box(parent, Vector3(width, 0.45, 0.8), pos + Vector3(0, 0.22, 0.45), m, true)
	B.box(parent, Vector3(width, 0.8, 0.2), pos + Vector3(0, 0.6, 0.85), m)
	for s in [-1.0, 1.0]:
		B.box(parent, Vector3(0.15, 0.65, 0.8), pos + Vector3(s * (width / 2.0 + 0.07), 0.32, 0.45), m)
	_seat_button(parent, pos + Vector3(width / 2.0 + 0.07, 0.68, 0.3), pos, 0.0)


## Reservado: sofá y botón BAILE PRIVADO ($100). Aparece alguien que baila delante del sofá 25 s.
static func _private_booth(g: Node3D, pos: Vector3, yaw: float, cls: String, info: Dictionary) -> void:
	var b := Node3D.new()
	b.position = pos
	b.rotation.y = yaw
	g.add_child(b)
	var velvet := B.mat(Color(0.55, 0.05, 0.2), 0.0, 0.1, 0.8)
	B.box(b, Vector3(2.2, 0.45, 0.8), Vector3(0, 0.22, -0.6), velvet, true)
	B.box(b, Vector3(2.2, 0.8, 0.2), Vector3(0, 0.6, -1.0), velvet)
	for s in [-1.0, 1.0]:
		B.box(b, Vector3(0.1, 2.4, 2.6), Vector3(s * 1.3, 1.2, 0.2), B.mat(Color(0.2, 0.0, 0.05), 0.0, 0.2, 0.6))
	var rl := OmniLight3D.new()
	rl.light_color = Color(1, 0.25, 0.5) if cls == "bailarina" else Color(0.5, 0.6, 1.0)
	rl.light_energy = 1.3
	rl.omni_range = 3.5
	rl.position = Vector3(0, 2.2, 0)
	b.add_child(rl)
	var booth := {"node": b, "t": 0.0, "g": null, "cls": cls, "price": 100}
	var who: String = {"bailarina": "una bailarina", "bailarina_trans": "una chica trans"}.get(cls, "un bailarín")
	# Sentarse en el sofá del reservado, mirando a quien baila
	B.box(b, Vector3(0.3, 0.9, 0.3), Vector3(-0.9, 0.45, 0.9), B.mat(Color(0.15, 0.05, 0.1)), true)
	_seat_button(b, Vector3(-0.9, 0.95, 0.9), Vector3(0, 0, -0.1), PI)
	B.label(b, "BAILE PRIVADO\n$100", Vector3(0, 2.0, 1.4), 56, Color(1, 0.6, 0.8), 0.004, 8)
	Btn3D.make_buy(b, Vector3(0.45, 0.06, 0.22), Vector3(0.9, 0.95, 0.9), "BAILE $100", Color(0.7, 0.1, 0.4), func() -> void: Game.private_dance(booth), "Pagar un baile privado ($100): %s baila para ti en el reservado" % who)
	B.box(b, Vector3(0.3, 0.9, 0.3), Vector3(0.9, 0.45, 0.9), B.mat(Color(0.15, 0.05, 0.1)), true)
	info["booths"].append(booth)
	info["anim"].append(func(t: float) -> void:
		var dn = booth["g"]
		if dn == null or not is_instance_valid(dn):
			return
		var k := t * 2.2
		dn.position = Vector3(sin(t * 0.7) * 0.2, absf(sin(k)) * 0.06, 0.6)
		dn.rotation = Vector3(0, PI + sin(t * 0.9) * 0.6, sin(k) * 0.1)
		var arms: Array = dn.get_meta("arms")
		arms[0].rotation.x = -2.6 + sin(k) * 0.4
		arms[1].rotation.x = -1.0 + cos(k) * 0.7
		var legs: Array = dn.get_meta("legs")
		legs[0].rotation.x = sin(k) * 0.3
		legs[1].rotation.x = -sin(k) * 0.3
	)


## Sala Arcoíris (anexo al fondo de La Casa Roja): bailarines en barra, luces de colores, su
## propio reservado y clientela.
static func _rainbow_room(g: Node3D, info: Dictionary) -> void:
	var a := Node3D.new()
	a.position = Vector3(0, 0, -10.0)
	g.add_child(a)
	var wall := B.tex("pared", Color(0.25, 0.2, 0.35), 0.5, 0.8)
	B.box(a, Vector3(9.0, 4.0, 0.4), Vector3(0, 2.0, -4.0), wall, true)
	B.box(a, Vector3(0.4, 4.0, 8.0), Vector3(-4.5, 2.0, 0), wall, true)
	B.box(a, Vector3(0.4, 4.0, 8.0), Vector3(4.5, 2.0, 0), wall, true)
	B.box(a, Vector3(9.4, 0.2, 8.4), Vector3(0, 4.1, 0), B.mat(Color(0.08, 0.06, 0.12)))
	B.box(a, Vector3(8.6, 0.03, 7.6), Vector3(0, 0.015, 0), B.carpet(Color(0.1, 0.05, 0.2), Color(0.7, 0.3, 1.0)))
	var rainbow := [Color(1, 0.1, 0.1), Color(1, 0.5, 0.0), Color(1, 0.9, 0.0), Color(0.1, 0.8, 0.2), Color(0.1, 0.4, 1.0), Color(0.6, 0.1, 0.9)]
	for k in rainbow.size():
		B.box(a, Vector3(8.6, 0.12, 0.05), Vector3(0, 3.2 - k * 0.14, -3.78), B.mat(rainbow[k], 3.0))
	B.label(a, "SALA ARCOÍRIS", Vector3(0, 3.6, -3.75), 96, Color(1, 1, 1), 0.006, 10)
	B.cyl(a, 1.6, 1.7, 0.4, Vector3(0, 0.2, -1.8), B.mat(Color(0.1, 0.05, 0.15), 0.0, 0.7, 0.2), 20)
	B.cyl(a, 1.7, 1.7, 0.05, Vector3(0, 0.42, -1.8), B.mat(Color(0.5, 0.3, 1.0), 2.5), 20)
	B.collider(a, Vector3(3.2, 0.4, 3.2), Vector3(0, 0.2, -1.8))
	var chrome := B.mat(Color(0.9, 0.9, 0.95), 0.3, 1.0, 0.1)
	# Bailarines y chicas trans en las barras
	var room_cls := ["bailarin", "bailarina_trans", "bailarin"]
	for k in room_cls.size():
		_pole_dancer(a, Vector3(-1.0 + k * 1.0, 0.4, -1.8), room_cls[k], k * 1.7 + 0.5, info, chrome)
	_private_booth(a, Vector3(3.2, 0, 1.6), -PI / 2, "bailarin", info)
	_private_booth(a, Vector3(-3.2, 0, 1.6), PI / 2, "bailarina_trans", info)
	_sofa(a, Vector3(0.6, 0, 2.6), 1.8, Color(0.35, 0.15, 0.55))
	for k in 3:
		_person(a, ["fiestero", "rico", "turista"][k], Vector3(-1.4 + k * 1.1, 0, 1.0), PI, {"role": "cliente", "loot": randi_range(30, 200)}, 0)
	var lights := []
	for k in 3:
		var l := OmniLight3D.new()
		l.light_energy = 1.6
		l.omni_range = 6.0
		l.position = Vector3(-3 + k * 3, 3.2, -1.0)
		a.add_child(l)
		lights.append(l)
	info["anim"].append(func(t: float) -> void:
		for k in lights.size():
			lights[k].light_color = Color.from_hsv(fmod(t * 0.2 + k * 0.33, 1.0), 0.9, 1.0)
	)


## Banco (acera este, entre el diner y el Neón Trébol): ventanillas con cajeros, cámara acorazada
## y guardias que DISPARAN si atracas o te ven con estrellas.
static func _bank(root: Node3D, info: Dictionary) -> void:
	var g := _small(root, Vector3(24, 0, 2.5), "BANCO DE LAS VEGAS", Color(0.8, 0.78, 0.7), Color(0.4, 0.9, 0.5), Color(1, 0.95, 0.85))
	info["bank"] = g
	B.box(g, Vector3(11.4, 0.03, 11.4), Vector3(0, 0.015, 0), B.checker(Color(0.85, 0.82, 0.75), Color(0.6, 0.55, 0.5), 0.7))
	for x in [-4.5, -1.5, 1.5, 4.5]:
		B.cyl(g, 0.3, 0.3, 5.6, Vector3(x, 2.8, 3.8), B.tex("pared", Color(1, 1, 1), 0.5, 0.5), 12)
	# Mostrador con cristal y dos ventanillas
	B.box(g, Vector3(8.0, 1.1, 0.8), Vector3(0, 0.55, -1.5), B.tex("madera", Color(0.6, 0.45, 0.3), 1.0, 0.5), true)
	B.box(g, Vector3(8.0, 1.0, 0.04), Vector3(0, 1.6, -1.5), B.unlit(Color(0.7, 0.85, 1.0), 0.2))
	var tellers := []
	for x in [-2.0, 2.0]:
		tellers.append(_person(g, "cajero", Vector3(x, 0, -2.3), 0.0, {"role": "cajero", "loot": 250}))
		B.label(g, "VENTANILLA", Vector3(x, 2.4, -1.45), 48, Color(0.5, 1, 0.6), 0.004, 6)
	# Cámara acorazada al fondo
	B.box(g, Vector3(3.0, 3.0, 0.3), Vector3(0, 1.5, -5.5), B.tex("metal", Color(0.7, 0.7, 0.75), 0.8, 0.3, 0.9))
	B.cyl(g, 1.2, 1.2, 0.2, Vector3(0, 1.5, -5.3), B.tex("metal", Color(0.85, 0.85, 0.9), 0.8, 0.2, 1.0), 24).rotation.x = PI / 2
	for k in 6:
		var a := TAU * k / 6.0
		B.box(g, Vector3(0.06, 0.4, 0.06), Vector3(cos(a) * 0.5, 1.5 + sin(a) * 0.5, -5.15), B.mat(Color(0.3, 0.3, 0.3), 0.0, 0.9, 0.2))
	# Guardias (disparan) y clientes
	_person(g, "policia", Vector3(-4.6, 0, 2.5), PI * 0.75, {"role": "guardia", "guard": true, "weapon": "pistola", "loot": 60}, 0)
	_person(g, "policia", Vector3(4.6, 0, -3.5), -PI * 0.25, {"role": "guardia", "guard": true, "weapon": "pistola", "loot": 60}, 1)
	for k in 2:
		_person(g, "ejecutivo", Vector3(-1.0 + k * 2.0, 0, 0.2), PI, {"role": "cliente", "loot": randi_range(80, 250)})
	info["heists"].append({"name": "el BANCO", "kind": "banco", "tellers": tellers, "zone": g, "half": Vector3(6, 3, 6), "cd": 0.0, "money": [2000, 5000], "stars": 3,
		"safe_parent": g, "safe_pos": Vector3(2.4, 0, -4.9)})
	B.cull(g, 35.0)


static func _station(root: Node3D, info: Dictionary) -> void:
	var g := _small(root, Vector3(26, 0, 44), "POLICÍA", Color(0.85, 0.88, 0.95), Color(0.2, 0.45, 1), Color(0.8, 0.85, 1))
	B.box(g, Vector3(11.4, 0.03, 11.4), Vector3(0, 0.015, 0), B.tex("suelo_baldosas", Color(0.7, 0.7, 0.75), 0.6, 0.6))
	B.box(g, Vector3(4.0, 1.1, 0.8), Vector3(0, 0.55, -3.0), B.mat(Color(0.2, 0.25, 0.4)), true)
	_person(g, "policia", Vector3(0, 0, -3.8), 0.0, {"role": "guardia", "guard": true, "weapon": "pistola", "loot": 50})
=======
	B.label(g, "psst...", Vector3(3.6, 2.2, 0), 64, Color(0.8, 0.8, 0.8), 0.005, 8).billboard = BaseMaterial3D.BILLBOARD_ENABLED
	B.cull(g, 40.0)


static func _station(root: Node3D, info: Dictionary) -> void:
	var g := _small(root, Vector3(26, 0, 44), "POLICÍA", Color(0.85, 0.88, 0.95), Color(0.2, 0.45, 1), Color(0.8, 0.85, 1))
	B.box(g, Vector3(11.4, 0.03, 11.4), Vector3(0, 0.015, 0), B.mat(Color(0.5, 0.5, 0.55)))
	B.box(g, Vector3(4.0, 1.1, 0.8), Vector3(0, 0.55, -3.0), B.mat(Color(0.2, 0.25, 0.4)), true)
	var cop := B.human(Color(0.1, 0.2, 0.5), Color(0.08, 0.1, 0.25), Color(0.05, 0.05, 0.08))
	cop.position = Vector3(0, 0, -3.8)
	g.add_child(cop)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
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


<<<<<<< HEAD
## Callejón trasero: franja estrecha entre los edificios y la valla, con escondites (contenedores,
## cajas, furgonetas, muretes) que tapan la vista a la policía.
static func _backlots(root: Node3D) -> void:
	var dumpster := B.mat(Color(0.12, 0.35, 0.18), 0.0, 0.5, 0.6)
	var crate := B.tex("caja", Color(0.85, 0.7, 0.5), 1.0, 0.8)
	var concrete := B.tex("pared", Color(0.5, 0.5, 0.52), 0.6, 0.9)
	var spots := []
	for z in range(-80, 56, 9):
		spots.append(Vector3(-40.5, 0, z))
		spots.append(Vector3(39.0, 0, z))
	for x in range(-34, 36, 9):
		spots.append(Vector3(x, 0, -86.0))
	var k := 0
	for p in spots:
		k += 1
		var n := Node3D.new()
		n.position = p
		n.rotation.y = (k % 4) * PI / 2
		root.add_child(n)
		match k % 4:
			0:
				B.box(n, Vector3(1.9, 1.3, 1.1), Vector3(0, 0.65, 0), dumpster, true)
				B.box(n, Vector3(2.0, 0.08, 1.2), Vector3(0, 1.34, 0), B.mat(Color(0.08, 0.2, 0.1)))
			1:
				B.box(n, Vector3(1.0, 1.0, 1.0), Vector3(0, 0.5, 0), crate, true)
				B.box(n, Vector3(1.0, 1.0, 1.0), Vector3(1.05, 0.5, 0.1), crate, true)
				B.box(n, Vector3(1.0, 1.0, 1.0), Vector3(0.5, 1.5, 0.05), crate, true)
			2:
				var van := B.car(Color(0.85, 0.85, 0.85))
				van.scale = Vector3(1.15, 1.6, 1.25)
				n.add_child(van)
				B.collider(n, Vector3(2.3, 2.2, 5.4), Vector3(0, 1.1, 0))
			_:
				B.box(n, Vector3(3.0, 1.6, 0.4), Vector3(0, 0.8, 0), concrete, true)
		B.cull(n, 45.0)
	var lamp_spots := [Vector3(-40, 3.5, 10), Vector3(-40, 3.5, -40), Vector3(38.5, 3.5, 0), Vector3(38.5, 3.5, -50), Vector3(0, 3.5, -85)]
	for lp in lamp_spots:
		var l := OmniLight3D.new()
		l.light_color = Color(1, 0.7, 0.4)
		l.light_energy = 0.8
		l.omni_range = 9.0
		l.position = lp
		root.add_child(l)


## Consola junto al inicio (útil en VR, donde no se ve el menú 2D).
static func _console(root: Node3D, info: Dictionary) -> void:
	var g := Node3D.new()
	# Al final de la acera oeste, lejos de la puerta de La Casa Roja
	g.position = Vector3(-15.2, 0, 51.5)
	g.rotation.y = PI / 2
	root.add_child(g)
	B.box(g, Vector3(2.5, 1.0, 0.6), Vector3(0, 0.5, 0), B.mat(Color(0.12, 0.12, 0.22)), true)
	B.label(g, "PARTIDA", Vector3(0, 1.45, 0), 64, Color(1, 0.85, 0.4), 0.005, 8)
	Btn3D.make(g, Vector3(0.5, 0.06, 0.25), Vector3(-0.9, 1.04, 0), "GUARDAR", Color(0.1, 0.45, 0.15), func() -> void: Game.save_game())
	Btn3D.make(g, Vector3(0.5, 0.06, 0.25), Vector3(-0.3, 1.04, 0), "CARGAR", Color(0.15, 0.3, 0.7), func() -> void: Game.load_game())
	Btn3D.make(g, Vector3(0.5, 0.06, 0.25), Vector3(0.3, 1.04, 0), "SONIDO", Color(0.5, 0.35, 0.1), func() -> void:
		var m := not AudioServer.is_bus_mute(0)
		Sfx.set_muted(m)
		Game.say("Sonido desactivado" if m else "Sonido activado"))
	Btn3D.make(g, Vector3(0.5, 0.06, 0.25), Vector3(0.9, 1.04, 0), "TUTORIAL", Color(0.5, 0.15, 0.6), func() -> void:
		if Game.tutorial:
			Game.tutorial.restart(), "Volver a ver el tutorial")
	# Mafioso que da encargos (contracts.gd pone el botón ENCARGO en el atril)
	var mg := Node3D.new()
	mg.position = Vector3(-2.3, 0, 0)
	g.add_child(mg)
	B.box(mg, Vector3(0.8, 1.0, 0.5), Vector3(0, 0.5, 0), B.mat(Color(0.2, 0.05, 0.05)), true)
	B.label(mg, "ENCARGOS", Vector3(0, 1.45, 0), 56, Color(1, 0.3, 0.25), 0.005, 8)
	_person(g, "mafioso", Vector3(-2.3, 0, -0.8), 0.0, {"role": "mafioso", "loot": 400})
	info["contractor_spot"] = mg
	# Altura del jugador: ajusta fundas, bandolera de granadas y cuerpo (y la cámara en el PC)
	var hg := Node3D.new()
	hg.position = Vector3(2.1, 0, 0)
	g.add_child(hg)
	B.box(hg, Vector3(1.5, 1.0, 0.6), Vector3(0, 0.5, 0), B.mat(Color(0.12, 0.2, 0.22)), true)
	var hl := B.label(hg, "", Vector3(0, 1.45, 0), 56, Color(0.6, 1, 0.9), 0.005, 8)
	info["anim"].append(func(_t: float) -> void:
		hl.text = "TU ALTURA\n%.2f m" % Game.height
	)
	Btn3D.make(hg, Vector3(0.3, 0.06, 0.25), Vector3(-0.52, 1.04, 0), "−5 cm", Color(0.4, 0.2, 0.2), func() -> void: Game.set_height(Game.height - 0.05), "Bajar tu altura 5 cm")
	Btn3D.make(hg, Vector3(0.4, 0.06, 0.25), Vector3(0, 1.04, 0), "MEDIRME", Color(0.1, 0.45, 0.45), func() -> void: Game.measure_height(), "Ponte recto y pulsa: las gafas miden tu altura")
	Btn3D.make(hg, Vector3(0.3, 0.06, 0.25), Vector3(0.52, 1.04, 0), "+5 cm", Color(0.2, 0.4, 0.2), func() -> void: Game.set_height(Game.height + 0.05), "Subir tu altura 5 cm")
=======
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
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
