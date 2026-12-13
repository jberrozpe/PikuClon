extends SceneTree
## Prueba automática de guardado/reset/transiciones de GameState (Hito 1).
## Uso: godot_console.exe --headless --path PikuClon --script res://tools/test_game_state.gd
## Hace copia de seguridad de user://partida.cfg y la restaura al terminar.

const RUTA := "user://partida.cfg"
const RUTA_TMP := "user://partida.cfg.tmp"
const COPIA := "user://partida.cfg.test_backup"

var _fallos: PackedStringArray = []
var _comprobaciones: int = 0
var _gs: Node
var _ejecutado: bool = false


func _process(_delta: float) -> bool:
	# Se ejecuta en el primer frame, cuando los autoloads ya están en el árbol y han hecho su _ready.
	if _ejecutado:
		return true
	_ejecutado = true
	_ejecutar()
	return true


func _ejecutar() -> void:
	_gs = root.get_node_or_null("GameState")
	if _gs == null:
		print("[TEST] No se encontró el autoload GameState")
		quit(1)
		return
	_gs._iniciando = false  # el _ready de GameState sigue esperando 0.2 s

	var habia_guardado := FileAccess.file_exists(RUTA)
	if habia_guardado:
		DirAccess.copy_absolute(ProjectSettings.globalize_path(RUTA), ProjectSettings.globalize_path(COPIA))

	_probar_constantes()
	_probar_partida_corrupta()
	_probar_partida_antigua_e_invalida()
	_probar_ida_y_vuelta()
	_probar_reset_total()
	_probar_transiciones()
	_probar_fiesta_final()

	# Restaurar el guardado real del usuario.
	if FileAccess.file_exists(RUTA):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RUTA))
	if FileAccess.file_exists(RUTA_TMP):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RUTA_TMP))
	if habia_guardado:
		DirAccess.rename_absolute(ProjectSettings.globalize_path(COPIA), ProjectSettings.globalize_path(RUTA))

	print("Comprobaciones: %d, fallos: %d" % [_comprobaciones, _fallos.size()])
	for f in _fallos:
		print("  FALLO: ", f)
	quit(1 if _fallos.size() > 0 else 0)


func _ok(condicion: bool, texto: String) -> void:
	_comprobaciones += 1
	if not condicion:
		_fallos.append(texto)


func _escribir(texto: String) -> void:
	var f := FileAccess.open(RUTA, FileAccess.WRITE)
	f.store_string(texto)
	f.close()


func _probar_constantes() -> void:
	_ok(_gs.DESBLOQUEAR_TODO == false, "DESBLOQUEAR_TODO debe ser false")
	_ok(_gs.cueva_abierta == false, "cueva_abierta debe nacer en false")


func _probar_partida_corrupta() -> void:
	_gs.reiniciar_estado(false)
	_escribir("esto no es un cfg válido {{{ [[[ ===\n[progreso\nvidas=")
	_ok(_gs.cargar_partida() == false, "una partida corrupta no debe cargarse")
	_ok(_gs.vidas == 3 and _gs.piezas_brillantes == 0, "estado intacto tras partida corrupta")
	_ok(_gs.hay_partida_guardada() == false, "una partida corrupta no ofrece Continuar")
	_escribir("")
	_ok(_gs.cargar_partida() == false, "una partida vacía no debe cargarse")


func _probar_partida_antigua_e_invalida() -> void:
	_gs.reiniciar_estado(false)
	_escribir("""[progreso]
vidas="abc"
piezas_brillantes=99
corgis_rescatados=-4
hablo_con_alcalde=1
estrella_recogida="si"
mision_completada=true
clave_desconocida=5
script="res://evil.gd"
process_mode=3
__escena="res://escenas/no_existe.tscn"
__pos_x="x"
__pos_y=10.0
__hay_pos=true
leccion_grito_completada=true
mision_ali_completada=true

[vestuario]
desbloqueado={
"sombrero": ["corona", 5, "", "corona"],
"inventada": ["x"],
"gafas": "no soy una lista"
}
equipado={
"sombrero": "corona",
"gafas": "sol",
"guantes": 7
}
""")
	_ok(_gs.cargar_partida() == true, "partida antigua/incompleta debe cargar lo válido")
	_ok(typeof(_gs.vidas) == TYPE_INT and _gs.vidas == 3, "vidas inválido -> valor seguro (3)")
	_ok(_gs.piezas_brillantes == _gs.TOTAL_PIEZAS, "piezas_brillantes se limita al total")
	_ok(_gs.corgis_rescatados == 0, "contador negativo -> 0")
	_ok(_gs.hablo_con_alcalde == true, "bool guardado como 0/1 se acepta")
	_ok(_gs.estrella_recogida == false, "bool con tipo inválido se ignora")
	_ok(_gs.mision_completada == true, "valor válido se carga")
	_ok(_gs.grito_aprendido == true, "leccion_grito_completada implica grito_aprendido")
	_ok(_gs.talisman_obtenido == true, "mision_ali_completada implica talisman")
	_ok(_gs.escena_guardada == "" and _gs.hay_pos_guardada == false, "escena inexistente/posición inválida descartadas")
	_ok(_gs.vestuario_desbloqueado["sombrero"] == ["corona"], "vestuario: solo strings únicos")
	_ok(not _gs.vestuario_desbloqueado.has("inventada"), "vestuario: categoría inventada ignorada")
	_ok(_gs.vestuario_desbloqueado["gafas"] == [], "vestuario: lista inválida -> vacía")
	_ok(_gs.vestuario_equipado["sombrero"] == "corona", "vestuario: equipa lo desbloqueado")
	_ok(_gs.vestuario_equipado["gafas"] == "", "vestuario: no equipa lo bloqueado")
	_ok(_gs.vestuario_equipado["guantes"] == "", "vestuario: tipo inválido -> vacío")


