# Dirección artística 2.5D — Piku Chispazo

## Estándar obligatorio para todo el juego

La referencia de acabado de Piku Chispazo es **A3-M3.7**. Se aplica a todas las regiones, interiores, personajes, enemigos, objetos, elementos interactivos y ampliaciones, también a las zonas opcionales. H3-M1 conserva su función de referencia de movimiento. La estética propia de cada región puede cambiar la flora, la paleta y la arquitectura sin rebajar el detalle. Las escenas anteriores se conservan como historial. Una zona antigua que se incorpore al juego con la nueva dirección debe ajustarse a este estándar.

### Criterios de producción

- **Forma y suelo.** Esculpir perfiles continuos, con sección, cara superior, canto y base. Integrar salientes, terrazas, pendientes y escaleras en el relieve. Evitar juntas abiertas, penetraciones visibles, apoyos flotantes y filas de bloques repetidos. Hacer coincidir suelo físico, pisada, sombras y bordes visibles.
- **Profundidad.** Componer primer plano, recorrido, fondo medio y lejanía. Conservar perspectiva, escala de Piku, orientación y paralaje de M3.7. Las siluetas y acciones deben ser legibles a distancia de juego.
- **Modelado.** Usar Blender Bridge para las piezas nuevas y conservar mallas y generadores editables. Resolver biseles, pliegues, espesor, herrajes, apoyos y elementos móviles en volumen. Variar escala, orientación y agrupación de vegetación y roca. Cada sala debe tener un perfil, recorrido e identidad reconocibles.
- **Luz.** Usar Cycles para hornear luz directa e indirecta en mapas UV independientes de sol y luna en los elementos principales. Mantener suficiente resolución a la escala de cámara, islas sin solapar y margen de filtrado. Mezclar ambos estados en Godot y sumar luces locales, reflejos, emisión y efectos dinámicos. Reservar iluminación por vértice y sombreado procedural como complemento. Las superficies animadas como agua y lava necesitan continuidad espacial, variación, profundidad y reacción a la hora del día.
- **Interacción.** Mostrar el soporte y la función de la maquinaria ordinaria. Integrar secretos en el paisaje mediante indicios del entorno. Antes del descubrimiento se omiten rótulos, acciones sugeridas y marcadores que delaten una entrada. Después se registra su ubicación para facilitar el regreso.
- **Cierre.** Comparar con M3.7 en el encuadre jugable, de día y noche, incluyendo las transiciones entre tramos. Si el usuario reserva la prueba, dejar la escena abierta y registrar las comprobaciones pendientes. Solo el usuario aprueba el acabado. Tras cada aprobación, actualizar el informe, el registro y el plan con la revisión exacta, alcance, fuentes, escena, controles y pendientes. Una aprobación previa conserva su alcance aunque se publique una revisión integrada posterior.

Referencias de producción en [M3.2](prototipos/flujo/informes/A3-M3-2.md), [M3.3](prototipos/flujo/informes/A3-M3-3.md), [M3.4](prototipos/flujo/informes/A3-M3-4.md), [M3.5](prototipos/flujo/informes/A3-M3-5.md), [M3.6](prototipos/flujo/informes/A3-M3-6.md) y [M3.7](prototipos/flujo/informes/A3-M3-7.md).

## Objetivo

Conservar la identidad, proporciones, expresividad, paleta y legibilidad del juego, con personajes, objetos y escenarios de volumen tridimensional perceptible. La estrella 3D de H3 inspiró el acabado. La referencia aprobada por el usuario es [H3-M1](prototipos/flujo/informes/H3-M1.md), con modelos volumétricos, iluminación progresiva, giro de Piku y paralaje. Consultar su [comparativa](prototipos/flujo/evidencias/H3-M1-comparativa.png), [lámina de modelos](prototipos/flujo/evidencias/H3-M1-modelos.png) y [secuencia de movimiento](prototipos/flujo/evidencias/H3-M1-movimiento.png) al validar nuevos assets. La simulación y el recorrido siguen siendo laterales.

## Modelado y materiales

- Construir las formas principales con grosor y volumen coherentes en las vistas frontal, de tres cuartos y lateral. Usar curvas, biseles, superficies redondeadas y detalles modelados según el tipo de asset. La silueta y los puntos de contacto deben distinguirse desde la cámara del juego.
- Dar a la luz, la sombra y los reflejos suaves suficiente variación para hacer perceptibles las curvaturas, la profundidad y los materiales. Se permite sombreado estilizado progresivo, iluminación ambiental suave, sombras de contacto y brillos controlados. La paleta sigue siendo limpia y expresiva.
- Mantener coherencia de proporciones y materiales entre personajes, enemigos, vegetación, edificios, plataformas y objetos. El relieve, los bordes, los huecos y las superficies distinguibles deben favorecer la lectura del entorno.
- Utilizar mallas optimizadas, materiales compartidos y texturas de tamaño adecuado. Guardar fuentes de Blender cuando se use y registrar los ajustes de importación necesarios para reproducir el resultado.

## Personajes y movimiento

- Piku mantiene su marcha articulada, elasticidad de torso, dirección de la mirada, apoyo de pies, salto, caída, aterrizaje, rodamiento y patada de la versión original.
- Una inversión de dirección debe mostrar un giro perceptible y suave del modelo, con vistas de tres cuartos durante la transición. Coordinar torso, ojos, piernas y demás elementos visibles; conserva la respuesta inmediata a los controles y evita que el giro modifique la trayectoria o las colisiones.
- Las deformaciones, rotaciones de objetos y otros movimientos expresivos ayudan a mostrar volumen. Úsalos con moderación y de forma coherente con la identidad del personaje y la función del objeto.

## Escenarios y cámara

- Organizar los niveles en planos lejano, intermedio y cercano con paralaje visible durante el desplazamiento. Integrar volúmenes del paisaje, arquitectura y vegetación en profundidad. Mantener el plano de juego y sus colisiones estables.
- La cámara lateral puede incorporar un picado moderado que permita percibir caras superiores y laterales. El personaje, objetivos, enemigos y apoyos deben ser legibles durante el recorrido, sin que la decoración los oculte.

## Aceptación artística y técnica

Para cada asset principal nuevo o rediseñado, o familia de elementos que comparta modelo y material:

1. Revisar frontal y tres cuartos, además del lateral si la forma o la animación lo requiere. Verificar silueta, grosor, proporción, iluminación, materiales y apoyo. La geometría y el sombreado deben hacer reconocible su volumen a la escala real del juego.
2. Mostrarlo en una captura de Godot integrado en el escenario, bajo su cámara y luces reales. Para Piku y elementos animados, acompañar con una secuencia breve o prueba reproducible del movimiento y giro; una imagen fija no acredita una animación.
3. Verificar importación/carga sin errores atribuibles al asset, escala, orientación, recursos referenciados, materiales, tamaños de texturas y ausencia de cambios en colisiones o controles cuando el alcance sea artístico. Cuando el usuario solicite una revisión del rendimiento, medir el coste del lote de assets en una escena representativa.
4. Registrar el resultado de cada comprobación como conforme, pendiente o con defecto. Entregar la evidencia visual y señalar la escena exacta de prueba y sus controles. La aprobación artística de una muestra representativa corresponde al usuario antes de aplicar el acabado a más familias de assets.

El validador `tools/validar_estilo.py` se mantiene para los SVG. Las comprobaciones técnicas de las mallas se realizan en Godot/Blender y la percepción de volumen, la calidad de movimiento y la coherencia artística se verifican visualmente bajo la cámara del juego.
