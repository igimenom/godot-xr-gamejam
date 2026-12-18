extends Node

var current_scene: Node = null
var paused: bool = false

# Configuración de casinos
var casino_requirements = {
	"casino_low": {"min_money": 0, "name": "Casino Barato"},
	"casino_mid": {"min_money": 500, "name": "Casino Imperial"},
	"casino_high": {"min_money": 2000, "name": "Casino Royal VIP"}
}

func _ready():
	var root = get_tree().root
	current_scene = root.get_child(root.get_child_count() - 1)

func change_scene(path: String):
	call_deferred("_deferred_change_scene", path)

func _deferred_change_scene(path: String):
	if current_scene:
		current_scene.free()
	
	var new_scene = load(path)
	current_scene = new_scene.instantiate()
	
	get_tree().root.add_child(current_scene)
	get_tree().current_scene = current_scene

func can_enter_casino(casino_id: String) -> Dictionary:
	if not casino_requirements.has(casino_id):
		return {"allowed": true, "reason": ""}
	
	var req = casino_requirements[casino_id]
	if PlayerData.money < req["min_money"]:
		return {
			"allowed": false, 
			"reason": "Necesitas al menos $%d para entrar a %s" % [req["min_money"], req["name"]]
		}
	
	return {"allowed": true, "reason": ""}

func toggle_pause():
	paused = !paused
	get_tree().paused = paused

func save_game():
	var save_data = {
		"money": PlayerData.money,
		"wanted_level": PlayerData.wanted_level,
		"drunk_level": PlayerData.drunk_level
	}
	
	var save_file = FileAccess.open("user://savegame.save", FileAccess.WRITE)
	save_file.store_var(save_data)
	save_file.close()

func load_game():
	if not FileAccess.file_exists("user://savegame.save"):
		return false
	
	var save_file = FileAccess.open("user://savegame.save", FileAccess.READ)
	var save_data = save_file.get_var()
	save_file.close()
	
	PlayerData.money = save_data.get("money", 200.0)
	PlayerData.wanted_level = save_data.get("wanted_level", 0)
	PlayerData.drunk_level = save_data.get("drunk_level", 0.0)
	
	return true
