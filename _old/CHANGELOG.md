# Changelog - Gran Casino Imperial

Todos los cambios notables del proyecto serán documentados en este archivo.

## [1.0.0] - 2024

### ✨ Añadido

#### Core Systems
- Sistema completo de movimiento del jugador (WASD, sprint, salto)
- Cámara con perspectiva primera y tercera persona
- Sistema de economía con dinero persistente
- Sistema de guardado y carga de partidas
- Gestión automática de escenas

#### Juegos de Casino
- **Blackjack** con sistema de apuestas flexible
  - Botones de apuesta rápida ($10, $50, $100, Max)
  - Mecánicas completas: Hit, Stand, Double Down
  - Pagos correctos (3:2 Blackjack, 2:1 victoria normal)
  - UI clara con visualización de ambas manos
  
- **Poker Texas Hold'em** completo
  - 3 oponentes con AI básica
  - Sistema de blinds automático
  - Apuestas: Fold, Call, Raise, All-in
  - Fases: Pre-Flop, Flop, Turn, River, Showdown
  - Evaluación de manos
  
- **Tragaperras automáticas**
  - Parada automática después de 2 segundos
  - 7 símbolos diferentes con pagos variados
  - Animación fluida de giro
  - Sistema de premios con jackpots
  
- **Ruleta Europea**
  - 37 números (0-36)
  - Apuestas internas (números directos)
  - Apuestas externas (rojo/negro, par/impar, docenas, columnas)
  - Sistema de repetición de apuestas
  - Pagos correctos según tipo de apuesta

#### Sistema de Sustancias
- **Alcohol**: Efectos de visión borrosa, movimiento torpe, ondulación
- **Marihuana**: Colores saturados, movimiento lento, visión relajada
- **Cocaína**: Movimiento acelerado, visión aguda, pulsaciones
- **LSD**: Distorsión visual intensa, colores cambiantes, efectos caleidoscópicos
- Shader personalizado para efectos visuales de drogas
- Sistema de duración e intensidad de efectos
- Efectos que decaen con el tiempo

#### NPCs y AI
- **Peatones**:
  - Sistema de patrulla con waypoints
  - Cartera con dinero variable
  - Reacción al ser robados (huir, alertar policía)
  - Regeneración de dinero con el tiempo
  
- **Policía**:
  - Máquina de estados (Patrulla, Investigación, Persecución, Arresto)
  - Detección visual mediante raycast
  - Detección de drogas basada en proximidad
  - Sistema de persecución inteligente
  - Arresto con multas proporcionales
  - Confiscación de drogas
  - Sistema de sobornos ($150)

#### Tráfico
- Sistema de spawn automático de vehículos
- Rutas curvas configurables por waypoints
- Navegación sin atravesar edificios
- Traffic Manager con límite de vehículos
- Sistema de reciclaje de vehículos fuera de rango

#### Entrada a Casinos
- Sistema de verificación de dinero mínimo
- Tres niveles de casino (Barato $0, Imperial $500, VIP $2000)
- Bouncers con animaciones de aprobación/rechazo
- Mensajes claros de requisitos
- Teletransporte al interior del casino

#### Minijuegos
- **Fregar Platos Mejorado**:
  - Tres fases: Fregar, Enjuagar, Secar
  - Sistema de puntuación con bonus
  - Medidor de limpieza visual
  - Pago base + bonus por perfección + bonus por velocidad
  - 10 platos en 60 segundos

#### VR Support
- Controlador VR completo con XROrigin3D
- Soporte para controles OpenXR
- UI de muñeca para información (dinero, búsqueda, efectos)
- Interacciones con raycast desde controladores
- Movimiento con joystick y rotación snap/smooth
- Efectos de drogas adaptados a VR

#### Herramientas de Desarrollo
- Sistema de debug con panel F12
- Comandos de consola para testing
- God mode, dinero infinito, desactivar policía
- Teletransporte rápido
- Visualización de FPS y estadísticas en tiempo real

#### Documentación
- README completo con todas las características
- GUIA_RAPIDA con instrucciones de setup
- ARQUITECTURA detallada del código
- TODO.md con roadmap del proyecto
- CHANGELOG para seguimiento de versiones

### 🎨 Mejoras Visuales
- Shader de efectos de drogas con múltiples técnicas
  - Distorsión ondulante
  - Aberración cromática
  - Cambio de saturación
  - Ruido visual procedural
  - Viñeta dinámica
  - Rotación de colores (LSD)

### 🔧 Technical
- Sistema de señales para comunicación entre sistemas
- Patrón Singleton para datos globales
- FSM (Finite State Machine) para AI
- Object pooling preparado para vehículos
- Sistema de navegación 3D con NavigationAgent
- Capas de colisión organizadas

### 📝 Scripts Creados
- `game_manager.gd` - Gestión global del juego
- `player_data.gd` - Datos persistentes del jugador
- `player_controller.gd` - Control del jugador desktop/normal
- `vr_player_controller.gd` - Control del jugador VR
- `police_officer.gd` - IA de policía
- `pedestrian.gd` - IA de peatones
- `vehicle.gd` - Comportamiento de vehículos
- `traffic_manager.gd` - Gestión del tráfico
- `blackjack_table.gd` - Lógica de Blackjack
- `poker_table.gd` - Lógica de Poker
- `slot_machine.gd` - Lógica de tragaperras
- `roulette_table.gd` - Lógica de ruleta
- `casino_entrance.gd` - Sistema de entrada
- `dish_washing_game.gd` - Minijuego de platos
- `consumable_item.gd` - Sistema de consumibles
- `main_menu.gd` - Menú principal
- `debug_tools.gd` - Herramientas de debug
- `drug_effects.gdshader` - Shader de efectos visuales

### 🎮 Controles Implementados
- Movimiento: WASD / Flechas
- Sprint: Shift
- Salto: Espacio
- Interactuar: E
- Robar: F
- Sobornar policía: H
- Cambiar cámara: V
- Capturar ratón: Clic izquierdo
- Liberar ratón: Esc
- Debug panel: F12 (en modo desarrollo)

## [Futuro] - Por implementar

Ver TODO.md para lista completa de características planificadas.

### Prioridades Inmediatas
- Assets 3D de calidad (edificios, NPCs, vehículos)
- Configuración de escenas con navegación
- Sistema de audio (música y efectos)
- Animaciones de personajes
- Optimizaciones de performance

---

## Formato

Este changelog sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.0.0/),
y este proyecto se adhiere a [Semantic Versioning](https://semver.org/lang/es/).

### Tipos de Cambios
- `Añadido` para nuevas características
- `Cambiado` para cambios en funcionalidad existente
- `Obsoleto` para características que serán removidas
- `Eliminado` para características removidas
- `Corregido` para corrección de bugs
- `Seguridad` para vulnerabilidades
