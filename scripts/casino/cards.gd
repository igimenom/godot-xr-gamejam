class_name Cards
extends RefCounted
## Baraja, cartas 3D (atlas dibujado una vez) y evaluador rápido de manos de póker.
## Carta = {"r": 2..14 (14 = As), "s": 0..3}

const RANK := ["", "", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K", "A"]
const RANK_PL := ["", "", "doses", "treses", "cuatros", "cincos", "seises", "sietes", "ochos", "nueves", "dieces", "jotas", "damas", "reyes", "ases"]
const CAT := ["Carta alta", "Pareja", "Doble pareja", "Trío", "Escalera", "Color", "Full", "Póker", "Escalera de color"]
const W := 0.11
const H := 0.155

static var _atlas: SubViewport
static var _back: SubViewport
static var _face_mats := {}
static var _back_mat: StandardMaterial3D
static var _plane: PlaneMesh


static func deck(n := 1) -> Array:
	var d := []
	for k in n:
		for s in 4:
			for r in range(2, 15):
				d.append({"r": r, "s": s})
	d.shuffle()
	return d


static func _ensure() -> void:
	if _atlas != null:
		return
	_atlas = Painter.make(Game, Vector2i(13 * 128, 4 * 180), _draw_atlas)
	_back = Painter.make(Game, Vector2i(128, 180), _draw_back)
	_plane = PlaneMesh.new()
	_plane.size = Vector2(W, H)
	_back_mat = StandardMaterial3D.new()
	_back_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_back_mat.albedo_texture = _back.get_texture()


static func _draw_atlas(ci: CanvasItem) -> void:
	for s in 4:
		for r in range(2, 15):
			var o := Vector2((r - 2) * 128, s * 180)
			ci.draw_rect(Rect2(o + Vector2(2, 2), Vector2(124, 176)), Color(0.98, 0.98, 0.96))
			ci.draw_rect(Rect2(o + Vector2(2, 2), Vector2(124, 176)), Color(0.6, 0.6, 0.6), false, 2.0)
			var col := Color(0.8, 0.05, 0.1) if (s == 1 or s == 2) else Color(0.08, 0.08, 0.1)
			Painter.text(ci, RANK[r], o + Vector2(26, 28), 34, col)
			Painter.suit(ci, s, o + Vector2(26, 62), 22.0)
			if r >= 11 and r <= 13:
				ci.draw_rect(Rect2(o + Vector2(34, 46), Vector2(60, 90)), Color(0.95, 0.85, 0.4))
				ci.draw_rect(Rect2(o + Vector2(34, 46), Vector2(60, 90)), col, false, 3.0)
				Painter.text(ci, RANK[r], o + Vector2(64, 88), 48, col)
			else:
				Painter.suit(ci, s, o + Vector2(64, 110), 70.0)


static func _draw_back(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, 0, 128, 180), Color(0.1, 0.18, 0.55))
	for i in range(-180, 180, 14):
		ci.draw_line(Vector2(i, 0), Vector2(i + 180, 180), Color(0.25, 0.35, 0.8), 3.0)
	ci.draw_rect(Rect2(6, 6, 116, 168), Color(0.95, 0.8, 0.3), false, 4.0)


static func face_mat(c: Dictionary) -> StandardMaterial3D:
	_ensure()
	var key := "%d_%d" % [c["r"], c["s"]]
	if not _face_mats.has(key):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_texture = _atlas.get_texture()
		m.uv1_scale = Vector3(1.0 / 13.0, 0.25, 1.0)
		m.uv1_offset = Vector3((c["r"] - 2) / 13.0, c["s"] * 0.25, 0.0)
		_face_mats[key] = m
	return _face_mats[key]


## Nodo carta. face_up=false la deja boca abajo (rotation.z = PI); flip() la gira.
static func make(c: Dictionary, face_up := true) -> Node3D:
	_ensure()
	var n := Node3D.new()
	var f := MeshInstance3D.new()
	f.mesh = _plane
	f.material_override = face_mat(c)
	f.position.y = 0.0008
	n.add_child(f)
	var b := MeshInstance3D.new()
	b.mesh = _plane
	b.material_override = _back_mat
	b.rotation.z = PI
	b.position.y = -0.0008
	n.add_child(b)
	if not face_up:
		n.rotation.z = PI
	return n


static func flip(n: Node3D) -> void:
	var tw := n.create_tween()
	tw.tween_property(n, "position:y", n.position.y + 0.06, 0.12)
	tw.parallel().tween_property(n, "rotation:z", 0.0, 0.25)
	tw.tween_property(n, "position:y", n.position.y, 0.1)


