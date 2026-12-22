class_name People
extends RefCounted
## Personajes low-poly con cara (ojos, boca, maquillaje), manos, zapatos y cuerpo de hombre o mujer
## (las mujeres con más pecho y cadera). Brazos, piernas y cabeza son nodos aparte (metas "arms",
## "legs", "head") para animarlos y desmembrarlos.
## make(clase) viste a cada tipo de gente según el sitio: turistas, ricos, punkis, fiesteros,
## ejecutivos, vagabundos, macarras, camareras, bailarinas, bailarines, porteros, crupieres...

const SKINS := [Color(0.95, 0.78, 0.64), Color(0.86, 0.66, 0.5), Color(0.7, 0.5, 0.36), Color(0.48, 0.32, 0.22), Color(0.98, 0.86, 0.76)]
const HAIRS := [Color(0.08, 0.05, 0.03), Color(0.35, 0.2, 0.08), Color(0.85, 0.7, 0.4), Color(0.6, 0.6, 0.6), Color(0.55, 0.15, 0.08)]
const BRIGHT := [Color(0.95, 0.2, 0.35), Color(0.15, 0.6, 0.95), Color(1, 0.8, 0.1), Color(0.2, 0.85, 0.5), Color(0.75, 0.3, 0.95), Color(1, 0.5, 0.1)]
const DARK := [Color(0.08, 0.08, 0.1), Color(0.15, 0.15, 0.2), Color(0.2, 0.12, 0.08), Color(0.1, 0.12, 0.18)]


static func _m(c: Color, e := 0.0, metal := 0.05, rough := 0.7) -> StandardMaterial3D:
	return B.mat(c, e, metal, rough)


