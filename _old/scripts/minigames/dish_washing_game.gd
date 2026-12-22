extends Node3D

# Minijuego mejorado de fregar platos con mecánicas más interesantes

signal game_started
signal game_completed(money_earned: float)

@export var base_pay_per_dish: float = 2.0
@export var perfect_clean_bonus: float = 5.0
@export var time_limit: float = 60.0
@export var dishes_to_clean: int = 10

# Nodos UI
@onready var ui_panel: Control = $UI/DishWashingPanel
@onready var progress_label: Label = $UI/DishWashingPanel/ProgressLabel
@onready var timer_label: Label = $UI/DishWashingPanel/TimerLabel
@ontml var score_label: Label = $UI/DishWashingPanel/ScoreLabel
@onready var instruction_label: Label = $UI/DishWashingPanel/InstructionLabel
@onready var dish_sprite: TextureRect = $UI/DishWashingPanel/DishView
@ontml var clean_meter: ProgressBar = $UI/DishWashingPanel/CleanMeter
@ontml var scrub_button: Button = $UI/DishWashingPanel/ScrubButton
@ontml var rinse_button: Button = $UI/DishWashingPanel/RinseButton
@ontml var dry_button: Button = $UI/DishWashingPanel/DryButton
@ontml var start_button: Button = $UI/DishWashingPanel/StartButton
@ontml var quit_button: Button = $UI/DishWashingPanel/QuitButton

enum DishState {
	DIRTY,
	SCRUBBED,
	RINSED,
	DRIED
}

enum GamePhase {
	NOT_STARTED,
	SCRUBBING,
	RINSING,
	DRYING,
	COMPLETE
}

var current_phase: GamePhase = GamePhase.NOT_STARTED
var current_dish_state: DishState = DishState.DIRTY
var dishes_completed: int = 0
var perfect_cleans: int = 0
var time_remaining: float = 0.0
var current_cleanliness: float = 0.0
var is_game_active: bool = false
var total_score: float = 0.0
var scrub_progress: float = 0.0
var rinse_progress: float = 0.0
var dry_progress: float = 0.0

func _ready():
	ui_panel.visible = false
	
	start_button.pressed.connect(_start_game)
	quit_button.pressed.connect(_quit_game)
	scrub_button.pressed.connect(_scrub_dish)
	rinse_button.pressed.connect(_rinse_dish)
	dry_button.pressed.connect(_dry_dish)
	
	_reset_ui()

func interact(player: Node):
	ui_panel.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_reset_ui()

func _start_game():
	is_game_active = true
	dishes_completed = 0
	perfect_cleans = 0
	time_remaining = time_limit
	total_score = 0.0
	
	start_button.visible = false
	_start_new_dish()
	
	game_started.emit()

func _start_new_dish():
	current_dish_state = DishState.DIRTY
	current_phase = GamePhase.SCRUBBING
	scrub_progress = 0.0
	rinse_progress = 0.0
	dry_progress = 0.0
	current_cleanliness = 0.0
	
	_update_ui()
	instruction_label.text = "¡Friega el plato! Haz clic en FREGAR varias veces"

func _scrub_dish():
	if current_phase != GamePhase.SCRUBBING:
		return
	
	# Aumentar progreso de fregado con cada clic
	scrub_progress += randf_range(0.15, 0.25)
	scrub_progress = min(scrub_progress, 1.0)
	
	current_cleanliness = scrub_progress
	
	if scrub_progress >= 1.0:
		current_dish_state = DishState.SCRUBBED
		current_phase = GamePhase.RINSING
		instruction_label.text = "¡Bien! Ahora ENJUAGA el plato"
	
	_update_ui()

