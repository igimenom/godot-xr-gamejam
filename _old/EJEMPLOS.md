# 📖 Ejemplos de Código - Gran Casino Imperial

Ejemplos prácticos de cómo usar y extender el sistema.

## 🎮 Ejemplos de Gameplay

### 1. Agregar Dinero al Jugador

```gdscript
# Simple
PlayerData.add_money(100)

# Con verificación
if PlayerData.has_money(50):
    PlayerData.remove_money(50)
    print("Compra exitosa")
else:
    print("No tienes suficiente dinero")

# Escuchar cambios
func _ready():
    PlayerData.money_changed.connect(_on_money_changed)

func _on_money_changed(new_amount: float):
    print("Tu dinero ahora es: $%.0f" % new_amount)
```

### 2. Consumir Sustancias

```gdscript
# Consumir alcohol
PlayerData.consume_substance(PlayerData.SubstanceType.ALCOHOL, 1.0)

# Consumir marihuana
PlayerData.consume_substance(PlayerData.SubstanceType.MARIJUANA, 1.0)

# Verificar efectos activos
if PlayerData.drug_effects.has("alcohol"):
    print("Estás borracho")

# Obtener intensidad total
var intensity = PlayerData.get_total_effect_intensity()
print("Intensidad de efectos: %.0f%%" % (intensity * 100))
```

### 3. Sistema de Búsqueda

```gdscript
# Aumentar nivel de búsqueda
PlayerData.increase_wanted_level()

# Limpiar búsqueda
PlayerData.clear_wanted_level()

# Verificar nivel actual
if PlayerData.wanted_level >= 3:
    print("¡Búsqueda alta! Cuidado con la policía")

# Escuchar cambios
PlayerData.wanted_level_changed.connect(_on_wanted_changed)

func _on_wanted_changed(new_level: int):
    if new_level > 0:
        print("⭐ Nivel de búsqueda: %d" % new_level)
```

## 🎰 Ejemplos de Casino

### 4. Crear Nuevo Juego de Casino (Dados)

```gdscript
extends Node3D

signal game_started
signal game_ended(won: bool, payout: float)

@export var min_bet: float = 10.0

@onready var ui_panel: Control = $UI/DicePanel
@ontml var bet_input: SpinBox = $UI/DicePanel/BetInput
@ontml var roll_button: Button = $UI/DicePanel/RollButton
@ontml var result_label: Label = $UI/DicePanel/ResultLabel

var current_bet: float = 10.0

func _ready():
    ui_panel.visible = false
    roll_button.pressed.connect(_on_roll_pressed)
    bet_input.value_changed.connect(func(val): current_bet = val)

func interact(player: Node):
    if PlayerData.money < min_bet:
        _show_message("Necesitas al menos $%.0f" % min_bet)
        return
    
    ui_panel.visible = true
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_roll_pressed():
    if not PlayerData.has_money(current_bet):
        _show_message("No tienes suficiente dinero")
        return
    
    # Deducir apuesta
    PlayerData.remove_money(current_bet)
    game_started.emit()
    
    # Lanzar dados
    var dice1 = randi() % 6 + 1
    var dice2 = randi() % 6 + 1
    var total = dice1 + dice2
    
    result_label.text = "🎲 %d + 🎲 %d = %d" % [dice1, dice2, total]
    
    # Determinar resultado (ejemplo: 7 u 11 gana)
    var won = total == 7 or total == 11
    var payout = current_bet * 2 if won else 0
    
    if won:
        PlayerData.add_money(payout)
        _show_message("¡Ganaste $%.0f!" % payout)
    else:
        _show_message("Perdiste")
    
    game_ended.emit(won, payout)

func _show_message(text: String):
    result_label.text = text
```

### 5. Extender Blackjack con Nuevas Reglas

```gdscript
# Heredar del blackjack existente
extends "res://scripts/casino/blackjack_table.gd"

# Agregar regla de split
func _on_split_pressed():
    if player_hand.size() != 2:
        return
    
    if player_hand[0]["rank"] != player_hand[1]["rank"]:
        _show_message("Las cartas deben ser iguales para split")
        return
    
    if not PlayerData.has_money(current_bet):
        _show_message("No tienes suficiente para split")
        return
    
    # Separar mano
    var split_hand = [player_hand.pop_back()]
    
    # Duplicar apuesta
    PlayerData.remove_money(current_bet)
    
    # Dar carta adicional a cada mano
    _deal_card(player_hand)
    _deal_card(split_hand)
    
    # Jugar ambas manos...
```

