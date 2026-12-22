class_name Traffic
extends Node3D
## Tráfico en un circuito cerrado: los coches entran al Strip desde una curva (calle lateral),
## bajan por el carril derecho, dan la vuelta en la rotonda de la fuente (sin llegar al Palacio),
## suben y salen por la otra curva. Frenan ante el jugador y ante el coche de delante.
<<<<<<< HEAD
## Los coches son sólidos (no se pueden atravesar) y si te atropellan te desmayas.
## Tienen vida: a tiros o con explosivos arden y EXPLOTAN; el resto los esquiva hasta que retiran
## la chatarra (40 s) y llega un coche nuevo.
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2

const LANE_W := 7.0
const RING_C := Vector3(0, 0, -34)
const RING_R := 7.5
<<<<<<< HEAD
const CAR_HP := 120.0
const WRECK_TIME := 40.0
const COLORS := [Color(0.9, 0.1, 0.1), Color(1, 0.8, 0.0), Color(0.1, 0.5, 1), Color(0.1, 0.8, 0.4), Color(1, 0.3, 0.8), Color(0.95, 0.95, 0.95), Color(0.15, 0.15, 0.15), Color(1, 0.85, 0.2), Color(0.5, 0.2, 0.7)]
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2

var curve := Curve3D.new()
var length := 0.0
var cars := []
<<<<<<< HEAD
var faints := 0
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
var _hit_cd := 0.0


func _ready() -> void:
<<<<<<< HEAD
	Game.traffic = self
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	var pts := _points()
	for p in pts:
		curve.add_point(p)
	curve.add_point(pts[0])
	curve.bake_interval = 0.5
	length = curve.get_baked_length()
	var path := Path3D.new()
	path.curve = curve
	add_child(path)
	_road(pts)
<<<<<<< HEAD
	for i in COLORS.size():
=======
	var cols := [Color(0.9, 0.1, 0.1), Color(1, 0.8, 0.0), Color(0.1, 0.5, 1), Color(0.1, 0.8, 0.4), Color(1, 0.3, 0.8), Color(0.95, 0.95, 0.95), Color(0.15, 0.15, 0.15), Color(1, 0.85, 0.2), Color(0.5, 0.2, 0.7)]
	for i in cols.size():
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
		var f := PathFollow3D.new()
		f.rotation_mode = PathFollow3D.ROTATION_ORIENTED
		f.loop = true
		path.add_child(f)
<<<<<<< HEAD
		f.progress = length * i / COLORS.size()
		var car := {"f": f, "speed": 8.0, "cruise": randf_range(10.0, 13.0), "honk": 0.0, "hp": CAR_HP, "wreck": false, "wreck_t": 0.0, "burn": 0.0, "i": i}
		_build(car)
		cars.append(car)


## Carrocería, ruido de motor y colisión sólida (se mueve con el coche).
func _build(car: Dictionary) -> void:
	var f: PathFollow3D = car["f"]
	var i: int = car["i"]
	var model := B.car(COLORS[i] if not car["wreck"] else Color(0.08, 0.07, 0.06), i == 1 or i == 7)
	f.add_child(model)
	car["model"] = model
	var snd := AudioStreamPlayer3D.new()
	snd.stream = Sfx.loop("engine")
	snd.unit_size = 4.0
	snd.max_distance = 40.0
	snd.volume_db = -8.0
	snd.autoplay = true
	f.add_child(snd)
	car["snd"] = snd
	var body := AnimatableBody3D.new()
	body.collision_layer = 2
	body.collision_mask = 0
	body.sync_to_physics = false
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(2.0, 1.4, 4.4)
	cs.shape = bs
	cs.position = Vector3(0, 0.75, 0)
	body.add_child(cs)
	f.add_child(body)
	body.set_meta("car", car)
	car["body"] = body
=======
		f.progress = length * i / cols.size()
		var model := B.car(cols[i], i == 1 or i == 7)
		f.add_child(model)
		var snd := AudioStreamPlayer3D.new()
		snd.stream = Sfx.loop("engine")
		snd.unit_size = 4.0
		snd.max_distance = 40.0
		snd.volume_db = -8.0
		snd.autoplay = true
		f.add_child(snd)
		cars.append({"f": f, "speed": 8.0, "cruise": randf_range(10.0, 13.0), "honk": 0.0, "snd": snd})
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2


func _line(pts: PackedVector3Array, a: Vector3, b: Vector3) -> void:
	var n := maxi(1, int(a.distance_to(b) / 2.0))
	for i in n:
		pts.append(a.lerp(b, float(i) / n))


