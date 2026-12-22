extends Node3D

# Tragaperras mejorada con parada automática

signal spin_started
signal spin_stopped(result: Array, won: bool, payout: float)

@export var bet_amount: float = 5.0
@export var spin_duration: float = 2.0

# Símbolos y pagos
var symbols = ["🍒", "🍋", "🍊", "🍇", "💎", "7️⃣", "⭐"]
var payouts = {
	"🍒🍒🍒": 10,
	"🍋🍋🍋": 15,
	"🍊🍊🍊": 20,
	"🍇🍇🍇": 25,
	"💎💎💎": 50,
	"7️⃣7️⃣7️⃣": 100,
	"⭐⭐⭐": 500
}

# Nodos
@onready var reel1_label: Label = $UI/SlotMachinePanel/ReelsContainer/Reel1
@onready var reel2_label: Label = $UI/SlotMachinePanel/ReelsContainer/Reel2
@onready var reel3_label: Label = $UI/SlotMachinePanel/ReelsContainer/Reel3
@onready var result_label: Label = $UI/SlotMachinePanel/ResultLabel
@onready var bet_label: Label = $UI/SlotMachinePanel/BetLabel
@onready var payout_label: Label = $UI/SlotMachinePanel/PayoutLabel
@onready var spin_button: Button = $UI/SlotMachinePanel/SpinButton
@onready var ui_panel: Control = $UI/SlotMachinePanel

var is_spinning: bool = false
var spin_timer: float = 0.0
var final_result: Array = []

func _ready():
	ui_panel.visible = false
	spin_button.pressed.connect(_on_spin_button_pressed)
	_update_ui()

func interact(player: Node):
	if PlayerData.money < bet_amount:
		_show_result("No tienes suficiente dinero")
		return
	
	ui_panel.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_update_ui()

func _on_spin_button_pressed():
	if is_spinning:
		return
	
	if PlayerData.money < bet_amount:
		_show_result("No tienes suficiente dinero")
		return
	
	# Deducir apuesta
	PlayerData.remove_money(bet_amount)
	
	# Iniciar giro automático
	_start_spin()

func _start_spin():
	is_spinning = true
	spin_timer = 0.0
	spin_started.emit()
	
	# Generar resultado final inmediatamente
	final_result = [
		symbols[randi() % symbols.size()],
		symbols[randi() % symbols.size()],
		symbols[randi() % symbols.size()]
	]
	
	spin_button.disabled = true
	_show_result("Girando...")
	_update_ui()

func _process(delta):
	if is_spinning:
		spin_timer += delta
		
		# Animación de giro (símbolos cambiando)
		if spin_timer < spin_duration:
			_animate_reels(delta)
		else:
			# Detener automáticamente
			_stop_spin()

func _animate_reels(delta: float):
	# Cambiar símbolos rápidamente durante el giro
	var speed = 10.0  # Cambios por segundo
	
	if int(spin_timer * speed) != int((spin_timer - delta) * speed):
		reel1_label.text = symbols[randi() % symbols.size()]
		reel2_label.text = symbols[randi() % symbols.size()]
		reel3_label.text = symbols[randi() % symbols.size()]

func _stop_spin():
	is_spinning = false
	
	# Mostrar resultado final
	reel1_label.text = final_result[0]
	reel2_label.text = final_result[1]
	reel3_label.text = final_result[2]
	
	# Calcular pago
	var result_string = "".join(final_result)
	var payout = 0.0
	var won = false
	
	if payouts.has(result_string):
		payout = payouts[result_string] * bet_amount
		won = true
		PlayerData.add_money(payout)
		_show_result("¡GANASTE $%.0f!" % payout)
	else:
		# Verificar si hay 2 símbolos iguales (pago menor)
		if final_result[0] == final_result[1] or final_result[1] == final_result[2]:
			payout = bet_amount * 2
			won = true
			PlayerData.add_money(payout)
			_show_result("2 iguales - Ganas $%.0f" % payout)
		else:
			_show_result("Perdiste - Intenta de nuevo")
	
	spin_stopped.emit(final_result, won, payout)
	spin_button.disabled = false
	_update_ui()

func _update_ui():
	bet_label.text = "Apuesta: $%.0f" % bet_amount
	payout_label.text = "Dinero: $%.0f" % PlayerData.money
	spin_button.disabled = is_spinning or PlayerData.money < bet_amount

func _show_result(text: String):
	result_label.text = text
