extends Node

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
	"res://escenas/nivel_espana_boss.tscn": "espana_boss",
	"res://escenas/fiesta_final.tscn": "fiesta_final",
}

var _reproductor: AudioStreamPlayer
var _tema_actual: String = ""
var _ultima_escena: String = ""
var _ultimo_completado: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_reproductor = AudioStreamPlayer.new()
	_reproductor.name = "ReproductorMusica"
	_reproductor.volume_db = -10.0
	_reproductor.finished.connect(_on_musica_finished)
	add_child(_reproductor)


func _process(_delta: float) -> void:
	var escena := get_tree().current_scene
	if escena == null:
		return
	var ruta := escena.scene_file_path
	if ruta != _ultima_escena or GameState.juego_completado != _ultimo_completado:
		_ultima_escena = ruta
		_ultimo_completado = GameState.juego_completado
		var tema: String = MAPA_ESCENAS.get(ruta, "pueblo")
		if ruta == "res://escenas/pueblo.tscn" and GameState.juego_completado:
			tema = "fiesta_final"
		reproducir_tema(tema)


func reproducir_tema(nombre_tema: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if nombre_tema == _tema_actual and _reproductor.playing:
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

	_reproductor.stop()
	_reproductor.stream = recurso
	_tema_actual = nombre_tema
	_reproductor.play()


func detener_musica() -> void:
	_reproductor.stop()
	_reproductor.stream = null
	_tema_actual = ""


func _exit_tree() -> void:
	if _reproductor != null:
		_reproductor.stop()
		_reproductor.stream = null


func _on_musica_finished() -> void:
	if not _tema_actual.is_empty() and _reproductor.stream != null:
		_reproductor.play()
