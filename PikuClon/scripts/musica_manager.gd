extends Node

const RUTA_AJUSTES := "user://ajustes.cfg"
const BUS_MUSICA := &"Music"
const VOLUMEN_MUSICA_BASE_DB := -10.0
const DURACION_CROSSFADE := 0.8
const BUSES_AJUSTABLES := ["Master", "Music", "SFX", "UI"]

const TEMAS := {
	"titulo_inicio": "res://recursos/musica/titulo_inicio.mp3",
	"creditos": "res://recursos/musica/creditos.mp3",
	"pueblo": "res://recursos/musica/pueblo.mp3",
	"prueba": "res://recursos/musica/prueba.mp3",
	"austria": "res://recursos/musica/austria.wav",
	"selva_negra": "res://recursos/musica/selva_negra.mp3",
	"inglaterra": "res://recursos/musica/inglaterra.mp3",
	"desierto": "res://recursos/musica/desierto.mp3",
	"cuevas": "res://recursos/musica/cuevas.mp3",
	"japon": "res://recursos/musica/japon.mp3",
	"espana_boss": "res://recursos/musica/espana_boss.mp3",
	"fiesta_final": "res://recursos/musica/fiesta_final.mp3",
}

const MAPA_ESCENAS := {
	"res://escenas/pantalla_inicio.tscn": "titulo_inicio",
	"res://escenas/creditos.tscn": "creditos",
	"res://escenas/pueblo.tscn": "pueblo",
	"res://escenas/interior_casa_amarilla.tscn": "pueblo",
	"res://escenas/interior_casa_roja.tscn": "pueblo",
	"res://escenas/nivel_prueba.tscn": "prueba",
	"res://escenas/nivel_2.tscn": "prueba",
	"res://escenas/interior_casa_queso.tscn": "prueba",
	"res://escenas/nivel_austria.tscn": "austria",
	"res://escenas/nivel_selva_negra.tscn": "selva_negra",
	"res://escenas/nivel_inglaterra.tscn": "inglaterra",
	"res://escenas/nivel_arabia.tscn": "desierto",
	"res://escenas/cueva_ali.tscn": "cuevas",
	"res://escenas/interior_volcan.tscn": "cuevas",
	"res://escenas/nivel_japon.tscn": "japon",
	"res://escenas/nivel_tibet.tscn": "japon",
	"res://escenas/nivel_espana_boss.tscn": "espana_boss",
	"res://escenas/fiesta_final.tscn": "fiesta_final",
}

var _reproductor_a: AudioStreamPlayer
var _reproductor_b: AudioStreamPlayer
var _activo: AudioStreamPlayer
var _inactivo: AudioStreamPlayer
var _tween_crossfade: Tween

var _tema_actual: String = ""
var _ultima_escena: String = ""
var _ultimo_completado: bool = false
var _volumenes: Dictionary = {
	"Master": 1.0,
	"Music": 1.0,
	"SFX": 1.0,
	"UI": 1.0,
}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_reproductor_a = _crear_reproductor("ReproductorMusicaA")
	_reproductor_b = _crear_reproductor("ReproductorMusicaB")
	_activo = _reproductor_a
	_inactivo = _reproductor_b

	cargar_ajustes()

	var arbol := get_tree()
	if arbol != null and arbol.has_signal("scene_changed"):
		arbol.scene_changed.connect(_actualizar_musica_escena)
	if GameState != null and GameState.has_signal("mision_actualizada"):
		GameState.mision_actualizada.connect(_actualizar_musica_escena)
	call_deferred("_actualizar_musica_escena")


