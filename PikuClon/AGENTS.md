# Reglas del Proyecto (PikuClon)

1. Estamos creando Piku Chispazo en Godot 4 usando GDScript. La campaña actual tiene simulación y presentación 2D; la dirección 2.5D se evalúa en prototipos aislados.
2. Mantén una estructura de carpetas limpia: `res://escenas/`, `res://scripts/`, `res://recursos/`.
3. Cada vez que crees o modifiques algo, dime exactamente qué escena tengo que abrir en Godot para probarlo y qué teclas usar.
5. Todo arte nuevo (SVG) debe cumplir `docs/ESTILO_PIKUNIKU.md` y validarse con:
   `python3 tools/validar_estilo.py`. No se exporta ningún asset con FAIL.
6. Antes de añadir un sprite a una escena, colócalo apoyado en el suelo
   (`pie(alto, escala)`)
7. Los modelos, materiales, iluminación y animaciones de las variantes 2.5D deben cumplir "docs/ESTILO_25D.md". En cada entrega, documenta las comprobaciones técnicas y visuales de los assets nuevos o modificados. Antes de extender una dirección artística a la campaña, presenta una muestra jugable y espera la aprobación del usuario.

8. El estándar de A3-M3.7 definido en docs/ESTILO_25D.md es obligatorio para todo el juego. Aplicarlo también a ampliaciones y secretos. Usar Blender Bridge y Cycles, con atlas UV de sol y luna para piezas principales. Registrar cada aprobación expresa en el informe del hito, REGISTRO.md y PLAN_DIRECTOR_PIKU.md. Conservar el alcance de las aprobaciones anteriores y dejar las revisiones nuevas pendientes de valoración.
