class_name Hud
extends CanvasLayer
## HUD y menú de escritorio. En VR se usa el panel de la muñeca (ver player.gd).

var overlay: ColorRect
var money_lbl: Label
var info_lbl: Label
var hint_lbl: Label
var toast_lbl: Label
var cross: Label
var menu: Control
var play_btn: Button
<<<<<<< HEAD
var height_slider: HSlider
var height_label: Label
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
var _toast_t := 0.0


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay = ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/trip.gdshader")
	overlay.material = sm
	overlay.visible = false
	add_child(overlay)
	money_lbl = _label(30, Vector2(16, 10))
	info_lbl = _label(18, Vector2(16, 52))
	hint_lbl = _label(20, Vector2(0, 0))
	hint_lbl.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint_lbl.position = Vector2(-500, -110)
	hint_lbl.size = Vector2(1000, 30)
	hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_lbl = _label(22, Vector2(0, 0))
	toast_lbl.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	toast_lbl.position = Vector2(-600, -70)
	toast_lbl.size = Vector2(1200, 40)
	toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_lbl.add_theme_color_override("font_color", Color(1, 0.88, 0.45))
	cross = _label(22, Vector2(0, 0))
	cross.text = "+"
	cross.set_anchors_preset(Control.PRESET_CENTER)
	cross.position = Vector2(-6, -16)
	_build_menu()
	Game.toast.connect(_on_toast)


func _label(size: int, pos: Vector2) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_override("font", Game.font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func _build_menu() -> void:
	menu = ColorRect.new()
	(menu as ColorRect).color = Color(0.03, 0.02, 0.1, 0.85)
	menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(menu)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.position = Vector2(-260, -300)
	box.custom_minimum_size = Vector2(520, 0)
	box.add_theme_constant_override("separation", 10)
	menu.add_child(box)
	var title := Label.new()
	title.text = "GRAN CASINO IMPERIAL"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", Game.font)
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", Color(1, 0.84, 0.37))
	box.add_child(title)
	play_btn = _button(box, "JUGAR", func() -> void: open_menu(false))
	_button(box, "GUARDAR PARTIDA", func() -> void: Game.save_game())
	_button(box, "CARGAR PARTIDA", func() -> void:
		if Game.load_game():
			open_menu(false))
	var vol := HSlider.new()
	vol.min_value = 0.0
	vol.max_value = 1.0
	vol.step = 0.05
	vol.value = 0.8
	vol.value_changed.connect(func(v: float) -> void: Sfx.set_volume(v))
	var vl := Label.new()
	vl.text = "Volumen"
	box.add_child(vl)
	box.add_child(vol)
	var mute := CheckBox.new()
	mute.text = "Silenciar"
	mute.toggled.connect(func(on: bool) -> void: Sfx.set_muted(on))
	box.add_child(mute)
<<<<<<< HEAD
	var hl := Label.new()
	hl.text = "Tu altura: %.2f m" % Game.height
	box.add_child(hl)
	var hs := HSlider.new()
	hs.min_value = Game.HEIGHT_MIN
	hs.max_value = Game.HEIGHT_MAX
	hs.step = 0.01
	hs.value = Game.height
	hs.value_changed.connect(func(v: float) -> void:
		Game.set_height(v, true)
		hl.text = "Tu altura: %.2f m" % Game.height)
	box.add_child(hs)
	height_slider = hs
	height_label = hl
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	_button(box, "SALIR", func() -> void: get_tree().quit())
	var help := Label.new()
	help.text = "WASD mover · Shift correr · Espacio saltar · Ratón mirar · Clic/E usar · Q/clic der. consumir · G tirar\nF robar (cartera o caja del casino) · H sobornar policía · V cámara · Esc menú"
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.add_theme_font_size_override("font_size", 15)
	box.add_child(help)


func _button(parent: Node, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 46)
	b.add_theme_font_override("font", Game.font)
	b.add_theme_font_size_override("font_size", 22)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


<<<<<<< HEAD
signal menu_closed


func open_menu(v: bool) -> void:
	if menu.visible and not v:
		menu_closed.emit.call_deferred()
=======
func open_menu(v: bool) -> void:
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	menu.visible = v
	Game.in_menu = v
	get_tree().paused = v
	if v:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		play_btn.text = "CONTINUAR" if Game.time > 0.0 else "JUGAR"
<<<<<<< HEAD
		height_slider.set_value_no_signal(Game.height)
		height_label.text = "Tu altura: %.2f m" % Game.height
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	else:
		Sfx.start_music()
		if Game.player and not Game.player.locked:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("menu"):
		open_menu(not menu.visible)


func _process(dt: float) -> void:
<<<<<<< HEAD
	var gear := ""
	if Game.armor > 0.0:
		gear += "   Chaleco %d" % int(Game.armor)
	if Game.grenades > 0:
		gear += "   Granadas %d" % Game.grenades
	money_lbl.text = "$%d  %s   ♥ %d%s   %s" % [Game.shown_money(), "★".repeat(Game.wanted), int(Game.health), gear, Game.clock_text()]
	var lines := []
	if Game.held_id != "":
		var extra := "  (¡ILEGAL!)" if Game.held_is_illegal() else ""
		if Game.held_is_weapon():
			extra = "  " + Game.weapons.ammo_text()
		elif Game.held_id == "fajo":
			extra = "  (%d billetes)" % Game.bills
		lines.append("En la mano: %s%s" % [Shop.ITEMS[Game.held_id]["name"], extra])
	if Game.holsters and Game.holsters.summary() != "":
		lines.append("Fundas: " + Game.holsters.summary())
=======
	money_lbl.text = "$%d  %s" % [Game.money, "★".repeat(Game.wanted)]
	var lines := []
	if Game.held_id != "":
		lines.append("En la mano: %s%s" % [Shop.ITEMS[Game.held_id]["name"], "  (¡ILEGAL!)" if Game.held_is_illegal() else ""])
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
	if Game.effects:
		var st: String = Game.effects.status_text()
		if st != "":
			lines.append(st)
	info_lbl.text = "\n".join(lines)
	var h := ""
	if Game.hover and is_instance_valid(Game.hover):
		h = str(Game.hover.hint)
	hint_lbl.text = h
	cross.visible = not Game.in_menu and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	_toast_t -= dt
	toast_lbl.modulate.a = clampf(_toast_t, 0.0, 1.0)
<<<<<<< HEAD
	toast_lbl.visible = _toast_t > 0.0
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2


func _on_toast(t: String) -> void:
	toast_lbl.text = t
	_toast_t = 3.5
