extends Node
## Recorrido automatizado mediante las mismas acciones que recibe el jugador.
## Lanzar con -- --h0-medicion para medir y repetir tras un reinicio real de escena.

static var repeticion := false
var activo := false
var inicio_us := 0
var ultimo_us := 0
var muestras: Array[float] = []
var memoria_pico := 0.0
var ruta_elevada := false
var salto := false
var enemigo_cruzado := false
var sentido := 1
var salto_restante := 0.0
var saltos_lanzados: Array[String] = []
var interaccion := false
var configurado := false

@onready var nivel = get_parent()
@onready var jugador: CharacterBody2D = nivel.get_node("Jugador")
@onready var enemigo: CharacterBody2D = nivel.get_node("Enemigo")

func _ready() -> void:
	activo = "--h0-medicion" in OS.get_cmdline_user_args()
	if not activo:
		return
	call_deferred("_configurar")

func _configurar() -> void:
	var ventana := get_window()
	ventana.mode = Window.MODE_WINDOWED
	ventana.size = Vector2i(1152, 648)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 60
	await get_tree().process_frame
	await get_tree().process_frame
	configurado = true
	inicio_us = Time.get_ticks_usec()
	ultimo_us = inicio_us
	print("H0 INICIO repeticion=", repeticion, " ventana=", ventana.size,
		" viewport=", nivel.get_viewport_rect().size, " FPS limite=", Engine.max_fps,
		" VSync=", DisplayServer.window_get_vsync_mode(), " render=", RenderingServer.get_current_rendering_method())

func _physics_process(delta: float) -> void:
	if not configurado:
		return
	Input.action_release("interactuar")
	var x := jugador.position.x
	ruta_elevada = ruta_elevada or (x > 1020 and x < 1490 and jugador.is_on_floor() and jugador.position.y < 450)
	salto = salto or (x > 2300 and sentido == 1)
	enemigo_cruzado = enemigo_cruzado or (x > 5000 and sentido == 1)
	if nivel.salido:
		_soltar()
		return
	if sentido == 1 and nivel.gestor.obtener_estado(nivel.ID) == GestorMisiones.EstadoMision.LISTA_ENTREGAR:
		sentido = -1
	if sentido == -1 and x < 210 and not interaccion:
		Input.action_press("interactuar")
		interaccion = true
	Input.action_press("mover_derecha" if sentido == 1 else "mover_izquierda")
	Input.action_release("mover_izquierda" if sentido == 1 else "mover_derecha")
	salto_restante -= delta
	if salto_restante <= 0.0:
		Input.action_release("saltar")
		if jugador.is_on_floor():
			var puntos := [1000, 2200, 3450, 4850] if sentido == 1 else [4950, 3550, 2300]
			for punto in puntos:
				var distancia: float = (punto - x) * sentido
				if distancia >= -5 and distancia < 110:
					_saltar(str(punto))
			var distancia_enemigo := (enemigo.position.x - x) * sentido
			if distancia_enemigo > 0 and distancia_enemigo < 120:
				_saltar("enemigo")

func _saltar(etiqueta: String) -> void:
	if salto_restante > 0:
		return
	salto_restante = 0.65
	Input.action_press("saltar")
	saltos_lanzados.append(etiqueta)

func _process(_delta: float) -> void:
	if not configurado:
		return
	var ahora := Time.get_ticks_usec()
	muestras.append((ahora - ultimo_us) / 1000.0)
	ultimo_us = ahora
	memoria_pico = maxf(memoria_pico, Performance.get_monitor(Performance.MEMORY_STATIC))
	var segundos := (ahora - inicio_us) / 1000000.0
	if repeticion and nivel.salido:
		print("H0 REPETICION OK: ", segundos, " s; salto=", salto, " elevada=", ruta_elevada, " enemigo=", enemigo_cruzado)
		get_tree().quit()
	elif segundos >= 60.0:
		_soltar()
		configurado = false
		print("H0 VALIDACION: salida=", nivel.salido, " salto=", salto, " elevada=", ruta_elevada,
			" enemigo=", enemigo_cruzado, " x=", jugador.position.x, " saltos=", saltos_lanzados)
		if repeticion or not (nivel.salido and salto and ruta_elevada and enemigo_cruzado):
			get_tree().quit(1)
			return
		muestras.sort()
		print("H0 MEDICION: segundos=", segundos, " n=", muestras.size(), " FPS=", muestras.size() / segundos,
			" ms medio=", segundos * 1000.0 / muestras.size(), " p50=", muestras[muestras.size() / 2],
			" p95=", muestras[int((muestras.size() - 1) * 0.95)], " max=", muestras.back(),
			" memoria_estatica_pico_MiB=", memoria_pico / 1048576.0,
			" memoria_video_MiB=", Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0)
		repeticion = true
		nivel.reiniciar()

func _soltar() -> void:
	for accion in ["mover_derecha", "mover_izquierda", "saltar", "interactuar"]:
		Input.action_release(accion)

