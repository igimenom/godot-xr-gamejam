extends Control

@ontml var btn_start_vr: Button = $MenuContainer/StartVRButton
@ontml var btn_load_game: Button = $MenuContainer/LoadGameButton
@ontml var btn_save_game: Button = $MenuContainer/SaveGameButton
@ontml var btn_options: Button = $MenuContainer/OptionsButton
@ontml var btn_quit: Button = $MenuContainer/QuitButton
@ontml var title_label: Label = $MenuContainer/TitleLabel
@ontml var money_display: Label = $MenuContainer/MoneyDisplay

@ontml var options_panel: Panel = $OptionsPanel
@ontml var volume_slider: HSlider = $OptionsPanel/VolumeSlider
@ontml var mute_checkbox: CheckBox = $OptionsPanel/MuteCheckbox
@ontml var btn_close_options: Button = $OptionsPanel/CloseButton

var is_in_game: bool = false

func _ready():
	# Conectar botones principales
	btn_start_vr.pressed.connect(_on_start_vr_pressed)
	btn_load_game.pressed.connect(_on_load_game_pressed)
	btn_save_game.pressed.connect(_on_save_game_pressed)
	btn_options.pressed.connect(_on_options_pressed)
	btn_quit.pressed.connect(_on_quit_pressed)
	
	# Conectar opciones
	btn_close_options.pressed.connect(_on_close_options_pressed)
	volume_slider.value_changed.connect(_on_volume_changed)
	mute_checkbox.toggled.connect(_on_mute_toggled)
	
	# Configurar
	options_panel.visible = false
	_update_money_display()
	
	# Verificar si hay partida guardada
	btn_load_game.disabled = not FileAccess.file_exists("user://savegame.save")

func _on_start_vr_pressed():
	# Iniciar juego
	GameManager.change_scene("res://scenes/casino_world.tscn")

func _on_load_game_pressed():
	if GameManager.load_game():
		_update_money_display()
		GameManager.change_scene("res://scenes/casino_world.tscn")
	else:
		_show_message("No hay partida guardada")

func _on_save_game_pressed():
	GameManager.save_game()
	_show_message("Partida guardada")

func _on_options_pressed():
	options_panel.visible = true

func _on_close_options_pressed():
	options_panel.visible = false

func _on_quit_pressed():
	get_tree().quit()

func _on_volume_changed(value: float):
	# Configurar volumen del juego
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(value / 100.0))

func _on_mute_toggled(muted: bool):
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), muted)

func _update_money_display():
	if money_display:
		money_display.text = "Dinero: $%.0f" % PlayerData.money

func _show_message(text: String):
	print(text)
	# Aquí podrías agregar un popup o notificación visual

func _process(_delta):
	# Abrir menú con Esc si estamos en juego
	if Input.is_action_just_pressed("ui_cancel") and is_in_game:
		visible = !visible
		get_tree().paused = visible
		
		if visible:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
