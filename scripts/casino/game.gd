extends Node
## Estado global: dinero, búsqueda policial, objeto en la mano, guardado y controles.

signal toast(text: String)
signal changed

const SAVE_PATH := "user://partida.json"
const STATION_SPAWN := Vector3(18.5, 0.0, 44.0)

var money := 200
var wanted := 0
var held_id := ""
var player
var effects: Node
<<<<<<< HEAD
var robo: Node
var weapons: Node
var holsters: Node
var hands: Node
var traffic: Node
var military: Node
var tutorial_armory: Node
var npcs: Node
## Vida del jugador (se regenera si no te dan en 5 s). A 0: hospital.
var health := 100.0
var _hurt_t := 0.0
var damage_flash := 0.0
## Alucinaciones: dinero falso que se ve en el HUD un rato.
var fake_money := 0
var fake_t := 0.0
var deaths := 0
var bills := 0
## Chaleco antibalas (0-100). Absorbe parte del daño de balas y explosiones.
var armor := 0.0
const ARMOR_ABSORB := 0.65
## Granadas en la bandolera del pecho (máx. 5).
var grenades := 0
const MAX_GRENADES := 5
## ¿El juego corre en unas gafas (Pico 4 / OpenXR activo)? Se decide al arrancar,
## antes de que la sesión VR tenga el foco, para no enseñar nunca cosas del PC en las gafas.
var vr_device := false

# ---------------------------------------------------------------- altura del jugador
## Altura real del jugador en metros (se guarda en user://ajustes.json).
## La usan las fundas, la bandolera de granadas, el cuerpo de XR Tools y la cámara del PC.
const SETTINGS_PATH := "user://ajustes.json"
const HEIGHT_MIN := 1.2
const HEIGHT_MAX := 2.2
var height := 1.75


## Altura de los ojos (unos 11 cm por debajo de la coronilla).
func eye_height() -> float:
	return height - 0.11


func set_height(h: float, quiet := false) -> void:
	height = clampf(snappedf(h, 0.01), HEIGHT_MIN, HEIGHT_MAX)
	_apply_height()
	_save_settings()
	if not quiet:
		say("Tu altura: %.2f m. Fundas, granadas y cuerpo ajustados" % height)


## Mide la altura con las gafas: ponte recto y mira al frente.
func measure_height() -> void:
	if player == null or not player.xr:
		say("Medir la altura solo funciona con las gafas puestas. Usa − y +")
		return
	var eye: float = player.cam.global_position.y - player.body.global_position.y
	if eye < 0.9:
		say("Ponte de pie y recto para medirte")
		return
	set_height(eye + 0.11)


func _apply_height() -> void:
	XRToolsUserSettings.player_height = height
	if player == null:
		return
	if player.xr:
		# El cuerpo de colisión de XR Tools se recalibra con la altura nueva
		player.body.player_calibrate_height = true
	else:
		player.cam.position.y = eye_height()


func _save_settings() -> void:
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"height": height}))


func load_settings() -> void:
	if FileAccess.file_exists(SETTINGS_PATH):
		var d = JSON.parse_string(FileAccess.get_file_as_string(SETTINGS_PATH))
		if typeof(d) == TYPE_DICTIONARY:
			height = clampf(float(d.get("height", height)), HEIGHT_MIN, HEIGHT_MAX)
	_apply_height()
## Bono diario: nombre del casino -> último día de juego en que se cobró.
var bonus_claimed := {}

## Reloj del juego: 1 hora de juego = 50 s reales, un día = 20 min. Empieza el día 1 a las 20:00.
const HOUR_SECONDS := 50.0
const START_HOUR := 20.0


func day() -> int:
	return int((time / HOUR_SECONDS + START_HOUR) / 24.0) + 1


func clock_text() -> String:
	var h := fmod(time / HOUR_SECONDS + START_HOUR, 24.0)
	return "Día %d · %02d:%02d" % [day(), int(h), int(fmod(h, 1.0) * 60.0)]


## Minutos reales que faltan para el día siguiente.
func minutes_to_next_day() -> int:
	var h := fmod(time / HOUR_SECONDS + START_HOUR, 24.0)
	return ceili((24.0 - h) * HOUR_SECONDS / 60.0)


var tutorial: Node
## Planes de atraco comprados (kind -> true), se gastan en el siguiente atraco de ese tipo.
var plans := {}


func buy_plan(kind: String, price: int) -> void:
	if plans.get(kind, false):
		say("Ya tienes el plan del %s preparado" % kind)
		return
	if not pay(price):
		return
	plans[kind] = true
	Sfx.play("coin")
	say("Plan del %s listo: el próximo atraco dará +50%% y la policía tardará más" % kind)


## Baile privado en un reservado del club.
func private_dance(booth: Dictionary) -> void:
	if booth["g"] != null and is_instance_valid(booth["g"]):
		say("Ya tienes un baile en marcha")
		return
	if not pay(booth["price"]):
		return
	Sfx.play("cash")
	var dn := People.make(booth["cls"], 1 if String(booth["cls"]).begins_with("bailarina") else 0)
	booth["node"].add_child(dn)
	dn.position = Vector3(0, 0, 0.6)
	booth["g"] = dn
	say("Baile privado durante 25 s · pulsa SENTARSE para verlo desde el sofá")
	get_tree().create_timer(25.0).timeout.connect(_end_dance.bind(booth, dn))


func _end_dance(booth: Dictionary, dn: Node3D) -> void:
	if is_instance_valid(dn):
		dn.queue_free()
	booth["g"] = null
	say("Se acaba el baile privado. «¡Vuelve pronto!»")


