class_name Painter
extends Control
## Dibuja con _draw() dentro de un SubViewport para generar texturas (tapete, ruleta, cartas, rodillos).

var fn: Callable


func _draw() -> void:
	if fn.is_valid():
		fn.call(self)


## Crea un SubViewport que se renderiza una vez. Usa get_texture() como textura.
static func make(parent: Node, size: Vector2i, fn: Callable, transparent := false) -> SubViewport:
	var vp := SubViewport.new()
	vp.size = size
	vp.transparent_bg = transparent
	vp.disable_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var p := Painter.new()
	p.fn = fn
	p.size = Vector2(size)
	vp.add_child(p)
	parent.add_child(vp)
	return vp


static func redraw(vp: SubViewport) -> void:
	(vp.get_child(0) as Painter).queue_redraw()
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE


static func text(ci: CanvasItem, t: String, center: Vector2, size: int, col: Color) -> void:
	var f: Font = Game.font
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	ci.draw_string(f, center + Vector2(-w / 2.0, size * 0.35), t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


static func ellipse(ci: CanvasItem, c: Vector2, r: Vector2, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	ci.draw_colored_polygon(pts, col)


static func poly(ci: CanvasItem, c: Vector2, s: float, pts: Array, col: Color) -> void:
	var out := PackedVector2Array()
	for p in pts:
		out.append(c + Vector2(p[0], p[1]) * s)
	ci.draw_colored_polygon(out, col)


## Palos dibujados con formas (no dependen de que la fuente tenga ♠♥♦♣). 0♠ 1♥ 2♦ 3♣
static func suit(ci: CanvasItem, s: int, c: Vector2, sz: float) -> void:
	var col := Color(0.8, 0.05, 0.1) if (s == 1 or s == 2) else Color(0.08, 0.08, 0.1)
	match s:
		0:
			ci.draw_circle(c + Vector2(-0.25, 0.1) * sz, 0.27 * sz, col)
			ci.draw_circle(c + Vector2(0.25, 0.1) * sz, 0.27 * sz, col)
			poly(ci, c, sz, [[-0.51, 0.05], [0.51, 0.05], [0.0, -0.6]], col)
			poly(ci, c, sz, [[0.0, 0.1], [-0.18, 0.6], [0.18, 0.6]], col)
		1:
			ci.draw_circle(c + Vector2(-0.25, -0.12) * sz, 0.27 * sz, col)
			ci.draw_circle(c + Vector2(0.25, -0.12) * sz, 0.27 * sz, col)
			poly(ci, c, sz, [[-0.51, -0.05], [0.51, -0.05], [0.0, 0.6]], col)
		2:
			poly(ci, c, sz, [[0.0, -0.6], [0.42, 0.0], [0.0, 0.6], [-0.42, 0.0]], col)
		_:
			ci.draw_circle(c + Vector2(0.0, -0.28) * sz, 0.23 * sz, col)
			ci.draw_circle(c + Vector2(-0.27, 0.08) * sz, 0.23 * sz, col)
			ci.draw_circle(c + Vector2(0.27, 0.08) * sz, 0.23 * sz, col)
			poly(ci, c, sz, [[0.0, -0.05], [-0.18, 0.6], [0.18, 0.6]], col)
