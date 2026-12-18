# 📑 Índice General - Gran Casino Imperial

## 🚀 Comienza Aquí

¿Primera vez con este proyecto? Sigue este orden:

1. 📄 **[STATUS.txt](STATUS.txt)** - Vista rápida del estado del proyecto
2. 📖 **[README.md](README.md)** - Introducción y características principales
3. 🔧 **[INSTALACION.md](INSTALACION.md)** - Cómo configurar el proyecto paso a paso
4. ⚡ **[GUIA_RAPIDA.md](GUIA_RAPIDA.md)** - Setup rápido y resolución de problemas

## 📚 Documentación Principal

### Para Usuarios/Jugadores
- **[README.md](README.md)** - Características, controles, y overview del juego
- **[CHANGELOG.md](CHANGELOG.md)** - Historial de cambios y versiones

### Para Desarrolladores
- **[INSTALACION.md](INSTALACION.md)** - Instalación detallada paso a paso
- **[GUIA_RAPIDA.md](GUIA_RAPIDA.md)** - Configuración rápida y troubleshooting
- **[ARQUITECTURA.md](ARQUITECTURA.md)** - Diseño del código y sistemas
- **[EJEMPLOS.md](EJEMPLOS.md)** - Código de ejemplo para extender el proyecto
- **[TODO.md](TODO.md)** - Roadmap y tareas pendientes

### Referencia Rápida
- **[RESUMEN.md](RESUMEN.md)** - Resumen ejecutivo del proyecto
- **[STATUS.txt](STATUS.txt)** - Estado actual en formato ASCII

## 🗂️ Estructura de Archivos

```
vrgame/
├── 📄 Documentación (Este nivel)
│   ├── INDEX.md              ← Estás aquí
│   ├── README.md             ← Comienza aquí si eres nuevo
│   ├── INSTALACION.md        ← Guía de instalación completa
│   ├── GUIA_RAPIDA.md        ← Setup rápido
│   ├── ARQUITECTURA.md       ← Para entender el código
│   ├── EJEMPLOS.md           ← Snippets de código
│   ├── TODO.md               ← Tareas pendientes
│   ├── CHANGELOG.md          ← Historial de cambios
│   ├── RESUMEN.md            ← Resumen ejecutivo
│   └── STATUS.txt            ← Estado del proyecto
│
├── 🔧 Configuración
│   ├── project.godot         ← Configuración de Godot
│   ├── .gitignore            ← Git ignore
│   └── icon.svg              ← Icono del proyecto
│
├── 📜 scripts/
│   ├── singletons/           ← Sistemas globales
│   │   ├── game_manager.gd
│   │   └── player_data.gd
│   │
│   ├── player/               ← Control del jugador
│   │   └── player_controller.gd
│   │
│   ├── vr/                   ← Soporte VR
│   │   └── vr_player_controller.gd
│   │
│   ├── casino/               ← Juegos de casino
│   │   ├── blackjack_table.gd
│   │   ├── poker_table.gd
│   │   ├── slot_machine.gd
│   │   ├── roulette_table.gd
│   │   └── casino_entrance.gd
│   │
│   ├── npc/                  ← NPCs e IA
│   │   ├── police_officer.gd
│   │   └── pedestrian.gd
│   │
│   ├── traffic/              ← Sistema de tráfico
│   │   ├── vehicle.gd
│   │   └── traffic_manager.gd
│   │
│   ├── minigames/            ← Minijuegos
│   │   └── dish_washing_game.gd
│   │
│   ├── items/                ← Items del mundo
│   │   └── consumable_item.gd
│   │
│   ├── ui/                   ← Interfaces
│   │   └── main_menu.gd
│   │
│   └── utils/                ← Utilidades
│       ├── debug_tools.gd
│       └── setup_helper.gd
│
├── 🎨 shaders/
│   └── drug_effects.gdshader ← Shader de efectos de drogas
│
├── 🎬 scenes/                ← Escenas (por crear)
│   ├── main_menu.tscn
│   ├── casino_world.tscn
│   ├── player.tscn
│   └── vehicle.tscn
│
└── 📦 assets/                ← Assets (por agregar)
    ├── models/
    ├── textures/
    ├── audio/
    └── fonts/
```

## 🎯 Guías por Objetivo

### "Quiero jugar el juego"
1. ✅ Instalación → [INSTALACION.md](INSTALACION.md)
2. ✅ Crear escenas básicas → [GUIA_RAPIDA.md](GUIA_RAPIDA.md) sección "Escenas"
3. ✅ Descargar assets → [TODO.md](TODO.md) sección "Assets 3D"
4. ✅ Testear → Presionar F5 en Godot