func _rinse_dish():
	if current_phase != GamePhase.RINSING:
		return
	
	# Aumentar progreso de enjuague
	rinse_progress += randf_range(0.2, 0.3)
	rinse_progress = min(rinse_progress, 1.0)
	
	# Si enjuagas mal, puedes perder limpieza
	if randf() < 0.1:  # 10% chance de salpicar jabón
		scrub_progress = max(scrub_progress - 0.1, 0.5)
	
	if rinse_progress >= 1.0:
		current_dish_state = DishState.RINSED
		current_phase = GamePhase.DRYING
		instruction_label.text = "¡Casi listo! SECA el plato"
	
	_update_ui()

func _dry_dish():
	if current_phase != GamePhase.DRYING:
		return
	
	# Aumentar progreso de secado
	dry_progress += randf_range(0.25, 0.35)
	dry_progress = min(dry_progress, 1.0)
	
	if dry_progress >= 1.0:
		current_dish_state = DishState.DRIED
		current_phase = GamePhase.COMPLETE
		_complete_dish()
	
	_update_ui()

func _complete_dish():
	dishes_completed += 1
	
	# Calcular puntaje basado en limpieza
	var dish_score = base_pay_per_dish
	
	# Bonus por limpieza perfecta
	if scrub_progress >= 1.0 and rinse_progress >= 1.0 and dry_progress >= 1.0:
		perfect_cleans += 1
		dish_score += perfect_clean_bonus
		instruction_label.text = "¡PERFECTO! +$%.0f" % (base_pay_per_dish + perfect_clean_bonus)
	else:
		instruction_label.text = "Completado. +$%.0f" % base_pay_per_dish
	
	total_score += dish_score
	
	# Verificar si quedan más platos
	if dishes_completed >= dishes_to_clean:
		_end_game()
	else:
		# Pequeña pausa antes del siguiente plato
		await get_tree().create_timer(1.0).timeout
		_start_new_dish()

func _end_game():
	is_game_active = false
	
	# Bonus por velocidad
	var time_bonus = 0.0
	if time_remaining > 0:
		time_bonus = time_remaining * 0.5
	
	total_score += time_bonus
	
	# Pagar al jugador
	PlayerData.add_money(total_score)
	
	instruction_label.text = "¡Trabajo terminado!\nPlatos perfectos: %d/%d\nTotal ganado: $%.0f" % [perfect_cleans, dishes_to_clean, total_score]
	
	start_button.visible = true
	start_button.text = "Jugar de nuevo"
	
	game_completed.emit(total_score)

func _process(delta):
	if is_game_active:
		time_remaining -= delta
		
		if time_remaining <= 0:
			time_remaining = 0
			instruction_label.text = "¡Se acabó el tiempo! Ganaste $%.0f" % total_score
			_end_game()
		
		_update_ui()

func _update_ui():
	progress_label.text = "Platos: %d/%d" % [dishes_completed, dishes_to_clean]
	timer_label.text = "Tiempo: %.1fs" % time_remaining
	score_label.text = "Dinero: $%.0f" % total_score
	
	# Actualizar medidor de limpieza
	var total_progress = (scrub_progress + rinse_progress + dry_progress) / 3.0
	clean_meter.value = total_progress * 100.0
	
	# Estado de los botones
	scrub_button.disabled = current_phase != GamePhase.SCRUBBING
	rinse_button.disabled = current_phase != GamePhase.RINSING
	dry_button.disabled = current_phase != GamePhase.DRYING
	
	# Colores del medidor según progreso
	if total_progress < 0.33:
		clean_meter.modulate = Color.RED
	elif total_progress < 0.66:
		clean_meter.modulate = Color.YELLOW
	else:
		clean_meter.modulate = Color.GREEN

func _reset_ui():
	is_game_active = false
	dishes_completed = 0
	time_remaining = time_limit
	total_score = 0.0
	
	start_button.visible = true
	start_button.text = "Comenzar trabajo"
	instruction_label.text = "Lava %d platos en %.0f segundos\nPlatos perfectos dan bonus!" % [dishes_to_clean, time_limit]
	
	_update_ui()

func _quit_game():
	ui_panel.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	if is_game_active:
		# Dar dinero proporcional si sale a mitad del juego
		PlayerData.add_money(total_score)
		game_completed.emit(total_score)
