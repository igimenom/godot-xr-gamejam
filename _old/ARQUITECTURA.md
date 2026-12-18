# 🏗️ Arquitectura del Proyecto - Gran Casino Imperial

## Visión General

Este documento describe la arquitectura de código del proyecto Gran Casino Imperial, un juego de casino en primera persona con elementos de mundo abierto.

## Principios de Diseño

1. **Modularidad**: Cada sistema es independiente y comunicado mediante señales
2. **Singleton Pattern**: Datos globales (GameManager, PlayerData) como AutoLoad
3. **Separación de Responsabilidades**: Lógica de juego separada de presentación
4. **Reutilización**: Componentes genéricos que pueden extenderse
5. **Performance First**: Pooling, culling y optimizaciones desde el diseño

## Estructura de Carpetas

```
vrgame/
├── project.godot           # Configuración del proyecto
├── README.md               # Documentación principal
├── GUIA_RAPIDA.md         # Guía de setup
├── TODO.md                 # Lista de tareas
├── ARQUITECTURA.md         # Este archivo
│
├── scenes/                 # Escenas del juego
│   ├── main_menu.tscn
│   ├── casino_world.tscn
│   ├── player.tscn
│   ├── vehicle.tscn
│   └── ...
│
├── scripts/                # Scripts GDScript
│   ├── singletons/        # AutoLoad globals
│   │   ├── game_manager.gd
│   │   └── player_data.gd
│   │
│   ├── player/            # Sistema del jugador
│   │   └── player_controller.gd
│   │
│   ├── npc/               # NPCs y AI
│   │   ├── police_officer.gd
│   │   └── pedestrian.gd
│   │
│   ├── traffic/           # Sistema de tráfico
│   │   ├── vehicle.gd
│   │   └── traffic_manager.gd
│   │
│   ├── casino/            # Juegos de casino
│   │   ├── blackjack_table.gd
│   │   ├── poker_table.gd
│   │   ├── slot_machine.gd
│   │   ├── roulette_table.gd
│   │   └── casino_entrance.gd
│   │
│   ├── minigames/         # Minijuegos adicionales
│   │   └── dish_washing_game.gd
│   │
│   ├── items/             # Items del mundo
│   │   └── consumable_item.gd
│   │
│   ├── vr/                # Soporte VR
│   │   └── vr_player_controller.gd
│   │
│   ├── ui/                # Interfaces de usuario
│   │   └── main_menu.gd
│   │
│   └── utils/             # Utilidades
│       └── debug_tools.gd
│
├── shaders/                # Shaders personalizados
│   └── drug_effects.gdshader
│
├── assets/                 # Assets del juego (crear)
│   ├── models/
│   ├── textures/
│   ├── audio/
│   └── fonts/
│
└── addons/                 # Plugins de terceros (futuro)
```

## Sistemas Principales

### 1. Sistema de Gestión Global (Singletons)

#### GameManager
**Responsabilidad**: Gestión de escenas, configuración de casinos, pausas

```gdscript
Funciones principales:
- change_scene(path: String)
- can_enter_casino(casino_id: String) -> Dictionary
- toggle_pause()
- save_game() / load_game()
```

**Uso**:
```gdscript
GameManager.change_scene("res://scenes/casino_world.tscn")
var can_enter = GameManager.can_enter_casino("casino_high")
```

#### PlayerData
**Responsabilidad**: Estado persistente del jugador

```gdscript
Datos:
- money: float
- wanted_level: int
- drug_effects: Dictionary
- drunk_level: float

Señales:
- money_changed(new_amount)
- wanted_level_changed(new_level)
- substance_consumed(type, amount)

Funciones principales:
- add_money(amount) / remove_money(amount)
- consume_substance(type, amount)
- increase_wanted_level() / clear_wanted_level()
```

**Uso**:
```gdscript
PlayerData.money_changed.connect(_on_money_changed)
PlayerData.add_money(100)
PlayerData.consume_substance(PlayerData.SubstanceType.ALCOHOL, 1.0)
```

### 2. Sistema del Jugador

#### PlayerController (Desktop/Normal)
**Responsabilidad**: Movimiento, interacciones, efectos visuales

```gdscript
Componentes:
- CharacterBody3D: Física del personaje
- CameraPivot: Rotación de cámara
- FirstPersonCamera / ThirdPersonCamera
- InteractionRay: Detección de interacciones
- UI: HUD y efectos de drogas

Métodos públicos:
- _rotate_camera(relative: Vector2)
- _toggle_camera_perspective()
- _try_interact()
- _try_steal()
- _try_bribe_police()
```

**Efectos de Drogas**:
- Modifica velocidad de movimiento
- Aplica efectos visuales mediante shader
- Afecta precisión de controles

