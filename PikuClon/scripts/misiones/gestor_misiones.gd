class_name GestorMisiones
extends Node
## Gestor modular de misiones basado en Resource, señales y persistencia propia.
## Puede registrarse como Autoload ("GestorMisiones") o usarse mediante GestorMisiones.obtener().

enum EstadoMision { NO_INICIADA, ACTIVA, LISTA_ENTREGAR, COMPLETADA }

signal mision_iniciada(mision: MisionData)
signal objetivo_actualizado(mision: MisionData, objetivo_id: String, actual: int, requerido: int)
signal mision_lista_para_entregar(mision: MisionData)
signal mision_completada(mision: MisionData)

const RUTA_GUARDADO := "user://misiones_modulares.cfg"

var _misiones: Dictionary = {}
var _progreso: Dictionary = {}
var _cargado: bool = false


static func obtener(arbol: SceneTree) -> GestorMisiones:
	if arbol == null or arbol.root == null:
		return null
	var autoload := arbol.root.get_node_or_null("GestorMisiones") as GestorMisiones
	if autoload != null:
		return autoload
	var runtime := arbol.root.get_node_or_null("GestorMisionesRuntime") as GestorMisiones
	if runtime != null:
		return runtime
	if arbol.root.has_meta("_gestor_misiones_inst"):
		var inst := arbol.root.get_meta("_gestor_misiones_inst") as GestorMisiones
		if is_instance_valid(inst):
			return inst
	runtime = GestorMisiones.new()
	runtime.name = "GestorMisionesRuntime"
	arbol.root.set_meta("_gestor_misiones_inst", runtime)
	runtime.cargar_misiones()
	arbol.root.call_deferred("add_child", runtime)
	return runtime


func _ready() -> void:
	if not _cargado:
		cargar_misiones()


func registrar_mision(mision: MisionData) -> void:
	if mision == null or mision.id.is_empty():
		return
	_misiones[mision.id] = mision
	if not _progreso.has(mision.id):
		_progreso[mision.id] = {
			"estado": EstadoMision.NO_INICIADA,
			"objetivos": {},
		}
	_asegurar_objetivos_en_progreso(mision)


func iniciar_mision(mision: MisionData) -> bool:
	if mision == null or mision.id.is_empty():
		return false
	registrar_mision(mision)
	var datos: Dictionary = _progreso[mision.id]
	if int(datos["estado"]) != EstadoMision.NO_INICIADA:
		return false
	datos["estado"] = EstadoMision.LISTA_ENTREGAR if mision.objetivos.is_empty() else EstadoMision.ACTIVA
	guardar_misiones()
	mision_iniciada.emit(mision)
	if int(datos["estado"]) == EstadoMision.LISTA_ENTREGAR:
		mision_lista_para_entregar.emit(mision)
	return true


func registrar_progreso(mision_id: String, objetivo_id: String, cantidad: int = 1) -> void:
	if cantidad <= 0 or not _misiones.has(mision_id):
		return
	var mision: MisionData = _misiones[mision_id]
	var datos: Dictionary = _progreso[mision_id]
	if int(datos["estado"]) != EstadoMision.ACTIVA:
		return
	var objetivo := _buscar_objetivo(mision, objetivo_id)
	if objetivo == null:
		return
	var mapa_obj: Dictionary = datos["objetivos"]
	var actual := int(mapa_obj.get(objetivo_id, 0))
	if actual >= objetivo.cantidad_requerida:
		return
	var nuevo := mini(actual + cantidad, objetivo.cantidad_requerida)
	mapa_obj[objetivo_id] = nuevo
	objetivo_actualizado.emit(mision, objetivo_id, nuevo, objetivo.cantidad_requerida)

	if _todos_objetivos_cumplidos(mision, mapa_obj):
		datos["estado"] = EstadoMision.LISTA_ENTREGAR
		mision_lista_para_entregar.emit(mision)
	guardar_misiones()


## Notifica un evento global ("recoger", "derrotar", "hablar", "llevar", "evento")
## a todas las misiones activas que tengan un objetivo coincidente.
func notificar_evento(tipo: String, clave: String, cantidad: int = 1) -> void:
	for mision_id in _misiones.keys():
		var mision: MisionData = _misiones[mision_id]
		if obtener_estado(mision_id) != EstadoMision.ACTIVA:
			continue
		for objetivo in mision.objetivos:
			if objetivo == null:
				continue
			if objetivo.tipo == tipo and objetivo.objetivo_clave == clave:
				registrar_progreso(mision_id, objetivo.id, cantidad)


