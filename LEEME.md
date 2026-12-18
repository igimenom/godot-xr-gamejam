# Gran Casino Imperial VR (Pico 4)

Juego hecho sobre la **plantilla XR Pico 4 de la Game Jam** (`godot-xr-gamejam/plantilla_xr_pico4`).
Se mantiene todo lo de la plantilla: `StartXR`, manos de XR Tools, dedo **Poke**, `FunctionPickup`,
`MovementDirect`, `MovementTurn`, `PlayerBody`, renderizador Mobile, foveado, mapa de acciones con
el perfil del mando de Pico 4 y el preset de exportación **"Pico 4"** (APK: `build/GranCasinoVR.apk`).

Cambios respecto a la plantilla:
- En la mano derecha, el **teletransporte** se ha cambiado por un **láser** (`FunctionPointer`) para pulsar
  los botones de las mesas desde lejos. El índice (Poke) sigue sirviendo para tocar botones de cerca.
- Nodo nuevo `XROrigin3D/MovimientoCasino` (un `XRToolsMovementProvider`): aplica los efectos de
  bebidas y drogas a la velocidad, correr, saltar y el modo PC con teclado y ratón.
- `Mundo` se llena por código con el Strip (`scripts/casino/city.gd`). Los puzzles de ejemplo ya no se usan.

## Controles en las Pico 4
| Mando | Acción |
|---|---|
| Stick izquierdo (clic = correr) | Andar |
| Stick derecho | Girar |
| Gatillo derecho | Láser: pulsar botones, casillas de ruleta, palancas, comprar |
| Índice (grip sin gatillo) | Tocar botones de cerca |
| A | Saltar |
| B, o acercar la mano a la boca | Consumir lo que llevas en la mano |
| X / Y | Robar cartera o caja / sobornar a un policía |

El panel de la **muñeca izquierda** muestra dinero, estrellas, efectos y lo que señalas.
Guardar/cargar: consola "PARTIDA" junto al inicio.

En el PC sin gafas: WASD, ratón, clic o E para pulsar, Q consumir, G tirar, F robar, H sobornar, Esc menú.

## Exportar a las gafas
Igual que la plantilla: *Proyecto > Exportar... > Pico 4*, o el icono de Android con las gafas
conectadas por USB. La carpeta `android/` ya está copiada de la plantilla; si cambiáis de versión de
Godot, borradla y haced *Proyecto > Instalar plantilla de compilación de Android*.

## Estructura
- `escenas/main.tscn` — rig XR de la plantilla + `Mundo`.
- `scripts/main.gd` — arranque, entorno nocturno, porteros.
- `scripts/casino/` — ciudad, tráfico, NPCs y policía, efectos, juegos (tragaperras, blackjack, póker, ruleta), fregar, tienda, sonido.
- `shaders/` — efectos visuales de las sustancias (`vision.gdshader` es el que se ve en VR).
- `tools/autotest.ps1` — prueba automática (20 comprobaciones).
- `escenas/reutilizables/`, `escenas/puzzles/`, `addons/` — de la plantilla, sin tocar.
- `_desktop_v1/` y `_old/` — versiones anteriores, ignoradas por Godot. Se pueden borrar.