func _probar_ida_y_vuelta() -> void:
	_gs.reiniciar_estado(false)
	_gs.estrella_recogida = true
	_gs.vidas = 4
	_gs.tablones_rotos = 2
	_gs.desbloquear_prenda("sombrero", "corona")
	_gs.equipar_accesorio("sombrero", "corona")
	_gs.escena_guardada = "res://escenas/nivel_prueba.tscn"
	_gs.guardar_partida()
	_ok(FileAccess.file_exists(RUTA), "guardar_partida crea el archivo")
	_ok(not FileAccess.file_exists(RUTA_TMP), "no queda archivo temporal")
	_gs.reiniciar_estado(false)
	_ok(_gs.estrella_recogida == false, "reset limpia estrella")
	_ok(_gs.cargar_partida() == true, "carga de lo guardado")
	_ok(_gs.estrella_recogida and _gs.vidas == 4 and _gs.tablones_rotos == 2, "ida y vuelta de progreso")
	_ok(_gs.vestuario_desbloqueado["sombrero"] == ["corona"], "ida y vuelta de vestuario desbloqueado")
	_ok(_gs.vestuario_equipado["sombrero"] == "corona", "ida y vuelta de vestuario equipado")
	_ok(_gs.hay_partida_guardada() == true, "hay partida guardada tras guardar")


func _probar_reset_total() -> void:
	# Ensucia TODO lo que sea variable de estado y comprueba que el reset lo deja como al inicio.
	for nombre in _gs._valores_iniciales:
		var inicial: Variant = _gs._valores_iniciales[nombre]
		match typeof(inicial):
			TYPE_BOOL:
				_gs.set(nombre, not inicial)
			TYPE_INT:
				_gs.set(nombre, 2)
			TYPE_STRING:
				_gs.set(nombre, "sucio")
			TYPE_VECTOR2:
				_gs.set(nombre, Vector2(9, 9))
			TYPE_DICTIONARY:
				var d: Dictionary = _gs.get(nombre)
				for k in d.keys():
					d[k] = ["x"] if d[k] is Array else "x"
	_gs.reiniciar_estado(false)
	var sucias: PackedStringArray = []
	for nombre in _gs._valores_iniciales:
		var esperado: Variant = _gs._valores_iniciales[nombre]
		var actual: Variant = _gs.get(nombre)
		if actual != esperado:
			sucias.append(nombre)
	_ok(sucias.is_empty(), "reiniciar_estado deja variables sucias: %s" % ", ".join(sucias))
	_ok(_gs._valores_iniciales.size() > 60, "se capturaron todas las variables de estado")
	_ok(_gs.punto_aparicion == "" and _gs.zona_actual == "Pueblo" and not _gs.dialogo_abierto, "reset de estado de sesión")
	_ok(_gs.reloj_inglaterra_listo == false, "reset de reloj_inglaterra_listo")
	_gs.borrar_guardado()
	_ok(not FileAccess.file_exists(RUTA), "borrar_guardado elimina el archivo")
	_ok(_gs.hay_partida_guardada() == false, "sin archivo no hay Continuar")


func _probar_transiciones() -> void:
	_gs._cambiando_escena = false
	_ok(_gs.ir_a_escena("res://escenas/no_existe.tscn", "X") == false, "destino inexistente rechazado")
	_ok(_gs.punto_aparicion == "", "destino inexistente no ensucia punto_aparicion")
	_gs._marcar_cambio_escena()
	_ok(_gs.ir_a_escena("res://escenas/pueblo.tscn", "PuntoDesdeViaje") == false, "llamada reentrante rechazada")
	_ok(_gs.punto_aparicion == "", "llamada reentrante no ensucia punto_aparicion")
	_gs._cambiando_escena = false


func _probar_fiesta_final() -> void:
	_gs.reiniciar_estado(false)
	_gs.escena_guardada = "res://escenas/fiesta_final.tscn"
	_gs.guardar_partida()
	var cfg := ConfigFile.new()
	cfg.load(RUTA)
	_ok(not str(cfg.get_value("progreso", "__escena", "")).ends_with("fiesta_final.tscn"),
			"fiesta_final no se guarda como punto de continuación")