## Cuerpo base. o: top, pants, hair, skin, female, curvy (0..2), makeup (0..2), hair_style, shoes,
## sleeves ("long", "short", "none"), legs ("pants", "shorts", "bare"), dress (Color o null),
## hat, glasses, extra ("camera", "briefcase", "chain", "bowtie", "badge", "beard", "tie").
static func body(o: Dictionary) -> Node3D:
	var g := Node3D.new()
	var f: bool = o.get("female", false)
	var curvy: float = o.get("curvy", 0.35 if f else 0.0)
	var bikini: bool = o.get("bikini", false)
	var shoulders: float = o.get("shoulders", 0.0)
	var skin: Color = o.get("skin", SKINS[0])
	var top: Color = o.get("top", Color(0.3, 0.3, 0.6))
	var pants: Color = o.get("pants", Color(0.15, 0.15, 0.25))
	var hair: Color = o.get("hair", HAIRS[0])
	var shoes: Color = o.get("shoes", Color(0.07, 0.07, 0.07))
	var sleeves: String = o.get("sleeves", "long")
	var legs_kind: String = o.get("legs", "pants")
	var sk := _m(skin, 0.0, 0.0, 0.55)
	var tm := _m(top)
	var pm := _m(pants)
	var extra: Array = o.get("extra", [])
	# Cadera y torso
	var hip_w := 0.36 + 0.06 * curvy
	if bikini:
		# Braguita del bikini y la cadera en piel
		B.box(g, Vector3(hip_w, 0.1, 0.22), Vector3(0, 0.88, 0), pm)
		B.box(g, Vector3(hip_w - 0.02, 0.1, 0.2), Vector3(0, 0.97, 0), sk)
		for s in [-1.0, 1.0]:
			B.box(g, Vector3(0.012, 0.012, 0.2), Vector3(s * (hip_w / 2.0 - 0.02), 0.96, 0.0), pm).rotation.z = s * 0.5
	else:
		B.box(g, Vector3(hip_w, 0.2, 0.22), Vector3(0, 0.92, 0), pm)
	if f:
		var torso := sk if bikini else tm
		B.box(g, Vector3(0.3, 0.22, 0.2), Vector3(0, 1.1, 0), torso)
		B.box(g, Vector3(0.36 + shoulders, 0.24, 0.22), Vector3(0, 1.32, 0), torso)
		var bust := 0.055 + 0.03 * curvy
		for s in [-1.0, 1.0]:
			var bm := B.sphere(g, bust, Vector3(s * 0.075, 1.31, 0.08 + 0.012 * curvy), tm)
			bm.scale = Vector3(1, 0.95, 0.85)
			var glute := B.sphere(g, 0.08 + 0.04 * curvy, Vector3(s * 0.085, 0.9, -0.05 - 0.015 * curvy), pm)
			glute.scale = Vector3(1, 1, 0.9)
		if bikini:
			# Tirantes y lazo del bikini, ombligo con piercing
			for s in [-1.0, 1.0]:
				B.box(g, Vector3(0.012, 0.13, 0.012), Vector3(s * 0.09, 1.43, 0.06), tm).rotation.z = -s * 0.35
			B.box(g, Vector3(0.36 + shoulders + 0.01, 0.02, 0.23), Vector3(0, 1.3, -0.005), tm)
			B.sphere(g, 0.008, Vector3(0, 1.02, 0.1), _m(skin.darkened(0.35)))
			B.sphere(g, 0.007, Vector3(0, 1.0, 0.105), _m(Color(1, 0.85, 0.3), 1.2, 1.0, 0.1))
	else:
		B.box(g, Vector3(0.44, 0.52, 0.25), Vector3(0, 1.21, 0), tm)
	B.cyl(g, 0.055, 0.06, 0.1, Vector3(0, 1.49, 0), sk, 8)
	if o.has("dress"):
		var dm := _m(o["dress"], 0.15, 0.2, 0.5)
		var skirt := B.cyl(g, 0.17, 0.27, 0.42, Vector3(0, 0.72, 0), dm, 12)
		skirt.name = "skirt"
	# Cabeza (un nodo, para que salga entera al desmembrar)
	var head := Node3D.new()
	head.name = "head"
	head.position = Vector3(0, 1.63, 0)
	g.add_child(head)
	B.sphere(head, 0.135, Vector3.ZERO, sk).scale = Vector3(0.95, 1.08, 1.0)
	var eye_w := _m(Color(0.97, 0.97, 0.97), 0.0, 0.0, 0.3)
	var makeup: float = o.get("makeup", 0.35 if f else 0.0)
	if o.get("jewelry", false):
		var gold := _m(Color(1, 0.82, 0.3), 1.0, 1.0, 0.15)
		for s in [-1.0, 1.0]:
			B.sphere(head, 0.014, Vector3(s * 0.13, -0.05, 0.0), gold)
		B.cyl(g, 0.06, 0.06, 0.02, Vector3(0, 1.5, 0), _m(o.get("shadow", Color(0.1, 0.1, 0.1)), 0.4, 0.3, 0.3), 10)
		# Pestañas largas
		for s in [-1.0, 1.0]:
			B.box(head, Vector3(0.055, 0.008, 0.02), Vector3(s * 0.047, 0.016, 0.14), _m(Color(0.02, 0.02, 0.02)))
	# Ojos: blanco, iris de color, pupila y brillo, bien por delante de la cara (antes el pelo
	# y las gafas los tapaban y se veía una franja negra)
	var iris := _m(o.get("eyes", [Color(0.35, 0.2, 0.08), Color(0.2, 0.45, 0.75), Color(0.25, 0.5, 0.25), Color(0.15, 0.1, 0.05)].pick_random()), 0.0, 0.0, 0.25)
	var black := _m(Color(0.02, 0.02, 0.02), 0.0, 0.0, 0.2)
	var shine := B.unlit(Color(1, 1, 1))
	for s in [-1.0, 1.0]:
		var ew := B.sphere(head, 0.025, Vector3(s * 0.047, 0.0, 0.124), eye_w)
		ew.scale = Vector3(1.15, 0.9, 0.6)
		var ir := B.sphere(head, 0.013, Vector3(s * 0.047, 0.0, 0.137), iris)
		ir.scale = Vector3(1, 1, 0.5)
		var pu := B.sphere(head, 0.006, Vector3(s * 0.047, 0.0, 0.1435), black)
		pu.scale = Vector3(1, 1, 0.5)
		B.sphere(head, 0.0025, Vector3(s * 0.047 + 0.004, 0.005, 0.1465), shine)
		B.box(head, Vector3(0.045, 0.008, 0.01), Vector3(s * 0.047, 0.036, 0.137), _m(hair.darkened(0.3)))
		if makeup > 0.0:
			var shadow := o.get("shadow", Color(0.55, 0.2, 0.6)) as Color
			B.box(head, Vector3(0.05, 0.01, 0.008), Vector3(s * 0.047, 0.022, 0.138), _m(shadow, 0.2 * makeup, 0.3, 0.3))
			if makeup > 0.8:
				var blush := B.sphere(head, 0.022, Vector3(s * 0.075, -0.03, 0.11), _m(Color(1, 0.5, 0.55), 0.1))
				blush.scale = Vector3(1, 0.6, 0.3)
	var lips := Color(0.8, 0.1, 0.2) if makeup > 0.0 else skin.darkened(0.25)
	B.box(head, Vector3(0.05 + 0.01 * makeup, 0.014 + 0.006 * makeup, 0.014), Vector3(0, -0.06, 0.128), _m(lips, 0.15 * makeup, 0.2, 0.3))
	B.box(head, Vector3(0.018, 0.03, 0.02), Vector3(0, -0.01, 0.14), _m(skin.darkened(0.08)))
	_hair(head, o.get("hair_style", "long" if f else "short"), hair)
	if "beard" in extra:
		B.box(head, Vector3(0.2, 0.08, 0.06), Vector3(0, -0.09, 0.1), _m(hair))
	if o.get("glasses", false):
		# Montura fina y cristales tintados que dejan ver los ojos
		var frame := _m(Color(0.05, 0.05, 0.05), 0.0, 0.8, 0.2)
		var lens := StandardMaterial3D.new()
		lens.albedo_color = Color(0.15, 0.2, 0.3, 0.35)
		lens.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		lens.metallic = 0.5
		lens.roughness = 0.1
		for s in [-1.0, 1.0]:
			B.box(head, Vector3(0.052, 0.034, 0.004), Vector3(s * 0.047, 0.0, 0.152), lens)
			B.box(head, Vector3(0.056, 0.005, 0.006), Vector3(s * 0.047, 0.019, 0.152), frame)
			B.box(head, Vector3(0.006, 0.006, 0.12), Vector3(s * 0.078, 0.012, 0.095), frame)
		B.box(head, Vector3(0.02, 0.005, 0.006), Vector3(0, 0.012, 0.152), frame)
	match o.get("hat", ""):
		"cap":
			B.box(head, Vector3(0.28, 0.07, 0.28), Vector3(0, 0.12, 0), _m(top))
			B.box(head, Vector3(0.22, 0.02, 0.12), Vector3(0, 0.09, 0.15), _m(top))
		"fedora":
			var hc := _m(o.get("hat_color", Color(0.1, 0.1, 0.1)))
			B.cyl(head, 0.2, 0.2, 0.015, Vector3(0, 0.1, 0), hc, 12)
			B.cyl(head, 0.11, 0.12, 0.1, Vector3(0, 0.16, 0), hc, 12)
		"police":
			B.box(head, Vector3(0.3, 0.09, 0.3), Vector3(0, 0.13, 0), _m(Color(0.05, 0.08, 0.2)))
			B.box(head, Vector3(0.22, 0.02, 0.1), Vector3(0, 0.09, 0.16), _m(Color(0.02, 0.02, 0.02)))
		"helmet":
			B.sphere(head, 0.165, Vector3(0, 0.03, -0.01), _m(o.get("helmet", Color(0.2, 0.25, 0.15)), 0.0, 0.3, 0.5), true)
	# Brazos
	var arms := []
	for s in [-1.0, 1.0]:
		var a := Node3D.new()
		a.position = Vector3(s * ((0.21 + shoulders / 2.0) if f else 0.25), 1.42, 0)
		g.add_child(a)
		var upper := tm if sleeves != "none" else sk
		var lower := tm if sleeves == "long" else sk
		B.box(a, Vector3(0.095 if f else 0.11, 0.32, 0.1), Vector3(0, -0.16, 0), upper)
		B.box(a, Vector3(0.085 if f else 0.095, 0.28, 0.09), Vector3(0, -0.45, 0), lower)
		B.sphere(a, 0.05, Vector3(0, -0.62, 0.01), sk)
		arms.append(a)
	if "briefcase" in extra:
		B.box(arms[1], Vector3(0.08, 0.28, 0.36), Vector3(0, -0.8, 0), _m(Color(0.25, 0.12, 0.05), 0.0, 0.2, 0.4))
	# Piernas
	var legs := []
	for s in [-1.0, 1.0]:
		var l := Node3D.new()
		l.position = Vector3(s * (0.1 + 0.015 * curvy), 0.86, 0)
		g.add_child(l)
		var thigh := pm if legs_kind == "pants" else (pm if legs_kind == "shorts" else sk)
		var shin := pm if legs_kind == "pants" else sk
		B.box(l, Vector3(0.15 + 0.02 * curvy, 0.42, 0.16), Vector3(0, -0.21, 0), thigh)
		B.box(l, Vector3(0.12, 0.42, 0.13), Vector3(0, -0.61, 0), shin)
		if f and o.get("heels", false):
			B.box(l, Vector3(0.09, 0.05, 0.2), Vector3(0, -0.83, 0.05), _m(shoes, 0.2, 0.6, 0.2))
			B.box(l, Vector3(0.025, 0.08, 0.025), Vector3(0, -0.86, -0.04), _m(shoes, 0.2, 0.6, 0.2))
		else:
			B.box(l, Vector3(0.13, 0.08, 0.25), Vector3(0, -0.84, 0.05), _m(shoes, 0.0, 0.2, 0.4))
		legs.append(l)
	# Complementos
	if "camera" in extra:
		# Cámara de fotos colgada (gris con objetivo y correa, no un bloque negro)
		var cz: float = 0.2 if f else 0.15
		B.box(g, Vector3(0.11, 0.07, 0.05), Vector3(0, 1.18, cz), _m(Color(0.55, 0.55, 0.58), 0.0, 0.6, 0.3))
		var lens_c := B.cyl(g, 0.022, 0.022, 0.04, Vector3(0, 1.18, cz + 0.04), _m(Color(0.15, 0.15, 0.17), 0.0, 0.5, 0.2), 10)
		lens_c.rotation.x = PI / 2
		for s in [-1.0, 1.0]:
			B.box(g, Vector3(0.012, 0.3, 0.012), Vector3(s * 0.06, 1.33, cz - 0.04), _m(Color(0.3, 0.2, 0.1))).rotation.x = -0.3
	if "chain" in extra:
		B.box(g, Vector3(0.2, 0.02, 0.02), Vector3(0, 1.4, 0.13), _m(Color(1, 0.8, 0.2), 0.6, 1.0, 0.2))
	if "bowtie" in extra:
		B.box(g, Vector3(0.1, 0.04, 0.02), Vector3(0, 1.43, 0.13), _m(Color(0.6, 0.0, 0.05)))
	if "tie" in extra:
		B.box(g, Vector3(0.05, 0.3, 0.02), Vector3(0, 1.28, 0.13), _m(o.get("tie_color", Color(0.6, 0.05, 0.1))))
	if "badge" in extra:
		B.box(g, Vector3(0.07, 0.07, 0.02), Vector3(0.12, 1.32, 0.13), _m(Color(1, 0.85, 0.3), 1.5, 0.9, 0.2))
	if "bulge" in extra:
		# Paquete marcado en el calzón (con ropa, nada explícito)
		var bl := B.sphere(g, 0.05, Vector3(0, 0.85, 0.1), pm)
		bl.scale = Vector3(0.9, 0.85, 0.65)
	if "vest" in extra:
		B.box(g, Vector3(0.45, 0.4, 0.27), Vector3(0, 1.22, 0), _m(o.get("vest_color", Color(0.1, 0.1, 0.1)), 0.0, 0.2, 0.6))
	g.set_meta("arms", arms)
	g.set_meta("legs", legs)
	g.set_meta("head", [head])
	g.set_meta("female", f)
	return g


