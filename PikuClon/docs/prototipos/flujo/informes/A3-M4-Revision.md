# A3-M4 · Revisión artística posterior a M3.7

**R3 aprobada por el usuario. [Integración de A3-M4](A3-M4.md).** Abrir `res://escenas/prototipos/a3_m4_revision/valle.tscn` con F6. La revisión se limita a la integración independiente. Las aprobaciones históricas y las escenas originales se conservan. Se ha registrado la nueva ruta en el aislamiento de GameState.

## Revisión de fuentes y cambios

| Hito | Situación previa | Cambios en la muestra integrada |
| --- | --- | --- |
| [M4.1](A3-M4-1.md) aprobado | Obrador y recorrido de M3.7. Miel y engranajes con material en tiempo real | Se conservan formas y movimiento. Nuevos atlas UV de Miel, alas y ruedas, 1536 × 1536 |
| [M4.2 R2](A3-M4-2.md) aprobado | Suelo inferior con mapas. Bóveda y camino superior con iluminación calculada en Godot. Taller simplificado | Sol y luna sobre la sección superior, 3072 × 1024. Atlas compartido para taller y madera de pasarela, 2048 × 2048. Cerchas, ribetes y óculo. Se mantienen agua, montacargas y rutas |
| [M4.3 R1](A3-M4-3.md) aprobado | Iluminación parcial por vértice, relieve y lava dinámicos | Mapas de la ladera de 3072 × 1024 y de la torre y los cañones de 2048 × 2048. Se conservan vapor, lava, engranajes y puerta animada |
| [M4.4](A3-M4-4.md) sin aprobar | Arcos y soluciones señalizados. Salas con el mismo trazado, bloques superpuestos y luz por vértice | Accesos disimulados y marcadores tras la apertura. Bóvedas continuas, repisas y rutas diferentes, campanario con agua y nenúfares, geoda radial, apoyos de cable y movimiento de patas y alas. Atlas de salas de 3072 × 2048 y escarabajo de 1024 × 1024 |

## Producción y entrega

Blender Bridge generó Interior.blend e Interior.glb. En `recursos/prototipos/a3_m4_revision/fuentes` se conservan interior.py e iluminar.py. El segundo se ejecuta en Blender local en segundo plano con Cycles, en procesos separados de la sesión interactiva. Sin argumentos adicionales genera los lotes de valle y volcán. Con `-- salas` y `-- actores` produce interiores y personajes. Usa las fuentes Miel.blend, CumbresR2.blend, CalderaSol.blend e Interior.blend. Los catorce mapas registran luz difusa directa e indirecta con dos rebotes. Se fuerza la salida a textura para evitar que las fuentes de M4.3 reutilicen la configuración de color por vértice. Las mallas estáticas mantienen la escala de Modelos. Godot mezcla el par de mapas de cada lote con los materiales y efectos locales.

Los efectos móviles y elementos de apoyo conservan sombreado en tiempo real. No se ha trasladado el prototipo a la campaña. Se abrió la escena para el usuario sin capturas, pruebas jugables ni mediciones. En la primera revisión se reservaron al usuario la calidad visual, las uniones y apoyos, la legibilidad nocturna, la dificultad de descubrimiento y el recorrido de las nuevas repisas.

## Controles

A/D para moverse, W para saltar hasta tres veces, E para hablar, entrar, viajar y entregar, Espacio para patear, F para hielo, Q para grito, T para escudo, M para el mapa, N para el ciclo de luz, L para la lámpara y R para reiniciar. Hablar con Miel, reunir dos piezas, abrir el observatorio y devolver la estrella. La tercera habilita el cable. Las abejas siguen siendo opcionales.

Las decisiones de R2 y R3 se recogen a continuación.

## R2 · Taller y fauna · Incorporada en R3

La escena integrada sigue en res://escenas/prototipos/a3_m4_revision/valle.tscn. El usuario señaló el tamaño y el apoyo del enemigo, la falta de colisión de la caja y el cruce entre la cabina y las rocas de la orilla. La aceptación corresponde al conjunto posterior en R3.

- Tres escarabajos en las pendientes del recorrido subterráneo. Modelo nuevo a escala 0,56, dos grupos de patas alternos y giro independiente de la inclinación. Cada uno se puede eliminar al caer sobre el caparazón o conectar una patada con Espacio. El pisotón impulsa a Piku. F mantiene el hielo individual durante seis segundos y T evita el rechazo lateral.
- La caja de la noria tiene un cuerpo de 80 × 50 que desplaza también el modelo. Patear desde la izquierda mirando a la derecha para frenar la noria. Se puede saltar encima.
- Eje del montacargas de la noria desplazado de 6580 a 6710 en la revisión, con cabina, cables, poleas, señalización, interacción, destino y mapa. El ascensor del molino y la coordenada predeterminada de los prototipos anteriores se conservan.
- Taller con tejado, engranajes, jardineras y chimenea, refuerzos del pozo, cambios de material en la orilla, columnas termales, raíces y hongos en las salas. Blender Bridge generó Oficios.blend y Oficios.glb desde fuentes/oficios.py. En Blender local, fuentes/iluminar.py con el argumento oficios hornea mediante Cycles los pares de mapas de Oficios y Fauna, a 2048 y 1536 píxeles por lado respectivamente.
- Apertura para el usuario sin errores en el registro inicial. Sin recorrido jugable ni capturas nuevas. Se dejaron para la revisión del usuario el contacto con la pendiente, el alcance de ambos ataques, la caja y la separación de la cabina respecto a la orilla.

## R3 · Observatorio y guardiana · Aprobada por el usuario

La escena integrada permanece en res://escenas/prototipos/a3_m4_revision/valle.tscn.

La inspección de fuentes confirmó bóvedas continuas, perfiles de repisa diferentes, pilares y campana con mapas de sol y luna. La geoda y otros remates de Interior carecían de estos mapas. R3 incorpora los atlas de Cristales y Cimientos, nervaduras de la geoda y molduras del campanario. Continúan dinámicos el agua, los efectos y las luces. El usuario aprobó la integración R3 y recordó el alcance de [A3-M4.5](../prompts/A3-M4-5.md), pendiente de ejecución.

Se añadió una base continua desde la subida hasta más allá del límite de cámara, con basalto, esquisto, piedras de borde y losas al pie del observatorio. Se conserva la superficie física. El generador anterior excluía los cantos pequeños del entorno inmediato de la torre. Sin recorrido no se puede atribuir a esa exclusión todo el defecto descrito.

Una abeja guardiana patrulla la última subida. Retrocede, avisa y ataca hacia una posición fijada antes del picado. W para esquivar o pisarla, Espacio para patear, F para congelar cuatro segundos y T para bloquear. Es independiente del contador de abejas rescatadas.

Blender Bridge generó Atalaya.blend y Atalaya.glb mediante fuentes/atalaya.py. El horneado local de Cycles con fuentes/iluminar.py y el argumento atalaya genera los pares de mapas de Cristales y Cimientos a 2048 × 2048 y Guardiana a 1024 × 1024. Corregido el orden de creación del aviso al arrancar. Se abrió Godot sin recorrido ni capturas nuevas.
