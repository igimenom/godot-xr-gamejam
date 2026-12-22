class_name Contracts
extends Node
## Encargos del MAFIOSO (junto a la consola PARTIDA, al inicio): te pide que mates a una persona
## concreta del Strip. El objetivo va vestido distinto (traje dorado y sombrero rojo) y lleva una
## marca roja encima que se ve a través de las paredes. Si muere, cobras.

const REWARD := [800, 2000]
const COOLDOWN := 20.0

var info: Dictionary
var npcs: Npcs
var target = null
var reward := 0
var completed := 0
var _cd := 0.0
var _marker: Label3D


func _ready() -> void:
	Game.set_meta("contracts", self)
	var spot: Node3D = info.get("contractor_spot")
	if spot:
		Btn3D.make(spot, Vector3(0.5, 0.06, 0.25), Vector3(0, 1.04, 0), "ENCARGO", Color(0.6, 0.05, 0.05), accept,
			"Mafioso: «Tengo un trabajito para ti...» (aceptar un encargo)")


func accept() -> void:
	if target != null:
		Game.say("Mafioso: «Aún no has hecho el último trabajo. Busca la marca roja»")
		return
	if _cd > 0.0:
		Game.say("Mafioso: «Vuelve dentro de un rato, ahora no tengo nada»")
		return
	var pool: Array = []
	for p in npcs.peds:
		if not p["static"] and not p["dead"] and not p["dealer"] and p["mug"] == "" and not p["held"]:
			pool.append(p)
	if pool.is_empty():
		Game.say("Mafioso: «Ahora mismo no hay nadie a quien liquidar»")
		return
	var p: Dictionary = pool.pick_random()
	_mark(p)
	target = p
	reward = randi_range(REWARD[0], REWARD[1])
	Sfx.play("deny", 0.7)
	Game.say("Mafioso: «Liquida al del TRAJE DORADO y sombrero rojo (marca roja). Te pago $%d. Discreción...»" % reward)


## Viste al objetivo de forma única y le pone la marca encima.
func _mark(p: Dictionary) -> void:
	var old: Node3D = p["g"]
	var fresh := People.make("objetivo")
	old.get_parent().add_child(fresh)
	fresh.transform = old.transform
	p["g"] = fresh
	p["cls"] = "objetivo"
	p["female"] = fresh.get_meta("female", false)
	p["frozen"] = false
	old.queue_free()
	_marker = B.label(fresh, "▼ OBJETIVO", Vector3(0, 2.25, 0), 72, Color(1, 0.15, 0.1), 0.006, 10)
	_marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_marker.no_depth_test = true
	_marker.render_priority = 120


func _process(dt: float) -> void:
	if Game.in_menu:
		return
	_cd -= dt
	if target == null:
		return
	if target["dead"]:
		Game.add_money(reward)
		completed += 1
		Sfx.play("bigwin")
		Game.say("Encargo cumplido: +$%d. Mafioso: «Buen trabajo. Vuelve cuando quieras»" % reward)
		if is_instance_valid(_marker):
			_marker.queue_free()
		target = null
		_cd = COOLDOWN
	elif not npcs.peds.has(target) and not is_instance_valid(target["g"]):
		# Ha desaparecido de otra forma: se cancela
		target = null
