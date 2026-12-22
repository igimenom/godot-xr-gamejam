extends Node3D
## Escena principal (basada en la plantilla XR Pico 4 de la Game Jam).
##
## De la plantilla se usan tal cual: StartXR, XROrigin3D con las manos, el dedo Poke,
## FunctionPickup, MovementDirect (stick izq.), MovementTurn (stick der.) y PlayerBody.
## En la mano derecha, en lugar del teletransporte hay un FunctionPointer (láser con el gatillo)
## para pulsar los botones de las mesas desde lejos. El casino se construye por código en "Mundo".

const START := Vector3(-13.8, 0, 45)

var info := {}
var env: Environment
var player: Player
var npcs: Npcs
var hud: Hud
var _bulb_t := 0.0


func _ready() -> void:
	# Renderizado foveado de la plantilla: en las Pico 4 da bastantes FPS.
	get_viewport().vrs_mode = Viewport.VRS_XR
	_environment()
	var mundo: Node3D = $Mundo
	info = City.build(mundo)
	mundo.add_child(Traffic.new())
	npcs = Npcs.new()
	npcs.cashiers = info["cashiers"]
	npcs.dealer_spot = info.get("dealer_spot")
	mundo.add_child(npcs)
	var robo := Robo.new()
	add_child(robo)
	npcs.robo = robo
	Game.robo = robo
	var weapons := Weapons.new()
	weapons.npcs = npcs
	weapons.info = info
	add_child(weapons)
	Game.weapons = weapons
	npcs.weapons = weapons
	var holsters := Holsters.new()
	add_child(holsters)
	Game.holsters = holsters
	var club := Club.new()
	club.info = info
	add_child(club)
	add_child(Visions.new())
	Game.npcs = npcs
	add_child(Military.new())
	var heists := Heists.new()
	heists.info = info
	add_child(heists)
	var contracts := Contracts.new()
	contracts.info = info
	contracts.npcs = npcs
	add_child(contracts)
	player = Player.new()
	add_child(player)
	player.setup(self)
	Game.player = player
	var hands := Agarre.new()
	add_child(hands)
	Game.hands = hands
	var tut := Tutorial.new()
	add_child(tut)
	var fx := Effects.new()
	fx.env = env
	fx.player = player
	Game.effects = fx
	add_child(fx)
	hud = Hud.new()
	add_child(hud)
	fx.screen_rect = hud.overlay
	fx.screen = hud.overlay.material
	fx.vision = player.vision_mat
	player.steal_requested.connect(npcs.try_steal)
	player.bribe_requested.connect(npcs.try_bribe)
	player.teleport(START, 0.0)
	Game.load_settings()
	var args := OS.get_cmdline_user_args()
	# En las gafas, OpenXR ya está inicializado aunque la sesión aún no tenga el foco:
	# así nunca se enseña el menú ni los textos del PC dentro de las gafas.
	var oxr := XRServer.find_interface("OpenXR")
	Game.vr_device = OS.has_feature("android") or (oxr != null and oxr.is_initialized())
	if player.xr:
		_start_vr()
	elif Game.vr_device:
		hud.visible = false
		Game.in_menu = false
	else:
		hud.open_menu(true)
		hud.menu_closed.connect(_first_play, CONNECT_ONE_SHOT)
	for tool_name in ["autotest", "shots", "people"]:
		if "--" + tool_name in args:
			var t: Node = load("res://tools/%s.gd" % tool_name).new()
			t.main = self
			t.process_mode = Node.PROCESS_MODE_ALWAYS
			add_child(t)
			t.run()


func _on_start_xr_xr_started() -> void:
	_start_vr()


var _started := false


func _start_vr() -> void:
	Game.vr_device = true
	hud.open_menu(false)
	hud.visible = false
	Game._apply_height()
	_first_play()


## Primera vez que se juega: arranca el mini tutorial (salvo en las pruebas automáticas).
func _first_play() -> void:
	if _started:
		return
	_started = true
	var args := OS.get_cmdline_user_args()
	if "--autotest" in args or "--shots" in args or "--people" in args:
		return
	if Game.tutorial:
		Game.tutorial.start()


func _environment() -> void:
	var we := WorldEnvironment.new()
	env = Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.01, 0.01, 0.06)
	sm.sky_horizon_color = Color(0.22, 0.08, 0.3)
	sm.ground_horizon_color = Color(0.12, 0.05, 0.18)
	sm.ground_bottom_color = Color(0.02, 0.02, 0.04)
	sm.sun_angle_max = 0.0
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.4, 0.38, 0.6)
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.8
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.0
	env.fog_enabled = true
	env.fog_light_color = Color(0.16, 0.09, 0.28)
	env.fog_density = 0.006
	env.fog_sky_affect = 0.4
	env.adjustment_enabled = true
	we.environment = env
	add_child(we)
	var moon := DirectionalLight3D.new()
	moon.light_color = Color(0.7, 0.75, 1.0)
	moon.light_energy = 0.35
	moon.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	moon.rotation = Vector3(deg_to_rad(-55), deg_to_rad(30), 0)
	add_child(moon)


func _unhandled_input(e: InputEvent) -> void:
	player.handle_input(e)


func _process(dt: float) -> void:
	player.process(dt)
	var t := Game.time
	for f in info["anim"]:
		f.call(t)
	_bulb_t += dt
	if _bulb_t > 0.25:
		_bulb_t = 0.0
		var odd := int(t * 4.0) % 2 == 0
		for pair in info["bulbs"]:
			pair[0].emission_energy_multiplier = 5.0 if odd else 0.6
			pair[1].emission_energy_multiplier = 0.6 if odd else 5.0
	_doors()


## Porteros: bloquean la entrada si no llevas el mínimo o si te busca la policía.
func _doors() -> void:
	var pp := player.global_position
	for d in info["doors"]:
		var g: Node3D = d["g"]
		var lp := g.to_local(pp)
		var half: float = d["d"] / 2.0
		var outside := lp.z > half
		var near := outside and lp.z < half + 6.0 and absf(lp.x) < 5.0
		var poor: bool = Game.money < d["min"]
		var hot := Game.wanted >= 2
		var armed := Game.held_is_weapon()
		# Sin portero (muerto o tumbado) nadie controla la puerta
		var guard = d.get("bouncer")
		var guarded: bool = guard != null and not guard["dead"] and guard["down"] <= 0.0 and not guard["held"]
		var block := outside and guarded and (poor or hot or armed)
		var shape: CollisionShape3D = d["shape"]
		if shape.disabled == block:
			shape.disabled = not block
			d["rope"].visible = block
		if near and block and not d["warned"]:
			d["warned"] = true
			Sfx.play("deny")
			if hot:
				Game.say("Portero: «Con la policía detrás de ti, aquí no entras»")
			elif armed:
				Game.say("Portero: «Las armas se quedan fuera, amigo». Guárdala para entrar")
			else:
				Game.say("Portero: «En el %s se entra con mínimo $%d en el bolsillo»" % [d["name"], d["min"]])
		elif near and not block and not d["warned"] and d["min"] > 0:
			d["warned"] = true
			Game.say("Portero: «Adelante, bienvenido al %s»" % d["name"])
		elif not near:
			d["warned"] = false
