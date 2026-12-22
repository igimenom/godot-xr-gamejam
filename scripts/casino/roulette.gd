class_name Roulette
extends Node3D
## Ruleta europea. Apuntas a una casilla del tapete y pulsas para poner la ficha elegida.
## Plenos 35:1, docenas y columnas 2:1, sencillas 1:1. DESHACER, LIMPIAR y REPETIR.

const ORDER := [0, 32, 15, 19, 4, 21, 2, 25, 17, 34, 6, 27, 13, 36, 11, 30, 8, 23, 10, 5, 24, 16, 33, 1, 20, 14, 31, 9, 22, 18, 29, 7, 28, 12, 35, 3, 26]
const RED := [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36]
const C := 0.22
const BX := -1.45
const BZ := 0.05
const WHEEL := Vector3(0.9, 0.0, -0.85)

static var _board_vp: SubViewport
static var _wheel_vp: SubViewport

var chips := [5, 25, 100]
var chip_i := 0
var max_total := 1000
var bets := []
var last_bets := []
var spinning := false
var history := []
var wheel: Node3D
var ball: MeshInstance3D
var guide: MeshInstance3D
var marker: MeshInstance3D
var status: Label3D
var cells := []
var chip_btn: Btn3D
var _t := 0.0
var _spin := {}


func _init(chip_values := [5, 25, 100], mx := 1000) -> void:
	chips = chip_values
	max_total = mx


<<<<<<< HEAD
var _board_lines := []


## Marcador de los últimos números (como en los casinos de verdad), junto a la rueda.
func _build_board(top: float) -> void:
	var b := Node3D.new()
	b.position = Vector3(2.05, top, -1.3)
	add_child(b)
	B.cyl(b, 0.03, 0.03, 1.1, Vector3(0, 0.55, 0), B.mat(Color(0.2, 0.2, 0.22), 0.0, 0.8, 0.3), 8)
	B.box(b, Vector3(0.36, 1.05, 0.06), Vector3(0, 1.55, 0), B.mat(Color(0.03, 0.03, 0.05), 0.0, 0.2, 0.5))
	B.label(b, "ÚLTIMOS", Vector3(0, 2.0, 0.04), 40, Color(1, 0.85, 0.4), 0.0025, 4)
	for i in 10:
		var l := B.label(b, "", Vector3(0, 1.88 - i * 0.085, 0.04), 52 if i == 0 else 40, Color.WHITE, 0.0025, 4)
		_board_lines.append(l)


func _update_board() -> void:
	for i in _board_lines.size():
		var l: Label3D = _board_lines[i]
		if i >= history.size():
			l.text = ""
			continue
		var n: int = history[i]
		l.text = str(n)
		l.modulate = Color(0.2, 1, 0.4) if n == 0 else (Color(1, 0.25, 0.25) if red(n) else Color(0.85, 0.85, 0.9))
		# Rojos a la izquierda, negros a la derecha, verde en el centro
		l.position.x = 0.0 if n == 0 else (-0.08 if red(n) else 0.08)


=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
static func red(n: int) -> bool:
	return RED.has(n)


func _ready() -> void:
<<<<<<< HEAD
	add_to_group("juego")
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	var top := Table.build(self, 4.4, 2.8, Color(0.04, 0.32, 0.14), "RULETA", "Fichas $%d-$%d · Máx $%d en mesa" % [chips[0], chips[-1], max_total])
	if _board_vp == null:
		_board_vp = Painter.make(Game, Vector2i(1400, 460), _draw_board)
		_wheel_vp = Painter.make(Game, Vector2i(512, 512), _draw_wheel, true)
	var board := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(14 * C, 4.6 * C)
	board.mesh = pm
	var bm := StandardMaterial3D.new()
	bm.albedo_texture = _board_vp.get_texture()
	bm.roughness = 0.9
	board.material_override = bm
	board.position = Vector3(BX + 7 * C, top + 0.003, BZ + 2.3 * C)
	add_child(board)
	B.cyl(self, 0.62, 0.66, 0.12, WHEEL + Vector3(0, top + 0.06, 0), B.mat(Color(0.3, 0.15, 0.05), 0.0, 0.3, 0.4), 32)
	B.cyl(self, 0.56, 0.56, 0.02, WHEEL + Vector3(0, top + 0.12, 0), B.mat(Color(0.7, 0.55, 0.3), 0.0, 0.7, 0.3), 32)
	wheel = Node3D.new()
	wheel.position = WHEEL + Vector3(0, top + 0.135, 0)
	add_child(wheel)
	var disc := MeshInstance3D.new()
	var dm := PlaneMesh.new()
	dm.size = Vector2(0.92, 0.92)
	disc.mesh = dm
	var wm := StandardMaterial3D.new()
	wm.albedo_texture = _wheel_vp.get_texture()
	wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	wm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	disc.material_override = wm
	wheel.add_child(disc)
	B.cyl(wheel, 0.02, 0.06, 0.08, Vector3(0, 0.04, 0), B.mat(Color(0.85, 0.7, 0.3), 0.3, 0.9, 0.2), 12)
	ball = B.sphere(self, 0.018, WHEEL + Vector3(0.5, top + 0.15, 0), B.mat(Color(1, 1, 1), 0.4))
	guide = B.box(self, Vector3(C, 0.004, C), Vector3.ZERO, B.unlit(Color(1, 0.9, 0.2), 0.45))
	guide.visible = false