func _crear_reproductor(nombre: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.name = nombre
	p.bus = BUS_MUSICA
	p.volume_db = VOLUMEN_MUSICA_BASE_DB
	p.finished.connect(_on_musica_finished.bind(p))
	add_child(p)
	return p


func _actualizar_musica_escena() -> void:
	var arbol := get_tree()
	if arbol == null:
		return
	var escena := arbol.current_scene
	if escena == null:
		return
	var ruta := escena.scene_file_path
	var completado := GameState.juego_completado if GameState != null else false
	if ruta == _ultima_escena and completado == _ultimo_completado:
		return
	_ultima_escena = ruta
	_ultimo_completado = completado
	var tema: String = MAPA_ESCENAS.get(ruta, "pueblo")
	if ruta == "res://escenas/pueblo.tscn" and completado:
		tema = "fiesta_final"
	reproducir_tema(tema)


func reproducir_tema(nombre_tema: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if nombre_tema == _tema_actual and _activo != null and _activo.playing:
		return
	if not TEMAS.has(nombre_tema):
		return

	var ruta: String = TEMAS[nombre_tema]
	var recurso := load(ruta)
	if recurso is AudioStreamMP3:
		(recurso as AudioStreamMP3).loop = true
	elif recurso is AudioStreamWAV:
		var wav := recurso as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		# loop_end va en fotogramas, independientemente del formato interno
		wav.loop_end = int(wav.get_length() * wav.mix_rate)

	_matar_tween_crossfade()

	if _activo != null and _activo.playing and _activo.stream != null:
		var saliente := _activo
		var entrante := _inactivo
		_activo = entrante
		_inactivo = saliente

		entrante.stop()
		entrante.stream = recurso
		entrante.volume_db = -60.0
		entrante.play()

		_tween_crossfade = create_tween()
		_tween_crossfade.set_parallel(true)
		_tween_crossfade.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		_tween_crossfade.tween_property(entrante, "volume_db", VOLUMEN_MUSICA_BASE_DB, DURACION_CROSSFADE) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_tween_crossfade.tween_property(saliente, "volume_db", -60.0, DURACION_CROSSFADE) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		_tween_crossfade.chain().tween_callback(func() -> void:
			if is_instance_valid(saliente):
				saliente.stop()
				saliente.stream = null
		)
	else:
		_activo.stop()
		_activo.stream = recurso
		_activo.volume_db = VOLUMEN_MUSICA_BASE_DB
		_activo.play()

	_tema_actual = nombre_tema


func detener_musica() -> void:
	_matar_tween_crossfade()
	for p in [_reproductor_a, _reproductor_b]:
		if p != null:
			p.stop()
			p.stream = null
	_tema_actual = ""


func establecer_volumen(bus: String, valor_0_a_1: float, guardar: bool = true) -> void:
	var valor := clampf(valor_0_a_1, 0.0, 1.0)
	_volumenes[bus] = valor
	_aplicar_volumen_bus(bus, valor)
	if guardar:
		guardar_ajustes()


func obtener_volumen(bus: String) -> float:
	return float(_volumenes.get(bus, 1.0))


func _aplicar_volumen_bus(bus: String, valor: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var idx := AudioServer.get_bus_index(bus)
	if idx == -1:
		return
	if valor <= 0.001:
		AudioServer.set_bus_mute(idx, true)
	else:
		AudioServer.set_bus_mute(idx, false)
		AudioServer.set_bus_volume_db(idx, linear_to_db(valor))


func guardar_ajustes() -> void:
	var cfg := ConfigFile.new()
	if FileAccess.file_exists(RUTA_AJUSTES):
		cfg.load(RUTA_AJUSTES)
	for bus in BUSES_AJUSTABLES:
		cfg.set_value("audio", bus, float(_volumenes.get(bus, 1.0)))
	cfg.save(RUTA_AJUSTES)


func cargar_ajustes() -> void:
	var cfg := ConfigFile.new()
	if FileAccess.file_exists(RUTA_AJUSTES):
		if cfg.load(RUTA_AJUSTES) != OK:
			return
	for bus in BUSES_AJUSTABLES:
		var val := clampf(float(cfg.get_value("audio", bus, 1.0)), 0.0, 1.0)
		_volumenes[bus] = val
		_aplicar_volumen_bus(bus, val)


func _matar_tween_crossfade() -> void:
	if _tween_crossfade != null and _tween_crossfade.is_valid():
		_tween_crossfade.kill()
	_tween_crossfade = null


func _exit_tree() -> void:
	_matar_tween_crossfade()
	for p in [_reproductor_a, _reproductor_b]:
		if p != null:
			p.stop()
			p.stream = null


func _on_musica_finished(reproductor: AudioStreamPlayer) -> void:
	if reproductor == _activo and not _tema_actual.is_empty() and reproductor.stream != null:
		reproductor.play()
