class_name Tutorial
extends Node3D
## Mini tutorial al empezar: un panel flotante delante de ti con todo lo que se puede hacer.
## SIGUIENTE / ANTERIOR / SALTAR con el láser (o clic). Se puede volver a ver desde la consola PARTIDA.

const VR := [
	["¡Bienvenido al Strip!", "Gran Casino Imperial. Este tutorial te enseña lo básico.\nApunta con el láser de la mano derecha y aprieta el GATILLO para pulsar SIGUIENTE."],
	["Moverte", "Stick izquierdo: andar. Clic del stick izquierdo: ESPRINTAR (se mantiene mientras andas).\nStick derecho: girar. Botón A: saltar."],
	["Pulsar y agarrar", "Gatillo derecho + láser: botones, casillas de la ruleta, comprar.\nTambién puedes tocar los botones con la punta del índice.\nGRIP: agarrar cosas, la palanca de las tragaperras... y a la gente."],
	["Casinos", "Tragaperras, blackjack, póker y ruleta. Cada casino tiene un cartel con sus LÍMITES y un BONO DIARIO en un atril dorado.\nAlgunos piden dinero mínimo para entrar."],
	["Beber y drogas", "Compra en las barras o al camello del callejón.\nLlévatelo a la boca (o pulsa B) para tomarlo. Clic del stick derecho: tirarlo.\nSe acumulan... ¡cuidado con la sobredosis!"],
	["Armas", "Armería en la acera oeste. Las armas se cogen por la EMPUÑADURA (aro dorado); las largas, también por delante (aro azul) con la otra mano.\nGatillo: disparar. B: recargar."],
	["Tu altura", "En la consola PARTIDA (junto al inicio) ajusta TU ALTURA con −5 / +5 cm o ponte recto y pulsa MEDIRME.\nAsí las fundas y la bandolera quedan en su sitio."],
	["Guardar armas", "Suelta el arma junto a la CADERA DERECHA o por encima del HOMBRO DERECHO para guardarla (las largas solo a la espalda). Puedes cambiarlas de funda.\nPara sacarla, agárrala ahí con el grip."],
	["Granadas y chaleco", "Las granadas van a la BANDOLERA del pecho (hasta 5): cógelas del pecho con el grip, gatillo = anilla, suelta para lanzar.\nEl CHALECO antibalas (armería) aguanta parte de los disparos. Comer en el diner recupera vida."],
	["Policía", "Solo te persiguen si un policía TE VE hacer algo (o te oye disparar).\n3★: te disparan. 4★: SWAT. 5★: tanques y helicópteros.\nEscóndete en los callejones traseros. Y: sobornar."],
	["Robar y atracar", "X: robar carteras, forzar cajas o saquear cuerpos.\nCAJAS FUERTES (banco y casinos): apunta a un cajero 4 s y te da la combinación; márcala en el teclado. O pon C4 (sala de atracos, Armería).\nSi nadie te ve, no viene la policía. El MAFIOSO de la entrada te encarga asesinatos."],
	["Y además...", "La Casa Roja: bailarinas, bailes privados, sofás (SENTARSE; A o el stick para levantarte) y Sala Arcoíris.\nEl diner busca friegaplatos. La muñeca izquierda muestra tu dinero, vida y estrellas.\n¡A jugar!"],
]
const PC := [
	["¡Bienvenido al Strip!", "Gran Casino Imperial. Haz clic en SIGUIENTE para ver lo básico."],
	["Moverte", "WASD: andar · Shift: esprintar · Espacio: saltar · Ratón: mirar · Esc: menú"],
	["Pulsar y agarrar", "Clic o E: pulsar botones y comprar · T: agarrar a alguien (clic para arrancarle una extremidad)"],
	["Casinos", "Tragaperras, blackjack, póker y ruleta. Cada casino tiene cartel de LÍMITES y un BONO DIARIO."],
	["Beber y drogas", "Q o clic derecho: tomar lo que llevas · G: tirarlo. Se acumulan: cuidado con la sobredosis."],
	["Armas", "Clic: disparar / golpear / lanzar · Q: recargar · G: guardar · 1-4: sacar o mover de funda · 5: granada del pecho.\nChaleco antibalas en la armería. Comer en el diner recupera vida. Tu altura: menú Esc."],
	["Policía", "Solo te persiguen si te ven. 3★ disparan, 4★ SWAT, 5★ tanques y helicópteros. H: sobornar."],
	["Robar y atracar", "F: robar, forzar cajas o saquear cuerpos. Apunta a un cajero 4 s: te da la combinación de la CAJA FUERTE. O usa C4. El MAFIOSO de la entrada da encargos."],
	["Y además...", "La Casa Roja, la Sala Arcoíris, el diner... ¡A jugar!"],
]

