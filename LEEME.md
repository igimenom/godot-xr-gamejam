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
| Clic del stick derecho | Tirar lo que llevas en la mano |
| X | Robar (cartera o caja) o saquear un cuerpo. Durante el robo: X o gatillo cuando la aguja esté en la zona verde |
| Y | Sobornar a un policía cercano ($50 por estrella, no funciona con 4★ o más) |
| Grip sobre una persona | Agarrarla; tira fuerte de un brazo, pierna o cabeza para arrancarlo |

**Comprar**: en VR solo se compra apuntando con el láser y apretando el gatillo (rozar con el dedo no compra).
La consola PARTIDA, TU ALTURA y el mafioso están al final de la acera oeste, pasada La Casa Roja.

**Tu altura**: en la consola PARTIDA hay un panel TU ALTURA (−5 cm, +5 cm y MEDIRME, que te mide de pie con las gafas).
En el PC, el deslizador del menú (Esc). Ajusta las fundas, la bandolera de granadas, el cuerpo de XR Tools y la cámara del PC.
Se guarda en `user://ajustes.json`.

**Sentarse**: botón SENTARSE en los sofás del club, de la Sala Arcoíris y de los reservados. Levántate cuando quieras con
A o empujando el stick izquierdo (PC: WASD o Espacio).

Al empezar sale un **tutorial** corto. Se puede volver a ver con el botón TUTORIAL de la consola "PARTIDA".

## Armería
Acera oeste, entre el Sótano Oxidado y el Club Dorado. Las armas están en la pared izquierda:
apunta con el láser y pulsa para comprar. A la derecha hay una galería de tiro con 3 dianas.

| Arma | Precio | Tipo |
|---|---|---|
| Bate, cuchillo, katana | $40 / $60 / $350 | Cuerpo a cuerpo (en VR, golpea moviendo la mano con fuerza) |
| Táser | $150 | Deja a un policía o peatón en el suelo 6 s: sirve para escapar |
| Pistola, revólver | $250 / $400 | Semiautomáticas (12 / 6 balas) |
| Escopeta | $650 | 8 perdigones, corto alcance |
| Subfusil, rifle de asalto | $900 / $1500 | Automáticas: mantén el gatillo |
| Francotirador | $2500 | Muy preciso y de largo alcance |
| Granada | $120 | Se lanza y explota a los 2 s (radio 5 m) |

- En VR las armas son objetos físicos: solo se cogen por la **empuñadura** (aro dorado). Las largas tienen
  un segundo agarre delante (aro azul): con una sola mano disparan mucho peor.
- Gatillo derecho (PC: clic) para usarla. Si el láser apunta a un botón, pulsa el botón en vez de disparar.
- B (PC: Q) recarga; también recarga sola al vaciar el cargador.
- **Silenciador** ($300, al fondo de la pared) para pistola, revólver, subfusil o rifle: la policía solo oye el disparo a 7 m (sin él, 35 m).
- Al fondo de la armería está la **sala de atracos** (planes para el banco y los casinos). Cómo guardar las armas se explica en el tutorial inicial.
- Llevarla es legal. En la galería disparar no es delito. Los porteros no te dejan entrar armado.
- Si te detienen, te quitan **todas** las armas (mano y fundas). El alcohol y las setas te hacen fallar más; los esteroides, menos.

## Atracos (cajas fuertes)
El **banco** (acera este) y cada casino tienen una **caja fuerte** con teclado. Dos formas de abrirla:
- **Contraseña**: apunta a un cajero con un arma de fuego 4 s y te dice la combinación. Márcala en el teclado y pulsa OK.
  Si nadie te ve (ni policía ni guardias; usa silenciador con los guardias del banco) es un atraco en **sigilo**: no viene la policía.
  Tres combinaciones mal hacen saltar la alarma.
- **C4** ($400, sala de atracos al fondo de la Armería): con el C4 en la mano pulsa PONER C4. Explota a los 5 s, la abre y salta la alarma.
Banco: $2000-5000 (3★ si salta la alarma); casinos: $600-1500 (2★). El plan da +50 %.

## Encargos del mafioso
Junto a la consola PARTIDA hay un mafioso con el atril ENCARGOS. Te marca a una persona (traje dorado, sombrero rojo
y una marca roja que se ve a través de las paredes). Si muere, cobras $800-2000.

