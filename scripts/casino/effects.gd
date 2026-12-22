class_name Effects
extends Node
<<<<<<< HEAD
## Efectos de bebidas y drogas sobre imagen, sonido y jugabilidad. SE ACUMULAN: cada dosis de la
## misma sustancia sube un nivel (máx. 3) y alarga el efecto. Mezclar demasiado = sobredosis.
##  Alcohol (acumulativo): andar torpe y con deriva, visión doble, sonido apagado; al 100% te desmayas.
##  Café: despeja algo el alcohol. Batido: subidón de azúcar leve.
##  Marihuana: párpados entrecerrados, todo va a cámara lenta, colores cálidos, hambre.
##  Cocaína: muy rápido, latido fuerte, visión de túnel y temblor; luego bajón.
##  Esteroides: fuerza bruta. Puñetazos que lanzan a la gente por los aires, saltos enormes, manos grandes.
##  MDMA: colores que laten, mucho brillo, la gente baila a tu alrededor; luego resaca gris.
##  Setas: el mundo cambia de color y ondula, ves figuras flotando y un fantasma que te dice
##         a qué apostar (no tiene por qué acertar). Ver visions.gd.
=======
## Efectos coherentes de bebidas y drogas sobre imagen, sonido y jugabilidad.
##  Alcohol (acumulativo): andar torpe y con deriva, visión doble, sonido apagado; al 100% te desmayas.
##  Café: despeja algo el alcohol, un poco más rápido. Batido: subidón de azúcar leve.
##  Marihuana: lento, mirada lenta, colores cálidos, eco suave, música más grave.
##  Cocaína: muy rápido, salto mayor, contraste, visión de túnel con latido; luego bajón.
##  Esteroides: fuerza (saltas más, robos más fáciles y jugosos).
##  MDMA: colores saturados y pulsantes, mucho brillo, música acelerada; luego resaca gris.
##  Setas: el mundo cambia de color, ondula y la niebla cambia de tono.
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2

const DUR := {"marihuana": 90.0, "cocaina": 45.0, "bajon": 30.0, "esteroides": 120.0, "mdma": 80.0, "resaca": 25.0, "setas": 100.0, "cafe": 40.0, "azucar": 25.0}
const NAMES := {"marihuana": "Marihuana", "cocaina": "Cocaína", "bajon": "Bajón", "esteroides": "Esteroides", "mdma": "MDMA", "resaca": "Resaca", "setas": "Setas", "cafe": "Café", "azucar": "Azúcar"}
const ILLEGAL := ["marihuana", "cocaina", "esteroides", "mdma", "setas", "bajon", "resaca"]
<<<<<<< HEAD
const DRUGS := ["marihuana", "cocaina", "esteroides", "mdma", "setas"]
const MAX_LVL := 3
const OVERDOSE := 6.0
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2

var env: Environment
var player
var screen: ShaderMaterial
var screen_rect: ColorRect
var vision: ShaderMaterial
var alcohol := 0.0
<<<<<<< HEAD
## k -> {"t": segundos restantes, "lvl": nivel 1..3, "age": segundos desde la primera dosis}
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
var fx := {}
var _t := 0.0
var _heart := 0.0
var _blackout := -1.0
<<<<<<< HEAD
var _overdose := false
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
var _base_fog := Color(0.16, 0.09, 0.28)


func consume(id: String) -> void:
<<<<<<< HEAD
	var heal: int = Shop.ITEMS.get(id, {}).get("heal", 0)
	if heal > 0:
		var before: float = Game.health
		Game.health = minf(100.0, Game.health + heal)
		var what: String = "Le das un buen mordisco a la extremidad. Asqueroso" if id == "extremidad" else Shop.ITEMS[id]["name"]
		Game.say("%s: recuperas %d de vida (♥ %d)" % [what, int(Game.health - before), int(Game.health)])
		return
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	match id:
		"cerveza":
			alcohol += 0.18
			Game.say("Cerveza bien fría. Te sueltas un poco.")
		"whisky":
			alcohol += 0.32
			Game.say("Whisky solo. Te arde la garganta y el suelo se mueve.")
		"coctel":
			alcohol += 0.25
<<<<<<< HEAD
			Game.say("Cubata de la casa. Dulce... y traicionero.")