var page := 0
var title: Label3D
var body: Label3D
var pages: Array = []
var _placed := false


func _ready() -> void:
	Game.tutorial = self
	var panel := B.box(self, Vector3(1.6, 1.0, 0.04), Vector3.ZERO, B.mat(Color(0.05, 0.03, 0.1), 0.0, 0.2, 0.7))
	panel.name = "panel"
	B.box(self, Vector3(1.66, 0.04, 0.06), Vector3(0, 0.5, 0), B.mat(Color(1, 0.8, 0.3), 2.0))
	B.box(self, Vector3(1.66, 0.04, 0.06), Vector3(0, -0.5, 0), B.mat(Color(1, 0.8, 0.3), 2.0))
	title = B.label(self, "", Vector3(0, 0.37, 0.03), 64, Color(1, 0.85, 0.4), 0.003, 8)
	body = B.label(self, "", Vector3(0, 0.02, 0.03), 34, Color.WHITE, 0.0024, 6)
	body.width = 600.0
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var prev := Btn3D.make(self, Vector3(0.36, 0.1, 0.04), Vector3(-0.55, -0.4, 0.04), "ANTERIOR", Color(0.3, 0.3, 0.4), func() -> void: _go(-1), "Página anterior")
	var nxt := Btn3D.make(self, Vector3(0.36, 0.1, 0.04), Vector3(0.0, -0.4, 0.04), "SIGUIENTE", Color(0.1, 0.55, 0.25), func() -> void: _go(1), "Página siguiente")
	var skip := Btn3D.make(self, Vector3(0.36, 0.1, 0.04), Vector3(0.55, -0.4, 0.04), "SALTAR", Color(0.5, 0.15, 0.15), close, "Cerrar el tutorial")
	for b in [prev, nxt, skip]:
		b.rotation.x = PI / 2
	visible = false


func start() -> void:
	pages = VR if (Game.player.xr or Game.vr_device) else PC
	page = 0
	_placed = false
	visible = true
	_show()


func restart() -> void:
	start()


func close() -> void:
	visible = false
	for c in get_children():
		if c is Btn3D:
			c.show_btn(false)
	Game.say("Tutorial cerrado. Puedes volver a verlo en la consola PARTIDA, junto al inicio")


func _go(d: int) -> void:
	if d > 0 and page >= pages.size() - 1:
		close()
		return
	page = clampi(page + d, 0, pages.size() - 1)
	_show()


func _show() -> void:
	for c in get_children():
		if c is Btn3D:
			c.show_btn(true)
	title.text = pages[page][0]
	body.text = pages[page][1] + "\n\n(%d/%d)" % [page + 1, pages.size()]


func _process(_dt: float) -> void:
	if not visible or Game.player == null:
		return
	# Se coloca una vez delante de ti, a la altura de los ojos
	if not _placed:
		var cam: XRCamera3D = Game.player.cam
		var fwd := -cam.global_basis.z
		fwd.y = 0.0
		if fwd.length() < 0.1:
			return
		fwd = fwd.normalized()
		global_position = cam.global_position + fwd * 1.4
		look_at(cam.global_position, Vector3.UP, true)
		_placed = true
	# Si te alejas mucho, se vuelve a colocar delante
	if global_position.distance_to(Game.player.cam.global_position) > 5.0:
		_placed = false
