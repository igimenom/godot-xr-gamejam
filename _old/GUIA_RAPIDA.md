# 🎮 Guía Rápida - Gran Casino Imperial

## Inicio Rápido

1. **Abre el proyecto en Godot 4.3+**
2. **Crea las escenas necesarias** (ver sección Escenas)
3. **Configura la navegación 3D** (NavigationRegion3D)
4. **Presiona F5** para jugar

## 🎯 Cómo Configurar el Proyecto

### 1. Crear Escena Principal (casino_world.tscn)

```
CasinoWorld (Node3D)
├── WorldEnvironment
├── DirectionalLight3D
├── NavigationRegion3D
│   └── MeshInstance3D (suelo/mapa)
├── Player (CharacterBody3D) [player_controller.gd]
│   ├── CollisionShape3D
│   ├── CameraPivot (Node3D)
│   │   ├── FirstPersonCamera (Camera3D)
│   │   ├── ThirdPersonCamera (Camera3D)
│   │   └── InteractionRay (RayCast3D)
│   └── UI (CanvasLayer)
│       ├── HUD (Control)
│       │   └── MoneyLabel (Label)
│       └── DrugEffects (ColorRect)
│           └── [Material: ShaderMaterial con drug_effects.gdshader]
├── Casino (Node3D)
│   ├── CasinoEntrance (Area3D) [casino_entrance.gd]
│   │   ├── CollisionShape3D
│   │   ├── Bouncer (MeshInstance3D - modelo 3D)
│   │   ├── EntranceLabel (Label3D)
│   │   └── InteractionPrompt (Label3D)
│   ├── BlackjackTable (Node3D) [blackjack_table.gd]
│   ├── PokerTable (Node3D) [poker_table.gd]
│   ├── SlotMachine (Node3D) [slot_machine.gd]
│   ├── RouletteTable (Node3D) [roulette_table.gd]
│   └── DishWashingStation (Node3D) [dish_washing_game.gd]
├── NPCs (Node3D)
│   ├── Pedestrian1 (CharacterBody3D) [pedestrian.gd]
│   ├── Pedestrian2 (CharacterBody3D) [pedestrian.gd]
│   └── PoliceOfficer1 (CharacterBody3D) [police_officer.gd]
│       ├── CollisionShape3D
│       ├── DetectionArea (Area3D)
│       ├── VisionRay (RayCast3D)
│       └── NavigationAgent3D
├── Traffic (Node3D) [traffic_manager.gd]
│   ├── SpawnPoints (Node3D)
│   │   ├── SpawnPoint1 (Marker3D)
│   │   │   └── Waypoints (Node3D)
│   │   │       ├── Waypoint1 (Marker3D)
│   │   │       ├── Waypoint2 (Marker3D)
│   │   │       └── ...
│   │   └── SpawnPoint2 (Marker3D)
│   └── [Vehículos se instancian dinámicamente]
└── Items (Node3D)
    ├── AlcoholItem (Node3D) [consumable_item.gd]
    ├── MarijuanaItem (Node3D) [consumable_item.gd]
    └── ...
```

### 2. Crear Escena de Menú Principal (main_menu.tscn)

```
MainMenu (Control) [main_menu.gd]
├── Background (ColorRect)
├── MenuContainer (VBoxContainer)
│   ├── TitleLabel (Label)
│   ├── MoneyDisplay (Label)
│   ├── StartVRButton (Button)
│   ├── LoadGameButton (Button)
│   ├── SaveGameButton (Button)
│   ├── OptionsButton (Button)
│   └── QuitButton (Button)
└── OptionsPanel (Panel)
    ├── VolumeSlider (HSlider)
    ├── MuteCheckbox (CheckBox)
    └── CloseButton (Button)
```

### 3. Crear Escena de Vehículo (vehicle.tscn)

```
Vehicle (VehicleBody3D) [vehicle.gd]
├── MeshInstance3D (modelo del coche)
├── CollisionShape3D
├── NavigationAgent3D
├── Wheel_FL (VehicleWheel3D)
├── Wheel_FR (VehicleWheel3D)
├── Wheel_RL (VehicleWheel3D)
└── Wheel_RR (VehicleWheel3D)
```

## 📋 Checklist de Configuración

### Paso 1: Configuración Básica
- [ ] Crear project.godot con los settings
- [ ] Crear carpeta scripts/ con todos los archivos .gd
- [ ] Crear carpeta shaders/ con drug_effects.gdshader
- [ ] Crear carpeta scenes/

### Paso 2: Escenas
- [ ] Crear main_menu.tscn
- [ ] Crear casino_world.tscn
- [ ] Crear player.tscn (CharacterBody3D)
- [ ] Crear vehicle.tscn (VehicleBody3D)
- [ ] Configurar main_menu.tscn como escena principal

### Paso 3: Navegación 3D
- [ ] En casino_world: Agregar NavigationRegion3D
- [ ] Crear NavigationMesh (menú: NavigationRegion3D → Bake NavigationMesh)
- [ ] Verificar que el suelo esté dentro del NavigationMesh

