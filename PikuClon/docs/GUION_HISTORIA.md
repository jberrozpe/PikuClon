# ¡PIKU CHISPAZO! — La Gran Rebelión de las Esquinas

> Documento maestro de historia, misiones (principales y secundarias), personajes, escenarios y hoja de ruta de nuevo contenido para **¡Piku Chispazo!**.

---

## 1. Premisa y Tono: Fantasía Naif, Extravagante y Simpática

### El Conflicto Central: *"La Gran Rebelión de las Esquinas"*
Una vez al año, todos los pueblos y criaturas del mundo celebran el **Festival del Gran Chispazo**, encendido por la **Máquina de Fuegos** de la plaza mayor. Esa máquina no funciona con electricidad: funciona con **Alegría Condensada**, canalizada a través de **4 Piezas Brillantes** que recogen la chispa de cuatro regiones del planeta.

Sin embargo, este año **Don Cuadrado** —un aristócrata cúbico tan millonario como alérgico a las curvas, al confetti y a las siestas interrumpidas por cohetes— ha proclamado el **Plan de Orden Recto Universal**:

1. **Sabotea el Festival:** Desmonta la Máquina de Fuegos del Pueblo y dispersa las **4 Piezas Brillantes** por Austria, la Selva Negra, Inglaterra y lo alto de un volcán en Japón, confiando en que nadie tan redondo como para vivir en el Pueblo sea capaz de recuperarlas.
2. **Desata pequeños enredos absurdos:** Sus cajas de mudanza, bichos mecánicos y carteles de *"Prohibido Rodar"* alteran la rutina de vecinos excéntricos (una vaca que aprende a cerrar establos, una tortuga de carreras inmóvil llamada Rayo, un enanito víctima de un pájaro bromista).
3. **Se atrinchera en la Plaza de España:** Convencido de que las esquinas de 90 grados son la forma suprema de la civilización, espera con embestidas rectilíneas mientras el mundo entero se queda sin fiesta.

### El Héroe: Piku
**Piku** es una criatura roja, elástica y sospechosamente optimista con piernas largas y cero sentido del protocolo. No lleva espada ni armadura: resuelve los problemas del mundo **dando patadas amables, haciéndose bolita, gritando desde la barriga y cayendo bien a todo el mundo**.

---

## 2. Reparto Completo y Vínculo con la Historia

| Personaje | Zona | Rol en la trama | Rasgo cómico |
|---|---|---|---|
| **Piku** | Todas | Protagonista elástico | Se toma las misiones épicas con calma y patea cualquier cosa cuadrada. |
| **Don Cuadrado** | España (Jefe) | Antagonista principal | Odia los círculos, los fuegos artificiales y el confetti (su debilidad literal). |
| **El Alcalde** | Pueblo / Casa Roja | Custodio de la Máquina de Fuegos | Pierde la carta oficial del festival en los tejados y guarda un gorro de hélice en su estantería. |
| **Vecino 1 y Vecino 2** | Pueblo | El corazón optimista del pueblo | Se preparan para bailar incluso antes de que haya fuegos artificiales. |
| **Don Quesito** | Casa de Don Quesito | Mecánico retirado y criador | Cree que **Rayo** (una pelota roja quieta) es una tortuga feroz de carreras; su caja repara el suministro de energía del globo. |
| **Brunilda (la Vaca) y el Pastor** | Alpes Austríacos | Vigía de la montaña y filósofo rural | Brunilda cierra el establo por fuera, lee el horóscopo (Tauro) y colecciona Flores Edelweiss. |
| **Barnabás** | Selva Negra | Guardián del bosque | Un enanito elegante al que un pájaro le robó su Bellota Dorada. |
| **Caballero Inglés y Oveja** | Campiña Inglesa | Aristócrata rural y oveja rebelde | Mantiene la flema británica incluso mientras su oveja rueda por el prado. |
| **Mono Termal** | Japón | Amante de los baños calientes y el arroz | Vive a los pies del volcán Fuji y solo piensa en su Onigiri. |
| **Maestro de Kárate** | Japón (Dojo exterior) | Entrenador de patadas aéreas | Enseña el **Doble Salto** y la **Patada Voladora** para poder asaltar lugares imposibles. |
| **Maestro Lama y 3 Yetis** | Tíbet Nevado | Sabio de la voz y vecinos acalorados | Solo tiene un alumno (Piku) y enseña a gritar con la barriga y a "enfriar ánimos". |
| **Ali (el menos famoso)** | Desierto de Arabia | Hermano olvidado de Alí Babá | Tiene una cueva sellada, un ego herido y el **Talismán del Escudo**. |
| **El Genio de la Lámpara** | Cueva de Alí | Genio jubilado | Regaló su lámpara porque le daba calor en las manos; concede el **Salto del Genio**. |

