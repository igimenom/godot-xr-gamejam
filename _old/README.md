# Gran Casino Imperial - VR Casino Game

Juego de casino en primera persona/VR para Godot 4.3+ con mecánicas de mundo abierto.

## 🎮 Características Implementadas

### Sistema de Jugador
- **Movimiento completo**: WASD, sprint, salto
- **Cámaras**: Primera y tercera persona (tecla V)
- **Sistema de dinero**: Gestión de fondos para apuestas
- **Nivel de búsqueda**: Sistema de policía reactivo

### 🎰 Juegos de Casino

#### Blackjack Mejorado
- Sistema de apuestas flexible con botones rápidos ($10, $50, $100, Max)
- Mecánicas completas: Hit, Stand, Double Down
- Pagos correctos: 3:2 para Blackjack, 2:1 para ganar normal
- UI clara mostrando ambas manos y puntajes
- Dealer automático que sigue reglas estándar

#### Poker (Texas Hold'em)
- Juego completo con 3 oponentes AI
- Blinds automáticas
- Sistema de apuestas: Fold, Call, Raise, All-in
- Cartas comunitarias (Flop, Turn, River)
- Evaluación de manos
- Showdown automático

#### Tragaperras Automáticas
- **Parada automática**: Las tragaperras se detienen solas después de 2 segundos
- 7 símbolos diferentes con distintos pagos
- Sistema de premios: 🍒🍒🍒 = 10x, 7️⃣7️⃣7️⃣ = 100x, ⭐⭐⭐ = 500x
- Bonus por 2 símbolos iguales
- Animación fluida de giro

### 💊 Sistema de Drogas y Alcohol

#### Efectos Visuales Mejorados
- **Alcohol**: Visión borrosa, ondulante, movimiento torpe
- **Marihuana**: Colores saturados, movimiento lento, visión relajada
- **Cocaína**: Movimiento rápido, visión aguda, pulsaciones
- **LSD**: Distorsión intensa, colores cambiantes, efectos caleidoscópicos

#### Efectos en el Gameplay
- Alcohol: -30% velocidad, visión ondulante
- Marihuana: -20% velocidad, saturación de colores
- Cocaína: +50% velocidad, efectos de pulsación
- LSD: +60% distorsión, cambio de colores

#### Shader Personalizado
- Distorsión ondulante en tiempo real
- Aberración cromática
- Cambio dinámico de saturación
- Efecto de viñeta
- Ruido visual para efectos intensos

### 👮 Sistema de Policía Mejorado

#### Detección Inteligente
- Patrulla automática por puntos predefinidos
- Detección visual mediante raycasting
- **Detección de drogas**: La policía detecta si llevas drogas visibles
- Sistema de búsqueda basado en crímenes

#### Estados de IA
1. **PATROL**: Ronda normal
2. **INVESTIGATE**: Ir a última posición conocida del jugador
3. **CHASE**: Persecución activa
4. **ARREST**: Detención y cobro de multa

#### Consecuencias
- Multa basada en nivel de búsqueda ($100 por nivel)
- Confiscación de dinero si no puedes pagar
- Eliminación de todas las drogas
- Teletransporte a comisaría

#### Sistema de Sobornos
- Presiona **H** cerca de un policía para sobornar ($150)
- Elimina tu nivel de búsqueda
- Solo funciona si hay policía cerca

### 🚗 Sistema de Tráfico Mejorado

#### Rutas Curvas
- Los vehículos ya NO atraviesan edificios
- Spawn desde curvas predefinidas
- Navegación mediante waypoints
- Rutas que evitan el casino del final de la calle

#### Traffic Manager
- Spawn automático cada 5 segundos
- Máximo 10 vehículos simultáneos
- Sistema de recycling de vehículos
- Rutas configurables por spawn point

### 🏢 Sistema de Entrada a Casinos

#### Requisitos de Entrada
- **Casino Barato**: Sin requisito mínimo
- **Casino Imperial**: $500 mínimo
- **Casino Royal VIP**: $2000 mínimo

#### Bouncer/Seguridad
- NPC que verifica tu dinero
- Animaciones de aprobación/rechazo
- Mensajes claros de requisitos
- Bloqueo físico si no cumples requisitos

### 🍽️ Minijuego de Fregar Platos Mejorado

#### Mecánicas en Tres Fases
1. **Fregar**: Haz clic múltiples veces para limpiar
2. **Enjuagar**: Elimina el jabón (cuidado con las salpicaduras)
3. **Secar**: Fase final para completar

