class_name B
extends RefCounted
## Utilidades para construir geometría procedural (sin assets externos).

static var _mats := {}
static var _meshes := {}
static var _window_mats := {}


static func mat(c: Color, emission := 0.0, metal := 0.1, rough := 0.65) -> StandardMaterial3D:
	var key := "%s_%.2f_%.2f_%.2f" % [c.to_html(), emission, metal, rough]
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = metal
	m.roughness = rough
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emission
	_mats[key] = m
	return m


static func unlit(c: Color, alpha := 1.0) -> StandardMaterial3D:
	var key := "unlit_%s_%.2f" % [c.to_html(), alpha]
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(c.r, c.g, c.b, alpha)
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mats[key] = m
	return m


## Textura de ventanas iluminadas, proyectada en coordenadas de mundo (sirve para cualquier tamaño).
static func windows(tint: Color) -> StandardMaterial3D:
	var key := tint.to_html()
	if _window_mats.has(key):
		return _window_mats[key]
	var img := Image.create(64, 128, false, Image.FORMAT_RGB8)
	img.fill(Color(0.02, 0.02, 0.05))
	var cols := [Color(1, 0.85, 0.5), Color(0.6, 0.9, 1), Color(1, 0.6, 0.85), Color(1, 1, 0.9)]
	for gx in 8:
		for gy in 16:
			if randf() < 0.45:
				var c: Color = cols[randi() % cols.size()]
				img.fill_rect(Rect2i(gx * 8 + 2, gy * 8 + 2, 5, 5), c)
	var tex := ImageTexture.create_from_image(img)
	var m := StandardMaterial3D.new()
	m.albedo_color = tint.darkened(0.7)
	m.emission_enabled = true
	m.emission_texture = tex
	m.emission = tint.lightened(0.3)
	m.emission_energy_multiplier = 1.4
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(1.0 / 16.0, 1.0 / 32.0, 1.0 / 16.0)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	_window_mats[key] = m
	return m


<<<<<<< HEAD
## Moqueta de casino: rejilla de rombos, medallones y motas, con mipmaps y filtro anisótropo
## (la versión anterior de 32 px hacía muaré y anillos al verla de lejos).
static func carpet(a: Color, b: Color) -> StandardMaterial3D:
	var key := "carpet_%s_%s" % [a.to_html(), b.to_html()]
	if _mats.has(key):
		return _mats[key]
	var n := 256
	var img := Image.create(n, n, false, Image.FORMAT_RGB8)
	var c := b.lerp(Color(1, 0.85, 0.4), 0.35)
	for x in n:
		for y in n:
			var u := float(x) / n
			var v := float(y) / n
			var col := a
			var d := absf(u - 0.5) + absf(v - 0.5)
			if absf(d - 0.5) < 0.025 or absf(d - 0.25) < 0.012:
				col = b
			var r := Vector2(u - 0.5, v - 0.5).length()
			if r < 0.12 and r > 0.08:
				col = c
			elif r < 0.05:
				col = b.lerp(a, 0.4)
			var corner := minf(Vector2(u, v).length(), minf(Vector2(1.0 - u, v).length(), minf(Vector2(u, 1.0 - v).length(), Vector2(1.0 - u, 1.0 - v).length())))
			if corner < 0.07:
				col = c.darkened(0.2)
			# Motas para que no se vea plano
			var h := fmod(sin(x * 12.9898 + y * 78.233) * 43758.5453, 1.0)
			col = col.darkened(absf(h) * 0.12)
			img.set_pixel(x, y, col)
	img.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(0.55, 0.55, 0.55)
	m.roughness = 0.95
	_mats[key] = m
	return m


## Material con una textura de la plantilla (texturas/*.png), teñida y en coordenadas de mundo.
static func tex(file: String, tint: Color, scale := 0.5, rough := 0.8, metal := 0.0) -> StandardMaterial3D:
	var key := "tex_%s_%s_%.2f" % [file, tint.to_html(), scale]
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	var t = load("res://texturas/%s.png" % file)
	if t:
		m.albedo_texture = t
	m.albedo_color = tint
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(scale, scale, scale)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.roughness = rough
	m.metallic = metal
	_mats[key] = m