---

## 3. Guion por Actos (Misiones Principales y Secundarias)

```mermaid
flowchart LR
    P["Prólogo: Pueblo y Don Quesito"] --> A1["Acto I: 4 Piezas Brillantes"]
    A1 --> A["1. Austria (Pieza 1)"]
    A --> S["2. Selva Negra (Pieza 2)"]
    S --> I["3. Inglaterra (Pieza 3)"]
    I --> J["4. Japón + Volcán (Pieza 4 + Kárate)"]
    J --> A2["Acto II: Poderes Ancestrales"]
    A2 --> T["5. Tíbet (Grito Q + Hielo F)"]
    T --> AR["6. Arabia + Cueva (Talismán T + Genio)"]
    AR --> A3["Acto III: Duelo con Don Cuadrado"]
    A3 --> F["Epílogo: Fiesta del Pueblo"]
```

---

### Prólogo — El Pueblo sin Chispazos
*Escenas: `pueblo.tscn`, `interior_casa_roja.tscn`, `interior_casa_amarilla.tscn`, `nivel_prueba.tscn`, `nivel_2.tscn`*

1. **Misión Principal 0 — *"La Carta y el Globo"***:
   - El Alcalde explica que Don Cuadrado saboteó la Máquina de Fuegos y robó las **4 Piezas Brillantes**. Antes de partir en el Globo Aerostático, Piku debe probar su agilidad en las nubes para recoger la **Carta Perdida** en los tejados y visitar la **Zona de Pruebas** para recuperar la **Estrella**.
2. **Misión Principal 1 — *"Domando a Rayo"*** (`nivel_2.tscn`):
   - El Globo necesita ayuda de **Don Quesito**, cuya "tortuga de carreras" **Rayo** se ha escapado. Piku patea suavemente a Rayo dentro de su caja de energía, calmando a Don Quesito y desbloqueando la ruta alpina del Globo.
3. **Misiones Secundarias e Interiores del Pueblo**:
   - **La Casa del Alcalde (`interior_casa_roja.tscn`)**: Piku entra por la puerta de la Casa Roja, charla con el Alcalde sobre rumores del pueblo y trepa por las estanterías para ganar el **Sombrero de Hélice**.
   - **El Almacén Amarillo (`interior_casa_amarilla.tscn`)**: Puzzle vertical donde Piku sube a la repisa, patea la caja pesada sobre el sensor del suelo para abrir el altillo y obtiene el **Bombín**.
   - **El Sótano Secreto del Este (`pueblo.tscn`)**: En las plataformas de la pradera derecha, Piku patea una caja desde lo alto hasta el sensor de peso que abre la trampilla del suelo (`TrampillaSotano`), descubriendo un sótano oculto con las **Gafas de Sol**.

---

### Acto I — Las 4 Piezas Brillantes y los Amigos del Mundo

#### Capítulo 1: Los Alpes Austríacos (`nivel_austria.tscn`)
- **Objetivo Principal:** Escalar la cadena de nubes móviles hasta la cima helada y recuperar la **Pieza Brillante 1**.
- **Secundarias y Folklore:**
  - **La Flor de Brunilda (`npc_vaca.gd`)**: Brunilda la vaca pide la **Flor Edelweiss** especial del saliente izquierdo a cambio de su **Sombrero Tirolés**.
  - **Las Crónicas del Pastor (`npc_pastor.gd`)**: Humor naif sobre una vaca que lee el horóscopo, baja por chimeneas y cierra el establo por fuera, dando pistas del mundo.

#### Capítulo 2: La Selva Negra Alemana (`nivel_selva_negra.tscn`)
- **Objetivo Principal:** Resolver el primer gran cierre de Don Cuadrado: usar la seta trampolín para subir por la caja física y dejarla sobre el interruptor rojo que abre la puerta hacia la **Pieza Brillante 2**.
- **Secundaria:**
  - **La Bellota de Barnabás (`npc_enanito.gd`)**: Rebotar en la seta roja gigante hasta la plataforma secreta alta para rescatar la **Bellota Dorada** y ganar la **Camisa a Rayas** y el **Sombrero de Copa**.