## 🤖 Ejemplos de NPCs

### 6. Crear NPC Personalizado (Vendedor)

```gdscript
extends CharacterBody3D

@export var dialogue: String = "¿Quieres comprar algo?"
@export var items_for_sale: Array[Dictionary] = []

var player_in_range: bool = false

func _ready():
    # Agregar área de detección
    var area = Area3D.new()
    area.body_entered.connect(_on_player_entered)
    area.body_exited.connect(_on_player_exited)
    add_child(area)
    
    var collision = CollisionShape3D.new()
    var sphere = SphereShape3D.new()
    sphere.radius = 3.0
    collision.shape = sphere
    area.add_child(collision)

func _process(_delta):
    if player_in_range and Input.is_action_just_pressed("interact"):
        _show_shop()

func _on_player_entered(body):
    if body.is_in_group("player"):
        player_in_range = true
        _show_prompt("Presiona E para hablar")

func _on_player_exited(body):
    if body.is_in_group("player"):
        player_in_range = false

func _show_shop():
    # Mostrar UI de tienda
    print(dialogue)
    for item in items_for_sale:
        print("- %s: $%.0f" % [item["name"], item["price"]])

func _show_prompt(text: String):
    # Mostrar Label3D sobre el NPC
    pass
```

### 7. IA con Comportamiento Complejo

```gdscript
extends CharacterBody3D

enum Behavior {
    IDLE,
    WANDER,
    TALK,
    GAMBLE,
    LEAVE
}

var current_behavior: Behavior = Behavior.IDLE
var behavior_timer: float = 0.0
var target_position: Vector3

func _ready():
    _choose_random_behavior()

func _physics_process(delta):
    behavior_timer -= delta
    
    if behavior_timer <= 0:
        _choose_random_behavior()
    
    match current_behavior:
        Behavior.IDLE:
            velocity = Vector3.ZERO
        
        Behavior.WANDER:
            _wander_randomly()
        
        Behavior.GAMBLE:
            _go_to_casino_table()
        
        Behavior.LEAVE:
            _exit_casino()
    
    move_and_slide()

func _choose_random_behavior():
    var behaviors = [Behavior.IDLE, Behavior.WANDER, Behavior.GAMBLE]
    current_behavior = behaviors[randi() % behaviors.size()]
    behavior_timer = randf_range(5.0, 15.0)

func _wander_randomly():
    if global_position.distance_to(target_position) < 1.0:
        target_position = global_position + Vector3(
            randf_range(-10, 10),
            0,
            randf_range(-10, 10)
        )
    
    var direction = (target_position - global_position).normalized()
    velocity = direction * 2.0

func _go_to_casino_table():
    var tables = get_tree().get_nodes_in_group("casino_tables")
    if tables.size() > 0:
        var table = tables[randi() % tables.size()]
        target_position = table.global_position
        
        var direction = (target_position - global_position).normalized()
        velocity = direction * 3.0

func _exit_casino():
    var exit = get_tree().get_first_node_in_group("casino_exit")
    if exit:
        target_position = exit.global_position
        var direction = (target_position - global_position).normalized()
        velocity = direction * 4.0
```

## 🚗 Ejemplos de Tráfico

### 8. Sistema de Semáforos