=======
			Game.say("Cóctel de la casa. Dulce... y traicionero.")
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
		"cafe":
			alcohol = maxf(0.0, alcohol - 0.15)
			_add("cafe")
			Game.say("Café cargado: despejas un poco la cabeza.")
		"batido":
			_add("azucar")
			Game.say("Batido de fresa. Subidón de azúcar.")
		"marihuana":
			_add("marihuana")
<<<<<<< HEAD
			Game.say(["Se te entrecierran los ojos... todo va más despacio.", "Otra calada. Tienes un hambre que te mueres.", "Estás tan fumado que el tiempo casi se para."][lvl("marihuana") - 1])
		"cocaina":
			fx.erase("bajon")
			_add("cocaina")
			Game.say(["Cocaína: el corazón a mil, te sientes imparable.", "Otra raya: te tiembla todo, vas a 200.", "El corazón te va a salir por la boca."][lvl("cocaina") - 1])
		"esteroides":
			_add("esteroides")
			Game.say(["Esteroides: fuerte como un toro. Prueba a dar un puñetazo.", "Más esteroides: tus manos parecen palas.", "ERES UNA BESTIA. Un puñetazo y vuelan por los aires."][lvl("esteroides") - 1])
		"mdma":
			fx.erase("resaca")
			_add("mdma")
			Game.say("MDMA: la música te atraviesa y todo brilla." if lvl("mdma") == 1 else "Más MDMA: quieres abrazar a todo el Strip.")
		"setas":
			_add("setas")
			Game.say(["Setas: los colores empiezan a respirar...", "Las figuras te rodean. Alguien te habla...", "Ya no sabes qué es real."][lvl("setas") - 1])
	alcohol = minf(alcohol, 1.05)
	if alcohol >= 0.75 and alcohol < 1.0:
		Game.say("Vas muy borracho. Una más y caes redondo.")
	var load := drug_load()
	if load >= OVERDOSE and _blackout < 0.0:
		_overdose = true
		_blackout = 0.0
		Game.say("SOBREDOSIS. Todo se apaga...")
	elif load >= OVERDOSE - 1.5:
		Game.say("Cuidado: estás al límite. Una dosis más y es sobredosis.")


## Suma de niveles de droga más el alcohol: mide lo cerca que estás de la sobredosis.
func drug_load() -> float:
	var s := alcohol * 2.0
	for k in DRUGS:
		s += lvl(k)
	return s


func _add(k: String) -> void:
	if fx.has(k):
		var e: Dictionary = fx[k]
		e["lvl"] = mini(e["lvl"] + 1, MAX_LVL)
		e["t"] = minf(e["t"] + DUR[k], DUR[k] * 2.5)
	else:
		fx[k] = {"t": DUR[k], "lvl": 1, "age": 0.0}


func lvl(k: String) -> int:
	return fx[k]["lvl"] if fx.has(k) else 0


## Intensidad de un efecto: sube en 3 s, baja los últimos 8 s y se multiplica por el nivel (0..3).
func i(k: String) -> float:
	if not fx.has(k):
		return 0.0
	var e: Dictionary = fx[k]
	return clampf(minf(e["age"] / 3.0, e["t"] / 8.0), 0.0, 1.0) * e["lvl"]


## Igual que i() pero sin pasar de 1 (para lo que no debe dispararse).
func n(k: String) -> float:
	return minf(i(k), 1.0)
=======
			Game.say("Todo va más despacio... y te entra un hambre...")
		"cocaina":
			fx.erase("bajon")
			_add("cocaina")
			Game.say("Cocaína: el corazón a mil, te sientes imparable.")
		"esteroides":
			_add("esteroides")
			Game.say("Esteroides: te sientes fuerte como un toro.")
		"mdma":
			fx.erase("resaca")
			_add("mdma")
			Game.say("MDMA: la música te atraviesa y todo brilla.")
		"setas":
			_add("setas")
			Game.say("Setas: los colores empiezan a respirar...")
	alcohol = minf(alcohol, 1.05)
	if alcohol >= 0.75 and alcohol < 1.0:
		Game.say("Vas muy borracho. Una más y caes redondo.")


func _add(k: String) -> void:
	fx[k] = DUR[k]


## Intensidad 0..1 de un efecto (sube en 3 s, baja los últimos 8 s).
func i(k: String) -> float:
	var left: float = fx.get(k, 0.0)
	if left <= 0.0:
		return 0.0
	return clampf(minf((DUR[k] - left) / 3.0, left / 8.0), 0.0, 1.0)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2


