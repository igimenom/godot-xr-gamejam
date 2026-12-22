class_name Gore
extends RefCounted
## Sangre y desmembramiento de los muñecos (B.human): los brazos, las piernas y la cabeza
## se convierten en piezas con física que salen despedidas. Todo se borra con el cadáver.

## Grupo de las extremidades sueltas: se pueden coger con la mano y comérselas.
const LIMB_GROUP := "extremidad"
static var _blood: StandardMaterial3D


static func blood_mat() -> StandardMaterial3D:
	if _blood == null:
		_blood = StandardMaterial3D.new()
		_blood.albedo_color = Color(0.45, 0.0, 0.02)
		_blood.roughness = 0.2
		_blood.metallic = 0.2
	return _blood


## Charco en el suelo bajo un cuerpo. Se añade a 'trash' para borrarlo después.
static func puddle(world: Node3D, at: Vector3, trash: Array, size := 0.7) -> void:
	var p := B.cyl(world, size, size, 0.01, Vector3.ZERO, blood_mat(), 16)
	p.global_position = Vector3(at.x, 0.012, at.z)
	p.scale = Vector3(0.2, 1, 0.2)
	var tw := p.create_tween()
	tw.tween_property(p, "scale", Vector3(1, 1, 1.3), 2.5)
	trash.append(p)


static func spray(world: Node3D, at: Vector3, dir: Vector3, amount := 24) -> void:
	var ps := CPUParticles3D.new()
	ps.one_shot = true
	ps.emitting = true
	ps.amount = amount
	ps.lifetime = 0.7
	ps.explosiveness = 0.9
	ps.direction = (dir + Vector3(0, 0.6, 0)).normalized()
	ps.spread = 50.0
	ps.initial_velocity_min = 1.5
	ps.initial_velocity_max = 4.0
	ps.gravity = Vector3(0, -9.8, 0)
	var sm := SphereMesh.new()
	sm.radius = 0.025
	sm.height = 0.05
	sm.radial_segments = 6
	sm.rings = 3
	sm.material = blood_mat()
	ps.mesh = sm
	world.add_child(ps)
	ps.global_position = at
	ps.finished.connect(ps.queue_free)


## Separa cabeza, brazos y piernas del muñeco 'g'. Devuelve las piezas (RigidBody3D).
static func dismember(g: Node3D, world: Node3D, dir: Vector3, trash: Array) -> void:
	if g.get_meta("dismembered", false):
		return
	g.set_meta("dismembered", true)
	var parts := []
	for a in g.get_meta("arms"):
		parts.append([a, Vector3(0.12, 0.6, 0.12), Vector3(0, -0.28, 0)])
	for l in g.get_meta("legs"):
		parts.append([l, Vector3(0.16, 0.82, 0.17), Vector3(0, -0.41, 0)])
	var head_parts: Array = g.get_meta("head", [])
	for part in parts:
		_detach([part[0]], part[1], part[2], world, dir, trash)
	if head_parts.size() > 0:
		_detach(head_parts, Vector3(0.3, 0.3, 0.3), Vector3.ZERO, world, dir * 1.3, trash, head_parts[0].global_position)
	spray(world, g.global_position + Vector3(0, 0.3, 0), dir, 40)
	Sfx.play("splat")


## Arranca UNA parte (brazo, pierna o cabeza). Devuelve la pieza con física.
static func rip(g: Node3D, part: Node3D, world: Node3D, dir: Vector3, trash: Array) -> RigidBody3D:
	var size := Vector3(0.3, 0.3, 0.3)
	var offset := Vector3.ZERO
	var origin := Vector3.INF
	if g.get_meta("arms", []).has(part):
		size = Vector3(0.12, 0.6, 0.12)
		offset = Vector3(0, -0.28, 0)
	elif g.get_meta("legs", []).has(part):
		size = Vector3(0.16, 0.82, 0.17)
		offset = Vector3(0, -0.41, 0)
	else:
		origin = part.global_position
	var rb := _detach([part], size, offset, world, dir, trash, origin)
	spray(world, part.global_position, dir, 30)
	puddle(world, g.global_position, trash, 0.4)
	Sfx.play("splat")
	return rb


static func _detach(nodes: Array, size: Vector3, offset: Vector3, world: Node3D, dir: Vector3, trash: Array, origin := Vector3.INF) -> RigidBody3D:
	var rb := RigidBody3D.new()
	rb.collision_layer = 0
	rb.collision_mask = 1
	rb.mass = 3.0
	rb.add_to_group(LIMB_GROUP)
	world.add_child(rb)
	rb.global_transform = nodes[0].global_transform if origin == Vector3.INF else Transform3D(Basis(), origin)
	for n in nodes:
		n.reparent(rb, true)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.position = offset
	rb.add_child(cs)
	var kick := (dir.normalized() * randf_range(2.0, 4.0) + Vector3(randf_range(-1.5, 1.5), randf_range(2.0, 4.0), randf_range(-1.5, 1.5)))
	rb.apply_central_impulse(kick * rb.mass)
	rb.apply_torque_impulse(Vector3(randf_range(-2, 2), randf_range(-2, 2), randf_range(-2, 2)))
	trash.append(rb)
	return rb