func _bez(pts: PackedVector3Array, a: Vector3, ta: Vector3, b: Vector3, tb: Vector3, k := -1.0) -> void:
	if k < 0.0:
		k = a.distance_to(b) / 3.0
	var p1 := a + ta * k
	var p2 := b - tb * k
	var n := maxi(6, int(a.distance_to(b) / 1.2))
	for i in n:
		var t := float(i) / n
		var u := 1.0 - t
		pts.append(a * u * u * u + p1 * 3.0 * u * u * t + p2 * 3.0 * u * t * t + b * t * t * t)


func _ring(th: float) -> Vector3:
	return RING_C + Vector3(cos(th), 0, sin(th)) * RING_R


func _ring_tan(th: float) -> Vector3:
	return Vector3(sin(th), 0, -cos(th))


func _points() -> PackedVector3Array:
	var pts := PackedVector3Array()
	var a0 := deg_to_rad(-10.0)
	var a1 := deg_to_rad(-170.0)
	_line(pts, Vector3(6, 0, 48), Vector3(6, 0, -24))
	_bez(pts, Vector3(6, 0, -24), Vector3(0, 0, -1), _ring(a0), _ring_tan(a0))
	var steps := 24
	for i in steps:
		var th := lerpf(a0, a1, float(i) / steps)
		pts.append(_ring(th))
	_bez(pts, _ring(a1), _ring_tan(a1), Vector3(-6, 0, -24), Vector3(0, 0, 1))
	_line(pts, Vector3(-6, 0, -24), Vector3(-6, 0, 48))
	_bez(pts, Vector3(-6, 0, 48), Vector3(0, 0, 1), Vector3(-22, 0, 62), Vector3(-1, 0, 0))
	_line(pts, Vector3(-22, 0, 62), Vector3(-78, 0, 62))
	_bez(pts, Vector3(-78, 0, 62), Vector3(-1, 0, 0), Vector3(-70, 0, 84), Vector3(1, 0, 0), 10.0)
	_line(pts, Vector3(-70, 0, 84), Vector3(70, 0, 84))
	_bez(pts, Vector3(70, 0, 84), Vector3(1, 0, 0), Vector3(78, 0, 62), Vector3(-1, 0, 0), 10.0)
	_line(pts, Vector3(78, 0, 62), Vector3(22, 0, 62))
	_bez(pts, Vector3(22, 0, 62), Vector3(-1, 0, 0), Vector3(6, 0, 48), Vector3(0, 0, -1))
	return pts


## Cinta de asfalto que sigue el recorrido (curvas y rotonda incluidas).
func _road(pts: PackedVector3Array) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := pts.size()
	for i in n:
		var a := pts[i]
		var b := pts[(i + 1) % n]
		var ta := (pts[(i + 1) % n] - pts[(i - 1 + n) % n]).normalized()
		var tb := (pts[(i + 2) % n] - pts[i]).normalized()
		var la := ta.cross(Vector3.UP) * (LANE_W / 2.0)
		var lb := tb.cross(Vector3.UP) * (LANE_W / 2.0)
		var y := Vector3(0, 0.025, 0)
		for v in [a + la + y, b + lb + y, b - lb + y, a + la + y, b - lb + y, a - la + y]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
<<<<<<< HEAD
	var m := B.tex("suelo_baldosas", Color(0.22, 0.22, 0.27), 0.15, 0.85)
	mi.material_override = m.duplicate()
=======
	mi.material_override = B.mat(Color(0.16, 0.16, 0.2), 0.0, 0.1, 0.8)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	mi.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
	add_child(mi)


<<<<<<< HEAD
# ---------------------------------------------------------------- daños

func damage_car(car: Dictionary, amount: float, wtype: String) -> void:
	if car["wreck"]:
		return
	var k := 2.0 if wtype == "boom" else (0.3 if wtype == "punch" or wtype == "melee" else 1.0)
	car["hp"] -= amount * k
	Game.weapons._spark(car["f"].global_position + Vector3(randf_range(-0.8, 0.8), 1.0, randf_range(-1.5, 1.5)), Color(1, 0.9, 0.5))
	if car["hp"] <= CAR_HP * 0.4 and car["burn"] <= 0.0:
		car["burn"] = 4.0
		_fire_fx(car)
		Game.say("¡El coche está ardiendo! Va a explotar")
	if car["hp"] <= 0.0:
		_explode_car(car)


func _fire_fx(car: Dictionary) -> void:
	var ps := CPUParticles3D.new()
	ps.amount = 30
	ps.lifetime = 0.8
	ps.direction = Vector3.UP
	ps.spread = 25.0
	ps.initial_velocity_min = 1.0
	ps.initial_velocity_max = 2.5
	ps.gravity = Vector3(0, 1, 0)
	var sm := SphereMesh.new()
	sm.radius = 0.12
	sm.height = 0.24
	sm.material = B.unlit(Color(1, 0.45, 0.1), 0.8)
	ps.mesh = sm
	ps.position = Vector3(0, 1.0, -1.4)
	car["model"].add_child(ps)
	car["fire"] = ps