#### Capítulo 3: La Campiña Inglesa (`nivel_inglaterra.tscn`)
- **Objetivo Principal:** Usar el túnel bajo y el modo bolita para tomar impulso en la rampa y cruzar el gran **Rizo**, cayendo sobre la plataforma elevada donde brilla la **Pieza Brillante 3**.
- **Secundaria:**
  - **La Oveja Rodante (`npc_ingles.gd` + `redil_ovejas.gd`)**: Ayudar al Caballero Inglés pateando con estilo su oveja esférica de vuelta al redil.

#### Capítulo 4: Japón y el Corazón del Volcán (`nivel_japon.tscn` + `interior_volcan.tscn`)
- **Objetivo Principal:**
  - Alcanzar el cráter del volcán —ya sea ascendiendo por las corrientes térmicas de vapor o metiéndose en el **Cañón Volcánico (`CanonVolcan`)** para salir disparado en arco sobre la ladera— y recuperar la **Pieza Brillante 4**.
  - **Incursión al Interior del Volcán (`interior_volcan.tscn`)**: Dentro de la boca del volcán aguarda una cámara subterránea custodiada por un **Guardia Robot** de Don Cuadrado, pozas de lava, corrientes ascendentes y un puzzle de caja + sensor en lo alto que desbloquea las **Gafas Estrella** y el portal de regreso.
- **Secundarias y Poderes de Combate:**
  - **El Onigiri del Mono Termal (`npc_mono.gd`)**: Subir sobre el primer géiser de vapor para bajarle su bola de arroz.
  - **La Academia del Maestro de Kárate (`maestro_karate.gd`)**:
    1. Romper 3 tablones → aprende el **Doble Salto**.
    2. Golpear 3 dianas colgantes en el aire → aprende la **Patada Voladora**.

---

### Acto II — El Camino de los Poderes Ancestrales
*Con las 4 Piezas Brillantes ya en camino, el Alcalde avisa de que Don Cuadrado se ha rodeado de muros de piedra y embestidas brutales. Piku necesita dominar tres artes absurdas.*

#### Capítulo 5: El Tíbet Nevado (`nivel_tibet.tscn`)
- **Entrenamiento con el Maestro Lama (`maestro_lama.gd`)**:
  1. **Grito Gutural (`Q`)**: Piku aprende a fruncir el ceño y gritar desde la barriga para hacer añicos 3 rocas macizas.
  2. **Magia del Hielo (`F`)**: Piku enfría los ánimos de los 3 Yetis del valle (congelándolos temporalmente sin hacerles daño).

#### Capítulo 6: Desierto de Arabia y la Cueva de Alí (`nivel_arabia.tscn` + `cueva_ali.tscn`)
- **Objetivo Principal (`ali_baba.gd`)**:
  - Usar el **Grito (`Q`)** aprendido en el Tíbet para derribar la losa sellada de piedra, sortear los bichos y pasadizos bajos de la cueva, y entregar el **Tesoro** a Alí ("el hermano menos famoso") a cambio del **Talismán del Escudo (`T`)**.
- **Secundarias de Alto Valor:**
  - **Los 3 Sellos de Oro (`sello_dorado.gd`)**: Explorar el desierto (jarrones rompibles y formaciones rocosas) para ganar **+1 Corazón de vida**.
  - **El Genio Jubilado (`genio.gd`)**: En la profundidad de la cueva iluminada con antorchas, reunir las **3 Monedas de Deseo** para recibir el **Salto del Genio** (3.º salto aéreo), la **Lámpara Mágica** (que ilumina cuevas oscuras con luz real) y **+1 Corazón extra**.

---

### Acto III — El Duelo Geométrico y la Fiesta Final
*Escenas: `nivel_espana_boss.tscn`, `fiesta_final.tscn`, `pueblo.tscn`*

1. **El Combate contra Don Cuadrado (`boss.gd`)**:
   - En la Plaza de España, Don Cuadrado lanza embestidas rectilíneas cada vez más veloces contra las curvas de Piku.
   - Cuando choca contra los límites de la plaza y queda mareado con estrellas girando sobre su cabeza, Piku patea las cajas físicas contra él: cada impacto lo hace estallar en **confetti dorado** (su mayor pesadilla).