func entregar_mision(mision_id: String) -> bool:
	if not _misiones.has(mision_id):
		return false
	var mision: MisionData = _misiones[mision_id]
	var datos: Dictionary = _progreso[mision_id]
	if int(datos["estado"]) != EstadoMision.LISTA_ENTREGAR:
		return false
	datos["estado"] = EstadoMision.COMPLETADA
	_aplicar_recompensas(mision)
	guardar_misiones()
	mision_completada.emit(mision)
	return true


func obtener_estado(mision_id: String) -> EstadoMision:
	if not _progreso.has(mision_id):
		return EstadoMision.NO_INICIADA
	return int(_progreso[mision_id]["estado"]) as EstadoMision


func obtener_progreso_objetivo(mision_id: String, objetivo_id: String) -> int:
	if not _progreso.has(mision_id):
		return 0
	var mapa_obj: Dictionary = _progreso[mision_id]["objetivos"]
	return int(mapa_obj.get(objetivo_id, 0))


func obtener_resumen_activa() -> String:
	for mision_id in _misiones.keys():
		var estado := obtener_estado(mision_id)
		if estado != EstadoMision.ACTIVA and estado != EstadoMision.LISTA_ENTREGAR:
			continue
		var mision: MisionData = _misiones[mision_id]
		if estado == EstadoMision.LISTA_ENTREGAR:
			return "%s: ¡vuelve a entregar la misión!" % mision.titulo
		for obj in mision.objetivos:
			if obj == null:
				continue
			var actual := obtener_progreso_objetivo(mision_id, obj.id)
			if actual < obj.cantidad_requerida:
				return "%s: %s (%d/%d)" % [mision.titulo, obj.descripcion, actual, obj.cantidad_requerida]
	return ""


func guardar_misiones() -> void:
	var cfg := ConfigFile.new()
	for mision_id in _progreso.keys():
		var datos: Dictionary = _progreso[mision_id]
		cfg.set_value(mision_id, "estado", int(datos["estado"]))
		cfg.set_value(mision_id, "objetivos", datos["objetivos"])
	cfg.save(RUTA_GUARDADO)


func cargar_misiones() -> void:
	_cargado = true
	var cfg := ConfigFile.new()
	if cfg.load(RUTA_GUARDADO) != OK:
		return
	for mision_id in cfg.get_sections():
		var estado := int(cfg.get_value(mision_id, "estado", EstadoMision.NO_INICIADA))
		var objetivos: Dictionary = cfg.get_value(mision_id, "objetivos", {})
		_progreso[mision_id] = {
			"estado": estado,
			"objetivos": objetivos,
		}


func reiniciar_misiones() -> void:
	_progreso.clear()
	for mision_id in _misiones.keys():
		var mision: MisionData = _misiones[mision_id]
		_progreso[mision_id] = {
			"estado": EstadoMision.NO_INICIADA,
			"objetivos": {},
		}
		_asegurar_objetivos_en_progreso(mision)
	if FileAccess.file_exists(RUTA_GUARDADO):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RUTA_GUARDADO))


func _asegurar_objetivos_en_progreso(mision: MisionData) -> void:
	var mapa_obj: Dictionary = _progreso[mision.id]["objetivos"]
	for obj in mision.objetivos:
		if obj != null and not obj.id.is_empty() and not mapa_obj.has(obj.id):
			mapa_obj[obj.id] = 0


func _buscar_objetivo(mision: MisionData, objetivo_id: String) -> ObjetivoData:
	for obj in mision.objetivos:
		if obj != null and obj.id == objetivo_id:
			return obj
	return null


func _todos_objetivos_cumplidos(mision: MisionData, mapa_obj: Dictionary) -> bool:
	for obj in mision.objetivos:
		if obj == null:
			continue
		if int(mapa_obj.get(obj.id, 0)) < obj.cantidad_requerida:
			return false
	return true


func _aplicar_recompensas(mision: MisionData) -> void:
	if not mision.categoria_vestuario.is_empty() and not mision.item_vestuario.is_empty():
		GameState.desbloquear_prenda(mision.categoria_vestuario, mision.item_vestuario)
	if not mision.flag_gamestate_completada.is_empty():
		if GameState.get(mision.flag_gamestate_completada) != null:
			GameState.set(mision.flag_gamestate_completada, true)
			GameState.mision_actualizada.emit()