func clear_illegal() -> void:
	for k in ILLEGAL:
		fx.erase(k)


<<<<<<< HEAD
func speed_mult() -> float:
	var m := (1.0 - 0.35 * minf(alcohol, 1.0)) * (1.0 - 0.15 * i("marihuana")) * (1.0 + 0.35 * i("cocaina")) \
		* (1.0 - 0.3 * n("bajon")) * (1.0 + 0.12 * i("esteroides")) * (1.0 + 0.08 * i("mdma")) \
		* (1.0 + 0.1 * n("cafe")) * (1.0 + 0.05 * n("azucar"))
	return clampf(m, 0.35, 2.4)


func jump_mult() -> float:
	return 1.0 + 0.9 * i("esteroides") + 0.2 * n("cocaina")


## Multiplicador de fuerza: daño de puñetazos y armas blancas y empuje (esteroides).
func strength() -> float:
	return 1.0 + 4.0 * i("esteroides")


func drift() -> float:
	return minf(alcohol, 1.0) * 1.2 + 0.4 * n("setas")
=======
func visibly_high() -> bool:
	return i("marihuana") + i("cocaina") + i("mdma") + i("setas") > 0.4


func speed_mult() -> float:
	return (1.0 - 0.35 * minf(alcohol, 1.0)) * (1.0 - 0.22 * i("marihuana")) * (1.0 + 0.45 * i("cocaina")) \
		* (1.0 - 0.3 * i("bajon")) * (1.0 + 0.15 * i("esteroides")) * (1.0 + 0.1 * i("mdma")) \
		* (1.0 + 0.1 * i("cafe")) * (1.0 + 0.05 * i("azucar"))


func jump_mult() -> float:
	return 1.0 + 0.6 * i("esteroides") + 0.2 * i("cocaina")


func drift() -> float:
	return minf(alcohol, 1.0) * 1.2 + 0.4 * i("setas")
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2


func clumsy() -> float:
	return clampf(alcohol * 1.1, 0.0, 0.9)


func look_mult() -> float:
<<<<<<< HEAD
	return clampf((1.0 - 0.25 * i("marihuana")) * (1.0 + 0.2 * i("cocaina")), 0.3, 1.8)


func steal_bonus() -> float:
	return 0.15 * i("esteroides") - 0.3 * minf(alcohol, 1.0) + 0.1 * n("cocaina")
=======
	return (1.0 - 0.4 * i("marihuana")) * (1.0 + 0.3 * i("cocaina"))


func steal_bonus() -> float:
	return 0.2 * i("esteroides") - 0.3 * minf(alcohol, 1.0) + 0.1 * i("cocaina")
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2


func status_text() -> String:
	var parts := []
	if alcohol > 0.03:
		parts.append("Alcohol %d%%" % int(alcohol * 100))
	for k in fx:
<<<<<<< HEAD
		var e: Dictionary = fx[k]
		parts.append("%s%s %ds" % [NAMES[k], " x%d" % e["lvl"] if e["lvl"] > 1 else "", int(e["t"])])
=======
		parts.append("%s %ds" % [NAMES[k], int(fx[k])])
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	return " · ".join(parts)


func _process(dt: float) -> void:
	if Game.in_menu:
		return
	_t += dt
	alcohol = maxf(0.0, alcohol - dt * 0.006)
	for k in fx.keys():
<<<<<<< HEAD
		var e: Dictionary = fx[k]
		e["t"] -= dt
		e["age"] += dt
		if e["t"] <= 0.0:
=======
		fx[k] -= dt
		if fx[k] <= 0.0:
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
			fx.erase(k)
			match k:
				"cocaina":
					_add("bajon")
					Game.say("Se acaba el subidón... llega el bajón.")
				"mdma":
					_add("resaca")
					Game.say("Se apaga la fiesta. Todo se ve gris.")
				_:
					Game.say("Se pasa el efecto: " + NAMES[k])
	_update_blackout(dt)
<<<<<<< HEAD
	_fake_wins(dt)
	_apply(dt)


var _faint_end := ""
var _fake_cd := 20.0


## Desmayo genérico (atropello): fundido a negro y despiertas en el mismo sitio.
func faint(start_msg: String, end_msg: String) -> void:
	if _blackout >= 0.0:
		return
	_blackout = 0.0
	_faint_end = end_msg
	Game.say(start_msg)