### "Quiero entender el código"
1. ✅ Overview → [ARQUITECTURA.md](ARQUITECTURA.md)
2. ✅ Sistemas principales → [ARQUITECTURA.md](ARQUITECTURA.md) sección "Sistemas"
3. ✅ Ejemplos de uso → [EJEMPLOS.md](EJEMPLOS.md)
4. ✅ Leer código → Explorar `/scripts/` con comentarios

### "Quiero agregar nuevas características"
1. ✅ Ver qué falta → [TODO.md](TODO.md)
2. ✅ Estudiar arquitectura → [ARQUITECTURA.md](ARQUITECTURA.md)
3. ✅ Ver ejemplos → [EJEMPLOS.md](EJEMPLOS.md)
4. ✅ Extender código → Seguir patrones existentes

### "Quiero contribuir con assets"
1. ✅ Ver necesidades → [TODO.md](TODO.md) sección "Assets 3D"
2. ✅ Formato y escala → [GUIA_RAPIDA.md](GUIA_RAPIDA.md) sección "Assets"
3. ✅ Importar en Godot → Drag & drop a `/assets/models/`

### "Tengo un problema"
1. ✅ Troubleshooting → [GUIA_RAPIDA.md](GUIA_RAPIDA.md) sección "Solución de Problemas"
2. ✅ Revisar errores → Consola de Godot (Output tab)
3. ✅ Debug tools → Presionar F12 en juego

## 📖 Contenido por Archivo

### README.md (7.6 KB)
- Descripción del proyecto
- Lista completa de características
- Controles del juego
- Estructura del proyecto
- Sistema económico
- Próximas mejoras

### INSTALACION.md (~10 KB)
- Requisitos previos
- Instalación paso a paso
- Configuración de Godot
- Crear escenas básicas
- Solución de problemas
- Siguientes pasos

### GUIA_RAPIDA.md (8.4 KB)
- Configuración rápida
- Estructura de escenas
- Checklist de configuración
- Modelos 3D recomendados
- Testing rápido
- Troubleshooting

### ARQUITECTURA.md (17.0 KB)
- Visión general
- Principios de diseño
- Estructura de carpetas
- Sistemas principales
- Flujo de datos
- Patrones de diseño
- Optimizaciones
- Convenciones de código

### EJEMPLOS.md (16.3 KB)
- Ejemplos de gameplay
- Crear nuevos juegos de casino
- NPCs personalizados
- Sistema de tráfico
- Efectos visuales
- Sistema de guardado
- Testing

### TODO.md (7.6 KB)
- Características completadas ✅
- Tareas pendientes ⏳
- Prioridades inmediatas
- Roadmap del proyecto
- Milestones

### CHANGELOG.md (6.2 KB)
- Historial de versiones
- Características añadidas
- Mejoras técnicas
- Scripts creados

### RESUMEN.md (9.0 KB)
- Resumen ejecutivo
- Estado actual
- Archivos creados
- Métricas del código
- Próximos pasos
- Comparación con solicitud original

### STATUS.txt (ASCII)
- Estado del proyecto en formato visual
- Estadísticas
- Progreso global
- Próximos pasos
- Recomendaciones

## 🔍 Búsqueda Rápida

### Por Tema

#### Gameplay
- Controles → [README.md](README.md) sección "Controles"
- Juegos de casino → [README.md](README.md) sección "Juegos de Casino"
- Sistema de drogas → [README.md](README.md) sección "Sistema de Drogas"
- Policía → [README.md](README.md) sección "Sistema de Policía"

#### Desarrollo
- Instalación → [INSTALACION.md](INSTALACION.md)
- Setup → [GUIA_RAPIDA.md](GUIA_RAPIDA.md)
- Arquitectura → [ARQUITECTURA.md](ARQUITECTURA.md)
- Ejemplos → [EJEMPLOS.md](EJEMPLOS.md)

#### Referencia
- Clases principales → [ARQUITECTURA.md](ARQUITECTURA.md) sección "Sistemas"
- Señales → [ARQUITECTURA.md](ARQUITECTURA.md) sección "Señales"
- Patrones → [ARQUITECTURA.md](ARQUITECTURA.md) sección "Patrones de Diseño"

### Por Script