func _explode_car(car: Dictionary) -> void:
	car["wreck"] = true
	car["wreck_t"] = WRECK_TIME
	car["speed"] = 0.0
	car["snd"].stop()
	var at: Vector3 = car["f"].global_position + Vector3(0, 0.8, 0)
	Game.weapons.explode(at, 1.4, 6.5)
	car["model"].queue_free()
	var wreck := B.car(Color(0.07, 0.06, 0.05))
	wreck.position.y = -0.15
	wreck.rotation.z = randf_range(-0.15, 0.15)
	car["f"].add_child(wreck)
	car["model"] = wreck
	_fire_fx(car)
	if Game.npcs:
		Game.npcs.crime(2, "¡Has hecho explotar un coche!")


func _restore_car(car: Dictionary) -> void:
	car["model"].queue_free()
	car["body"].queue_free()
	car["snd"].queue_free()
	car["wreck"] = false
	car["hp"] = CAR_HP
	car["burn"] = 0.0
	car["i"] = (car["i"] + 3) % COLORS.size()
	_build(car)


## Atropello: te desmayas unos segundos y despiertas en la acera.
func _run_over(car: Dictionary, push: Vector3) -> void:
	_hit_cd = 4.0
	faints += 1
	var p = Game.player
	p.teleport(p.global_position + push, p.yaw)
	Game.add_money(-25)
	Game.hurt(25.0, car["f"].global_position, false)
	Sfx.play("hit")
	if Game.effects:
		Game.effects.faint("¡Te ha atropellado un coche! Te desmayas...", "Te despiertas en la acera, dolorido. Hospital: -$25")


=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
func _physics_process(dt: float) -> void:
	_hit_cd -= dt
	var player = Game.player
	for c in cars:
		var f: PathFollow3D = c["f"]
<<<<<<< HEAD
		if c["wreck"]:
			c["wreck_t"] -= dt
			if c["wreck_t"] <= 0.0:
				_restore_car(c)
			continue
		if c["burn"] > 0.0:
			c["burn"] -= dt
			if c["burn"] <= 0.0:
				_explode_car(c)
				continue
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
		var target: float = c["cruise"]
		var p0 := curve.sample_baked(f.progress)
		var t0 := (curve.sample_baked(fmod(f.progress + 1.0, length)) - p0).normalized()
		var t1 := (curve.sample_baked(fmod(f.progress + 9.0, length)) - curve.sample_baked(fmod(f.progress + 8.0, length))).normalized()
		if t0.dot(t1) < 0.95:
			target = 6.0
		for o in cars:
			if o == c:
				continue
			var gap := fposmod(o["f"].progress - f.progress, length)
			if gap < 12.0:
<<<<<<< HEAD
				# Esquiva despacio la chatarra
				var stop := 6.0 if not o["wreck"] else 3.0
				target = minf(target, maxf(1.5 if o["wreck"] else 0.0, (gap - stop) * 1.5))
=======
				target = minf(target, maxf(0.0, (gap - 6.0) * 1.5))
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
		if player and not Game.in_menu:
			var lp := f.to_local(player.global_position)
			if lp.z < -1.5 and lp.z > -11.0 and absf(lp.x) < 1.8 and lp.y < 1.5:
				target = 0.0
				c["honk"] -= dt
				if c["honk"] <= 0.0:
					Sfx.play("horn", randf_range(0.9, 1.1))
					c["honk"] = 2.5
<<<<<<< HEAD
			if absf(lp.x) < 1.25 and absf(lp.z) < 2.4 and lp.y < 1.4 and c["speed"] > 2.5 and _hit_cd <= 0.0:
				_run_over(c, f.global_basis.x * (1.0 if lp.x >= 0.0 else -1.0) * 3.0)
=======
			if absf(lp.x) < 1.15 and absf(lp.z) < 2.3 and lp.y < 1.4 and c["speed"] > 2.5 and _hit_cd <= 0.0:
				_hit_cd = 2.0
				var push := f.global_basis.x * (1.0 if lp.x >= 0.0 else -1.0) * 3.0
				player.teleport(player.global_position + push, player.yaw)
				Game.add_money(-25)
				Sfx.play("hit")
				Game.say("¡Te atropella un coche! Hospital: -$25")
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
		var acc := 14.0 if target < c["speed"] else 4.0
		c["speed"] = move_toward(c["speed"], target, acc * dt)
		f.progress += c["speed"] * dt
		c["snd"].pitch_scale = 0.6 + c["speed"] / 20.0