## Alucinación: a veces crees que has ganado dinero (el HUD lo enseña) y luego no era verdad.
func _fake_wins(dt: float) -> void:
	var trip := n("setas") + 0.5 * n("mdma")
	if trip < 0.5:
		return
	_fake_cd -= dt
	if _fake_cd > 0.0:
		return
	_fake_cd = randf_range(25.0, 50.0)
	if randf() > 0.55:
		return
	var v: int = [100, 250, 500, 1000, 5000].pick_random()
	Game.fake_money = v
	Game.fake_t = 7.0
	Sfx.play("bigwin")
	Game.say("¡¡PREMIO!! +$%d" % v)
	get_tree().create_timer(7.2).timeout.connect(func() -> void: Game.say("...un momento. Tu cartera sigue igual. Eran las setas."))


=======
	_apply(dt)


>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
func _update_blackout(dt: float) -> void:
	if _blackout < 0.0 and alcohol >= 1.0:
		_blackout = 0.0
		Game.say("Todo da vueltas...")
	if _blackout < 0.0:
		return
	_blackout += dt
<<<<<<< HEAD
	if _blackout >= 2.0 and _blackout - dt < 2.0 and _faint_end != "":
		Game.say(_faint_end)
		_faint_end = ""
	elif _blackout >= 2.0 and _blackout - dt < 2.0:
		var lost := int(Game.money * randf_range(0.1, 0.3))
		Game.add_money(-lost)
		alcohol = 0.3 if _overdose else 0.45
		if _overdose:
			clear_illegal()
			Game.add_money(-mini(Game.money, 300))
			player.teleport(Vector3(-13.8, 0, 2), 0.0)
			Game.say("Te despiertas en urgencias: lavado de estómago y factura de hospital. Te faltan $%d." % (lost + 300))
		else:
			player.teleport(Vector3(-13.8, 0, 2), 0.0)
			Game.say("Te despiertas tirado en la acera. Te faltan $%d de la cartera." % lost)
		_overdose = false
=======
	if _blackout >= 2.0 and _blackout - dt < 2.0:
		var lost := int(Game.money * randf_range(0.1, 0.3))
		Game.add_money(-lost)
		alcohol = 0.45
		player.teleport(Vector3(-13.8, 0, 2), 0.0)
		Game.say("Te despiertas tirado en la acera. Te faltan $%d de la cartera." % lost)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	if _blackout > 4.0:
		_blackout = -1.0


func _apply(dt: float) -> void:
	var a := minf(alcohol, 1.0)
	var w := i("marihuana")
	var c := i("cocaina")
<<<<<<< HEAD
	var bj := n("bajon")
	var m := i("mdma")
	var rs := n("resaca")
	var s := i("setas")
	var st := i("esteroides")
	var black := 0.0
	if _blackout >= 0.0:
		black = clampf(1.0 - absf(_blackout - 2.0) / 2.0, 0.0, 1.0) * 1.2
	var pulse := pow(maxf(0.0, sin(_t * TAU * (1.4 + c * 0.6))), 8.0)
	var beat := pow(maxf(0.0, sin(_t * TAU * 2.0)), 4.0)
	# Marihuana: cámara lenta suave
	Engine.time_scale = clampf(1.0 - 0.1 * w, 0.72, 1.0)
	if env:
		env.adjustment_saturation = clampf(1.0 + 0.25 * minf(w, 2.0) + 0.45 * minf(m, 2.0) * (0.6 + 0.4 * beat) + 0.3 * minf(s, 2.0) - 0.55 * rs - 0.25 * minf(c, 1.0) - 0.2 * bj, 0.0, 2.2)
		env.adjustment_contrast = clampf(1.0 + 0.3 * c + 0.15 * m - 0.1 * minf(w, 1.0) + 0.1 * st, 0.6, 2.2)
		env.adjustment_brightness = clampf(1.0 - 0.12 * a + 0.08 * minf(c, 1.0) - 0.15 * bj + 0.15 * m * beat, 0.4, 1.6)
		env.glow_intensity = clampf(0.8 + 0.6 * a + 0.8 * minf(m, 2.0) + 0.4 * minf(s, 2.0) + 0.2 * w, 0.0, 3.0)
		env.glow_bloom = clampf(0.04 + 0.2 * a + 0.12 * m, 0.0, 0.8)
		var trip := Color.from_hsv(fmod(_t * 0.05 * (1.0 + s), 1.0), 0.7, 0.4)
		env.fog_light_color = _base_fog.lerp(trip, clampf(s * 0.35, 0.0, 0.7))
	var desktop: bool = not player.xr
	var lids := 0.0
	if w > 0.0:
		lids = clampf(minf(w * 2.0, 1.0) * (0.35 + 0.12 * w) + 0.08 * sin(_t * 0.7), 0.0, 0.85)
	if desktop:
		player.cam.fov = 75.0 - 8.0 * minf(c, 2.0) + sin(_t * 0.8) * 7.0 * minf(s, 2.0) + sin(_t * 0.6) * 3.0 * a + 4.0 * minf(w, 1.0)
		var shake := 0.004 * c * (0.5 + pulse)
		player.roll = sin(_t * 0.5) * 0.05 * a + sin(_t * 0.3) * 0.04 * minf(s, 2.0) + randf_range(-shake, shake)
	if screen:
		var on := a + w + c + bj + m + rs + s + st + black + Game.damage_flash > 0.01