```gdscript
extends Node3D

signal light_changed(color: String)

enum LightState {
    RED,
    YELLOW,
    GREEN
}

@export var red_duration: float = 10.0
@export var yellow_duration: float = 3.0
@export var green_duration: float = 15.0

var current_state: LightState = LightState.RED
var timer: float = 0.0

@ontml var red_light: MeshInstance3D = $RedLight
@ontml var yellow_light: MeshInstance3D = $YellowLight
@ontml var green_light: MeshInstance3D = $GreenLight

func _ready():
    _update_lights()

func _process(delta):
    timer += delta
    
    var duration = _get_current_duration()
    
    if timer >= duration:
        timer = 0.0
        _next_state()

func _next_state():
    match current_state:
        LightState.RED:
            current_state = LightState.GREEN
        LightState.YELLOW:
            current_state = LightState.RED
        LightState.GREEN:
            current_state = LightState.YELLOW
    
    _update_lights()
    light_changed.emit(_get_state_name())

func _get_current_duration() -> float:
    match current_state:
        LightState.RED:
            return red_duration
        LightState.YELLOW:
            return yellow_duration
        LightState.GREEN:
            return green_duration
    return 0.0

func _update_lights():
    red_light.visible = current_state == LightState.RED
    yellow_light.visible = current_state == LightState.YELLOW
    green_light.visible = current_state == LightState.GREEN

func _get_state_name() -> String:
    match current_state:
        LightState.RED: return "red"
        LightState.YELLOW: return "yellow"
        LightState.GREEN: return "green"
    return ""

func can_vehicles_pass() -> bool:
    return current_state == LightState.GREEN
```

### 9. Vehículos que Respetan Semáforos

```gdscript
extends "res://scripts/traffic/vehicle.gd"

var nearest_traffic_light: Node3D = null
var is_stopped_at_light: bool = false

func _physics_process(delta):
    _check_traffic_lights()
    
    if is_stopped_at_light:
        # Detener el vehículo
        linear_velocity = linear_velocity.lerp(Vector3.ZERO, 5.0 * delta)
        return
    
    # Comportamiento normal
    super._physics_process(delta)

func _check_traffic_lights():
    # Buscar semáforo adelante
    var space_state = get_world_3d().direct_space_state
    var ray_origin = global_position + Vector3(0, 1, 0)
    var ray_direction = -global_transform.basis.z * 10.0
    
    var query = PhysicsRayQueryParameters3D.create(
        ray_origin,
        ray_origin + ray_direction
    )
    
    var result = space_state.intersect_ray(query)
    
    if result:
        var collider = result.collider
        if collider.is_in_group("traffic_light"):
            nearest_traffic_light = collider
            is_stopped_at_light = not collider.can_vehicles_pass()
            return
    
    nearest_traffic_light = null
    is_stopped_at_light = false
```

## 🎨 Ejemplos de Efectos Visuales

### 10. Efecto de Cámara Lenta (Bullet Time)

```gdscript
extends Node

var is_slow_motion: bool = false
var normal_time_scale: float = 1.0
var slow_time_scale: float = 0.3

func _process(_delta):
    if Input.is_action_just_pressed("activate_bullet_time"):
        toggle_bullet_time()

func toggle_bullet_time():
    is_slow_motion = !is_slow_motion
    
    if is_slow_motion:
        Engine.time_scale = slow_time_scale
        _apply_visual_effects()
    else:
        Engine.time_scale = normal_time_scale
        _remove_visual_effects()

func _apply_visual_effects():
    # Aplicar desaturación, motion blur, etc.
    var camera = get_viewport().get_camera_3d()
    if camera:
        # Agregar efectos de post-processing
        pass

func _remove_visual_effects():
    var camera = get_viewport().get_camera_3d()
    if camera:
        # Remover efectos
        pass
```

### 11. Partículas de Fichas de Casino

```gdscript
extends GPUParticles3D

func _ready():
    # Configurar partículas
    amount = 50
    lifetime = 2.0
    explosiveness = 0.8
    
    # Material
    var material = ParticleProcessMaterial.new()
    material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
    material.emission_sphere_radius = 0.5
    material.direction = Vector3(0, 1, 0)
    material.spread = 45.0
    material.initial_velocity_min = 3.0
    material.initial_velocity_max = 5.0
    material.gravity = Vector3(0, -9.8, 0)
    
    process_material = material
    
    # Mesh (ficha)
    var mesh = CylinderMesh.new()
    mesh.top_radius = 0.1
    mesh.bottom_radius = 0.1
    mesh.height = 0.02
    
    draw_pass_1 = mesh

func spawn_win_particles():
    emitting = true
```

## 🔧 Ejemplos de Utilidades

### 12. Sistema de Guardado Extendido

