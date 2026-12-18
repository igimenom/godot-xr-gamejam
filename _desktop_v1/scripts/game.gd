extends Node
## Estado global: dinero, búsqueda policial, objeto en la mano, guardado y controles.

signal toast(text: String)
signal changed

const SAVE_PATH := "user://partida.json"
const STATION_SPAWN := Vector3(18.5, 0.0, 44.0)

var money := 200
var wanted := 0
var held_id := ""
var player: Node3D
var effects: Node
var hover: Object
var font: Font
var in_menu := true
var time := 0.0
var last_toast := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var sf := SystemFont.new()
	sf.font_names = PackedStringArray(["Georgia", "Segoe UI", "Roboto", "Noto Sans", "DejaVu Sans", "sans-serif"])
	sf.font_weight = 700
	font = sf
	_setup_input()


func _process(dt: float) -> void:
	if not in_menu:
		time += dt


func _setup_input() -> void:
	var map := {
		"move_forward": [KEY_W, KEY_UP], "move_back": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
		"sprint": [KEY_SHIFT], "jump": [KEY_SPACE], "interact": [KEY_E],
		"steal": [KEY_F], "bribe": [KEY_H], "consume": [KEY_Q], "drop": [KEY_G],
		"camera": [KEY_V], "menu": [KEY_ESCAPE],
	}
	for action in map:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for k in map[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = k
			InputMap.action_add_event(action, ev)


func add_money(v: int) -> void:
	money = maxi(0, money + v)
	changed.emit()


## Cobra v si hay fondos. Si no, avisa y devuelve false.
func pay(v: int) -> bool:
	if money < v:
		say("Necesitas $%d" % v)
		Sfx.play("deny")
		return false
	money -= v
	changed.emit()
	return true


func say(t: String) -> void:
	last_toast = t
	toast.emit(t)


func add_wanted(n: int) -> void:
	wanted = clampi(wanted + n, 0, 5)
	changed.emit()


func clear_wanted() -> void:
	wanted = 0
	changed.emit()


func held_is_illegal() -> bool:
	return held_id != "" and Shop.ITEMS[held_id]["illegal"]


func save_game() -> void:
	if player == null:
		return
	var p: Vector3 = player.global_position
	var d := {"money": money, "wanted": wanted, "pos": [p.x, p.y, p.z], "yaw": player.yaw}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		say("No se pudo guardar")
		return
	f.store_string(JSON.stringify(d))
	say("Partida guardada")


func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		say("No hay partida guardada")
		return false
	var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(d) != TYPE_DICTIONARY:
		say("Partida dañada")
		return false
	money = int(d.get("money", 200))
	wanted = int(d.get("wanted", 0))
	var pos: Array = d.get("pos", [-13.8, 0, 45])
	if player:
		player.teleport(Vector3(pos[0], pos[1], pos[2]), float(d.get("yaw", 0.0)))
	changed.emit()
	say("Partida cargada")
	return true