<<<<<<< HEAD
	# Marcador del número ganador: un "dolly" de cristal (no parece una ficha)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.85, 0.95, 1.0, 0.45)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.metallic = 0.6
	glass.roughness = 0.05
	glass.emission_enabled = true
	glass.emission = Color(0.6, 0.8, 1.0)
	glass.emission_energy_multiplier = 0.6
	marker = B.cyl(self, 0.012, 0.045, 0.09, Vector3.ZERO, glass, 12)
	marker.visible = false
	_build_board(top)
=======
	marker = B.cyl(self, 0.05, 0.05, 0.05, Vector3.ZERO, B.mat(Color(1, 1, 1), 0.5), 12)
	marker.visible = false
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	status = B.label(self, "Haz tus apuestas", Vector3(0, 1.5, -1.1), 48, Color(1, 1, 1), 0.003, 8)
	_make_cells(top)
	var btns := Table.buttons(self, 1.3, [
		[-1.6, "", Color(0.15, 0.3, 0.75), _next_chip],
		[-0.9, "DESHACER", Color(0.45, 0.35, 0.1), _undo, "Quitar la última ficha"],
		[-0.2, "LIMPIAR", Color(0.5, 0.25, 0.1), _clear, "Recuperar todas las fichas"],
		[0.5, "REPETIR", Color(0.4, 0.2, 0.5), _repeat, "Repetir las apuestas anteriores"],
		[1.3, "GIRAR", Color(0.1, 0.55, 0.25), _go, "¡No va más!"],
	])
	chip_btn = btns[0]
	_update_chip()


func _cell_pos(col: float, row: float, w: float, h: float) -> Vector3:
	return Vector3(BX + (col + w / 2.0) * C, 0.0, BZ + (row + h / 2.0) * C)


func _make_cells(top: float) -> void:
	_cell(_cell_pos(0, 0, 1, 3), Vector2(1, 3), "n", 0, "Pleno al 0 (35 a 1)", top)
	for n in range(1, 37):
		var col := (n - 1) / 3
		var row := 2 - (n - 1) % 3
		_cell(_cell_pos(1 + col, row, 1, 1), Vector2(1, 1), "n", n, "Pleno al %d (35 a 1)" % n, top)
	for row in 3:
		_cell(_cell_pos(13, row, 1, 1), Vector2(1, 1), "col", 3 - row, "Columna %d (2 a 1)" % (3 - row), top)
	for k in 3:
		_cell(_cell_pos(1 + k * 4, 3, 4, 0.8), Vector2(4, 0.8), "doc", k + 1, "Docena %d (2 a 1)" % (k + 1), top)
	var outs := [["lo", "1-18"], ["ev", "PAR"], ["rd", "ROJO"], ["bk", "NEGRO"], ["od", "IMPAR"], ["hi", "19-36"]]
	for k in 6:
		_cell(_cell_pos(1 + k * 2, 3.8, 2, 0.8), Vector2(2, 0.8), outs[k][0], 0, "%s (1 a 1)" % outs[k][1], top)


func _cell(pos: Vector3, size: Vector2, kind: String, val: int, hint: String, top: float) -> void:
	pos.y = top + 0.01
	var b := Btn3D.make(self, Vector3(size.x * C * 0.95, 0.01, size.y * C * 0.95), pos, "", Color.TRANSPARENT, func() -> void: _bet(kind, val, pos), hint)
	b.set_meta("size", size)
	b.set_meta("count", 0)
	cells.append(b)


func _next_chip() -> void:
	chip_i = (chip_i + 1) % chips.size()
	_update_chip()


func _update_chip() -> void:
	chip_btn.set_text("FICHA $%d" % chips[chip_i])


func _total() -> int:
	var t := 0
	for b in bets:
		t += b["a"]
	return t