#### VRPlayerController
**Responsabilidad**: Control específico para VR

```gdscript
Componentes:
- XROrigin3D: Origen del sistema VR
- XRCamera3D: Cámara VR
- XRController3D (x2): Controladores izq/der
- WristUI: Interfaz en muñeca

Métodos públicos:
- _move_player(input_vector, delta)
- _try_grab_object(controller)
- _try_interact(controller)
```

### 3. Sistema de NPCs

#### Pedestrian
**Responsabilidad**: Peatones que pueden ser robados

```gdscript
Comportamiento:
- Patrulla por waypoints
- Cartera con cantidad aleatoria
- Reacciona al ser robado (huye, alerta policía)

Métodos públicos:
- get_robbed() -> float
```

#### PoliceOfficer
**Responsabilidad**: Aplicar la ley, perseguir criminales

```gdscript
Estados (FSM):
- PATROL: Ronda normal
- INVESTIGATE: Busca jugador
- CHASE: Persecución activa
- ARREST: Detención

Detección:
- Visión por raycast
- Detecta drogas visibles
- Responde al nivel de búsqueda

Métodos públicos:
- is_police() -> bool
```

**Comunicación con otros sistemas**:
```gdscript
# Pedestrian alerta a policía
cop.report_crime(global_position)

# Player soborna a policía
if npc.is_police() and PlayerData.has_money(150):
    PlayerData.clear_wanted_level()
```

### 4. Sistema de Tráfico

#### Vehicle
**Responsabilidad**: Vehículo individual con navegación

```gdscript
Componentes:
- VehicleBody3D: Física del vehículo
- NavigationAgent3D: Navegación

Métodos públicos:
- set_path(waypoints: Array[Vector3])
```

#### TrafficManager
**Responsabilidad**: Spawn y gestión de vehículos

```gdscript
Funcionalidad:
- Spawn automático cada N segundos
- Límite máximo de vehículos
- Rutas configurables por spawn point
- Reciclaje de vehículos

Configuración:
SpawnPoints → cada uno con Waypoints hijos
```

### 5. Sistema de Casino

Todos los juegos siguen un patrón similar:

```gdscript
Patrón Base:
- interact(player: Node)        # Abrir juego
- _start_game()                  # Iniciar ronda
- _place_bet(amount: float)      # Apostar
- _end_game(won: bool, payout)   # Finalizar

Señales comunes:
- game_started
- game_ended(won: bool, amount: float)
```

#### BlackjackTable
```gdscript
Estados:
- BETTING: Colocando apuesta
- DEALING: Repartiendo cartas
- PLAYER_TURN: Turno del jugador (hit/stand/double)
- DEALER_TURN: Turno automático del dealer
- GAME_OVER: Resultado

Métodos:
- _deal_card(hand: Array)
- _calculate_hand_value(hand: Array) -> int
```

#### PokerTable (Texas Hold'em)
```gdscript
Estados:
- WAITING: Esperando jugadores
- PRE_FLOP: Antes del flop
- FLOP: 3 cartas comunitarias
- TURN: 4ta carta
- RIVER: 5ta carta
- SHOWDOWN: Revelar manos

Clase PokerPlayer:
- name, chips, hand, current_bet, folded, is_human

AI:
- Decisiones basadas en probabilidades
- Fold / Call / Raise
```

#### SlotMachine
```gdscript
Características:
- Parada automática después de N segundos
- Símbolos con diferentes pagos
- Animación de giro
- Bonus por símbolos parciales

Configuración:
@export var bet_amount: float
@export var spin_duration: float
```

#### RouletteTable
```gdscript
Tipos de apuesta:
- Número directo (35:1)
- Rojo/Negro (1:1)
- Par/Impar (1:1)
- Docenas (2:1)
- Columnas (2:1)

Funciones:
- _create_number_buttons()
- _create_outside_bet_buttons()
- _calculate_payouts(winning_number) -> float
```

### 6. Sistema de Sustancias (Drogas)

#### Consumable
```gdscript
Tipos:
- ALCOHOL: Visión borrosa, lento
- MARIJUANA: Colores saturados, relajado
- COCAINE: Rápido, intenso
- LSD: Distorsión extrema

Parámetros:
- substance_type: enum
- cost: float
- is_illegal: bool

Interacción:
1. Player compra (E)
2. Se consume automáticamente
3. Efectos aplicados vía PlayerData
4. Policía puede detectar si está cerca
```

#### Shader de Efectos (drug_effects.gdshader)
```glsl
Uniforms:
- effect_color: Color del overlay
- distortion: Cantidad de distorsión
- intensity: Intensidad general
- time: Para animaciones

Efectos:
- Distorsión ondulante
- Aberración cromática
- Cambio de saturación
- Ruido visual
- Viñeta
- Rotación de color (LSD)
```