static func _hair(head: Node3D, style: String, c: Color) -> void:
	var hm := _m(c, 0.0, 0.1, 0.6)
	match style:
		"bald":
			pass
		"mohawk":
			B.box(head, Vector3(0.05, 0.12, 0.26), Vector3(0, 0.15, -0.01), _m(c, 1.0))
		"bun":
			B.sphere(head, 0.145, Vector3(0, 0.048, -0.012), hm, true)
			B.sphere(head, 0.06, Vector3(0, 0.12, -0.1), hm)
		"long":
			B.sphere(head, 0.148, Vector3(0, 0.048, -0.014), hm, true)
			B.box(head, Vector3(0.28, 0.32, 0.08), Vector3(0, -0.1, -0.1), hm)
			for s in [-1.0, 1.0]:
				B.box(head, Vector3(0.05, 0.24, 0.1), Vector3(s * 0.125, -0.06, -0.02), hm)
		"curly":
			for k in 7:
				var a := TAU * k / 7.0
				B.sphere(head, 0.07, Vector3(cos(a) * 0.1, 0.1, sin(a) * 0.1 - 0.02), hm)
		_:
			B.sphere(head, 0.143, Vector3(0, 0.048, -0.014), hm, true)


## Viste a una persona según su clase. female = -1 al azar.
## Cuántas mujeres y hombres se han creado: cuando el sexo va al azar, se elige el que falta
## para que en el mapa haya más o menos los mismos.
static var _women := 0
static var _men := 0
const ALWAYS_MALE := ["bailarin", "mafioso", "portero", "cocinero", "camello", "swat", "soldado"]
const ALWAYS_FEMALE := ["camarera", "bailarina", "bailarina_trans"]