```gdscript
extends Node

const SAVE_PATH = "user://extended_save.tres"

class SaveData:
    extends Resource
    
    @export var money: float
    @export var wanted_level: int
    @export var position: Vector3
    @export var casino_reputation: Dictionary
    @export var owned_items: Array[String]
    @export var completed_missions: Array[String]

func save_game():
    var save_data = SaveData.new()
    
    # Datos del jugador
    save_data.money = PlayerData.money
    save_data.wanted_level = PlayerData.wanted_level
    
    # Posición
    var player = get_tree().get_first_node_in_group("player")
    if player:
        save_data.position = player.global_position
    
    # Datos adicionales
    save_data.casino_reputation = {
        "casino_low": 50,
        "casino_mid": 30,
        "casino_high": 10
    }
    
    # Guardar
    ResourceSaver.save(save_data, SAVE_PATH)
    print("Juego guardado")

func load_game() -> bool:
    if not ResourceLoader.exists(SAVE_PATH):
        return false
    
    var save_data = ResourceLoader.load(SAVE_PATH) as SaveData
    if not save_data:
        return false
    
    # Restaurar datos
    PlayerData.money = save_data.money
    PlayerData.wanted_level = save_data.wanted_level
    
    # Restaurar posición
    var player = get_tree().get_first_node_in_group("player")
    if player:
        player.global_position = save_data.position
    
    print("Juego cargado")
    return true
```

### 13. Sistema de Logros

```gdscript
extends Node

signal achievement_unlocked(achievement_id: String)

var achievements = {
    "first_win": {
        "name": "Primera Victoria",
        "description": "Gana tu primer juego en el casino",
        "unlocked": false
    },
    "high_roller": {
        "name": "Alto Apostador",
        "description": "Apuesta más de $1000 en una sola mano",
        "unlocked": false
    },
    "escape_artist": {
        "name": "Artista del Escape",
        "description": "Escapa de la policía 5 veces",
        "unlocked": false
    }
}

func _ready():
    # Conectar a eventos del juego
    _connect_to_game_events()

func _connect_to_game_events():
    # Ejemplo: conectar a fin de juego de casino
    var tables = get_tree().get_nodes_in_group("casino_tables")
    for table in tables:
        if table.has_signal("game_ended"):
            table.game_ended.connect(_on_game_ended)

func _on_game_ended(won: bool, amount: float):
    if won and not achievements["first_win"]["unlocked"]:
        unlock_achievement("first_win")
    
    if amount >= 1000 and not achievements["high_roller"]["unlocked"]:
        unlock_achievement("high_roller")

func unlock_achievement(achievement_id: String):
    if not achievements.has(achievement_id):
        return
    
    if achievements[achievement_id]["unlocked"]:
        return
    
    achievements[achievement_id]["unlocked"] = true
    achievement_unlocked.emit(achievement_id)
    
    # Mostrar notificación
    _show_achievement_notification(achievement_id)

func _show_achievement_notification(achievement_id: String):
    var achievement = achievements[achievement_id]
    print("🏆 Logro desbloqueado: ", achievement["name"])
    print("   ", achievement["description"])
```

## 🎯 Ejemplos de Testing

### 14. Test de Juego de Casino

```gdscript
extends GutTest

# Testing framework: GUT (Godot Unit Test)
# https://github.com/bitwes/Gut

var blackjack_table: Node3D

func before_each():
    blackjack_table = load("res://scripts/casino/blackjack_table.gd").new()
    add_child_autofree(blackjack_table)

func test_deal_card():
    var deck = blackjack_table._create_deck()
    assert_eq(deck.size(), 52, "El mazo debe tener 52 cartas")

func test_calculate_hand_value():
    var hand = [
        {"rank": "10", "value": 10},
        {"rank": "A", "value": 11}
    ]
    var value = blackjack_table._calculate_hand_value(hand)
    assert_eq(value, 21, "10 + As debe ser 21")

func test_blackjack_payout():
    PlayerData.money = 100
    blackjack_table.current_bet = 10
    
    # Simular blackjack
    blackjack_table._end_game(true, 25)  # Blackjack paga 2.5x
    
    assert_eq(PlayerData.money, 125, "Debe ganar $25")
```

---

## 📚 Recursos Adicionales

- **Godot Docs**: https://docs.godotengine.org
- **GDScript Guide**: https://gdscript.com
- **Godot Recipes**: https://kidscancode.org/godot_recipes/4.x/

¿Necesitas más ejemplos? Consulta el código fuente en `scripts/` - está bien comentado y sigue las mejores prácticas.