=======
	var bj := i("bajon")
	var m := i("mdma")
	var rs := i("resaca")
	var s := i("setas")
	var black := 0.0
	if _blackout >= 0.0:
		black = clampf(1.0 - absf(_blackout - 2.0) / 2.0, 0.0, 1.0) * 1.2
	var pulse := pow(maxf(0.0, sin(_t * TAU * (1.4 + c * 0.8))), 8.0)
	if env:
		env.adjustment_saturation = maxf(0.0, 1.0 + 0.35 * w + 0.9 * m + 0.6 * s - 0.55 * rs - 0.25 * c - 0.2 * bj)
		env.adjustment_contrast = 1.0 + 0.35 * c + 0.15 * m - 0.1 * w
		env.adjustment_brightness = 1.0 - 0.12 * a + 0.08 * c - 0.15 * bj + 0.1 * m * pulse
		env.glow_intensity = 0.8 + 0.6 * a + 1.6 * m + 1.0 * s + 0.3 * w
		env.glow_bloom = 0.04 + 0.2 * a + 0.15 * m
		var trip := Color.from_hsv(fmod(_t * 0.05, 1.0), 0.7, 0.4)
		env.fog_light_color = _base_fog.lerp(trip, s * 0.8)
	var desktop: bool = not player.xr
	if desktop:
		player.cam.fov = 75.0 - 10.0 * c + sin(_t * 0.8) * 8.0 * s + sin(_t * 0.6) * 3.0 * a + 4.0 * w
		player.roll = sin(_t * 0.5) * 0.05 * a + sin(_t * 0.3) * 0.04 * s
	if screen:
		var on := a + w + c + bj + m + rs + s + black > 0.01
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
		screen_rect.visible = on and desktop
		if on:
			screen.set_shader_parameter("t", _t)
			screen.set_shader_parameter("drunk", a)