#### Sistema de Puntuación
- Pago base: $2 por plato
- Bonus por plato perfecto: $5 extra
- Bonus por velocidad: $0.5 por segundo restante
- 10 platos en 60 segundos

#### Feedback Visual
- Medidor de limpieza en tiempo real
- Cambio de color según progreso (rojo→amarillo→verde)
- Instrucciones claras en cada fase
- Contador de platos perfectos

### 🎮 Controles

#### Movimiento
- **W/A/S/D** o **Flechas**: Moverse
- **Shift**: Esprintar
- **Espacio**: Saltar
- **V**: Cambiar entre primera/tercera persona

#### Interacciones
- **E**: Interactuar con objetos/NPCs/juegos
- **F**: Robar cartera a peatón cercano
- **H**: Sobornar policía ($150)
- **Clic izquierdo**: Capturar ratón para mirar libremente
- **Esc**: Liberar ratón / Menú

#### En Juegos de Casino
- **Ratón**: Controlar UI de cada juego
- **Botones 3D**: Sistema de apuestas y acciones

### 💰 Sistema Económico
- Dinero inicial: $200
- Robo de NPCs: $10-$100 por víctima
- Trabajo de platos: $2-$7 por plato
- Ganancias en casino: Variables según juego
- Multas policiales: $100 por nivel de búsqueda
- Sobornos: $150

## 📁 Estructura del Proyecto

```
vrgame/
├── project.godot
├── scenes/
│   ├── main_menu.tscn
│   ├── casino_world.tscn
│   └── ...
├── scripts/
│   ├── singletons/
│   │   ├── game_manager.gd
│   │   └── player_data.gd
│   ├── player/
│   │   └── player_controller.gd
│   ├── npc/
│   │   ├── police_officer.gd
│   │   └── pedestrian.gd
│   ├── traffic/
│   │   ├── vehicle.gd
│   │   └── traffic_manager.gd
│   ├── casino/
│   │   ├── blackjack_table.gd
│   │   ├── poker_table.gd
│   │   ├── slot_machine.gd
│   │   └── casino_entrance.gd
│   └── minigames/
│       └── dish_washing_game.gd
└── shaders/
    └── drug_effects.gdshader
```

## 🛠️ Requisitos Técnicos

- **Godot Engine**: 4.3 o superior
- **Rendering**: Forward+
- **Sistema operativo**: Windows / Linux / macOS
- **VR (Opcional)**: Compatible con OpenXR

## 🚀 Mejoras Implementadas

### Respecto al Original
1. ✅ **Tragaperras automáticas** - Ya no necesitas pulsar de nuevo
2. ✅ **Blackjack mejorado** - Sistema de apuestas flexible y UI clara
3. ✅ **Poker completo** - Texas Hold'em con oponentes AI
4. ✅ **Efectos de drogas coherentes** - Shader personalizado con efectos realistas
5. ✅ **Minijuego de platos mejorado** - Tres fases con mecánicas interesantes
6. ✅ **Policía detecta drogas** - Sistema de detección visual inteligente
7. ✅ **Entrada con requisito mínimo** - Bouncers verifican tu dinero
8. ✅ **Tráfico mejorado** - Rutas curvas, sin atravesar edificios
9. ✅ **Modelos mejorados** - Sistema preparado para modelos 3D de calidad

## 📝 Notas de Desarrollo

### Para Agregar Contenido 3D
Los scripts están listos para trabajar con:
- Modelos de edificios (ImportarGLB/FBX)
- Modelos de vehículos
- Modelos de NPCs con animaciones
- Props de casino (mesas, sillas, máquinas)

### Sistema de Navegación
Para que la IA funcione correctamente:
1. Crear NavigationRegion3D en cada escena
2. Configurar NavigationMesh
3. Colocar Marker3D para puntos de patrulla

### VR Setup
El juego está preparado para VR:
1. Agregar XROrigin3D
2. Configurar XRCamera3D
3. Agregar XRController3D para las manos
4. Los controles ya contemplan input VR

## 🎯 Próximas Mejoras Sugeridas

- [ ] Sistema de misiones
- [ ] Más variedad de NPCs
- [ ] Interior de casino con más detalle
- [ ] Sistema de ahorro expandido
- [ ] Música y efectos de sonido
- [ ] Más minijuegos (ruleta, dados, etc.)
- [ ] Sistema de reputación
- [ ] Diferentes horas del día
- [ ] Más tipos de vehículos

## 📜 Licencia

Proyecto educativo - Libre para uso y modificación

---

**Desarrollado para Godot 4.3+ con todas las mejoras solicitadas** 🎰🎮