## Valor de blackjack: [total, es_blando]
static func bj_value(hand: Array) -> Array:
	var t := 0
	var aces := 0
	for c in hand:
		var r: int = c["r"]
		if r == 14:
			t += 11
			aces += 1
		else:
			t += mini(10, r)
	while t > 21 and aces > 0:
		t -= 10
		aces -= 1
	return [t, aces > 0]


# ---------- Evaluador de póker (5 a 7 cartas) ----------

static func _straight_high(m: int) -> int:
	if m & (1 << 14):
		m |= 1 << 1
	for hi in range(14, 4, -1):
		if ((m >> (hi - 4)) & 0x1F) == 0x1F:
			return hi
	return 0


static func _pack(cat: int, ks: Array) -> int:
	var v := cat << 20
	var sh := 16
	for k in ks:
		if sh < 0:
			break
		v |= int(k) << sh
		sh -= 4
	return v


## Devuelve una puntuación comparable: mayor = mejor mano.
static func eval(cards: Array) -> int:
	var cnt := PackedInt32Array()
	cnt.resize(15)
	var smask := [0, 0, 0, 0]
	var scnt := [0, 0, 0, 0]
	var mask := 0
	for c in cards:
		var r: int = c["r"]
		var s: int = c["s"]
		cnt[r] += 1
		mask |= 1 << r
		smask[s] |= 1 << r
		scnt[s] += 1
	for s in 4:
		if scnt[s] >= 5:
			var sf := _straight_high(smask[s])
			if sf > 0:
				return _pack(8, [sf])
			var ks := []
			for r in range(14, 1, -1):
				if smask[s] & (1 << r):
					ks.append(r)
			return _pack(5, ks.slice(0, 5))
	var quads := []
	var trips := []
	var pairs := []
	var singles := []
	for r in range(14, 1, -1):
		match cnt[r]:
			4: quads.append(r)
			3: trips.append(r)
			2: pairs.append(r)
			1: singles.append(r)
	if quads.size() > 0:
		var rest: Array = trips + pairs + singles
		rest.sort()
		return _pack(7, [quads[0], rest.back() if rest.size() > 0 else 0])
	if trips.size() > 0 and (trips.size() > 1 or pairs.size() > 0):
		var p: int = pairs[0] if pairs.size() > 0 else 0
		if trips.size() > 1:
			p = maxi(p, trips[1])
		return _pack(6, [trips[0], p])
	var st := _straight_high(mask)
	if st > 0:
		return _pack(4, [st])
	if trips.size() > 0:
		return _pack(3, [trips[0]] + singles.slice(0, 2))
	if pairs.size() >= 2:
		var k: int = singles[0] if singles.size() > 0 else 0
		if pairs.size() > 2:
			k = maxi(k, pairs[2])
		return _pack(2, [pairs[0], pairs[1], k])
	if pairs.size() == 1:
		return _pack(1, [pairs[0]] + singles.slice(0, 3))
	return _pack(0, singles.slice(0, 5))


static func hand_name(score: int) -> String:
	var cat := score >> 20
	var r1 := (score >> 16) & 15
	var r2 := (score >> 12) & 15
	match cat:
		1: return "Pareja de " + RANK_PL[r1]
		2: return "Doble pareja (%s y %s)" % [RANK_PL[r1], RANK_PL[r2]]
		3: return "Trío de " + RANK_PL[r1]
		6: return "Full de %s con %s" % [RANK_PL[r1], RANK_PL[r2]]
		7: return "Póker de " + RANK_PL[r1]
		0: return "Carta alta (%s)" % RANK[r1]
	return CAT[cat]


## Probabilidad de ganar de 'hole' contra una mano aleatoria (Monte Carlo).
static func equity(hole: Array, board: Array, iters := 160) -> float:
	var known := {}
	for c in hole + board:
		known["%d_%d" % [c["r"], c["s"]]] = true
	var rest := []
	for s in 4:
		for r in range(2, 15):
			if not known.has("%d_%d" % [r, s]):
				rest.append({"r": r, "s": s})
	var need := 2 + (5 - board.size())
	var score := 0.0
	for it in iters:
		for i in need:
			var j := i + randi() % (rest.size() - i)
			var tmp = rest[i]
			rest[i] = rest[j]
			rest[j] = tmp
		var full_board: Array = board + rest.slice(2, need)
		var a := eval(hole + full_board)
		var b := eval(rest.slice(0, 2) + full_board)
		if a > b:
			score += 1.0
		elif a == b:
			score += 0.5
	return score / iters