=======
## Textura de moqueta con rombos.
static func carpet(a: Color, b: Color) -> StandardMaterial3D:
	var img := Image.create(32, 32, false, Image.FORMAT_RGB8)
	for x in 32:
		for y in 32:
			var d := absi(x - 16) + absi(y - 16)
			img.set_pixel(x, y, b if (d % 16) < 2 else a)
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(0.6, 0.6, 0.6)
	m.roughness = 0.95
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	return m


static func checker(a: Color, b: Color, scale := 1.0) -> StandardMaterial3D:
	var img := Image.create(2, 2, false, Image.FORMAT_RGB8)
	img.set_pixel(0, 0, a)
	img.set_pixel(1, 1, a)
	img.set_pixel(1, 0, b)
	img.set_pixel(0, 1, b)
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(scale, scale, scale)
	m.roughness = 0.3
	return m


static func box_mesh(size: Vector3) -> BoxMesh:
	var key := "b%.3f_%.3f_%.3f" % [size.x, size.y, size.z]
	if not _meshes.has(key):
		var bm := BoxMesh.new()
		bm.size = size
		_meshes[key] = bm
	return _meshes[key]


static func box(parent: Node, size: Vector3, pos: Vector3, m: Material, solid := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = box_mesh(size)
	mi.material_override = m
	mi.position = pos
	parent.add_child(mi)
	if solid:
		collider(mi, size)
	return mi


static func collider(parent: Node3D, size: Vector3, offset := Vector3.ZERO, layer := 1) -> CollisionShape3D:
	var sb := StaticBody3D.new()
	sb.collision_layer = layer
	sb.collision_mask = 0
	sb.position = offset
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	sb.add_child(cs)
	parent.add_child(sb)
	return cs


static func cyl(parent: Node, top: float, bottom: float, h: float, pos: Vector3, m: Material, seg := 16) -> MeshInstance3D:
	var key := "c%.3f_%.3f_%.3f_%d" % [top, bottom, h, seg]
	if not _meshes.has(key):
		var cm := CylinderMesh.new()
		cm.top_radius = top
		cm.bottom_radius = bottom
		cm.height = h
		cm.radial_segments = seg
		cm.rings = 1
		_meshes[key] = cm
	var mi := MeshInstance3D.new()
	mi.mesh = _meshes[key]
	mi.material_override = m
	mi.position = pos
	parent.add_child(mi)
	return mi


static func sphere(parent: Node, r: float, pos: Vector3, m: Material, hemi := false) -> MeshInstance3D:
	var key := "s%.3f_%s" % [r, hemi]
	if not _meshes.has(key):
		var sm := SphereMesh.new()
		sm.radius = r
		sm.height = r if hemi else r * 2.0
		sm.is_hemisphere = hemi
		sm.radial_segments = 16
		sm.rings = 8
		_meshes[key] = sm
	var mi := MeshInstance3D.new()
	mi.mesh = _meshes[key]
	mi.material_override = m
	mi.position = pos
	parent.add_child(mi)
	return mi


static func label(parent: Node, text: String, pos: Vector3, size := 64, col := Color.WHITE, pixel := 0.01, outline := 10) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font = Game.font
	l.font_size = size
	l.pixel_size = pixel
	l.modulate = col
	l.outline_size = outline
	l.outline_modulate = Color(0, 0, 0, 0.85)
	l.position = pos
	parent.add_child(l)
	return l


static func multi(parent: Node, mesh: Mesh, m: Material, xforms: Array) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = m
	parent.add_child(mmi)
	return mmi


## Limita la distancia de dibujado de todo lo que cuelga de un nodo (rendimiento en Pico 4).
<<<<<<< HEAD
## Con fundido suave al acercarte en vez de aparecer de golpe.
static func cull(node: Node, dist: float) -> void:
	for c in node.get_children():
		if c is GeometryInstance3D:
			var gi := c as GeometryInstance3D
			gi.visibility_range_end = dist
			gi.visibility_range_end_margin = 6.0
			gi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
=======
static func cull(node: Node, dist: float) -> void:
	for c in node.get_children():
		if c is GeometryInstance3D:
			(c as GeometryInstance3D).visibility_range_end = dist
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
		cull(c, dist)


## Persona low-poly con brazos y piernas articulados (frente = +Z).
static func human(jacket: Color, pants: Color, hair: Color, skin := Color(0.93, 0.74, 0.58)) -> Node3D:
<<<<<<< HEAD
	return People.body({"top": jacket, "pants": pants, "hair": hair, "skin": skin})


## Versión antigua (sin cara), se conserva por si hace falta comparar.
static func human_old(jacket: Color, pants: Color, hair: Color, skin := Color(0.93, 0.74, 0.58)) -> Node3D:
	var g := Node3D.new()
	box(g, Vector3(0.46, 0.6, 0.26), Vector3(0, 1.12, 0), mat(jacket))
	var head := sphere(g, 0.15, Vector3(0, 1.6, 0), mat(skin))
	var hair_mi := sphere(g, 0.162, Vector3(0, 1.63, -0.01), mat(hair), true)
	g.set_meta("head", [head, hair_mi])
=======
	var g := Node3D.new()
	box(g, Vector3(0.46, 0.6, 0.26), Vector3(0, 1.12, 0), mat(jacket))
	sphere(g, 0.15, Vector3(0, 1.6, 0), mat(skin))
	sphere(g, 0.162, Vector3(0, 1.63, -0.01), mat(hair), true)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	var arms := []
	var legs := []
	for s in [-1.0, 1.0]:
		var a := Node3D.new()
		a.position = Vector3(s * 0.29, 1.38, 0)
		g.add_child(a)
		box(a, Vector3(0.11, 0.58, 0.11), Vector3(0, -0.28, 0), mat(jacket.darkened(0.1)))
		arms.append(a)
		var l := Node3D.new()
		l.position = Vector3(s * 0.12, 0.82, 0)
		g.add_child(l)
		box(l, Vector3(0.15, 0.82, 0.17), Vector3(0, -0.41, 0.01), mat(pants))
		legs.append(l)
	g.set_meta("arms", arms)
	g.set_meta("legs", legs)
	return g


static func walk(g: Node3D, t: float, amp: float) -> void:
	var arms: Array = g.get_meta("arms")
	var legs: Array = g.get_meta("legs")
	arms[0].rotation.x = sin(t) * amp
	arms[1].rotation.x = -sin(t) * amp
	legs[0].rotation.x = -sin(t) * amp
	legs[1].rotation.x = sin(t) * amp


static func seat(g: Node3D) -> void:
	for l in g.get_meta("legs"):
		l.rotation.x = -1.5
	g.position.y -= 0.32


## Coche (frente = -Z, como espera PathFollow3D).
static func car(col: Color, taxi := false) -> Node3D:
	var g := Node3D.new()
	box(g, Vector3(1.9, 0.55, 4.3), Vector3(0, 0.62, 0), mat(col, 0.0, 0.6, 0.3))
	box(g, Vector3(1.65, 0.5, 2.1), Vector3(0, 1.13, 0.25), mat(Color(0.08, 0.12, 0.2), 0.0, 0.9, 0.1))
	box(g, Vector3(1.92, 0.12, 4.32), Vector3(0, 0.38, 0), mat(Color(0.1, 0.1, 0.1)))
	for sx in [-0.65, 0.65]:
		box(g, Vector3(0.38, 0.16, 0.05), Vector3(sx, 0.7, -2.16), mat(Color(1, 0.97, 0.8), 4.0))
		box(g, Vector3(0.38, 0.14, 0.05), Vector3(sx, 0.72, 2.16), mat(Color(1, 0.05, 0.05), 3.0))
	var wheel := mat(Color(0.05, 0.05, 0.05))
	for sx in [-0.95, 0.95]:
		for sz in [-1.35, 1.35]:
			var w := cyl(g, 0.36, 0.36, 0.28, Vector3(sx, 0.36, sz), wheel, 12)
			w.rotation.z = PI / 2
	if taxi:
		box(g, Vector3(0.6, 0.18, 0.3), Vector3(0, 1.47, 0.25), mat(Color(1, 0.9, 0.2), 2.0))
	return g