static func make(cls: String, female := -1) -> Node3D:
	var f: bool
	if female >= 0:
		f = female == 1
	elif ALWAYS_FEMALE.has(cls):
		f = true
	elif ALWAYS_MALE.has(cls):
		f = false
	elif _women + 1 < _men:
		f = true
	elif _men + 1 < _women:
		f = false
	else:
		f = randf() < 0.5
	if f:
		_women += 1
	else:
		_men += 1
	var o := {"female": f, "skin": SKINS.pick_random(), "hair": HAIRS.pick_random()}
	match cls:
		"turista":
			o.merge({"top": BRIGHT.pick_random(), "pants": Color(0.75, 0.68, 0.5), "sleeves": "short", "legs": "shorts", "hat": "cap" if randf() < 0.2 else "", "glasses": randf() < 0.3, "extra": ["camera"], "shoes": Color(0.9, 0.9, 0.9)}, true)
		"rico":
			if f:
				o.merge({"top": [Color(0.85, 0.7, 0.25), Color(0.5, 0.05, 0.15), Color(0.05, 0.05, 0.08)].pick_random(), "pants": Color(0.1, 0.1, 0.1), "dress": Color(0.85, 0.7, 0.25), "legs": "bare", "sleeves": "short", "heels": true, "makeup": 0.6, "hair_style": "bun", "extra": ["chain"]}, true)
				o["dress"] = o["top"]
			else:
				o.merge({"top": DARK.pick_random(), "pants": Color(0.08, 0.08, 0.1), "extra": ["tie"], "tie_color": BRIGHT.pick_random(), "hat": "fedora" if randf() < 0.3 else ""}, true)
		"punk":
			o.merge({"top": Color(0.06, 0.06, 0.06), "pants": Color(0.12, 0.12, 0.2), "hair_style": "mohawk", "hair": BRIGHT.pick_random(), "extra": ["chain"], "makeup": 1.2 if f else 0.0, "shadow": Color(0.05, 0.05, 0.05)}, true)
		"fiestero":
			# Ellas: vestido hasta la rodilla o vaqueros, maquillaje discreto
			var dressed: bool = f and randf() < 0.4
			o.merge({"top": BRIGHT.pick_random(), "pants": DARK.pick_random() if not f or randf() < 0.5 else Color(0.2, 0.3, 0.55), "sleeves": "short", "glasses": randf() < 0.5, "makeup": 0.6 if f else 0.0, "legs": "bare" if dressed else "pants", "dress": BRIGHT.pick_random() if dressed else null, "heels": dressed}, true)
			if o["dress"] == null:
				o.erase("dress")
		"ejecutivo":
			o.merge({"top": Color(0.3, 0.32, 0.36), "pants": Color(0.25, 0.26, 0.3), "extra": ["briefcase", "tie"], "tie_color": Color(0.1, 0.2, 0.5), "hair_style": "bun" if f else "short"}, true)
		"vagabundo":
			o.merge({"top": Color(0.35, 0.28, 0.18), "pants": Color(0.25, 0.22, 0.18), "hair_style": "curly", "extra": ["beard"] if not f else [], "makeup": 0.0}, true)
		"macarra":
			# Chándal llamativo (nada de azul marino: que no se confundan con la policía)
			o.merge({"top": [Color(0.5, 0.1, 0.55), Color(0.4, 0.05, 0.05), Color(0.05, 0.3, 0.1), Color(0.85, 0.85, 0.85)].pick_random(), "pants": Color(0.12, 0.12, 0.14), "hat": "cap" if randf() < 0.3 else "", "extra": ["chain"], "makeup": 0.3 if f else 0.0, "hair_style": "bun" if f else "short", "shoes": Color(0.95, 0.95, 0.95)}, true)
		"camarera":
			o.merge({"female": true, "top": Color(0.95, 0.95, 0.95), "pants": Color(0.08, 0.08, 0.08), "dress": Color(0.08, 0.08, 0.08), "legs": "bare", "sleeves": "short", "makeup": 0.5, "hair_style": "bun", "extra": ["bowtie"]}, true)
		"bailarina", "bailarina_trans":
			# Bikini brillante, tacones, joyas y mucho maquillaje (sin falda)
			var c: Color = [Color(0.95, 0.1, 0.45), Color(0.1, 0.85, 0.95), Color(1, 0.8, 0.1), Color(0.65, 0.1, 0.9), Color(0.9, 0.05, 0.05), Color(0.05, 0.05, 0.05)].pick_random()
			o.merge({"female": true, "curvy": 1.8, "bikini": true, "top": c, "pants": c, "legs": "bare", "sleeves": "none", "heels": true,
				"shoes": c.darkened(0.3), "makeup": 2.0, "shadow": c.lightened(0.2), "hair_style": "long", "jewelry": true}, true)
			o["hair"] = [Color(0.95, 0.85, 0.5), Color(0.08, 0.05, 0.03), Color(0.7, 0.1, 0.1), Color(0.9, 0.5, 0.75), Color(0.35, 0.2, 0.08)].pick_random()
			if cls == "bailarina_trans":
				# Chicas trans de la Sala Arcoíris: algo más altas y de hombros más anchos
				o.merge({"curvy": 1.4, "shoulders": 0.06, "height": 1.06}, true)
		"bailarin":
			o.merge({"female": false, "top": SKINS[1], "pants": BRIGHT.pick_random(), "sleeves": "none", "legs": "shorts", "extra": ["bowtie", "bulge"], "hair_style": "short"}, true)
			o["top"] = o["skin"]
		"objetivo":
			# El objetivo de un encargo: traje dorado, sombrero rojo, imposible de confundir
			o.merge({"top": Color(1, 0.78, 0.15), "pants": Color(0.95, 0.95, 0.95), "hat": "fedora", "hat_color": Color(0.85, 0.05, 0.05), "extra": ["chain", "tie"], "tie_color": Color(0.85, 0.05, 0.05), "glasses": true}, true)
		"mafioso":
			o.merge({"female": false, "top": Color(0.95, 0.95, 0.93), "pants": Color(0.95, 0.95, 0.93), "hat": "fedora", "glasses": true, "extra": ["chain", "tie"], "tie_color": Color(0.05, 0.05, 0.05), "hair_style": "short"}, true)
		"portero":
			o.merge({"female": false, "top": Color(0.04, 0.04, 0.05), "pants": Color(0.04, 0.04, 0.05), "glasses": true, "hair_style": "bald", "extra": ["tie"], "tie_color": Color(0.02, 0.02, 0.02)}, true)
		"crupier":
			o.merge({"top": Color(0.95, 0.95, 0.95), "pants": Color(0.08, 0.08, 0.08), "extra": ["vest", "bowtie"], "vest_color": Color(0.5, 0.05, 0.1), "hair_style": "bun" if f else "short", "makeup": 0.8 if f else 0.0}, true)
		"barman":
			o.merge({"top": Color(0.08, 0.08, 0.08), "pants": Color(0.08, 0.08, 0.08), "extra": ["vest", "bowtie"], "vest_color": Color(0.15, 0.15, 0.15)}, true)
		"cajero":
			o.merge({"top": Color(0.2, 0.3, 0.5), "pants": Color(0.1, 0.1, 0.15), "extra": ["tie", "badge"], "glasses": randf() < 0.5}, true)
		"cocinero":
			o.merge({"female": false, "top": Color(0.97, 0.97, 0.97), "pants": Color(0.2, 0.2, 0.25), "hat": "", "hair_style": "short"}, true)
		"camello":
			o.merge({"female": false, "top": Color(0.12, 0.12, 0.13), "pants": Color(0.1, 0.1, 0.12), "hat": "cap" if randf() < 0.5 else "", "glasses": true, "extra": ["chain"]}, true)
		"policia":
			o.merge({"female": f, "top": Color(0.1, 0.18, 0.45), "pants": Color(0.07, 0.09, 0.22), "hat": "police", "extra": ["badge"], "hair_style": "bun" if f else "short", "makeup": 0.3 if f else 0.0}, true)
		"swat":
			o.merge({"female": false, "top": Color(0.06, 0.06, 0.07), "pants": Color(0.06, 0.06, 0.07), "hat": "helmet", "helmet": Color(0.05, 0.05, 0.06), "glasses": true, "extra": ["vest"], "vest_color": Color(0.1, 0.1, 0.12)}, true)
		"soldado":
			o.merge({"female": false, "top": Color(0.25, 0.3, 0.18), "pants": Color(0.22, 0.26, 0.16), "hat": "helmet", "helmet": Color(0.2, 0.25, 0.15), "extra": ["vest"], "vest_color": Color(0.18, 0.22, 0.13), "shoes": Color(0.15, 0.1, 0.05)}, true)
		_:
			o.merge({"top": BRIGHT.pick_random(), "pants": DARK.pick_random()}, true)
	var g := body(o)
	var hs: float = o.get("height", 1.0)
	if hs != 1.0:
		g.scale = Vector3.ONE * hs
	g.set_meta("cls", cls)
	return g
