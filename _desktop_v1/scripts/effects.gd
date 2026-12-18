class_name Effects
extends Node
## Efectos coherentes de bebidas y drogas sobre imagen, sonido y jugabilidad.
##  Alcohol (acumulativo): andar torpe y con deriva, visión doble, sonido apagado; al 100% te desmayas.
##  Café: despeja algo el alcohol, un poco más rápido. Batido: subidón de azúcar leve.
##  Marihuana: lento, mirada lenta, colores cálidos, eco suave, música más grave.
##  Cocaína: muy rápido, salto mayor, contraste, visión de túnel con latido; luego bajón.
##  Esteroides: fuerza (saltas más, robos más fáciles y jugosos).
##  MDMA: colores saturados y pulsantes, mucho brillo, música acelerada; luego resaca gris.
##  Setas: el mundo cambia de color, ondula y la niebla cambia de tono.

const DUR := {"marihuana": 90.0, "cocaina": 45.0, "bajon": 30.0, "esteroides": 120.0, "mdma": 80.0, "resaca": 25.0, "setas": 100.0, "cafe": 40.0, "azucar": 25.0}
const NAMES := {"marihuana": "Marihuana", "cocaina": "Cocaína", "bajon": "Bajón", "esteroides": "Esteroides", "mdma": "MDMA", "resaca": "Resaca", "setas": "Setas", "cafe": "Café", "azucar": "Azúcar"}
const ILLEGAL := ["marihuana", "cocaina", "esteroides", "mdma", "setas", "bajon", "resaca"]

var env: Environment
var player: Node3D
var screen: ShaderMaterial
var screen_rect: ColorRect
var vision: ShaderMaterial
var alcohol := 0.0
var fx := {}
var _t := 0.0
var _heart := 0.0
var _blackout := -1.0
var _base_fog := Color(0.16, 0.09, 0.28)


func consume(id: String) -> void:
	match id:
		"cerveza":
			alcohol += 0.18
			Game.say("Cerveza bien fría. Te sueltas un poco.")
		"whisky":
			alcohol += 0.32
			Game.say("Whisky solo. Te arde la garganta y el suelo se mueve.")
		"coctel":
			alcohol += 0.25
			Game.say("Cóctel de la casa. Dulce... y traicionero.")
		"cafe":
			alcohol = maxf(0.0, alcohol - 0.15)
			_add("cafe")
			Game.say("Café cargado: despejas un poco la cabeza.")
		"batido":
			_add("azucar")
			Game.say("Batido de fresa. Subidón de azúcar.")
		"marihuana":
			_add("marihuana")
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


func clear_illegal() -> void:
	for k in ILLEGAL:
		fx.erase(k)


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


func clumsy() -> float:
	return clampf(alcohol * 1.1, 0.0, 0.9)


func look_mult() -> float:
	return (1.0 - 0.4 * i("marihuana")) * (1.0 + 0.3 * i("cocaina"))


func steal_bonus() -> float:
	return 0.2 * i("esteroides") - 0.3 * minf(alcohol, 1.0) + 0.1 * i("cocaina")


func status_text() -> String:
	var parts := []
	if alcohol > 0.03:
		parts.append("Alcohol %d%%" % int(alcohol * 100))
	for k in fx:
		parts.append("%s %ds" % [NAMES[k], int(fx[k])])
	return " · ".join(parts)


func _process(dt: float) -> void:
	if Game.in_menu:
		return
	_t += dt
	alcohol = maxf(0.0, alcohol - dt * 0.006)
	for k in fx.keys():
		fx[k] -= dt
		if fx[k] <= 0.0:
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
	_apply(dt)


func _update_blackout(dt: float) -> void:
	if _blackout < 0.0 and alcohol >= 1.0:
		_blackout = 0.0
		Game.say("Todo da vueltas...")
	if _blackout < 0.0:
		return
	_blackout += dt
	if _blackout >= 2.0 and _blackout - dt < 2.0:
		var lost := int(Game.money * randf_range(0.1, 0.3))
		Game.add_money(-lost)
		alcohol = 0.45
		player.teleport(Vector3(-13.8, 0, 2), 0.0)
		Game.say("Te despiertas tirado en la acera. Te faltan $%d de la cartera." % lost)
	if _blackout > 4.0:
		_blackout = -1.0


func _apply(dt: float) -> void:
	var a := minf(alcohol, 1.0)
	var w := i("marihuana")
	var c := i("cocaina")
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
		screen_rect.visible = on and desktop
		if on:
			screen.set_shader_parameter("t", _t)
			screen.set_shader_parameter("drunk", a)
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