## Bono diario de un casino: se puede cobrar una vez por día de juego.
func claim_bonus(casino: String, amount: int) -> bool:
	if bonus_claimed.get(casino, 0) == day():
		Sfx.play("deny")
		say("Ya has cobrado el bono de hoy en %s. Vuelve mañana (en %d min)" % [casino, minutes_to_next_day()])
		return false
	bonus_claimed[casino] = day()
	add_money(amount)
	Sfx.play("bonus")
	say("¡Bono diario de %s: +$%d! (%s)" % [casino, amount, clock_text()])
	return true
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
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
<<<<<<< HEAD
		_hurt_t -= dt
		damage_flash = maxf(0.0, damage_flash - dt * 1.5)
		if _hurt_t <= 0.0 and health < 100.0:
			health = minf(100.0, health + dt * 8.0)
		if fake_t > 0.0:
			fake_t -= dt
			if fake_t <= 0.0:
				fake_money = 0


## Dinero que muestra el HUD (con alucinaciones puede ser falso un rato).
func shown_money() -> int:
	return money + (fake_money if fake_t > 0.0 else 0)


func hurt(amount: float, from := Vector3.INF, armor_ok := true) -> void:
	if in_menu or player == null:
		return
	# El chaleco se come el 65 % de balas y metralla hasta que se rompe
	if armor_ok and armor > 0.0:
		var absorbed := minf(amount * ARMOR_ABSORB, armor)
		armor -= absorbed
		amount -= absorbed
		if armor <= 0.0:
			armor = 0.0
			say("¡Tu chaleco antibalas está destrozado!")
	health -= amount
	_hurt_t = 5.0
	damage_flash = clampf(damage_flash + amount / 40.0, 0.0, 1.0)
	Sfx.play("hit", randf_range(1.2, 1.5), -6.0)
	if player.xr:
		player.lc.trigger_haptic_pulse("haptic", 0.0, 0.6, 0.1, 0.0)
		player.rc.trigger_haptic_pulse("haptic", 0.0, 0.6, 0.1, 0.0)
	if health <= 0.0:
		_die()


## Muerte: hospital, pierdes armas, droga y parte del dinero.
func _die() -> void:
	deaths += 1
	health = 100.0
	var lost := mini(int(money * 0.2), 1000) + 200
	lost = mini(lost, money)
	money -= lost
	confiscate_weapons()
	if held_is_illegal():
		player.drop(true)
	if effects:
		effects.clear_illegal()
	clear_wanted()
	armor = 0.0
	if npcs:
		npcs._prev_wanted = 0
	player.teleport(Vector3(-13.8, 0, 2), 0.0)
	Sfx.play("lose")
	say("HAS MUERTO. Despiertas en el hospital: factura de $%d y sin armas." % lost)
	changed.emit()


## Te quitan todas las armas (mano, fundas y las físicas de VR). Devuelve cuántas.
func confiscate_weapons() -> int:
	var n := 0
	if held_is_weapon() and not (player and player.xr):
		n += 1
		player.drop(true)
	if hands:
		n += hands.drop_all_weapons()
	if holsters:
		n += holsters.clear_all()
	if grenades > 0:
		n += 1
		grenades = 0
	return n
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2


func _setup_input() -> void:
	var map := {
		"move_forward": [KEY_W, KEY_UP], "move_back": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
		"sprint": [KEY_SHIFT], "jump": [KEY_SPACE], "interact": [KEY_E],
		"steal": [KEY_F], "bribe": [KEY_H], "consume": [KEY_Q], "drop": [KEY_G],
<<<<<<< HEAD
		"camera": [KEY_V], "menu": [KEY_ESCAPE], "grab": [KEY_T],
=======
		"camera": [KEY_V], "menu": [KEY_ESCAPE],
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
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


<<<<<<< HEAD
## ¿Llevas un arma en la mano? (PC: la de la mano; VR: alguna arma física empuñada)
func held_is_weapon() -> bool:
	if player and player.xr and hands:
		return not hands.held_weapons().is_empty()
	return held_id != "" and Shop.ITEMS[held_id].get("weapon", false)


=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
func save_game() -> void:
	if player == null:
		return
	var p: Vector3 = player.global_position
<<<<<<< HEAD
	var d := {"money": money, "wanted": wanted, "pos": [p.x, p.y, p.z], "yaw": player.yaw, "time": time, "bonus": bonus_claimed, "slots": holsters.slots if holsters else {}, "grenades": grenades, "armor": armor}
=======
	var d := {"money": money, "wanted": wanted, "pos": [p.x, p.y, p.z], "yaw": player.yaw}
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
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
<<<<<<< HEAD
	time = float(d.get("time", time))
	grenades = clampi(int(d.get("grenades", 0)), 0, MAX_GRENADES)
	armor = clampf(float(d.get("armor", 0.0)), 0.0, 100.0)
	bonus_claimed = {}
	var b: Dictionary = d.get("bonus", {})
	for k in b:
		bonus_claimed[k] = int(b[k])
	if holsters:
		var sl: Dictionary = d.get("slots", {})
		for s in sl:
			if holsters.slots.has(s) and (sl[s] == "" or Weapons.DATA.has(sl[s])):
				holsters.put(s, sl[s])
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	var pos: Array = d.get("pos", [-13.8, 0, 45])
	if player:
		player.teleport(Vector3(pos[0], pos[1], pos[2]), float(d.get("yaw", 0.0)))
	changed.emit()
	say("Partida cargada")
	return true
