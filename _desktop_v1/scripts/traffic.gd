class_name Traffic
extends Node3D
## Tráfico en un circuito cerrado: los coches entran al Strip desde una curva (calle lateral),
## bajan por el carril derecho, dan la vuelta en la rotonda de la fuente (sin llegar al Palacio),
## suben y salen por la otra curva. Frenan ante el jugador y ante el coche de delante.

const LANE_W := 7.0
const RING_C := Vector3(0, 0, -34)
const RING_R := 7.5

var curve := Curve3D.new()
var length := 0.0
var cars := []
var _hit_cd := 0.0


func _ready() -> void:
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
	var cols := [Color(0.9, 0.1, 0.1), Color(1, 0.8, 0.0), Color(0.1, 0.5, 1), Color(0.1, 0.8, 0.4), Color(1, 0.3, 0.8), Color(0.95, 0.95, 0.95), Color(0.15, 0.15, 0.15), Color(1, 0.85, 0.2), Color(0.5, 0.2, 0.7)]
	for i in cols.size():
		var f := PathFollow3D.new()
		f.rotation_mode = PathFollow3D.ROTATION_ORIENTED
		f.loop = true
		path.add_child(f)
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
	mi.material_override = B.mat(Color(0.16, 0.16, 0.2), 0.0, 0.1, 0.8)
	mi.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
	add_child(mi)


func _physics_process(dt: float) -> void:
	_hit_cd -= dt
	var player: Node3D = Game.player
	for c in cars:
		var f: PathFollow3D = c["f"]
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
				target = minf(target, maxf(0.0, (gap - 6.0) * 1.5))
		if player and not Game.in_menu:
			var lp := f.to_local(player.global_position)
			if lp.z < -1.5 and lp.z > -11.0 and absf(lp.x) < 1.8 and lp.y < 1.5:
				target = 0.0
				c["honk"] -= dt
				if c["honk"] <= 0.0:
					Sfx.play("horn", randf_range(0.9, 1.1))
					c["honk"] = 2.5
			if absf(lp.x) < 1.15 and absf(lp.z) < 2.3 and lp.y < 1.4 and c["speed"] > 2.5 and _hit_cd <= 0.0:
				_hit_cd = 2.0
				var push := f.global_basis.x * (1.0 if lp.x >= 0.0 else -1.0) * 3.0
				player.teleport(player.global_position + push, player.yaw)
				Game.add_money(-25)
				Sfx.play("hit")
				Game.say("¡Te atropella un coche! Hospital: -$25")
		var acc := 14.0 if target < c["speed"] else 4.0
		c["speed"] = move_toward(c["speed"], target, acc * dt)
		f.progress += c["speed"] * dt
		c["snd"].pitch_scale = 0.6 + c["speed"] / 20.0
