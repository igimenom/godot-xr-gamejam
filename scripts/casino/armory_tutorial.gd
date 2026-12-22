class_name ArmoryTutorial
extends Node3D
## Pizarra de la Armería que enseña TODO sobre las armas, paso a paso, y marca los pasos hechos:
## comprar, coger por la empuñadura, dos manos, disparar a una diana, recargar, guardar en la cadera
## o la espalda, sacarla, silenciador y atracos.

const STEPS := [
	["compra", "1. Compra un arma en la pared (apunta y pulsa)"],
	["coger", "2. Cógela por la EMPUÑADURA (aro dorado) con el grip"],
	["diana", "3. Dispara a una diana de la galería (gatillo)"],
	["recargar", "4. Recarga con B (o se recarga sola al vaciarla)"],
	["guardar", "5. Guárdala: suéltala junto a la cadera derecha (cortas) o sobre el hombro derecho (largas)"],
	["sacar", "6. Sácala agarrándola ahí con el grip"],
	["", "Largas: agárralas también por delante (aro azul) con la otra mano o fallarás mucho"],
	["", "Silenciador ($300, al fondo de la pared): la policía casi no oye tus disparos"],
	["", "Granada: gatillo para quitar la anilla y suelta el grip para lanzarla"],
	["", "Atracos: apunta a un cajero sin parar. Planea el golpe en la sala del fondo"],
]
const STEPS_PC := [
	["compra", "1. Compra un arma en la pared (apunta y clic)"],
	["coger", "2. La tienes en la mano"],
	["diana", "3. Dispara a una diana de la galería (clic)"],
	["recargar", "4. Recarga con Q"],
	["guardar", "5. Guárdala con G (va a la cadera o la espalda según su tamaño)"],
	["sacar", "6. Sácala con 1-4"],
	["", "Silenciador ($300, al fondo de la pared): la policía casi no oye tus disparos"],
	["", "Atracos: con un arma en la mano, mira al cajero sin parar"],
]

var done := {}
var label: Label3D


func _ready() -> void:
	Game.tutorial_armory = self
	B.box(self, Vector3(2.4, 1.9, 0.06), Vector3(0, 1.75, 0), B.mat(Color(0.08, 0.12, 0.08), 0.0, 0.1, 0.9))
	B.box(self, Vector3(2.5, 0.06, 0.1), Vector3(0, 2.72, 0), B.tex("madera", Color(0.6, 0.4, 0.25), 1.0, 0.8))
	B.box(self, Vector3(0.08, 0.8, 0.08), Vector3(-1.0, 0.4, 0), B.mat(Color(0.3, 0.2, 0.1)))
	B.box(self, Vector3(0.08, 0.8, 0.08), Vector3(1.0, 0.4, 0), B.mat(Color(0.3, 0.2, 0.1)))
	B.label(self, "ESCUELA DE TIRO", Vector3(0, 2.55, 0.04), 64, Color(1, 0.85, 0.4), 0.0035, 6)
	label = B.label(self, "", Vector3(0, 1.62, 0.04), 30, Color(0.95, 1, 0.95), 0.0021, 4)
	label.width = 1050.0
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_refresh()


func event(id: String) -> void:
	if done.get(id, false):
		return
	done[id] = true
	Sfx.play("ding", 1.3)
	_refresh()


func _refresh() -> void:
	var steps := STEPS_PC if (Game.player and not Game.player.xr) else STEPS
	var lines := []
	for s in steps:
		var mark := ""
		if s[0] != "":
			mark = "[✓] " if done.get(s[0], false) else "[  ] "
		else:
			mark = "• "
		lines.append(mark + s[1])
	label.text = "\n".join(lines)


func _process(_dt: float) -> void:
	# Detecta los pasos sin acoplarse a cada sistema
	if Game.weapons == null:
		return
	var holding := Game.held_is_weapon()
	if holding:
		event("compra")
		event("coger")
	if Game.weapons._reload_t > 0.0:
		event("recargar")
	if Game.holsters and Game.holsters.summary() != "":
		if done.get("coger", false):
			event("guardar")
		if holding and done.get("guardar", false):
			event("sacar")