**Aplicación**:
```gdscript
# En PlayerController._update_drug_visual_effects()
material.set_shader_parameter("effect_color", calculated_color)
material.set_shader_parameter("distortion", calculated_distortion)
material.set_shader_parameter("intensity", total_intensity)
```

### 7. Sistema de Entrada a Casinos

#### CasinoEntrance
```gdscript
Configuración:
@export var casino_id: String
@export var required_money: float
@export var casino_name: String

Verificación:
1. Jugador entra en Area3D
2. Presiona E para interactuar
3. Se verifica GameManager.can_enter_casino()
4. Si cumple: teleport al interior
5. Si no cumple: bouncer niega entrada

Animaciones del bouncer:
- _bouncer_allow_animation(): Asentir
- _bouncer_deny_animation(): Negar con cabeza
```

## Flujo de Datos

### Inicio del Juego
```
Usuario ejecuta
    ↓
main_menu.tscn carga
    ↓
Usuario presiona "Start VR"
    ↓
GameManager.change_scene("casino_world.tscn")
    ↓
Player spawn en posición inicial
    ↓
Sistemas inicializan (Traffic, NPCs, etc.)
```

### Interacción con Juego de Casino
```
Player acerca a mesa
    ↓
Presiona E (interact)
    ↓
table.interact(player) llamado
    ↓
UI del juego aparece
    ↓
Player coloca apuesta
    ↓
Juego ejecuta lógica
    ↓
Resultado calculado
    ↓
PlayerData.add_money() o remove_money()
    ↓
Señal money_changed emitida
    ↓
UI actualizada
```

### Sistema de Búsqueda Policial
```
Player roba NPC
    ↓
PlayerData.increase_wanted_level()
    ↓
Señal wanted_level_changed emitida
    ↓
Policías en rango detectan
    ↓
Estado → CHASE
    ↓
Persecución activa
    ↓
Si atrapado → ARREST
    ↓
Cobro de multa
    ↓
PlayerData.clear_wanted_level()
```

### Sistema de Drogas
```
Player compra sustancia
    ↓
PlayerData.consume_substance(type, amount)
    ↓
Efectos agregados a drug_effects Dictionary
    ↓
Señal substance_consumed emitida
    ↓
PlayerController._process() actualiza efectos visuales
    ↓
Shader recibe parámetros actualizados
    ↓
Efectos visuales renderizados
    ↓
Con el tiempo, efectos disminuyen
    ↓
PlayerData._process() reduce intensidad
```

## Señales y Comunicación

### Patrón Observer (Señales)

**Ventajas**:
- Desacoplamiento entre sistemas
- Fácil extensibilidad
- Múltiples observadores posibles

**Uso**:
```gdscript
# Emisor (PlayerData)
signal money_changed(new_amount)

func add_money(amount: float):
    money += amount
    money_changed.emit(money)

# Observador (UI)
func _ready():
    PlayerData.money_changed.connect(_on_money_changed)

func _on_money_changed(new_amount: float):
    money_label.text = "$%.0f" % new_amount
```

### Señales Principales del Proyecto

```gdscript
# PlayerData
- money_changed(new_amount: float)
- wanted_level_changed(new_level: int)
- substance_consumed(type: int, amount: float)

# Juegos de Casino
- game_started()
- game_ended(won: bool, amount: float)
- spin_started()
- spin_stopped(result, won, payout)

# NPCs
- crime_reported(position: Vector3)
- player_detected()
```

## Patrones de Diseño Utilizados

### 1. Singleton (AutoLoad)
```gdscript
# Acceso global a datos compartidos
PlayerData.money
GameManager.change_scene()
```

### 2. State Machine (FSM)
```gdscript
# En PoliceOfficer
enum State { PATROL, INVESTIGATE, CHASE, ARREST }
var current_state: State = State.PATROL

func _physics_process(delta):
    match current_state:
        State.PATROL: _patrol(delta)
        State.CHASE: _chase(delta)
        # ...
```

### 3. Observer (Señales)
```gdscript
signal money_changed(amount)
PlayerData.money_changed.connect(_update_ui)
```

### 4. Factory (TrafficManager)
```gdscript
func _spawn_vehicle():
    var vehicle = vehicle_scene.instantiate()
    add_child(vehicle)
    return vehicle
```

### 5. Component Pattern
```gdscript
# Player tiene componentes independientes
- CharacterBody3D: Física
- CameraPivot: Vista
- InteractionRay: Interacciones
- UI: Presentación
```

## Optimizaciones