func _bet(kind: String, val: int, pos: Vector3) -> void:
	if spinning:
		return
	var a: int = chips[chip_i]
	if _total() + a > max_total:
		Game.say("Máximo en mesa: $%d" % max_total)
		Sfx.play("deny")
		return
	if not Game.pay(a):
		return
	var same := 0
	for b in bets:
		if b["pos"] == pos:
			same += 1
	var chip := B.cyl(self, 0.035, 0.035, 0.008, pos + Vector3(0, 0.004 + same * 0.009, 0), B.mat(Table.CHIP_COLORS.get(a, Color(0.2, 0.4, 0.9)), 0.2), 12)
	bets.append({"k": kind, "v": val, "a": a, "pos": pos, "node": chip})
	Sfx.play("chip")
	status.text = "En mesa: $%d" % _total()


func _undo() -> void:
	if spinning or bets.is_empty():
		return
	var b: Dictionary = bets.pop_back()
	Game.add_money(b["a"])
	b["node"].queue_free()
	status.text = "En mesa: $%d" % _total()


func _clear(refund := true) -> void:
	for b in bets:
		if refund:
			Game.add_money(b["a"])
		b["node"].queue_free()
	bets.clear()
	status.text = "Haz tus apuestas"


func _repeat() -> void:
	if spinning or last_bets.is_empty():
		return
	_clear()
	var need := 0
	for b in last_bets:
		need += b["a"]
	if Game.money < need:
		Game.say("Necesitas $%d para repetir" % need)
		return
	var keep := chip_i
	for b in last_bets:
		chip_i = chips.find(b["a"])
		if chip_i >= 0:
			_bet(b["k"], b["v"], b["pos"])
	chip_i = keep


func _go() -> void:
	if spinning:
		return
	if bets.is_empty():
		Game.say("Pon alguna ficha en el tapete")
		Sfx.play("deny")
		return
	spinning = true
	marker.visible = false
	last_bets = []
	for b in bets:
		last_bets.append({"k": b["k"], "v": b["v"], "a": b["a"], "pos": b["pos"]})
	status.text = "No va más..."
	Sfx.play("whoosh")
	var k := randi() % 37
	var T := 6.0
	var w0 := wheel.rotation.y
	var v := 4.0
	var w_end := w0 + v * T / 2.0
	var a_k := TAU * k / 37.0
	var b0 := randf() * TAU
	var base := a_k - w_end
	var b_end := base - TAU * ceilf((b0 - base) / TAU) - TAU * 4.0
	_spin = {"t": 0.0, "T": T, "w0": w0, "v": v, "b0": b0, "b_end": b_end, "k": k, "last_tick": -1}


func _process(dt: float) -> void:
	_t += dt
	_update_guide()
	if _spin.is_empty():
		wheel.rotation.y += dt * 0.15
		return
	var s := _spin
	s["t"] += dt
	var T: float = s["T"]
	var t: float = minf(s["t"], T)
	wheel.rotation.y = s["w0"] + s["v"] * (t - t * t / (2.0 * T))
	var u := t / T
	var e := 1.0 - pow(1.0 - u, 3.0)
	var b: float = lerpf(s["b0"], s["b_end"], e)
	var r := 0.4
	var y := 0.16
	if u > 0.6:
		var q := (u - 0.6) / 0.4
		r = lerpf(0.4, 0.3, q) + 0.015 * absf(sin(q * 30.0)) * (1.0 - q)
		y = 0.155 - 0.01 * q
		var tick := int(b / (TAU / 37.0))
		if tick != s["last_tick"]:
			s["last_tick"] = tick
			Sfx.play("tick", 1.0 + randf() * 0.2)
	ball.position = WHEEL + Vector3(r * cos(b), 0.89 + 0.135 + 0.018 + (y - 0.155), r * sin(b))
	if s["t"] >= T:
		_resolve(ORDER[s["k"]])
		_spin = {}


func _resolve(n: int) -> void:
	spinning = false
	var win := 0
	for b in bets:
		var k: String = b["k"]
		var v: int = b["v"]
		var a: int = b["a"]
		var hit := false
		var mult := 1
		match k:
			"n":
				hit = v == n
				mult = 35
			"col":
				hit = n > 0 and ((n - 1) % 3) + 1 == v
				mult = 2
			"doc":
				hit = n > 0 and (n - 1) / 12 + 1 == v
				mult = 2
			"rd": hit = n > 0 and red(n)
			"bk": hit = n > 0 and not red(n)
			"ev": hit = n > 0 and n % 2 == 0
			"od": hit = n % 2 == 1
			"lo": hit = n >= 1 and n <= 18
			"hi": hit = n >= 19
		if hit:
			win += a * (mult + 1)
	var spent := _total()
	_clear(false)
	Game.add_money(win)
	history.push_front(n)
