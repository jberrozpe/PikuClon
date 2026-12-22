# Evidencias reproducibles de A5-M1

Desde la carpeta del proyecto que contiene `project.godot`, en PowerShell y con Godot fuera del editor:

```powershell
python docs/prototipos/flujo/evidencias/A5-M1/ejecutar.py 1080 1440 1080-unlimited 1440-unlimited
python docs/prototipos/flujo/evidencias/A5-M1/resumir.py
```

El lanzador evita sobrescribir una sesión anterior si existe su fichero de PID. Para repetir, conservar una copia de esta carpeta y mover a otra ubicación los resultados anteriores (ficheros que empiezan por las etiquetas de las pasadas). Se ejecutan las pasadas secuencialmente. Python usa exclusivamente la biblioteca estándar y las API Win32 de memoria. El juego permanece en primer plano durante la ejecución.

Cada pasada conserva los CSV de intervalos y memoria, los eventos de posición y estado, los metadatos efectivos, el log y, fuera del tiempo medido, una captura del framebuffer. `resumen.csv` se obtiene de los CSV de intervalos. Los tiempos se registran con `Time.get_ticks_usec()` en `RenderingServer.frame_post_draw`, sin paso fijo. Los inicios de tramo descartan el intervalo que cruzaría la frontera de la muestra. El registro escribe los datos al final del recorrido. Los FPS son número de intervalos dividido por su duración acumulada; los percentiles usan interpolación lineal. Memoria expresada en bytes en CSV.

El modo con límite fija 60 FPS y solicita VSync. El modo unlimited fija `Engine.max_fps=0` y solicita VSync desactivado; la variante abre un proceso nuevo y ejecuta cuatro tramos breves. En los tramos 01 y 01b usa la misma secuencia de entradas que la pasada con límite. El lago y el observatorio unlimited usan posiciones preparadas estáticas, por lo que su comparación con los recorridos con límite es orientativa.

`smoke.gd` y `smoke.log` corresponden al primer arranque observado en la calibración a resolución nativa. `1080-1-*` corresponden a un piloto anterior con recorrido ligeramente diferente, script `medicion_piloto.gd`. Se conservan para trazabilidad, independientes de la tabla principal. Comandos de calibración originales (desde el proyecto):

```powershell
$e = Join-Path (Get-Location) 'docs/prototipos/flujo/evidencias/A5-M1'
godot_console --path . --script "$e/smoke.gd" --scene res://escenas/prototipos/a4_m5/valle.tscn --log-file "$e/smoke.log"
godot_console --path . --script "$e/medicion_piloto.gd" --scene res://escenas/prototipos/a4_m5/valle.tscn --resolution 1920x1080 --log-file "$e/1080-1.log" -- "$e/1080-1" 1920 1080 capped
```

El script de medida se ejecuta como `SceneTree` con la escena original como `--scene`, también reconocida por GameState como prototipo aislado. No se integra en las escenas ni en los autoloads del proyecto. Las ubicaciones de preparación, duración y controles automatizados están en `medicion.gd`. Los estados preparados son únicamente de la instancia de medida; ver el informe para los límites de la prueba de jugabilidad.