## Vida, muerte y botín
- Tú tienes 100 de vida (♥ en el HUD y la muñeca) y se regenera. Si mueres, despiertas en el hospital sin armas y con factura.
- Todo el mundo puede morir: peatones, porteros, cajeros, camareros, bailarinas, policías, SWAT y soldados.
- Katana, escopeta a bocajarro, francotirador, granada o puñetazos con mucha fuerza los **desmiembran**.
- Matar o herir solo da estrellas si **te ve un policía o un guardia**, o si oyen el disparo. Herir a un policía siempre da estrellas.
- Saquear un cadáver sin que nadie te vea no tiene consecuencias.
- Al morir sueltan su arma (los policías siempre una pistola).
- Si matas al **camello** del callejón, su mercancía es **GRATIS** durante 3 minutos. Si matas al portero, la puerta queda libre.
- **Atracadores**: a veces un macarra viene a por tu cartera y sale el dial de defensa. Si te roba, pégale o dispárale y saquéale para recuperar el dinero.
- Puñetazos: VR, cierra el puño (grip) y golpea rápido con cualquiera de las dos manos; PC, clic con la mano vacía.
  A puñetazos se mata (en el suelo hacen más daño). Arrancar un brazo o una pierna hace que se desangre en un par de segundos.
- Cuerpos: agarra a cualquiera, también del suelo. Cuelga como un muñeco de trapo (de una pierna, cabeza abajo) y al soltarlo
  cae con la velocidad de tu mano. Las extremidades sueltas se cogen con el grip; acércatelas a la boca y te las comes (+20 vida).
  PC: la extremidad arrancada se queda en la mano (Q para comértela).
- Si no te ve ningún policía no sale ningún aviso: simplemente no ganas estrellas.
- **Coches**: tienen colisión. Si te atropellan, te desmayas unos segundos. Dispárales y arden y explotan.

## Fundas (lado derecho)
Suelta el arma cerca de la **cadera derecha** o por encima del **hombro derecho** y se queda guardada.
Las largas (bate, katana, escopeta, rifles) solo caben a la espalda: basta con soltarlas con la mano por encima
del hombro o detrás de la cabeza; las cortas, en cualquier funda, así que puedes
cambiarlas de sitio. Para sacarla, agárrala ahí por la empuñadura. PC: G guarda, 1-2 espalda, 3-4 cadera
(con un arma en la mano y la funda vacía, la mueve ahí). La muñeca ya no enseña lo que llevas en las fundas.

## Granadas, chaleco y comida
- Las granadas van a una **bandolera invisible en el pecho** (hasta 5). VR: cógela del pecho con el grip; devuélvela soltándola ahí. PC: tecla 5.
- **Chaleco antibalas** ($600, mostrador del armero): absorbe el 65 % del daño de balas y explosiones hasta romperse.
- **Comida** en el diner: hamburguesa (+45 vida), pizza (+30) y perrito (+25).
- **Tiro en la cabeza**: mata en el acto a quien no lleve casco. SWAT y soldados llevan casco (solo +50 % de daño).

## Tragaperras
Botón GIRAR o palanca. Volver a pulsar mientras gira hace que se paren antes.
En VR puedes agarrar la bola de la palanca con el grip y tirar hacia ti; vuelve a subirla para la siguiente tirada.
Cada máquina tiene una corona de luces que corren y destellan al ganar, limitadas a 3 destellos por segundo
(por encima de eso, en VR hay riesgo para personas fotosensibles).
La ruleta tiene un panel con los últimos números que han salido. En el póker solo se ven tus fichas en la mesa.
Cada casino tiene un cartel con sus límites (entrada mínima, apuesta máxima de tragaperras y mesas).

## Bono diario
Cada casino tiene un atril dorado a la derecha de la entrada: $50 / $100 / $250 / $500,
una vez por día de juego (1 día = 20 minutos reales; el reloj sale en el HUD y en la muñeca).

