extends Node

# Datos del jugador persistentes
var money: float = 200.0
var wanted_level: int = 0
var is_drunk: bool = false
var drunk_level: float = 0.0
var drug_effects: Dictionary = {}

# Estado de sustancias
enum SubstanceType {
	ALCOHOL,
	MARIJUANA,
	COCAINE,
	LSD
}

signal money_changed(new_amount)
signal wanted_level_changed(new_level)
signal substance_consumed(type, amount)

func _ready():
	pass

func add_money(amount: float):
	money += amount
	money_changed.emit(money)
	
func remove_money(amount: float) -> bool:
	if money >= amount:
		money -= amount
		money_changed.emit(money)
		return true
	return false
	
func has_money(amount: float) -> bool:
	return money >= amount

func increase_wanted_level():
	wanted_level = min(wanted_level + 1, 5)
	wanted_level_changed.emit(wanted_level)
	
func decrease_wanted_level():
	wanted_level = max(wanted_level - 1, 0)
	wanted_level_changed.emit(wanted_level)
	
func clear_wanted_level():
	wanted_level = 0
	wanted_level_changed.emit(wanted_level)

# Sistema de sustancias mejorado
func consume_substance(type: SubstanceType, amount: float = 1.0):
	match type:
		SubstanceType.ALCOHOL:
			_consume_alcohol(amount)
		SubstanceType.MARIJUANA:
			_consume_marijuana(amount)
		SubstanceType.COCAINE:
			_consume_cocaine(amount)
		SubstanceType.LSD:
			_consume_lsd(amount)
	
	substance_consumed.emit(type, amount)

func _consume_alcohol(amount: float):
	drunk_level += amount * 0.2
	drunk_level = min(drunk_level, 1.0)
	is_drunk = drunk_level > 0.3
	
	if not drug_effects.has("alcohol"):
		drug_effects["alcohol"] = {
			"intensity": 0.0,
			"duration": 0.0,
			"start_time": Time.get_ticks_msec()
		}
	
	drug_effects["alcohol"]["intensity"] = drunk_level
	drug_effects["alcohol"]["duration"] = 60.0 + (amount * 30.0)  # Segundos
	drug_effects["alcohol"]["start_time"] = Time.get_ticks_msec()

func _consume_marijuana(amount: float):
	if not drug_effects.has("marijuana"):
		drug_effects["marijuana"] = {
			"intensity": 0.0,
			"duration": 0.0,
			"start_time": Time.get_ticks_msec()
		}
	
	drug_effects["marijuana"]["intensity"] = min(0.8, amount * 0.4)
	drug_effects["marijuana"]["duration"] = 120.0  # 2 minutos
	drug_effects["marijuana"]["start_time"] = Time.get_ticks_msec()

func _consume_cocaine(amount: float):
	if not drug_effects.has("cocaine"):
		drug_effects["cocaine"] = {
			"intensity": 0.0,
			"duration": 0.0,
			"start_time": Time.get_ticks_msec()
		}
	
	drug_effects["cocaine"]["intensity"] = min(1.0, amount * 0.5)
	drug_effects["cocaine"]["duration"] = 45.0  # 45 segundos de efecto intenso
	drug_effects["cocaine"]["start_time"] = Time.get_ticks_msec()

func _consume_lsd(amount: float):
	if not drug_effects.has("lsd"):
		drug_effects["lsd"] = {
			"intensity": 0.0,
			"duration": 0.0,
			"start_time": Time.get_ticks_msec()
		}
	
	drug_effects["lsd"]["intensity"] = min(1.0, amount * 0.6)
	drug_effects["lsd"]["duration"] = 300.0  # 5 minutos de trip
	drug_effects["lsd"]["start_time"] = Time.get_ticks_msec()

func _process(delta):
	# Disminuir efectos con el tiempo
	for substance in drug_effects.keys():
		var effect = drug_effects[substance]
		var elapsed = (Time.get_ticks_msec() - effect["start_time"]) / 1000.0
		
		if elapsed >= effect["duration"]:
			drug_effects.erase(substance)
			if substance == "alcohol":
				drunk_level = 0.0
				is_drunk = false
		else:
			# Disminuir gradualmente la intensidad
			var remaining_ratio = 1.0 - (elapsed / effect["duration"])
			effect["intensity"] *= remaining_ratio

func has_visible_drugs() -> bool:
	# Verifica si el jugador tiene drogas visibles en la mano
	return drug_effects.size() > 0 and randf() < 0.3  # 30% chance si tiene efectos activos

func get_total_effect_intensity() -> float:
	var total = 0.0
	for effect in drug_effects.values():
		total += effect["intensity"]
	return min(total, 1.0)