<<<<<<< HEAD
			screen.set_shader_parameter("wobble", clampf(0.7 * s + a * 0.3, 0.0, 1.8))
			screen.set_shader_parameter("hue", minf(s, 2.0) * sin(_t * 0.2) * 0.3)
			screen.set_shader_parameter("chroma", clampf(minf(m, 2.0) * 0.5 * (0.5 + 0.5 * sin(_t * 8.0)) + minf(s, 2.0) * 0.3, 0.0, 1.2))
			screen.set_shader_parameter("vignette", clampf(0.3 * a + c * (0.4 + 0.6 * pulse) + 0.4 * bj, 0.0, 1.4))
			var tint := Color(1.08, 1.1, 0.85).lerp(Color(0.85, 0.9, 1.05), clampf(bj + rs, 0.0, 1.0))
			if st > 0.0:
				tint = tint.lerp(Color(1.25, 0.85, 0.8), clampf(st * 0.3, 0.0, 0.6))
			if Game.damage_flash > 0.0:
				tint = tint.lerp(Color(1.6, 0.3, 0.3), clampf(Game.damage_flash, 0.0, 1.0))
			screen.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
			screen.set_shader_parameter("tint_amt", clampf(0.35 * minf(w, 1.0) + 0.4 * (bj + rs) + 0.25 * minf(st, 2.0) + 0.6 * Game.damage_flash, 0.0, 1.0))
			screen.set_shader_parameter("black", clampf(black, 0.0, 1.0))
			screen.set_shader_parameter("lids", lids)
	if vision:
		var col := Color.from_hsv(fmod(_t * 0.1, 1.0), 0.8, 1.0)
		var alpha := 0.07 * minf(m, 2.0) * (0.6 + 0.4 * beat) + 0.06 * minf(s, 2.0) + 0.05 * minf(w, 1.5)
		if w > m and w > s:
			col = Color(0.5, 0.8, 0.3)
		if st > m and st > s and st > w:
			col = Color(0.9, 0.1, 0.05)
			alpha = 0.06 * st * (0.5 + 0.5 * pulse)
		# Daño recibido: destello rojo
		if Game.damage_flash > 0.0:
			col = col.lerp(Color(0.9, 0.0, 0.0), clampf(Game.damage_flash * 2.0, 0.0, 1.0))
			alpha = maxf(alpha, 0.35 * Game.damage_flash)
		elif Game.health < 40.0:
			col = Color(0.6, 0.0, 0.0)
			alpha = maxf(alpha, 0.12 * (1.0 - Game.health / 40.0))
		vision.set_shader_parameter("tint", Color(col.r, col.g, col.b, clampf(alpha, 0.0, 0.4)))
		vision.set_shader_parameter("vignette", clampf(0.35 * c * (0.5 + 0.5 * pulse) + 0.3 * a + 0.3 * bj, 0.0, 0.95))
		vision.set_shader_parameter("black", clampf(black, 0.0, 1.0))
		vision.set_shader_parameter("lids", lids)
	player.set_hand_scale(1.0 + 0.18 * st)
	Sfx.lowpass.cutoff_hz = lerpf(20000.0, 1200.0, pow(a, 1.5))
	Sfx.reverb.wet = clampf(0.3 * s + 0.15 * w, 0.0, 0.9)
	Sfx.music.pitch_scale = clampf(1.0 - 0.06 * w + 0.05 * m + 0.04 * sin(_t * 0.7) * s - 0.05 * bj, 0.6, 1.5)
	if c > 0.2 or m > 0.5:
		_heart -= dt
		if _heart <= 0.0:
			Sfx.play("heart", 1.0, -4.0 + 2.0 * minf(c, 2.0))
			_heart = 60.0 / clampf(90.0 + 50.0 * c + 25.0 * m, 60.0, 220.0)
=======
			screen.set_shader_parameter("wobble", s + a * 0.3)
			screen.set_shader_parameter("hue", s * sin(_t * 0.2) * 0.5)
			screen.set_shader_parameter("chroma", m * (0.5 + 0.5 * sin(_t * 8.0)) + s * 0.4)
			screen.set_shader_parameter("vignette", 0.3 * a + c * (0.5 + 0.5 * pulse) + 0.4 * bj)
			var tint := Color(1.08, 1.1, 0.85).lerp(Color(0.85, 0.9, 1.05), clampf(bj + rs, 0.0, 1.0))
			screen.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
			screen.set_shader_parameter("tint_amt", clampf(0.35 * w + 0.4 * (bj + rs), 0.0, 1.0))
			screen.set_shader_parameter("black", clampf(black, 0.0, 1.0))
	if vision:
		var col := Color.from_hsv(fmod(_t * 0.1, 1.0), 0.8, 1.0)
		var alpha := 0.12 * m * (0.6 + 0.4 * pulse) + 0.15 * s + 0.08 * w
		if w > m and w > s:
			col = Color(0.5, 0.8, 0.3)
		vision.set_shader_parameter("tint", Color(col.r, col.g, col.b, alpha))
		vision.set_shader_parameter("vignette", 0.35 * c * (0.6 + 0.4 * pulse) + 0.3 * a + 0.3 * bj)
		vision.set_shader_parameter("black", clampf(black, 0.0, 1.0))
	Sfx.lowpass.cutoff_hz = lerpf(20000.0, 1200.0, pow(a, 1.5))
	Sfx.reverb.wet = 0.45 * s + 0.2 * w
	Sfx.music.pitch_scale = 1.0 - 0.08 * w + 0.06 * m + 0.04 * sin(_t * 0.7) * s - 0.05 * bj
	if c > 0.2 or m > 0.5:
		_heart -= dt
		if _heart <= 0.0:
			Sfx.play("heart", 1.0, -4.0)
			_heart = 60.0 / (90.0 + 60.0 * c + 30.0 * m)
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
