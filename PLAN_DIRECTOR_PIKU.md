# Piku Chispazo · Plan director y registro de hitos

**A4 · Cámara y jugabilidad 2.5D — cerrada.** A3 se cerró con A3-M4.5. A4-M1 a [A4-M5](#a4-m5) están aprobados. La siguiente etapa prevista es A6, pendiente de inicio. A5 continúa aplazada.

Este documento reúne la hoja de ruta, las decisiones y las aprobaciones. Cada hito se actualiza en su etapa, con enlace a su informe técnico, versión aprobada, alcance y pendientes. El [historial de prototipos](#historial) conserva las decisiones previas a la producción.

## Estándar artístico obligatorio

[A3-M3.7 y el estándar de producción](PikuClon/docs/ESTILO_25D.md) se aplican a todo el juego. Las ampliaciones, piezas opcionales y nuevas regiones mantienen la misma exigencia de modelado, iluminación UV con Cycles, composición y lectura. Registrar cada aprobación explícita en el informe correspondiente y en este documento. La antigua ruta de REGISTRO.md remite aquí. Conservar el alcance exacto de las aprobaciones históricas.

## Fase de producción 2.5D — siete etapas

La prueba H3-M1 está aprobada. El historial de H0–H4 se conserva al final. Para continuar se aplica esta hoja de ruta. Cada etapa se divide en encargos pequeños según necesidad y requiere valoración del director y aprobación del usuario.

| Etapa | Alcance | Estado |
|---|---|---|
| A1 | Flujo Blender Bridge → Godot, convenciones y recurso de muestra reproducible | Aprobado |
| A2 | Personaje Piku y animaciones de movimiento, acciones y reacciones | A2-M1 aprobado |
| A3 | Primera región pequeña con calidad visual final, caminos y contenido representativo | A3 cerrado con A3-M4.5 aprobado el 22/12/2026 |
| A4 | Cámara y jugabilidad 2.5D, lectura de plataformas y ajuste del movimiento | A4 cerrada con A4-M5 aprobado el 22/12/2026 |
| A5 | Evaluación de rendimiento | Aplazada hasta que el usuario la solicite |
| A6 | Misiones modulares aprovechando los sistemas existentes | Pendiente |
| A7 | Ampliación del mundo mediante regiones conectadas | Pendiente |

A5 no bloquea A6 ni A7. En las demás etapas se valida únicamente el resultado funcional y visual del encargo. Usar Blender Bridge para la comunicación con Blender. Mantener el flujo de prompts e informes y esperar la aprobación del usuario antes de pasar de etapa.

## Desarrollo y registro por etapa

### A1 — Flujo de producción Blender → Godot

Definir un procedimiento repetible para crear escenarios y recursos a partir de la referencia H3-M1. Usar Blender Bridge para comunicarse con Blender y exportar a GLB para Godot. Documentar escala, orientación, nombres, materiales, iluminación y preparación de colisiones.

Entregar un recurso de escenario de muestra con su fuente y una escena aislada. La aceptación consiste en regenerarlo, importarlo y verlo correctamente apoyado y orientado en Godot. La guía debe permitir repetir el proceso con otro objeto.

- Informe [A1.md](PikuClon/docs/prototipos/flujo/informes/A1.md). Aprobado por el usuario tras evaluación favorable del director.
- Demostración `res://escenas/prototipos/a1/valla_demo.tscn` (F6; 1 frontal, 2 tres cuartos, 3 lateral). Revisada captura `PikuClon/docs/prototipos/flujo/evidencias/A1-integracion.png` y comprobada presencia de fuente Blender, generador y GLB. SHA-256 del GLB coincide con el informe de regeneración reproducible.
- Convenciones propuestas de ejes, origen de apoyo, escala (100 px lógicos = 1 unidad 3D), nombres, materiales y colisión 2D coherentes con H3-M1. Elemento decorativo sin colisión. Importación, material, apoyo y aislamiento validados según el informe. Alcance limitado a un recurso estático; la cadena de animación y los elementos con colisión deberán probarse cuando correspondan.

### A2 — Personaje Piku y animaciones

Crear el modelo de referencia de Piku con silueta y expresividad coherentes con la dirección aprobada. Preparar un esqueleto y animaciones reutilizables para reposo, caminar, correr, salto, caída y aterrizaje. Incorporar después las acciones existentes, como patada, doble salto y poderes, y las reacciones a daño e interacción.

Dividir en subhitos de modelo, animaciones básicas y acciones si hace falta. Integrar en una escena de prueba y comprobar visualmente las transiciones, el apoyo de los pies y la correspondencia con los controles. Reservar la aprobación de la apariencia final al usuario.

- Encargo [A2.md](PikuClon/docs/prototipos/flujo/prompts/A2.md), informe [A2.md](PikuClon/docs/prototipos/flujo/informes/A2.md). Alcance precisado por el usuario: personaje definitivo con modelo reconocible y expresivo, esqueleto y animaciones reutilizables, locomoción completa, patada, saltos múltiples, poderes, reacciones a daño/interacciones y transiciones suaves. Conservar diseño H3-M1 y validar en una demostración aislada. Se actualiza el prompt anterior para cubrir este alcance.
- Se mantiene la decisión de medir rendimiento únicamente a petición del usuario.

#### A2-M1 — Iluminación y poderes

- Informe [A2-M1.md](PikuClon/docs/prototipos/flujo/informes/A2-M1.md). Aprobado por el usuario tras evaluación favorable del director. Revisadas `PikuClon/docs/prototipos/flujo/evidencias/A2-M1-noche.png`, `A2-M1-luces.png` y `A2-M1-poderes.png`. Se comprueba el acabado visual diurno/nocturno, lámpara y antorcha, grito, hielo, saltos múltiples, patada voladora, escudo e impacto. Las pruebas de comportamiento fueron automatizadas; mando físico y valoración manual pendientes. Sin mediciones de rendimiento.
- Demo `res://escenas/prototipos/a2/piku_demo.tscn` (F6; N día/noche, O objeto, L luz). El usuario identifica un potencial jugable considerable en el sistema de día y noche. Se registran las cinco propuestas de exploración, secretos lunares, NPC/enemigos nocturnos, infiltración y puzles lumínicos en `PikuClon/docs/GUION_HISTORIA.md` (sección 5), para futuros hitos de misiones.

### A3 — Primera región de calidad visual final

**Cerrada el 22/12/2026.** El Valle del Colmenar reúne paisaje, rutas alternativas, secretos, edificios y vegetación reutilizables, personajes, misión y enemigos. M3.7 fija el acabado gráfico y la integración R3 es la referencia jugable de A3.

- [Encargo](PikuClon/docs/prototipos/flujo/prompts/A3.md), [primera pradera](PikuClon/docs/prototipos/flujo/informes/A3.md) y [valle ampliado](PikuClon/docs/prototipos/flujo/informes/A3-M1.md).

#### A3-M3 — Referencia visual del Valle del Colmenar

- **Aprobado por el usuario y cerrado** tras A3-M3.7. [Informe de cierre](PikuClon/docs/prototipos/flujo/informes/A3-M3.md). Referencia en Godot con F6 en `res://escenas/prototipos/a3_m3_7/ribera.tscn`. Se conservan las escenas anteriores.

#### A3-M4 — Integración jugable del Valle del Colmenar

**Integración R3 aprobada y revisión conjunta completada en A3-M4.5.** [Encargo](PikuClon/docs/prototipos/flujo/prompts/A3-M4.md) · [Balance de integración](PikuClon/docs/prototipos/flujo/informes/A3-M4.md) · [Historial de revisiones](PikuClon/docs/prototipos/flujo/informes/A3-M4-Revision.md).

- [M4.1](PikuClon/docs/prototipos/flujo/informes/A3-M4-1.md) aprobado. Obrador, dos sendas, molino y gruta.
- [M4.2 R2](PikuClon/docs/prototipos/flujo/informes/A3-M4-2.md) aprobado. Cumbres, lago, noria, taller, agua y montacargas.
- [M4.3 R1](PikuClon/docs/prototipos/flujo/informes/A3-M4-3.md) aprobado. Volcán y observatorio.
- [M4.4](PikuClon/docs/prototipos/flujo/informes/A3-M4-4.md) aprobado dentro de la integración R3. La primera muestra se descartó por la calidad de las salas y la señalización excesiva de los secretos. Se revisaron arquitectura, iluminación y descubrimiento. R2 incorporó escarabajos, colisión de caja y traslado del montacargas. R3 añadió cimientos, remates de las salas y abeja guardiana.

M3.7 sigue siendo el estándar gráfico obligatorio. La referencia jugable es `res://escenas/prototipos/a3_m4_revision/valle.tscn`. El informe documenta la aprobación del usuario sin nuevas pruebas ni mediciones.

#### [A3-M4.5 · Completar la misión y revisar la región en conjunto](PikuClon/docs/prototipos/flujo/prompts/A3-M4-5.md)

[Aprobada por el usuario el 22/12/2026](PikuClon/docs/prototipos/flujo/informes/A3-M4-5.md). Cierre de A3 sobre R3 con la misión de Miel, los avisos, el mapa y la revisión conjunta del valle. Fuentes, escena, controles y alcance de las pruebas en el informe.

<a id="a4"></a>

### A4 — Cámara y jugabilidad 2.5D · Cerrada

**Objetivo de la etapa.** Que el jugador pueda anticipar dónde aterrizará Piku, reconocer peligros a tiempo y ejecutar movimientos e interacciones de forma previsible. Mantener el plano lateral. Cualquier incorporación de profundidad jugable requiere una ventaja clara y aprobación expresa.

#### A4-M1 · Encuadre y seguimiento — Aprobado

[A4-M1 · Encuadre y seguimiento](PikuClon/docs/prototipos/flujo/informes/A4-M1.md) aprobado expresamente por el usuario. Variante `res://escenas/prototipos/a4_m1/valle.tscn` (F6). Se estabilizó el encuadre vertical, se ajustó el seguimiento durante traslados y se limitó el zoom a las dos salas. Conserva la física, el movimiento, las colisiones, el arte y el adelanto horizontal de R3. La campaña y sus guardados siguen aislados. El informe documenta carga técnica de la escena sin recorridos automáticos ni capturas.

#### Secuencia para cerrar A4

Se parte de la variante aprobada de A4-M1 y se incorporan las decisiones de cada hito al siguiente. Los criterios de cierre describen el resultado esperado. La ejecución y la aprobación se registrarán por separado.

<a id="a4-m2"></a>

#### A4-M2 · Anticipación de saltos, caídas y peligros — Aprobado

**Objetivo.** Hacer visible la información necesaria para decidir un salto antes de abandonar el apoyo. Revisar la anticipación horizontal al avanzar y girar, la visibilidad al coronar una cuesta y el encuadre de las caídas largas. Tomar como referencia las repisas de las cumbres, el descenso a la gruta y los géiseres del volcán. Conservar la física de A4-M1 para aislar el efecto de la cámara.

**Cierre.** El jugador distingue el borde de salida, la dirección del siguiente apoyo y los peligros inmediatos con tiempo para reaccionar. En las caídas largas, la zona de llegada aparece con margen para corregir la trayectoria. Se conserva la estabilidad vertical aprobada en M1.

[Informe A4-M2](PikuClon/docs/prototipos/flujo/informes/A4-M2.md). Variante `res://escenas/prototipos/a4_m2/valle.tscn` (F6), heredada de A4-M1. Incorpora adelanto lateral según marcha sostenida, una corrección limitada en cuestas y anticipación del descenso prolongado, con limpieza del estado durante los traslados. Por instrucción expresa no se ejecutaron pruebas, recorridos, capturas ni mediciones por parte del agente.

En la primera valoración manual, el usuario indicó que la sensación al jugar era brusca. Se revisó A4-M2 reduciendo los adelantos y limitando la velocidad de cambio del encuadre, incluso al recuperar la holgura tras una caída. El usuario confirmó el 22/12/2026 que la versión revisada se sentía mucho mejor y aprobó expresamente A4-M2. Esta versión es el punto de partida aprobado para A4-M3. La valoración no incluye un desglose individual de todos los criterios.

#### A4-M3 · Movimiento y respuesta de Piku — Aprobado

**Objetivo.** Afinar la aceleración, el frenado, los cambios de dirección y el control en el aire cuando dificulten la precisión. Revisar el apoyo al subir y bajar escalones, pendientes y plataformas móviles. Mantener las habilidades actuales y distinguir los problemas de movimiento de los de encuadre.

**Cierre.** Piku puede detenerse y girar sobre una repisa, encadenar saltos y recorrer desniveles sin deslizamientos ni pérdidas de apoyo involuntarias. Las animaciones de impulso y aterrizaje coinciden con la respuesta de los controles y se conservan las rutas existentes.

[A4-M3 aprobado por el usuario](PikuClon/docs/prototipos/flujo/informes/A4-M3.md). La escena `res://escenas/prototipos/a4_m3/valle.tscn` fija la referencia de movimiento para A4-M4. Incorpora ajustes de aceleración, frenado, control aéreo, memoria de salto y apoyo en pendientes. Conserva la cámara suavizada de M2.

<a id="a4-m4"></a>

#### A4-M4 · Combate, poderes e interacciones — Aprobado

[Encargo A4-M4](PikuClon/docs/prototipos/flujo/prompts/A4-M4.md) ejecutado.

**Objetivo.** Alinear el alcance y el momento de cada acción con lo que muestran Piku y su entorno. Revisar los pisotones y patadas contra escarabajos, el aviso y el picado de la guardiana, el escudo, el hielo y el grito. Revisar también la colisión de la caja, las llamadas al montacargas y la selección de la acción con E cuando coinciden varios elementos cercanos.

**Cierre.** Se entiende cuándo un golpe acierta, cuándo se bloquea y cuándo se recupera el control. Cada interacción activa el objeto esperado, los poderes producen una respuesta reconocible y los accesos secretos conservan sus indicios ambientales sin desvelarse antes de tiempo.

[Informe A4-M4](PikuClon/docs/prototipos/flujo/informes/A4-M4.md). El usuario aprobó expresamente el hito el 22/12/2026. La variante `res://escenas/prototipos/a4_m4/valle.tscn` (F6), heredada de A4-M3, incorpora el ajuste de los contactos de combate, la activación efectiva de los poderes, la sincronización de la caja con el freno de la noria y la selección única de E en la mitad oriental. Constituye la referencia aprobada para A4-M5. Por indicación del usuario, el agente no realizó pruebas, recorridos, capturas ni mediciones. La aprobación es global y no consta una valoración individual de cada criterio.

<a id="a4-m5"></a>
#### A4-M5 · Revisión integral y cierre de la jugabilidad — Aprobado

[Informe A4-M5](PikuClon/docs/prototipos/flujo/informes/A4-M5.md). Escena de referencia aprobada `res://escenas/prototipos/a4_m5/valle.tscn` (F6), heredada de A4-M4. La revisión de código ha corregido acciones residuales al cruzar transportes y salas, sombra de apoyo durante vuelos guiados y avisos de regreso y encargo cumplido. El usuario probó la escena y aprobó expresamente A4-M5 el 22/12/2026. A4 queda cerrada. La aprobación es global y no consta un desglose individual de cada criterio.

**Objetivo.** Valorar juntos cámara, movimiento, combate e interacciones en el recorrido del Colmenar. Incluir la ida desde el obrador, las rutas de superficie y subsuelo, el ascenso al observatorio y el regreso con la estrella. Prestar atención a las transiciones entre desplazamiento libre, transporte, salas y combate, tanto de día como de noche.

**Cierre.** La experiencia integrada conserva el recorrido principal y las alternativas aprobadas en A3. Se documentan los ajustes aceptados, la escena de referencia, los controles y cualquier limitación pendiente. El cierre de A4 requiere la aprobación expresa del usuario.

Con A4 cerrada y A5 aplazada, A6 es la siguiente etapa de producción prevista, pendiente de inicio. Las decisiones de cámara, movimiento, combate e interacciones quedan disponibles para las regiones de A7.

### A5 — Evaluación del rendimiento

Etapa reservada hasta que el usuario decida activarla. No ejecutar mediciones de FPS, memoria, perfiles ni campañas de optimización durante las demás etapas. Cuando se active, acordar equipos y escenarios representativos, medir y proponer ajustes según los resultados. Su aplazamiento permite continuar con A6 y A7.

### A6 — Misiones escalables

Reutilizar los sistemas de misiones y diálogos existentes. Facilitar la creación mediante recursos configurables para recogidas, entregas, conversaciones, desafíos, exploración y cadenas de misiones. Mantener condiciones y recompensas claras.

Demostrar el flujo con una misión nueva y una cadena breve según lo necesario para validar la reutilización. Comprobar inicio, progreso, final y guardado cuando el encargo afecte a la persistencia. Documentar cómo crear otra misión sin programar cada caso desde cero.

### A7 — Mundo ampliado por regiones

Ampliar gradualmente hacia un mundo semiabierto con pueblos, bosques, cuevas y caminos interconectados. Dar identidad a cada región y reutilizar el catálogo de A3. Incorporar rutas opcionales, secretos y conexiones que aprovechen habilidades existentes. Usar carga por regiones cuando la estructura lo requiera y viajes entre zonas descubiertas si aportan utilidad.

Empezar por una región conectada a la referencia de A3. Validar entradas, salidas, progreso y continuidad de misiones. Ampliar por encargos sucesivos con aprobación del usuario. Enemigos y secretos adicionales y la expansión completa de campaña quedan dentro de futuras ampliaciones aprobadas de esta etapa.

### Control de avance

El director prepara un único prompt por subhito y el programador entrega su informe Markdown. El director valora el resultado y propone correcciones u opciones cuando proceda. El usuario aprueba cada etapa o solicita una vuelta de mejora. Los criterios anteriores orientan la planificación y no autorizan ejecutar etapas futuras. Evitar repetir validaciones ya válidas.

### Diseño futuro de misiones — día y noche

El usuario quiere aprovechar el elevado potencial jugable de la iluminación mostrada en A2-M1. Las propuestas de exploración nocturna, secretos lunares, personajes/enemigos nocturnos, infiltración y puzles de iluminación se mantienen en `PikuClon/docs/GUION_HISTORIA.md`, sección 5, como referencia para los futuros encargos de diseño de misiones.

## Flujo entre chats

Para toda comunicación con Blender utilizar Blender Bridge. Si no está disponible, informar del bloqueo al director y al usuario antes de sustituirlo por otra vía. La evaluación del rendimiento queda aplazada hasta que el usuario la solicite.

1. El director prepara un archivo Markdown por hito o subhito en `PikuClon/docs/prototipos/flujo/prompts/`. El usuario copia su contenido en un chat programador nuevo. Cada prompt incluye objetivo único, rutas relevantes, límites, criterio de aceptación, validación mínima y ruta del informe. Debe ser autocontenido y referir documentos existentes sin copiarlos completos.
2. El programador ejecuta solo ese encargo, valida lo necesario y escribe un informe breve en `PikuClon/docs/prototipos/flujo/informes/`, con el mismo identificador. No decide el siguiente hito. Incluye cambios y rutas, resultado de cada criterio, mediciones si corresponden, escena y teclas, problemas y propuesta concreta si existe.
3. El usuario entrega al director la ruta del informe o su contenido. El director contrasta resultados con los criterios y revisa solo evidencias o archivos necesarios si hay dudas. Presenta al usuario una valoración breve de lo realizado, limitaciones y recomendación.
4. Si hay un fallo de aceptación, el director prepara un prompt de corrección limitado al fallo para otro chat programador. Si hay mejoras opcionales o alternativas creativas, presenta opciones con coste e impacto y espera la elección del usuario. Si el usuario aprueba el hito, prepara el siguiente prompt. Si el usuario solicita otra mejora, emitir un prompt de mejora y volver al paso 2.
5. Registrar los hitos aprobados, sus informes y decisiones en la sección correspondiente de este plan. El director conserva el control del orden y no reabre hitos aprobados salvo regresión comprobada. No asumir que un informe equivale a aprobación del usuario.

### Formato mínimo de informe del programador

- Identificador y estado — completado, parcial o bloqueado.
- Cambios — rutas y resumen breve.
- Validación — criterio, resultado y evidencia mínima.
- Prueba manual — escena y teclas.
- Pendientes — solo problemas reales y opciones relevantes.

Usar identificadores como `H1`, `H1-R1` para una corrección y `H1-M1` para una mejora solicitada. El director redacta el prompt de cada vuelta con el fallo o cambio concreto y evita repetir pruebas ya válidas. El informe de una corrección indica qué quedó resuelto.

<a id="historial"></a>

## Historial del prototipo H0–H4

Las anotaciones siguientes recogen el estado de cada prueba en su momento. La decisión final fue adoptar H3-M1 para la producción 2.5D. Las mediciones y condiciones de aquella comparación se conservan como antecedentes.

### H0 — Base y medición

- Informe [H0.md](PikuClon/docs/prototipos/flujo/informes/H0.md). Aprobado por el usuario tras evaluación favorable del director.
- Base común `res://escenas/prototipos/base_h0.tscn` (F6). Misión completa y reiniciable; ruta elevada y enemigo comprobados mediante acciones automatizadas, reinicio con R confirmado por el usuario según el informe. Guardado de campaña comprobado por metadatos.
- Medición base: 60,009851 s, 60,04 FPS, mediana 16,668 ms, p95 17,017 ms. Condiciones y memoria detalladas en el informe. El límite de 60 FPS reduce la visibilidad de diferencias de rendimiento.
- Pendientes menores: solapamiento inicial del jugador y vecino; ruta inferior manual sin comprobar. Las guardas de aislamiento reconocen la ruta exacta de H0, por lo que habrá que asegurar el mismo aislamiento para las nuevas escenas de prototipo.

### H1 — 2D mejorado

- Informe [H1.md](PikuClon/docs/prototipos/flujo/informes/H1.md). Aprobado por el usuario tras evaluación favorable del director.
- Variante `res://escenas/prototipos/variante_h1.tscn` (F6), heredada de H0. Capturas revisadas `PikuClon/docs/prototipos/flujo/evidencias/H1.png` y `PikuClon/docs/prototipos/flujo/evidencias/H1-recogida.png`. Recorrido automatizado completo y reinicio verificado; guarda de aislamiento ampliada a H1.
- Pasada válida de 60,006137 s: 60,04 FPS, mediana 16,671 ms, p95 17,184 ms; 48,66 MiB de memoria estática máxima y 33,77 MiB de vídeo al final. Primera pasada con un intervalo anómalo de 172,561 ms no reproducido. Producción aproximada: 15 minutos según el informe.
- Recomendación: aprobar sin correcciones obligatorias. Arte de prototipo sencillo y legible. En H4 conservar la nota sobre el tope de FPS, el pico aislado de la primera pasada y las limitaciones de las métricas.

### H2 — 2D con Blender prerenderizado

- Informe [H2.md](PikuClon/docs/prototipos/flujo/informes/H2.md). Aprobado por el usuario tras evaluación favorable del director.
- Variante `res://escenas/prototipos/variante_h2.tscn` (F6), heredada de H1. Revisadas escena, referencias de texturas, archivo `recursos/prototipos/h2/fuente/pradera.blend` y captura `PikuClon/docs/prototipos/flujo/evidencias/H2.png`. Estrella y margarita renderizadas en Blender, misión completa por recorrido automatizado y reinicio verificado, con guarda de aislamiento ampliada a H2.
- Pasada válida de 60,010909 s: 60,04 FPS, mediana 16,668 ms, p95 17,163 ms; 48,71 MiB de memoria estática máxima, 34,07 MiB de vídeo al final. Texturas nuevas 0,233 MiB estimados en RGBA8. Producción aproximada: 7 minutos según informe. Blender abierto en reposo durante la medición.
- Recomendación: aprobar sin correcciones obligatorias. Se demuestra la viabilidad del flujo Blender para objetos y elementos ambientales; la evaluación de personaje animado en prerender queda fuera de lo probado. La mejora visual es localizada y conviene conservar este límite para H4.

### H3 — 2.5D en Godot

- Informe [H3.md](PikuClon/docs/prototipos/flujo/informes/H3.md). Aprobado por el usuario tras evaluación favorable del director.
- Variante `res://escenas/prototipos/variante_h3.tscn` (F6). Revisadas escena, cámara y modelos 3D en tiempo real y captura `PikuClon/docs/prototipos/flujo/evidencias/H3.png`. La física 2D original permanece como base de simulación, con conversión de coordenadas a la representación 3D. Misión completa y reinicio verificados por entradas automatizadas; la ruta inferior también se comprobó. Guarda de aislamiento ampliada a H3.
- Pasada válida de 60,009536 s: 60,04 FPS, mediana 16,676 ms, p95 17,117 ms; 55,50 MiB de memoria estática máxima, 21,02 MiB de vídeo al final. Producción aproximada: 8 minutos según el informe.
- Recomendación: aprobar sin correcciones obligatorias. La escena muestra una dirección visual con profundidad más marcada que H1/H2. La prueba acredita presentación 3D con simulación 2D, con validación de recorrido automatizado y sin valoración manual prolongada del tacto. El rendimiento de grandes regiones queda pendiente de una evaluación específica si se elige esta dirección.

### H4 — Comparación y decisión

- Informe [H4.md](PikuClon/docs/prototipos/flujo/informes/H4.md). Evaluación favorable del director, pendiente de aprobación y elección de variante por el usuario.
- Comparación de H1/H2/H3 completada con datos válidos, capturas y pasada gráfica automatizada enfocada. Se documentan condiciones, anomalía de la primera pasada H1, límite de 60 FPS, memoria, coste y estimaciones de producción. Tacto subjetivo sin prueba manual.
- Recomendación del director: H3 (2.5D) por el mayor impacto visual y la lectura de la ruta elevada, manteniendo la simulación 2D original. El rendimiento medido permite continuar explorándolo, sin demostrar ventaja de capacidad ni escalabilidad regional. H1 es alternativa de menor esfuerzo artístico; H2 demostró prerender de objetos con coste de memoria reducido y alcance limitado.
- Siguiente evaluación posible si el usuario elige H3: carga y transición entre regiones con densidad representativa, memoria máxima, margen de rendimiento y prueba manual del movimiento. No iniciada.

### H3-R1 — Corrección solicitada tras prueba del usuario

- H3 había sido aprobado. El usuario detecta movimiento de Piku distinto del original y ausencia de paralaje perceptible. Comprobados en código: animación 3D simplificada independiente de la cinemática elástica y cámara ortográfica con planos de decorado sin velocidades relativas de desplazamiento.
- H4 documentó que no había valoración manual del tacto. Se reabre H3 de forma limitada y la decisión H4 queda pendiente hasta comprobar la corrección.
- Encargo [H3-R1.md](PikuClon/docs/prototipos/flujo/prompts/H3-R1.md), informe esperado [H3-R1.md](PikuClon/docs/prototipos/flujo/informes/H3-R1.md). Conservar física, recorrido y versiones H0–H2.

### Dirección artística 2.5D — cambio solicitado por el usuario

- El usuario toma la estrella 3D de H3 como referencia de volumen. Solicita más tridimensionalidad en el resto del arte y rotaciones expresivas, especialmente en Piku al cambiar de dirección.
- Norma `PikuClon/docs/ESTILO_25D.md`, referenciada desde `AGENTS.md`, la norma de SVG y el plan director. Validación técnica y visual por asset/familia, muestra jugable aprobada antes de extender el acabado. Las reglas de SVG se conservan para el arte 2D.
- Pendiente de diseñar y aprobar una muestra artística 2.5D representativa antes de aplicar el cambio a más assets. H3-R1 entregado, pendiente de evaluación del director y aprobación manual del usuario.

### H3-M1 — Muestra de dirección artística 2.5D

- Encargo solicitado por el usuario: aplicar la nueva dirección artística con Blender Bridge a la pradera H3. Crear una variante aislada F6 sobre H3-R1 que permita comparar el acabado y validar volumen, giro de Piku, movimiento y paralaje antes de extenderlo al juego.
- Prompt [H3-M1.md](PikuClon/docs/prototipos/flujo/prompts/H3-M1.md). Informe esperado [H3-M1.md](PikuClon/docs/prototipos/flujo/informes/H3-M1.md). La aprobación visual quedará a cargo del usuario; H4 y la extensión a otras regiones siguen pendientes.

#### Evaluación H3-M1

- Informe [H3-M1.md](PikuClon/docs/prototipos/flujo/informes/H3-M1.md), evidencias `PikuClon/docs/prototipos/flujo/evidencias/H3-M1-*`. Evaluación artística y técnica favorable del director, pendiente de partida manual y aprobación del usuario. Revisadas comparativas, lámina de modelos, secuencia de movimiento, captura de la estrella, pasarela y enemigo. Volumen y sombreado mejorados perceptiblemente en personajes, árboles y construcciones. Los planos de colinas conservan un acabado más sencillo.
- Variante `res://escenas/prototipos/variante_h3_m1.tscn` (F6), H3-R1 disponible en su escena anterior. `Pradera.blend`, GLB y scripts de reproducción presentes. Se conserva simulación 2D; giro de ±37,2°, poses y paralaje comprobados automáticamente. Misiones completas y recarga por la función de R comprobadas; tacto y pulsación física de R pendientes.
- Pasada válida de 60,010733 s: 60,04 FPS, mediana 16,665 ms, p95 17,080 ms; 53,49 MiB de memoria estática máxima y 27,35 MiB de vídeo al final (+6,33 MiB frente a H3-R1). 15 mallas, 35 296 triángulos únicos antes de instanciar, 27 materiales, sin texturas. Producción y pruebas ≈10 min según el informe. El tope de FPS limita la evaluación del margen de rendimiento.
- Recomendación: aceptar la dirección artística como muestra si el usuario confirma tras jugar F6 el volumen, el giro y el tacto. No extender aún a la campaña ni cerrar H4 hasta su decisión.

#### Aprobación del usuario — H3-M1

- El usuario aprueba expresamente el estilo 2.5D volumétrico, el movimiento de Piku y el acabado visual de H3-M1. La escena `res://escenas/prototipos/variante_h3_m1.tscn` es la referencia artística aprobada para las futuras pruebas 2.5D.
- Evidencia de referencia: `PikuClon/docs/prototipos/flujo/evidencias/H3-M1-comparativa.png`, `H3-M1-modelos.png` y `H3-M1-movimiento.png`. Fuente reproducible en `recursos/prototipos/h3_m1/fuentes/Pradera.blend`. Conservar esta referencia de volumen, giro, movimiento y paralaje.
- La aprobación artística no acredita por sí sola el rendimiento con densidad regional. La próxima evaluación prevista en el plan es la carga y transición entre regiones representativas antes de extender la dirección al juego completo.

### Decisión de cierre — 2.5D H3-M1

- El usuario elige H3-M1 como dirección artística del futuro juego 2.5D y da por válido provisionalmente el rendimiento de la prueba actual. Se cierra la comparación de prototipos.
- Se pospone la prueba regional independiente prevista en H4 por decisión del usuario. Las revisiones y mediciones de rendimiento se harán únicamente cuando el usuario las solicite, utilizando H3-M1 como referencia inicial.
- El resultado actual corresponde a una pradera de prueba. La calidad artística y la experiencia de movimiento aprobadas se mantienen como referencia del trabajo posterior según `PikuClon/docs/ESTILO_25D.md`.

## Anexo histórico · Encargo y criterios originales del prototipo

## Encargo

Crear tres pruebas jugables comparables en Godot 4 y recomendar una dirección visual con datos. Un chat director coordina chats programadores sucesivos, sin ejecución paralela. No migrar el juego completo, ampliar la campaña ni cambiar el motor. No hacer commits ni publicar. El usuario decide qué variante continuar al cierre.

## Reglas de ejecución y ahorro

- Leer `PikuClon/AGENTS.md`, las secciones pertinentes de `docs/ESTILO_PIKUNIKU.md` y únicamente las funciones o escenas necesarias. Consultar `INFORME_TECNICO.md` por búsqueda puntual si hace falta. Evitar volcados completos, historial y lecturas repetidas.
- Mantener todo el prototipo en carpetas nuevas `res://escenas/prototipos/`, `res://scripts/prototipos/` y `res://recursos/prototipos/`. Reutilizar recursos existentes sin modificarlos. Evitar cambios en escena inicial, configuración global y guardados de campaña. Si un ajuste global resulta imprescindible, documentarlo y preservar el comportamiento actual.
- Un hito o subhito por chat programador. El director prepara únicamente el siguiente prompt tras la aprobación correspondiente. Registrar estado, rutas, resultados y pendientes en este documento.
- Validar solo lo cambiado. Ejecutar una prueba enfocada por hito y una pasada comparativa final. Si falla, corregir y repetir solo la prueba afectada. No lanzar suites completas, exportaciones a todas las plataformas ni capturas masivas.
- Respetar la identidad artística existente. Para SVG nuevos aplicar el documento de estilo y ejecutar `python tools/validar_estilo.py` desde el proyecto; revisar hallazgos atribuibles al arte nuevo sin modificar el baseline. Blender se usa si está disponible; comprobarlo una vez cuando corresponda. Sin descargas de pago ni instalaciones automáticas.

- Para la variante 2.5D, aplicar `PikuClon/docs/ESTILO_25D.md`: el usuario ha solicitado formas con volumen perceptible, iluminación estilizada y giros expresivos. Validar visualmente una muestra antes de extenderla a más assets. Las reglas SVG anteriores conservan su ámbito.

## Escenario común

Una zona corta de aproximadamente 60–90 segundos, con salida, salto, ruta elevada opcional, un enemigo, un objeto y una misión de recoger y entregar. Incluir un punto de reinicio de la prueba. Misma geometría jugable, objetivos, dificultad, habilidades, controles, recorrido y resolución en las tres variantes. Elegir un bioma existente y una paleta común. No utilizar el guardado real para registrar la misión de prueba.

## Hitos

### H0 — Base y medición

Localizar ejecutable Godot, escena de jugador, colisiones y misión reutilizables mediante búsquedas dirigidas. Preparar una escena de referencia aislada y un acceso directo por F6. Usar geometría simple y estado local reiniciable. Registrar hardware, versión, resolución y método de medición. Obtener una pasada base de duración fija de 60 s con recorrido repetible.

Aceptación — Se puede completar y reiniciar la misión sin alterar la campaña. Registrar controles y escena exacta. La base sirve también para las tres variantes.

### H1 — 2D mejorado

Sobre la base, añadir una capa de fondo con paralaje, iluminación o sombras discretas, detalle ambiental y respuesta visual al salto y recogida. Reutilizar arte existente siempre que encaje. Mantener física y rutas.

Aceptación — Una partida completa muestra las mejoras y conserva el recorrido. Validar SVG nuevos si los hay. Guardar una captura representativa y medir 60 s con el método de H0.

### H2 — 2D con Blender prerenderizado

Crear en Blender un personaje sencillo o un objeto protagonista y un elemento de escenario con la misma dirección artística. Renderizar con fondo transparente a sprites; para el personaje, incluir al menos reposo y salto o movimiento. Integrar en la base 2D con colisiones originales. Conservar archivo fuente y parámetros de render para reproducirlo. Si Blender no está disponible, registrar el bloqueo y avanzar H3; no declarar esta variante terminada.

Aceptación — La variante muestra arte realmente renderizado desde Blender y completa la misión. Una captura y 60 s medidos en iguales condiciones. Revisar legibilidad, escala y memoria de texturas.

### H3 — 2.5D en Godot

Crear una escena 3D separada con cámara lateral fija o suavemente seguida, escenario tridimensional, luz y materiales estilizados. Mantener desplazamiento en un plano. Reutilizar lógica de misión si es independiente; adaptar solo lo imprescindible. Si el controlador 2D no es reutilizable, implementar movimiento equivalente limitado al plano y documentar diferencias de salto y colisión. Modelar con primitivas o recursos de Blender disponibles; priorizar que sea jugable.

Aceptación — Completar y reiniciar la misma misión, comprobar saltos y visibilidad del recorrido, guardar una captura y medir 60 s. No integrar el controlador 3D en la campaña.

### H4 — Comparación y decisión

Con los datos existentes preparar una tabla de las tres variantes con claridad visual, tacto del movimiento, FPS y tiempo de fotograma, memoria si se puede medir, coste de producción y limitaciones. Medir en ejecución gráfica con misma máquina, resolución, límite de FPS y recorrido; anotar si el límite oculta diferencias y medir tiempos de fotograma si están disponibles. Si falta medición, marcarla como no disponible. Repetir únicamente una medición anómala o inválida. Entregar las tres rutas F6, teclas y capturas. Recomendar una variante y señalar el siguiente hito posible sin ejecutarlo.

## Límites de la evaluación

Una zona demuestra viabilidad local, no garantiza el rendimiento de un mundo grande. Estimar la producción de misiones y regiones a partir del trabajo registrado, indicando incertidumbre. No implementar streaming, mundo abierto ni nuevos sistemas de campaña en estas pruebas. Si gana 2.5D, la siguiente evaluación separada deberá probar carga por regiones y rendimiento con densidad representativa.

## Formato de cierre de cada hito

Indicar brevemente qué funciona, escena que abrir, teclas, validación realizada y cualquier limitación. Registrar duración aproximada de producción y métricas una sola vez. Evitar pegar código y repetir resultados anteriores.
