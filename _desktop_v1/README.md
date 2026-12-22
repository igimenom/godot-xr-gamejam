# Gran Casino Imperial VR (Godot 4.8)

Port a Godot del juego HTML "Gran Casino Imperial: Las Vegas Strip", con las mejoras pedidas.
Todo se genera por código (edificios, personas, coches, texturas, música y sonidos): no hace falta
descargar assets. Funciona en escritorio y en VR (OpenXR, pensado para Pico 4).

## Cómo jugar
Abre `project.godot` con Godot 4.8 y pulsa F5.

| Escritorio | VR (Pico 4) | Acción |
|---|---|---|
| WASD / Shift / Espacio | Stick izq. (clic = correr) / A | Mover / correr / saltar |
| Ratón | Cabeza + stick der. (giro por pasos) | Mirar |
| Clic izq. o E | Gatillo der. | Pulsar botones, palancas, casillas, comprar |
| Q o clic der. | B | Consumir lo que llevas en la mano |
| G | Agarre der. | Tirar el objeto |
| F | X | Robar cartera / atracar la caja de un casino |
| H | Y | Sobornar a un policía cercano |
| V / Esc | — | Cámara 1ª/3ª persona / menú |

En VR el panel de la muñeca izquierda muestra dinero, estrellas, efectos y lo que señalas.
Para guardar/cargar en VR usa la consola "PARTIDA" junto al punto de inicio.

## Qué hay
- **Casinos rediseñados**: Sótano Oxidado (depósito, chapa, cartel que parpadea), Neón Trébol
  (torre con anillos y trébol giratorio), Club Dorado Royale (columnas y corona art déco, **mínimo $500**),
  Gran Palacio Imperial (columnata, frontón, cúpula, focos al cielo, lámparas, **mínimo $1000**).
  Marquesinas con bombillas que corren, barra con botellas, caja atracable, porteros con cordón.
  Con 2 o más estrellas el portero tampoco te deja pasar.
- **Tragaperras**: palanca o GIRAR y los rodillos **se paran solos** uno tras otro; apuesta ajustable,
  modo AUTO, tabla de premios a la vista, retorno ~90%.
- **Blackjack**: fichas visibles, mínimo/máximo por mesa, PEDIR, PLANTARSE, DOBLAR, RENDIRSE,
  REPETIR apuesta, 6 barajas, crupier se planta en 17, Blackjack paga 3:2, totales blandos.
- **Póker Texas Hold'em** contra Pedro: rondas de apuesta reales (pasar, igualar, apostar/subir con
  tamaño ajustable, bote, all-in, retirarse). Pedro decide con probabilidad de ganar calculada.
  Siempre ves el nombre de tu mano.
- **Ruleta**: apuntas a la casilla (se ilumina) y pones la ficha elegida; plenos, columnas, docenas
  y sencillas; DESHACER, LIMPIAR, REPETIR; historial de números.
- **Fregar platos** (Starlight Diner): turno de 90 s; frotas cada mancha moviendo la esponja
  (lo quemado cuesta más), enjuagas y el plato va al escurridor. $6 + bonus por rapidez y racha + propina.
- **Bebidas y drogas con efectos coherentes** (imagen, sonido y control):
  alcohol acumulativo (andar torpe, visión doble, sonido apagado, a tope te desmayas y te roban),
  café despeja, marihuana ralentiza, cocaína acelera con latido y luego bajón, esteroides dan fuerza
  (saltas más, robas mejor), MDMA satura y acelera la música y luego resaca gris, setas cambian
  los colores y ondulan la vista.
- **Policía**: si te ve con droga en la mano, te persigue (★★); si vas visiblemente colocado cerca,
  sospecha y te persigue; a los borrachos les avisa. Si te pillan: multa, te quitan la droga y sales
  de comisaría. Puedes escapar (10 s sin que te vean = una estrella menos) o sobornar.
- **Tráfico**: los coches entran desde curvas en calles laterales, bajan por su carril, rodean la
  rotonda de la fuente **sin tocar el Palacio** y salen por la otra curva. Frenan ante ti y ante el
  coche de delante, pitan, y si te cruzas muy cerca te atropellan.

## Pico 4
El proyecto ya usa el renderizador Mobile y OpenXR. Para exportar al casco:
1. Editor > Gestionar plantillas de exportación > instalar las de 4.8.
2. Configura el SDK de Android (Editor > Configuración del editor > Exportar > Android).
3. AssetLib: instala **Godot OpenXR Vendors** y actívalo.
4. Proyecto > Exportar > Añadir Android: XR Mode = OpenXR, activa el plugin de **Pico**,
   arquitectura arm64. Conecta el Pico 4 en modo desarrollador y usa "Exportar y ejecutar".

Sin casco conectado, el juego arranca en modo escritorio (el aviso de OpenXR en la consola es normal).

## Pruebas
- `powershell -File tools/autotest.ps1`: juega solo y comprueba 18 cosas (tragaperras que paran solas,
  blackjack, póker, ruleta, efectos, policía detecta droga y detiene, porteros, coches fuera de
  edificios, fregar paga). Última ejecución: 18/18 PASS.
- `godot --path . -- --shots`: guarda capturas en `tools/shots/`.

## Estructura
`scripts/` game.gd y sfx.gd (autoloads), b.gd (geometría), city.gd (mundo), traffic.gd, npcs.gd,
player.gd, effects.gd, hud.gd, shop.gd, dish.gd, cards.gd, painter.gd, btn3d.gd y `games/`.
`_old/` contiene la versión anterior rota (Godot la ignora); se puede borrar.
