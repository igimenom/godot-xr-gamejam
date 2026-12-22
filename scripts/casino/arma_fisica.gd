class_name ArmaFisica
extends RigidBody3D
## Arma con física (VR). Solo se coge por la EMPUÑADURA (el origen del modelo).
## Las armas largas tienen además una empuñadura DELANTERA para la segunda mano.
## Estados: free (física, en el suelo), held (en la mano), holster (en una funda), display (flotando
## recién comprada, esperando a que la cojas).

const GROUP := "arma_fisica"

var id := ""
var state := "free"
var model: Node3D
var hand: XRController3D
var second: XRController3D
var fore_local := Vector3.ZERO
var two_hand := false
var armed := false
var fuse := 0.0
var slot := ""
var silencer: MeshInstance3D


static func make(weapon_id: String) -> ArmaFisica:
	var a := ArmaFisica.new()
	a.setup(weapon_id)
	return a


func setup(weapon_id: String) -> void:
	id = weapon_id
	add_to_group(GROUP)
	var d: Dictionary = Weapons.DATA[id]
	var length: float = d["len"]
	collision_layer = 1 << 10
	collision_mask = 1
	mass = clampf(length * 3.0, 0.4, 4.0)
	continuous_cd = true
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	model = Weapons.model(id)
	add_child(model)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.07, 0.13, maxf(length, 0.12))
	cs.shape = bs
	cs.position = Vector3(0, 0, -length / 2.0 + 0.05)
	add_child(cs)
	two_hand = length >= 0.5 and d["type"] == "gun"
	fore_local = Vector3(0, 0.01, -length * 0.55)
	# Marca visual de las empuñaduras (aro dorado tenue)
	var ring := B.cyl(self, 0.035, 0.035, 0.01, Vector3(0, -0.07, 0.01), B.unlit(Color(1, 0.85, 0.3), 0.35), 12)
	ring.name = "grip_mark"
	if two_hand:
		var r2 := B.cyl(self, 0.03, 0.03, 0.01, fore_local + Vector3(0, -0.05, 0), B.unlit(Color(0.4, 0.8, 1.0), 0.35), 12)
		r2.name = "fore_mark"
	if Game.weapons and Game.weapons.silenced.get(id, false):
		add_silencer()


func add_silencer() -> void:
	if silencer:
		return
	var mz := model.get_node_or_null("muzzle")
	if mz == null:
		return
	silencer = B.cyl(model, 0.022, 0.022, 0.16, mz.position + Vector3(0, 0, -0.08), B.mat(Color(0.08, 0.08, 0.09), 0.0, 0.7, 0.3), 10)
	silencer.rotation.x = PI / 2
	mz.position.z -= 0.16


func grip_point() -> Vector3:
	return global_position


func fore_point() -> Vector3:
	return to_global(fore_local)


func muzzle() -> Vector3:
	var mz := model.get_node_or_null("muzzle")
	return mz.global_position if mz else global_position


func forward() -> Vector3:
	return -global_basis.z.normalized()


func hold(ctrl: XRController3D) -> void:
	if state == "holster" and Game.holsters:
		Game.holsters.vr_take(self)
	if get_parent() != Game.weapons:
		reparent(Game.weapons, true)
	state = "held"
	hand = ctrl
	freeze = true
	slot = ""
	_set_solid(false)


func release(vel: Vector3, ang := Vector3.ZERO) -> void:
	state = "free"
	hand = null
	second = null
	freeze = false
	_set_solid(true)
	linear_velocity = vel
	angular_velocity = ang


func park(anchor: Node3D, s: String) -> void:
	state = "holster"
	hand = null
	second = null
	freeze = true
	slot = s
	_set_solid(false)
	reparent(anchor, false)
	transform = Transform3D.IDENTITY


func display_at(xf: Transform3D) -> void:
	state = "display"
	freeze = true
	_set_solid(false)
	global_transform = xf


## En la mano, en la funda o flotando NO choca con nada: si no, el cuerpo del jugador de XR Tools
## (máscara 1023, incluye esta capa) se choca con su propia arma y la mano/el jugador tiemblan y se empujan.
func _set_solid(on: bool) -> void:
	# Capa 11: fuera de la máscara del jugador, así un arma soltada a tus pies no te empuja
	collision_layer = (1 << 10) if on else 0
	collision_mask = 1 if on else 0


func _physics_process(dt: float) -> void:
	if armed:
		fuse -= dt
		if fuse <= 0.0:
			armed = false
			Game.weapons.explode_grenade(self)
	# Nunca atraviesa el suelo (algunos suelos solo son una malla): se queda encima
	if state == "free" and global_position.y < 0.03:
		global_position.y = 0.05
		if linear_velocity.y < 0.0:
			linear_velocity = Vector3(linear_velocity.x * 0.5, 0.0, linear_velocity.z * 0.5)