2. **Epílogo: La Fiesta del Pueblo (`fiesta_final.tscn` + `fiesta_pueblo.gd`)**:
   - Don Cuadrado es derrotado y reducido a un cubo minúsculo; Piku desbloquea la **Corona Real**.
   - Todos los amigos conocidos en el viaje (**Don Quesito, Brunilda la Vaca, Barnabás el Enanito, el Caballero Inglés y el Mono Termal**) viajan hasta el Pueblo para celebrar bajo una lluvia de confetti y los fuegos artificiales de la Máquina por fin encendida.

---

## 4. Hoja de Ruta para Crear Nuevo Contenido (Siguiente Etapa)

Toda la arquitectura modular de las Fases 1–4 (`DirectorCinematica` + `Tween.tween_await()`, `MisionData`, `PuertaCasa`, `TrampillaSuelo`, `EnemigoModular`, `ConstructorNivelModular` con `TileMapLayer`) está lista para expandir esta historia sin romper nada existente:

1. **Cinemática de Apertura del Pueblo (`DirectorCinematica` + `Tween.tween_await()`)**:
   - Escena introductoria automática al empezar nueva partida donde Don Cuadrado aparece brevemente frente a la Máquina de Fuegos, suelta un monólogo pomposo contra las curvas y huye dejando la primera misión en el HUD.
2. **Nuevos Interiores Visitables en Cada País (`PuertaCasa` + mini-puzzles)**:
   - *Cabaña Alpina* en Austria (el misterio del queso y el horóscopo de Brunilda).
   - *Casita del Bosque* en Selva Negra (taller de carpintería de Barnabás).
   - *Interior del Dojo* en Japón y *Templo/Pagoda* en Tíbet (salas de pruebas secretas con recompensas de vestuario).
3. **Patrullas de Don Cuadrado (`EnemigoModular`)**:
   - Desplegar *Guardias Robot* (`enemigo_robot_guardia.tres`) y *Bichos Mecánicos* en tramos vacíos de Inglaterra, Arabia y Austria, vinculados a misiones modulares (`MisionData`) que se actualicen por señal al derrotarlos.
4. **Misión Secundaria Global en Cadena: *"El Correo del Mundo"***:
   - Usar `GestorMisiones` + `MisionData` para que el Pastor de Austria envíe un paquete de "rumores enfrascados" al Mono Termal de Japón, este te dé salsa secreta para Ali en Arabia, y Ali desbloquee un accesorio exclusivo en el Armario.
5. **Nuevo Bioma con `TileMapLayer`: *"La Fábrica de Cajas de Don Cuadrado"***:
   - Un nivel intermedio inédito creado con `ConstructorNivelModular` (entre Arabia y España) lleno de trampillas, cintas/plataformas unidireccionales, sensores de peso y guardias robot antes del enfrentamiento final.

## 5. Potencial jugable del sistema de día y noche

La demostración 2.5D de A2-M1 incorpora iluminación diurna y nocturna, antorcha y lámpara mágica con luz local sobre Piku y el entorno. El usuario considera que este sistema tiene mucho potencial jugable y quiere aprovecharlo en el futuro diseño de misiones.

- **Exploración nocturna:** caminos y zonas que requieran iluminarse para descubrir el recorrido, anticipar obstáculos y orientarse.
- **Secretos bajo la luna:** lugares, pistas u objetos que solo aparezcan o se revelen bajo la luz lunar.
- **Personajes y enemigos nocturnos:** habitantes y criaturas con comportamientos, rutinas o encuentros propios de la noche.
- **Misiones de infiltración:** encender la antorcha ofrece visibilidad, pero puede delatar a Piku ante enemigos o vigilantes. Apagarla permite ocultarse y obliga a desplazarse con menos información visual.
- **Puzles de iluminación:** desafíos que requieran la lámpara mágica para revelar elementos, encontrar pistas o activar mecanismos mediante la luz.

Estas cinco posibilidades son líneas de diseño para futuras misiones. A2-M1 demuestra la presentación e iluminación; las reglas de activación, horarios, detección, secretos y puzles deberán concretarse y aprobarse en los hitos de diseño e implementación correspondientes. Referencia: [informe A2-M1](prototipos/flujo/informes/A2-M1.md) y [pradera nocturna](prototipos/flujo/evidencias/A2-M1-noche.png).