| Script | Descripción | Documentación |
|--------|-------------|---------------|
| `game_manager.gd` | Gestión global | [ARQUITECTURA.md](ARQUITECTURA.md) → Sistema de Gestión |
| `player_data.gd` | Datos del jugador | [ARQUITECTURA.md](ARQUITECTURA.md) → PlayerData |
| `player_controller.gd` | Control desktop | [ARQUITECTURA.md](ARQUITECTURA.md) → PlayerController |
| `vr_player_controller.gd` | Control VR | [ARQUITECTURA.md](ARQUITECTURA.md) → VRPlayerController |
| `blackjack_table.gd` | Blackjack | [ARQUITECTURA.md](ARQUITECTURA.md) → BlackjackTable |
| `poker_table.gd` | Poker | [ARQUITECTURA.md](ARQUITECTURA.md) → PokerTable |
| `slot_machine.gd` | Tragaperras | [ARQUITECTURA.md](ARQUITECTURA.md) → SlotMachine |
| `roulette_table.gd` | Ruleta | [ARQUITECTURA.md](ARQUITECTURA.md) → RouletteTable |
| `police_officer.gd` | IA policía | [ARQUITECTURA.md](ARQUITECTURA.md) → PoliceOfficer |
| `pedestrian.gd` | IA peatones | [ARQUITECTURA.md](ARQUITECTURA.md) → Pedestrian |
| `vehicle.gd` | Vehículos | [ARQUITECTURA.md](ARQUITECTURA.md) → Vehicle |
| `traffic_manager.gd` | Gestión tráfico | [ARQUITECTURA.md](ARQUITECTURA.md) → TrafficManager |

## 🎓 Tutoriales y Guías

### Tutorial 1: Setup Básico (30 min)
1. Lee [INSTALACION.md](INSTALACION.md)
2. Abre el proyecto en Godot
3. Configura AutoLoads
4. Crea escena main_menu
5. Testea con F5

### Tutorial 2: Crear Casino World (1 hora)
1. Lee [GUIA_RAPIDA.md](GUIA_RAPIDA.md) sección "Crear Escena Principal"
2. Crea suelo con colisión
3. Agrega Player
4. Configura NavigationMesh
5. Testea movimiento

### Tutorial 3: Agregar Juego de Casino (45 min)
1. Lee [EJEMPLOS.md](EJEMPLOS.md) sección "Crear Nuevo Juego de Casino"
2. Crea nodo Node3D para mesa
3. Adjunta script (ej: blackjack_table.gd)
4. Crea UI básica
5. Testea interacción (E)

### Tutorial 4: Agregar NPC (30 min)
1. Crea CharacterBody3D
2. Adjunta script (pedestrian.gd o police_officer.gd)
3. Agrega colisión
4. Crea patrol points
5. Testea patrulla

## 💡 Tips Rápidos

### Para Godot
- **F5**: Ejecutar proyecto
- **F6**: Ejecutar escena actual
- **F12**: Debug panel (en juego)
- **Ctrl+S**: Guardar
- **Ctrl+Shift+S**: Guardar escena como
- **Ctrl+D**: Duplicar nodo

### Para el Proyecto
- Usa Debug Panel (F12) para testing
- Revisa Output tab para errores
- Sigue las convenciones de código en [ARQUITECTURA.md](ARQUITECTURA.md)
- Lee comentarios en los scripts

### Para Assets
- Formato: .glb o .fbx para modelos
- Escala: 1 unidad = 1 metro
- Texturas: Potencias de 2 (512, 1024, 2048)
- Audio: .ogg para música, .wav para efectos

## 🔗 Enlaces Útiles

### Godot
- **Documentación**: https://docs.godotengine.org
- **Tutoriales**: https://docs.godotengine.org/en/stable/community/tutorials.html
- **Discord**: https://discord.gg/godotengine
- **Reddit**: https://reddit.com/r/godot

### Assets Gratuitos
- **Kenney**: https://kenney.nl
- **Polyhaven**: https://polyhaven.com
- **Mixamo**: https://mixamo.com
- **Freesound**: https://freesound.org

### Herramientas
- **Blender**: https://blender.org (Modelado 3D)
- **GIMP**: https://gimp.org (Edición de imágenes)
- **Audacity**: https://audacityteam.org (Edición de audio)

## 📧 Soporte

¿Problemas? Sigue este orden:

1. 🔍 Busca en la documentación (este índice)
2. 🐛 Revisa [GUIA_RAPIDA.md](GUIA_RAPIDA.md) sección "Solución de Problemas"
3. 📝 Revisa la consola de Godot (Output)
4. 🤔 Pregunta en Godot Discord o Reddit

## 🏆 Contribuciones

Queremos:
- 🎨 Assets 3D (edificios, NPCs, vehículos)
- 🔊 Audio (música, efectos de sonido)
- 🎬 Animaciones
- 📝 Mejoras en documentación
- 🐛 Reportes de bugs
- ✨ Nuevas características

## 📜 Licencia

Proyecto de código abierto. Siéntete libre de usar y modificar.

---

**Creado**: 2024  
**Estado**: Beta - Código completo, falta contenido visual  
**Versión Docs**: 1.0  

**¿No encuentras algo?** Usa Ctrl+F para buscar en este índice o en los documentos individuales.