### 1. Object Pooling
```gdscript
# En TrafficManager
var vehicle_pool: Array[Vehicle] = []

func _get_vehicle():
    if vehicle_pool.is_empty():
        return _create_new_vehicle()
    return vehicle_pool.pop_back()

func _return_vehicle(vehicle: Vehicle):
    vehicle.visible = false
    vehicle_pool.append(vehicle)
```

### 2. Culling
```gdscript
# NPCs desactivan AI si están lejos
func _process(delta):
    var distance_to_player = global_position.distance_to(player.global_position)
    if distance_to_player > 50.0:
        set_physics_process(false)
```

### 3. LOD (Level of Detail)
```gdscript
# En modelos 3D (configurar en escenas)
- LOD0: Detalle completo (cerca)
- LOD1: Detalle medio (distancia media)
- LOD2: Detalle bajo (lejos)
```

## Testing y Debug

### Debug Tools
```gdscript
# Acceso: F12
- Panel con FPS, dinero, posición
- Botones de trampa (money, wanted level, etc.)
- God mode, infinite money, no police
- Comandos de consola
```

### Comandos de Consola
```
money <cantidad>     # Agregar dinero
wanted <nivel>       # Establecer búsqueda
tp <x> <y> <z>       # Teletransportar
god                  # Toggle god mode
give <sustancia>     # Dar droga
clear                # Limpiar efectos
help                 # Mostrar ayuda
```

## Extensibilidad

### Agregar Nuevo Juego de Casino

1. Crear script heredando de Node3D
2. Implementar `interact(player: Node)`
3. Definir señales `game_started` y `game_ended`
4. Crear UI en un nodo hijo
5. Implementar lógica del juego
6. Agregar a escena de casino

```gdscript
extends Node3D

signal game_started
signal game_ended(won: bool, payout: float)

@export var min_bet: float = 10.0

func interact(player: Node):
    # Abrir UI
    pass

func _start_game():
    game_started.emit()
    # Lógica
    
func _end_game(won: bool, amount: float):
    if won:
        PlayerData.add_money(amount)
    game_ended.emit(won, amount)
```

### Agregar Nueva Sustancia

1. Agregar a enum en PlayerData:
```gdscript
enum SubstanceType {
    ALCOHOL,
    MARIJUANA,
    COCAINE,
    LSD,
    NUEVA_DROGA  # Agregar aquí
}
```

2. Implementar método de consumo:
```gdscript
func _consume_nueva_droga(amount: float):
    drug_effects["nueva_droga"] = {
        "intensity": amount * 0.5,
        "duration": 90.0,
        "start_time": Time.get_ticks_msec()
    }
```

3. Agregar efectos visuales en shader o PlayerController

### Agregar Nuevo Tipo de NPC

1. Extender de CharacterBody3D
2. Agregar NavigationAgent3D
3. Implementar lógica de comportamiento
4. Agregar al grupo apropiado
5. Configurar colisiones y detección

## Convenciones de Código

### Nomenclatura
```gdscript
# Variables
var player_speed: float          # snake_case
var is_jumping: bool             # prefijo is_ para booleanos

# Constantes
const MAX_HEALTH = 100           # UPPER_CASE

# Funciones públicas
func calculate_damage():         # snake_case

# Funciones privadas
func _update_internal_state():   # prefijo _

# Señales
signal health_changed            # snake_case
```

### Organización de Scripts
```gdscript
extends Node

# 1. Señales
signal damage_taken(amount)

# 2. Enums
enum State { IDLE, WALKING, RUNNING }

# 3. Constantes
const MAX_SPEED = 10.0

# 4. @export variables
@export var health: float = 100.0

# 5. Variables públicas
var current_state: State = State.IDLE

# 6. Variables privadas
var _internal_timer: float = 0.0

# 7. @onready variables
@onready var sprite: Sprite2D = $Sprite2D

# 8. Métodos de ciclo de vida
func _ready():
    pass

func _process(delta):
    pass

# 9. Métodos públicos
func take_damage(amount: float):
    pass

# 10. Métodos privados
func _update_state(delta: float):
    pass

# 11. Callbacks de señales
func _on_button_pressed():
    pass
```

## Recursos y Referencias

### Documentación de Godot
- [Godot 4 Docs](https://docs.godotengine.org/en/stable/)
- [GDScript Style Guide](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_styleguide.html)
- [Navigation System](https://docs.godotengine.org/en/stable/tutorials/navigation/index.html)

### Assets
- [Kenney Assets](https://kenney.nl/)
- [Polyhaven](https://polyhaven.com/)
- [Mixamo](https://www.mixamo.com/)

---

**Versión**: 1.0  
**Última actualización**: 2024

Este documento debe actualizarse cuando se agreguen nuevos sistemas o se modifique la arquitectura existente.