## La Casa Roja
Club en la acera oeste junto al inicio: bailarinas en barras, barra de copas, un camello en el
reservado y **fajos de billetes** (10 por $50) para lanzárselos a las bailarinas: gatillo o gesto de lanzar.
Reservado de **baile privado** ($100, 25 s) y, al fondo, la **Sala Arcoíris** con bailarines, chicas trans y dos reservados.
Las bailarinas van en bikini; los bailarines, sin camiseta. Contenido no explícito: sin desnudos.
Los billetes solo salen con el gatillo o con un gesto de lanzar (andar o girar no cuenta).

## Drogas (acumulables)
Cada dosis de la misma droga sube un nivel (hasta x3) y alarga el efecto. Mezclar demasiado = **sobredosis**
(te despiertas en urgencias con factura). Los cubatas y demás se consumen llevándolos a la boca.
- Porro: párpados entrecerrados, cámara lenta, colores cálidos.
- Cocaína: velocidad, latido fuerte, visión de túnel y temblor; luego bajón.
- Esteroides: fuerza bruta (x13 a tope), saltos enormes, manos grandes, puñetazos que lanzan a la gente.
- MDMA: colores que laten y la gente baila a tu alrededor; luego resaca.
- Setas: el mundo ondula y cambia de color, figuras flotando y un **fantasma** que te dice a qué apostar
  según la mesa que tengas cerca. Se lo inventa. A veces ves que ganas un premio que no es real.
- En el callejón y en la Casa Roja hay un cartel que explica qué hace cada droga.

## Policía y robos
- Solo te persigue por drogas si te ve con la droga **en la mano**. Primero te da el alto ("¡EH, TÚ!")
  y tienes 1,8 s para tirarla, tomártela o esconderte. Lo que ya te has tomado no cuenta, y el alcohol nunca es delito.
- Si ningún policía ni guardia te ve (ni oye un disparo), no te pueden perseguir.
- Cuando salta la persecución, la policía tarda 2 s en arrancar y corre a unos 3 m/s (tú, esprintando, 5,4).
  6 s fuera de su vista = una estrella menos.
- Por estrellas: 1-2★ te persiguen para detenerte; 3★ te disparan; 4★ llega el SWAT; 5★ soldados, un tanque y un helicóptero
  (se pueden destruir). Cuantas más estrellas, más agentes (3, 4, 6, 8 y 9) y mejor puntería.
- Detrás de los casinos hay un callejón con contenedores, cajas y furgonetas para esconderte. Una valla marca el límite del mapa.
- Robar: aparece un dial; aciertas pulsando en la zona verde (cartera: 1 vez, caja del casino: 3 veces).
  Si fallas, la víctima grita o salta la alarma. Los esteroides y la cocaína agrandan la zona verde; el alcohol la encoge.

El panel de la **muñeca izquierda** muestra dinero, estrellas, efectos y lo que señalas.
Guardar/cargar: consola "PARTIDA" junto al inicio.

En el PC sin gafas: WASD, Shift esprintar, ratón, clic o E para pulsar, Q consumir, G tirar, F robar, H sobornar,
T agarrar a alguien (clic: arrancarle una extremidad), Esc menú.

## Exportar a las gafas
Igual que la plantilla: *Proyecto > Exportar... > Pico 4*, o el icono de Android con las gafas
conectadas por USB. La carpeta `android/` ya está copiada de la plantilla; si cambiáis de versión de
Godot, borradla y haced *Proyecto > Instalar plantilla de compilación de Android*.

## Estructura
- `escenas/main.tscn` — rig XR de la plantilla + `Mundo`.
- `scripts/main.gd` — arranque, entorno nocturno, porteros.
- `scripts/casino/` — ciudad, tráfico, NPCs y policía, efectos, juegos (tragaperras, blackjack, póker, ruleta), fregar, tienda, sonido.
- `shaders/` — efectos visuales de las sustancias (`vision.gdshader` es el que se ve en VR).
- `tools/autotest.ps1` — prueba automática en PC (152 comprobaciones; se lanza con `--xr-mode off` para no depender de que haya un runtime de OpenXR). `-- --shots` y `-- --people` sacan capturas a `tools/shots/`.
- `escenas/reutilizables/`, `escenas/puzzles/`, `addons/` — de la plantilla, sin tocar.
- `_desktop_v1/` y `_old/` — versiones anteriores, ignoradas por Godot. Se pueden borrar.