### Paso 4: Capas de Colisión (Project Settings → Layer Names)
- [ ] Layer 1: "World"
- [ ] Layer 2: "Player"
- [ ] Layer 3: "NPC"
- [ ] Layer 4: "Interactive"
- [ ] Layer 5: "Vehicle"

### Paso 5: Grupos
Asignar estos grupos en el Inspector:
- [ ] Player → grupo "player"
- [ ] PoliceOfficer → grupo "police"
- [ ] Consumables → grupo según tipo

### Paso 6: Material de Drogas
1. Crear nuevo ShaderMaterial
2. Asignar drug_effects.gdshader
3. Aplicar a ColorRect en Player/UI/DrugEffects
4. Configurar el ColorRect:
   - Anchors: Full Rect
   - Visible: false (se activa por código)

## 🎨 Modelos 3D Recomendados

### Edificios
- Casino principal: Edificio art deco con luces de neón
- Casinos secundarios: Variedad de estilos (moderno, clásico)
- Comisaría: Edificio gubernamental

### Props de Casino
- Mesas de blackjack (fieltro verde)
- Mesas de poker (con fichas)
- Tragaperras (estilo Vegas)
- Ruleta con rueda giratoria
- Sillas, barreras de terciopelo

### NPCs
- Peatones (5-10 variaciones)
- Policías (uniforme)
- Bouncers/Seguridad (traje negro)
- Dealers de casino

### Vehículos
- Coches (sedanes, deportivos, taxis)
- 3-5 modelos diferentes

## 🔧 Configuración Avanzada

### Sistema de Patrulla (NPCs y Policía)

1. Crear un nodo `PatrolPoints` como hijo de la escena
2. Agregar Marker3D como puntos de patrulla
3. Los scripts automáticamente los detectarán

Ejemplo:
```
CasinoWorld
└── PatrolPoints
    ├── Point1 (Marker3D)
    ├── Point2 (Marker3D)
    └── Point3 (Marker3D)
```

### Sistema de Tráfico

1. Crear nodo `SpawnPoints` en TrafficManager
2. Cada SpawnPoint debe tener un hijo `Waypoints` con Marker3D
3. Los coches seguirán la ruta de waypoints

```
Traffic
└── SpawnPoints
    ├── Spawn1 (Marker3D)
    │   └── Waypoints
    │       ├── Way1 (Marker3D)
    │       ├── Way2 (Marker3D) ← crear curvas aquí
    │       └── Way3 (Marker3D)
    └── Spawn2 (Marker3D)
        └── Waypoints
            └── ...
```

### Entrada de Casinos

En cada `CasinoEntrance`, configurar:
- **casino_id**: "casino_low", "casino_mid", "casino_high"
- **required_money**: 0, 500, 2000
- **casino_name**: Nombre visible

## 🎯 Testing Rápido

### Probar Movimiento
1. F5 para ejecutar
2. WASD para moverse
3. Shift para correr
4. Espacio para saltar

### Probar Juegos de Casino
1. Acércate a una mesa
2. Presiona E para interactuar
3. UI debería aparecer

### Probar Sistema de Drogas
1. Acércate a un consumible
2. Presiona E para consumir
3. Deberías ver efectos visuales

### Probar Policía
1. Roba a un NPC (F cerca de él)
2. La policía debería perseguirte
3. Presiona H cerca de policía para sobornar

## ⚠️ Solución de Problemas Comunes

### "No se mueve el jugador"
- Verifica que CharacterBody3D tenga CollisionShape3D
- Verifica que el suelo tenga colisión

### "NPCs/Policía no patrullan"
- Asegúrate de que NavigationRegion3D esté configurado
- Bake el NavigationMesh
- Verifica que haya PatrolPoints

### "No aparecen efectos de drogas"
- Verifica que el shader esté asignado al ColorRect
- Verifica que el Material sea ShaderMaterial
- Revisa que drug_effects.gdshader esté en la ruta correcta

### "Los coches atraviesan edificios"
- Configura Waypoints en curvas
- Asegúrate de que los edificios tengan colisión
- Verifica la layer de colisión (Layer 5: Vehicle)

### "UI de casino no aparece"
- Verifica que los nodos UI existan en la escena
- Revisa la consola por errores de nodos faltantes
- Asegúrate de que @onready var esté correctamente escrito

## 📚 Recursos Adicionales

### Assets Gratuitos Recomendados
- **Kenney**: kenney.nl (props, vehículos)
- **Polyhaven**: polyhaven.com (texturas, HDRIs)
- **Mixamo**: mixamo.com (personajes animados)

### Documentación
- Godot Docs: docs.godotengine.org
- Godot 4 Navigation: docs.godotengine.org/en/stable/tutorials/navigation

## 🚀 Siguiente Nivel

Una vez que todo funcione:
1. Agregar sonidos (AudioStreamPlayer3D)
2. Mejorar modelos 3D
3. Agregar más animaciones
4. Sistema de misiones
5. Multijugador (networking)

---

**¿Problemas?** Revisa la consola de Godot (Output) para ver errores específicos.