<<<<<<< HEAD
	if history.size() > 10:
		history.pop_back()
	_update_board()
=======
	if history.size() > 8:
		history.pop_back()
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	var col := "VERDE" if n == 0 else ("ROJO" if red(n) else "NEGRO")
	status.text = "Sale el %d %s · %s\nÚltimos: %s" % [n, col, ("¡Ganas $%d!" % win) if win > 0 else "Pierdes $%d" % spent, " ".join(history.map(func(x): return str(x)))]
	Game.say("Ruleta: sale el %d %s%s" % [n, col, (" · +$%d" % win) if win > 0 else ""])
	Sfx.play("win" if win > 0 else "lose")
	var mp := _cell_pos(0, 0, 1, 3) if n == 0 else _cell_pos(1 + (n - 1) / 3, 2 - (n - 1) % 3, 1, 1)
<<<<<<< HEAD
	marker.position = mp + Vector3(0, 0.945, 0)
=======
	marker.position = mp + Vector3(0, 0.92, 0)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	marker.visible = true


func _update_guide() -> void:
	var h = Game.hover
	if h != null and is_instance_valid(h) and cells.has(h) and not spinning:
		var sz: Vector2 = h.get_meta("size")
		guide.visible = true
		guide.position = h.position + Vector3(0, 0.003, 0)
		guide.scale = Vector3(sz.x, 1, sz.y)
	else:
		guide.visible = false


static func _draw_board(ci: CanvasItem) -> void:
	var px := 100.0
	ci.draw_rect(Rect2(0, 0, 1400, 460), Color(0.04, 0.32, 0.14))
	var cell := func(col: float, row: float, w: float, h: float, txt: String, fill: Color) -> void:
		var r := Rect2(col * px + 3, row * px + 3, w * px - 6, h * px - 6)
		ci.draw_rect(r, fill)
		ci.draw_rect(r, Color(1, 1, 1, 0.8), false, 2.0)
		Painter.text(ci, txt, r.get_center(), 40, Color(1, 1, 1))
	cell.call(0, 0, 1, 3, "0", Color(0.05, 0.5, 0.2))
	for n in range(1, 37):
		cell.call(1 + (n - 1) / 3, 2 - (n - 1) % 3, 1, 1, str(n), Color(0.75, 0.05, 0.1) if red(n) else Color(0.08, 0.08, 0.08))
	for row in 3:
		cell.call(13, row, 1, 1, "2:1", Color(0.05, 0.4, 0.18))
	for k in 3:
		cell.call(1 + k * 4, 3, 4, 0.8, ["1ª 12", "2ª 12", "3ª 12"][k], Color(0.05, 0.4, 0.18))
	var outs := ["1-18", "PAR", "ROJO", "NEGRO", "IMPAR", "19-36"]
	for k in 6:
		var f := Color(0.75, 0.05, 0.1) if k == 2 else (Color(0.08, 0.08, 0.08) if k == 3 else Color(0.05, 0.4, 0.18))
		cell.call(1 + k * 2, 3.8, 2, 0.8, outs[k], f)


static func _draw_wheel(ci: CanvasItem) -> void:
	var c := Vector2(256, 256)
	ci.draw_circle(c, 250, Color(0.35, 0.18, 0.06))
	var seg := TAU / 37.0
	for k in 37:
		var n: int = ORDER[k]
		var col := Color(0.05, 0.5, 0.2) if n == 0 else (Color(0.75, 0.05, 0.1) if red(n) else Color(0.08, 0.08, 0.08))
		var a0 := k * seg - seg / 2.0
		var pts := PackedVector2Array([c + Vector2(cos(a0), sin(a0)) * 140, c + Vector2(cos(a0), sin(a0)) * 236, c + Vector2(cos(a0 + seg), sin(a0 + seg)) * 236, c + Vector2(cos(a0 + seg), sin(a0 + seg)) * 140])
		ci.draw_colored_polygon(pts, col)
		ci.draw_set_transform(c + Vector2(cos(k * seg), sin(k * seg)) * 212, k * seg + PI / 2.0, Vector2.ONE)
		Painter.text(ci, str(n), Vector2.ZERO, 22, Color(1, 1, 1))
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	ci.draw_circle(c, 140, Color(0.55, 0.4, 0.2))
	ci.draw_circle(c, 60, Color(0.75, 0.6, 0.3))
