# 🚀 Guía de Instalación - Gran Casino Imperial

## Requisitos Previos

### Software Necesario
- ✅ **Godot Engine 4.3+** (Descargar de https://godotengine.org/)
- ✅ **Sistema Operativo**: Windows 10/11, Linux, o macOS
- ✅ **Espacio en disco**: ~500 MB (proyecto base) + espacio para assets
- ✅ **RAM**: Mínimo 4GB, recomendado 8GB+
- ✅ **GPU**: Compatible con OpenGL 3.3+ o Vulkan

### Opcional (Para VR)
- OpenXR compatible headset (Meta Quest, Valve Index, etc.)
- SteamVR o Oculus Runtime

## Instalación Paso a Paso

### 1. Descargar Godot

```bash
# Opción A: Descargar desde sitio web
Visita: https://godotengine.org/download
Descarga: Godot Engine 4.3+ (Standard o .NET según preferencia)

# Opción B: Steam
Busca "Godot Engine" en Steam y descarga
```

### 2. Verificar Archivos del Proyecto

Asegúrate de que tienes todos estos archivos:

```
✅ Verificación de Archivos Creados:

📄 Configuración (1 archivo)
  ✅ project.godot

📜 Scripts Core (6 archivos)
  ✅ scripts/singletons/game_manager.gd
  ✅ scripts/singletons/player_data.gd
  ✅ scripts/player/player_controller.gd
  ✅ scripts/vr/vr_player_controller.gd
  ✅ scripts/ui/main_menu.gd
  ✅ scripts/utils/debug_tools.gd
  ✅ scripts/utils/setup_helper.gd

🎰 Scripts Casino (5 archivos)
  ✅ scripts/casino/blackjack_table.gd
  ✅ scripts/casino/poker_table.gd
  ✅ scripts/casino/slot_machine.gd
  ✅ scripts/casino/roulette_table.gd
  ✅ scripts/casino/casino_entrance.gd

🤖 Scripts NPCs (2 archivos)
  ✅ scripts/npc/police_officer.gd
  ✅ scripts/npc/pedestrian.gd

🚗 Scripts Tráfico (2 archivos)
  ✅ scripts/traffic/vehicle.gd
  ✅ scripts/traffic/traffic_manager.gd

🎮 Scripts Otros (2 archivos)
  ✅ scripts/minigames/dish_washing_game.gd
  ✅ scripts/items/consumable_item.gd

🎨 Shaders (1 archivo)
  ✅ shaders/drug_effects.gdshader

📚 Documentación (10 archivos)
  ✅ README.md
  ✅ GUIA_RAPIDA.md
  ✅ ARQUITECTURA.md
  ✅ TODO.md
  ✅ CHANGELOG.md
  ✅ RESUMEN.md
  ✅ EJEMPLOS.md
  ✅ INSTALACION.md (este archivo)
  ✅ .gitignore
  ✅ icon.svg

TOTAL: 29 archivos ✅
```

### 3. Abrir el Proyecto en Godot

1. **Lanzar Godot Engine**
2. Click en **"Import"** o **"Importar"**
3. Navegar a la carpeta `vrgame`
4. Seleccionar el archivo `project.godot`
5. Click en **"Import & Edit"** o **"Importar y Editar"**

```
Godot Project Manager
├── Import
│   └── Browse → Seleccionar c:\Users\igimenom\vrgame\project.godot
│   └── Import & Edit
```

### 4. Primera Ejecución

Cuando se abra el proyecto:

1. Godot importará todos los scripts automáticamente
2. Verás el FileSystem lleno de archivos `.gd`
3. **Nota**: Verás errores porque faltan las escenas `.tscn`

```
Expected Errors:
❌ "Invalid Scene 'res://scenes/main_menu.tscn'"
❌ "Invalid Scene 'res://scenes/casino_world.tscn'"

Esto es NORMAL - vamos a crearlas ahora.
```

### 5. Configurar AutoLoads (Singletons)

**Project → Project Settings → Autoload**

Agregar estos en orden:

| Name         | Path                                          | Enabled |
|--------------|-----------------------------------------------|---------|
| GameManager  | res://scripts/singletons/game_manager.gd      | ✅      |
| PlayerData   | res://scripts/singletons/player_data.gd       | ✅      |

Click **"Add"** para cada uno.

### 6. Configurar Input Map

**Project → Project Settings → Input Map**

Agregar estas acciones:

#### Movimiento
- `move_forward`: W, Flecha Arriba
- `move_back`: S, Flecha Abajo
- `move_left`: A, Flecha Izquierda
- `move_right`: D, Flecha Derecha
- `sprint`: Left Shift
- `jump`: Space

#### Interacciones
- `interact`: E
- `steal`: F
- `bribe_police`: H
- `toggle_camera`: V

### 7. Configurar Collision Layers

**Project → Project Settings → Layer Names → 3D Physics**

| Layer | Name        |
|-------|-------------|
| 1     | World       |
| 2     | Player      |
| 3     | NPC         |
| 4     | Interactive |
| 5     | Vehicle     |

### 8. Crear Escenas Básicas

#### Opción A: Script Automático (Recomendado)

1. Abrir `scripts/utils/setup_helper.gd`
2. En el editor: **File → Run** (o Ctrl+Shift+X)
3. El script creará carpetas y verificará la configuración

#### Opción B: Manual

**Escena 1: Main Menu**

1. Click en **"+"** (Scene → New Scene)
2. Root Node: **Control**
3. Nombre: `MainMenu`
4. Adjuntar script: `scripts/ui/main_menu.gd`
5. Agregar hijos:
   ```
   MainMenu (Control)
   ├── Background (ColorRect)
   ├── MenuContainer (VBoxContainer)
   │   ├── TitleLabel (Label) → "GRAN CASINO IMPERIAL"
   │   ├── MoneyDisplay (Label)
   │   ├── StartVRButton (Button) → "Start VR"
   │   ├── LoadGameButton (Button) → "Load Game"
   │   ├── SaveGameButton (Button) → "Save Game"
   │   ├── OptionsButton (Button) → "Options"
   │   └── QuitButton (Button) → "Quit"
   └── OptionsPanel (Panel)
       ├── VolumeSlider (HSlider)
       ├── MuteCheckbox (CheckBox)
       └── CloseButton (Button)
   ```
6. Guardar como: `scenes/main_menu.tscn`
7. **Scene → Project Settings → Application → Run → Main Scene**
   - Seleccionar `res://scenes/main_menu.tscn`

**Escena 2: Casino World**

1. Nueva escena: Root Node **Node3D**
2. Nombre: `CasinoWorld`
3. Agregar hijos básicos:
   ```
   CasinoWorld (Node3D)
   ├── WorldEnvironment
   ├── DirectionalLight3D
   ├── Ground (StaticBody3D)
   │   ├── MeshInstance3D (PlaneMesh 100x100)
   │   └── CollisionShape3D (BoxShape)
   └── NavigationRegion3D
   ```
4. Guardar como: `scenes/casino_world.tscn`

**Escena 3: Player**

1. Nueva escena: Root Node **CharacterBody3D**
2. Nombre: `Player`
3. Adjuntar script: `scripts/player/player_controller.gd`
4. Estructura:
   ```
   Player (CharacterBody3D)
   ├── CollisionShape3D (CapsuleShape: radius 0.5, height 1.8)
   ├── CameraPivot (Node3D) → Position: (0, 1.6, 0)
   │   ├── FirstPersonCamera (Camera3D) → Current: true
   │   ├── ThirdPersonCamera (Camera3D) → Position: (0, 1, 5)
   │   └── InteractionRay (RayCast3D) → Target: (0, 0, -3)
   └── UI (CanvasLayer)
       ├── HUD (Control)
       │   └── MoneyLabel (Label)
       └── DrugEffects (ColorRect)
           └── Material: ShaderMaterial
   ```

5. Configurar DrugEffects:
   - ColorRect: Anchors → Full Rect
   - Material: New ShaderMaterial
   - Shader: Cargar `shaders/drug_effects.gdshader`
   - Visible: false

6. Guardar como: `scenes/player.tscn`

7. **Agregar Player a CasinoWorld**:
   - Abrir `casino_world.tscn`
   - Instanciar `player.tscn` (Drag & drop o Scene → Instance Child Scene)
   - Posición: (0, 1, 0)

**Escena 4: Vehicle (Opcional)**

1. Nueva escena: Root Node **VehicleBody3D**
2. Nombre: `Vehicle`
3. Adjuntar script: `scripts/traffic/vehicle.gd`
4. Agregar:
   ```
   Vehicle (VehicleBody3D)
   ├── MeshInstance3D (BoxMesh - placeholder)
   ├── CollisionShape3D (BoxShape)
   ├── NavigationAgent3D
   ├── Wheel_FL (VehicleWheel3D)
   ├── Wheel_FR (VehicleWheel3D)
   ├── Wheel_RL (VehicleWheel3D)
   └── Wheel_RR (VehicleWheel3D)
   ```
5. Guardar como: `scenes/vehicle.tscn`

### 9. Configurar Navegación 3D

1. Abrir `casino_world.tscn`
2. Seleccionar **NavigationRegion3D**
3. En Inspector → Navigation Mesh:
   - Click en **dropdown** → "New NavigationMesh"
   - Click en el icono del NavigationMesh
4. En la barra superior: Click en **"Bake NavigationMesh"**
5. Esperar unos segundos
6. Deberías ver un mesh azul transparente

### 10. Primer Test

1. **Presiona F5** (o Play button)
2. Deberías ver el menú principal
3. Click en **"Start VR"**
4. Deberías cargar en el mundo 3D
5. **Testear controles**:
   - WASD para moverse
   - Shift para correr
   - Espacio para saltar
   - V para cambiar cámara
   - Esc para menú/salir

```bash
✅ Si ves el jugador moverse = Éxito!
❌ Si hay errores = Revisa la consola (Output tab)
```

## Solución de Problemas

### Error: "Cannot find autoload"
**Solución**: Verifica que GameManager y PlayerData estén en Project Settings → Autoload

### Error: "Invalid script"
**Solución**: 
1. Abre el script con errores
2. Verifica que no haya typos en @onready var
3. Guarda el script (Ctrl+S)

### Error: "NavigationMesh not baked"
**Solución**: 
1. Selecciona NavigationRegion3D
2. Click en "Bake NavigationMesh" en la barra superior

### Player no se mueve
**Solución**:
1. Verifica que Player tenga CollisionShape3D
2. Verifica que Ground tenga colisión
3. Verifica Input Map configurado

### No aparece UI de juegos
**Solución**:
1. Verifica que los nodos UI existan (revisar nombres en script)
2. Agrega las mesas/juegos a la escena casino_world
3. Instancia las escenas de juegos (crear siguiendo estructura de GUIA_RAPIDA.md)

## Siguientes Pasos

Una vez que el proyecto carga correctamente:

1. ✅ **Agregar Assets 3D**
   - Descargar de Kenney.nl, Polyhaven, etc.
   - Importar a `assets/models/`

2. ✅ **Crear Juegos de Casino**
   - Instanciar mesas (Node3D)
   - Adjuntar scripts (blackjack_table.gd, etc.)
   - Crear UI para cada juego

3. ✅ **Agregar NPCs**
   - Instanciar pedestrian.tscn
   - Agregar patrol points
   - Instanciar police_officer.tscn

4. ✅ **Configurar Tráfico**
   - Instanciar traffic_manager
   - Crear spawn points con waypoints

5. ✅ **Testing y Polish**
   - Usar Debug Panel (F12)
   - Ajustar valores en @export variables
   - Agregar audio y partículas

## Recursos de Ayuda

- 📖 **Documentación Completa**: Lee `README.md`
- 🏃 **Guía Rápida**: Lee `GUIA_RAPIDA.md`
- 🏗️ **Arquitectura**: Lee `ARQUITECTURA.md`
- 📋 **Tareas Pendientes**: Lee `TODO.md`
- 📝 **Ejemplos de Código**: Lee `EJEMPLOS.md`

## Comunidad y Soporte

- **Godot Docs**: https://docs.godotengine.org
- **Godot Discord**: https://discord.gg/godotengine
- **Godot Reddit**: r/godot
- **Stack Overflow**: Tag [godot]

## Licencia

Este proyecto es de código abierto. Siéntete libre de modificar y usar como base para tus propios proyectos.

---

**¡Disfruta desarrollando tu casino VR!** 🎰🎮

Si encuentras problemas, revisa la consola de Godot (Output tab) para mensajes de error específicos.
