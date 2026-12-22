extends Node

signal mision_actualizada
signal vestuario_cambiado
signal vidas_cambiadas
signal partida_guardada

const TOTAL_PIEZAS: int = 4
const TABLONES_MISION: int = 3
const DIANAS_MISION: int = 3
const ROCAS_MISION: int = 3
const YETIS_MISION: int = 3

## MODO PRUEBAS: con true, todos los destinos del globo están disponibles y la
## cueva de Ali Babá nace abierta. Ponlo en false para la versión final.
const DESBLOQUEAR_TODO: bool = false

var piezas_brillantes: int = 0
var hablo_con_alcalde: bool = false
var carta_tejados_recogida: bool = false
var vecino1_completado: bool = false
var vecino2_completado: bool = false
var hablo_con_npc: bool = false
var estrella_recogida: bool = false
var mision_completada: bool = false
var hablo_con_quesito: bool = false
var rayo_en_caja: bool = false
var mision_quesito_completada: bool = false
var pieza_austria_recogida: bool = false
var hablo_con_vaca: bool = false
var flor_vaca_recogida: bool = false
var vaca_completada: bool = false
var pieza_selva_recogida: bool = false
var hablo_con_enanito: bool = false
var bellota_recogida: bool = false
var enanito_completado: bool = false
var pieza_inglaterra_recogida: bool = false
var hablo_con_ingles: bool = false
var oveja_en_redil: bool = false
var reloj_inglaterra_listo: bool = false
var ingles_completado: bool = false
var corgis_rescatados: int = 0
var mision_reina_completada: bool = false
var patata_dorada_recogida: bool = false
var mision_cocinero_completada: bool = false
var guardia_reido: bool = false
var ingredientes_panadero: int = 0
var mision_panadero_completada: bool = false
var relojero_despertado: bool = false
var pieza_japon_recogida: bool = false
var hablo_con_mono: bool = false
var onigiri_recogido: bool = false
var mono_completado: bool = false
var hablo_con_maestro: bool = false
var tablones_rotos: int = 0
var leccion_doble_salto_completada: bool = false
var doble_salto_aprendido: bool = false
var dianas_golpeadas: int = 0
var leccion_patada_completada: bool = false
var patada_voladora_aprendida: bool = false
var hablo_con_lama: bool = false
var rocas_rotas: int = 0
var leccion_grito_completada: bool = false
var grito_aprendido: bool = false
var yetis_congelados: int = 0
var leccion_hielo_completada: bool = false
var hielo_aprendido: bool = false
var cueva_abierta: bool = false
var hablo_con_ali: bool = false
var tesoro_recogido: bool = false
var mision_ali_completada: bool = false
var vidas: int = 3
var sellos_recogidos: int = 0
var sellos_completados: bool = false
var deseos_recogidos: int = 0
var genio_completado: bool = false
var lampara_obtenida: bool = false
var objeto_mano_sacado: bool = true
var talisman_obtenido: bool = false
var boss_derrotado: bool = false
var juego_completado: bool = false
var dialogo_abierto: bool = false
var punto_aparicion: String = ""
var zona_actual: String = "Pueblo"

var vestuario_desbloqueado: Dictionary = {
	"sombrero": [],
	"gafas": [],
	"guantes": [],
	"corbata": [],
	"camisa": [],
	"lampara": [],
}

var vestuario_equipado: Dictionary = {
	"sombrero": "",
	"gafas": "",
	"guantes": "",
	"corbata": "",
	"camisa": "",
	"lampara": "",
}


const RUTA_GUARDADO := "user://partida.cfg"
const RUTA_GUARDADO_TMP := "user://partida.cfg.tmp"
## Versión del formato de user://partida.cfg (sección [meta] version).
## v1: sección [progreso] con una clave por variable + __escena/__pos_*.
## v2: igual, pero sin claves duplicadas (escena_guardada/hay_pos_guardada) y con [meta].
const FORMATO_GUARDADO: int = 2

const ESCENA_INICIAL := "res://escenas/pueblo.tscn"

const ESCENAS_MENU := [
	"res://escenas/pantalla_inicio.tscn",
	"res://escenas/creditos.tscn",
]

## Escenas que nunca se usan como punto de continuación (cinemáticas finales):
## si se guardara fiesta_final, "Continuar" volvería siempre a los fuegos artificiales.
const ESCENAS_NO_REANUDABLES := [
	"res://escenas/fiesta_final.tscn",
]

## Variables que no se guardan como "progreso" genérico (estado momentáneo de la sesión
## o que se guardan con clave propia: escena/posición/vestuario).
const NO_GUARDAR := [
	"dialogo_abierto", "punto_aparicion", "zona_actual", "vestuario_equipado",
	"vestuario_desbloqueado", "escena_guardada", "pos_guardada", "hay_pos_guardada",
]

## Límite superior de los contadores al cargar (evita valores imposibles de partidas editadas/corruptas).
const MAXIMOS := {
	"vidas": 5,
	"piezas_brillantes": TOTAL_PIEZAS,
	"corgis_rescatados": 3,
	"ingredientes_panadero": 3,
	"tablones_rotos": TABLONES_MISION,
	"dianas_golpeadas": DIANAS_MISION,
	"rocas_rotas": ROCAS_MISION,
	"yetis_congelados": YETIS_MISION,
	"sellos_recogidos": 3,
	"deseos_recogidos": 3,
}

## Margen (px) por debajo/lados de los límites de cámara a partir del cual se considera
## que el jugador cayó al vacío y se le rescata.
const MARGEN_VACIO: float = 900.0


var escena_guardada: String = ""
var pos_guardada: Vector2 = Vector2.ZERO
var hay_pos_guardada: bool = false
var _en_transicion: bool = false
var _iniciando: bool = true
var _restaurando: bool = false  # true mientras "Continuar" recoloca al jugador
var _cambiando_escena: bool = false  # guarda anti-reentrada de ir_a_escena/ir_a_menu
var _t_cambio_ms: int = 0
var _guardado_valido: bool = false
var _temporizador: Timer
var _valores_iniciales: Dictionary = {}
var _tipos_guardables: Dictionary = {}
var _id_escena_vigilada: int = 0
var _frames_limpieza: int = 0
var _t_vigilancia: float = 0.0
var _pos_segura: Vector2 = Vector2.ZERO
var _pos_segura_valida: bool = false
var _rescates: Array = []


# F6 inicia los autoloads antes de que exista current_scene.
# Detectar el arranque directo de los prototipos antes de abrir cualquier guardado.
func es_prueba_h0() -> bool:
	for argumento in OS.get_cmdline_args():
		var ruta := argumento.replace("\\", "/")
		if (ruta.ends_with("escenas/prototipos/base_h0.tscn")
				or ruta.ends_with("escenas/prototipos/variante_h1.tscn")
				or ruta.ends_with("escenas/prototipos/variante_h2.tscn")
				or ruta.ends_with("escenas/prototipos/variante_h3.tscn")
				or ruta.ends_with("escenas/prototipos/variante_h3_m1.tscn")
				or ruta.ends_with("escenas/prototipos/a1/valla_demo.tscn")
				or ruta.ends_with("escenas/prototipos/a2/piku_demo.tscn")
				or ruta.ends_with("escenas/prototipos/a3/pradera_a3.tscn")
				or ruta.ends_with("escenas/prototipos/a3_m1/valle.tscn")
				or ruta.ends_with("escenas/prototipos/a3_m2/garganta.tscn")
				or ruta.ends_with("escenas/prototipos/a3_m3_1/comparativa.tscn")
				or ruta.ends_with("escenas/prototipos/a3_m3_2/ribera.tscn")
				or ruta.ends_with("escenas/prototipos/a3_m3_3/ribera.tscn")
				or ruta.ends_with("escenas/prototipos/a3_m3_4/ribera.tscn")
				or ruta.ends_with("escenas/prototipos/a3_m3_5/ribera.tscn")
				or ruta.ends_with("escenas/prototipos/a3_m3_6/ribera.tscn")
				or ruta.ends_with("escenas/prototipos/a3_m3_7/ribera.tscn")
				or ruta.ends_with("escenas/prototipos/a3_m4_1/colmenar.tscn")
				or ruta.ends_with("escenas/prototipos/a3_m4_2/cumbres.tscn")
				or ruta.ends_with("escenas/prototipos/a3_m4_3/volcan.tscn")
				or ruta.ends_with("escenas/prototipos/a3_m4_4/colmenar.tscn")
				or ruta.ends_with("escenas/prototipos/a3_m4_revision/valle.tscn")
				or ruta.ends_with("escenas/prototipos/a4_m1/valle.tscn")
				or ruta.ends_with("escenas/prototipos/a4_m2/valle.tscn")
				or ruta.ends_with("escenas/prototipos/a4_m3/valle.tscn")
				or ruta.ends_with("escenas/prototipos/a4_m4/valle.tscn")
				or ruta.ends_with("escenas/prototipos/a4_m5/valle.tscn")):
			return true
	return false


func _ready() -> void:
	# Sigue vigilando escena/jugador aunque el árbol esté en pausa (menús, globo).
	process_mode = Node.PROCESS_MODE_ALWAYS
	_capturar_valores_iniciales()
	if es_prueba_h0():
		return
	AtmosferaBioma.asegurar(get_tree())
	cargar_partida()
	if DESBLOQUEAR_TODO:
		cueva_abierta = true
	_normalizar_estado()
	mision_actualizada.connect(guardar_partida)

	_temporizador = Timer.new()
	_temporizador.wait_time = 15.0
	_temporizador.autostart = true
	_temporizador.timeout.connect(_autoguardar)
	add_child(_temporizador)

	while get_tree().current_scene == null:
		await get_tree().process_frame
	var escena_inicial := get_tree().current_scene
	if escena_inicial != null and escena_inicial.scene_file_path == ESCENA_INICIAL \
			and not escena_guardada.is_empty() and escena_guardada != escena_inicial.scene_file_path \
			and not (escena_guardada in ESCENAS_MENU) \
			and not (escena_guardada in ESCENAS_NO_REANUDABLES) \
			and ResourceLoader.exists(escena_guardada):
		_restaurando = hay_pos_guardada
		get_tree().call_deferred("change_scene_to_file", escena_guardada)
		await get_tree().process_frame
		await get_tree().process_frame
	if not es_pantalla_menu():
		await _aplicar_pos_guardada()
	_restaurando = false
	await get_tree().create_timer(0.2).timeout
	_iniciando = false


func es_pantalla_menu() -> bool:
	if es_prueba_h0():
		return true
	var arbol := get_tree()
	if arbol == null or arbol.current_scene == null:
		return false
	return arbol.current_scene.scene_file_path in ESCENAS_MENU


func hay_partida_guardada() -> bool:
	if not FileAccess.file_exists(RUTA_GUARDADO) and not FileAccess.file_exists(RUTA_GUARDADO_TMP):
		return false
	# Un archivo corrupto/ilegible no ofrece "Continuar".
	if not _guardado_valido:
		return false
	return escena_guardada.is_empty() or not (escena_guardada in ESCENAS_MENU)


## Devuelve true si se puede iniciar un cambio de escena ahora. La guarda se libera
## sola cuando la escena nueva está activa (ver _al_entrar_escena) o tras 3 s por seguridad.
func _puede_cambiar_escena() -> bool:
	if _cambiando_escena and Time.get_ticks_msec() - _t_cambio_ms < 3000:
		return false
	return true


func _marcar_cambio_escena() -> void:
	_cambiando_escena = true
	_t_cambio_ms = Time.get_ticks_msec()


func ir_a_menu(ruta_menu: String) -> bool:
	if not _puede_cambiar_escena():
		return false
	if not ResourceLoader.exists(ruta_menu):
		push_warning("GameState.ir_a_menu: la escena no existe: %s" % ruta_menu)
		return false
	_marcar_cambio_escena()
	get_tree().paused = false
	dialogo_abierto = false
	punto_aparicion = ""
	get_tree().call_deferred("change_scene_to_file", ruta_menu)
	return true


func continuar_partida() -> void:
	if not _puede_cambiar_escena():
		return
	_marcar_cambio_escena()
	get_tree().paused = false
	dialogo_abierto = false
	punto_aparicion = ""
	var destino := ESCENA_INICIAL
	if not escena_guardada.is_empty() and not (escena_guardada in ESCENAS_MENU) \
			and not (escena_guardada in ESCENAS_NO_REANUDABLES) and ResourceLoader.exists(escena_guardada):
		destino = escena_guardada
	else:
		# Escena guardada inválida: se entra por el pueblo y se descarta la posición antigua.
		escena_guardada = ""
		hay_pos_guardada = false
	# Mientras se recoloca al jugador no se puede guardar: el _ready del jugador emite
	# mision_actualizada y machacaría pos_guardada con la posición de aparición.
	_restaurando = hay_pos_guardada
	get_tree().call_deferred("change_scene_to_file", destino)
	await get_tree().process_frame
	await get_tree().process_frame
	await _aplicar_pos_guardada()
	_restaurando = false


func nueva_partida() -> void:
	if not _puede_cambiar_escena():
		return
	get_tree().paused = false
	borrar_guardado()
	reiniciar_estado(false)
	vestuario_cambiado.emit()
	vidas_cambiadas.emit()
	ir_a_escena(ESCENA_INICIAL, "")


func _aplicar_pos_guardada() -> void:
	if not hay_pos_guardada:
		return
	for i in range(120):
		await get_tree().process_frame
		var escena := get_tree().current_scene
		if escena == null or escena.scene_file_path != escena_guardada:
			continue
		var jugador := escena.get_node_or_null("Jugador")
		if jugador is Node2D:
			if _posicion_valida(jugador as Node2D, pos_guardada):
				(jugador as Node2D).global_position = pos_guardada + Vector2(0, -2)
				if jugador is CharacterBody2D:
					(jugador as CharacterBody2D).velocity = Vector2.ZERO
			else:
				push_warning("GameState: posición guardada fuera de límites; se usa el punto de aparición.")
			break
	# La posición se consume siempre (aplicada, inválida o escena que no llegó): nunca queda sucia.
	hay_pos_guardada = false


## Rect de límites de cámara del jugador (exports camara_limite_*). Rect2() vacío si no los tiene.
func _limites_nivel(jugador: Node) -> Rect2:
	var izq: Variant = jugador.get("camara_limite_izquierdo")
	var sup: Variant = jugador.get("camara_limite_superior")
	var der: Variant = jugador.get("camara_limite_derecho")
	var inf: Variant = jugador.get("camara_limite_inferior")
	if typeof(izq) != TYPE_INT or typeof(sup) != TYPE_INT \
			or typeof(der) != TYPE_INT or typeof(inf) != TYPE_INT:
		return Rect2()
	return Rect2(float(izq), float(sup), float(der - izq), float(inf - sup))


## true si pos es finita y está dentro de los límites del nivel (con margen).
func _posicion_valida(jugador: Node, pos: Vector2) -> bool:
	if not (is_finite(pos.x) and is_finite(pos.y)):
		return false
	var limites := _limites_nivel(jugador)
	if limites.size == Vector2.ZERO:
		return true
	return limites.grow(128.0).has_point(pos)


func _autoguardar() -> void:
	if get_tree().paused or es_pantalla_menu():
		return
	var escena := get_tree().current_scene
	if escena == null:
		return
	var jugador := escena.get_node_or_null("Jugador")
	if jugador is CharacterBody2D and (jugador as CharacterBody2D).is_on_floor():
		guardar_partida()


func _notification(que: int) -> void:
	if que == NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree() and not es_pantalla_menu():
		guardar_partida()


func guardar_partida() -> void:
	if es_prueba_h0():
		return
	if _iniciando or _restaurando:
		return
	if not _en_transicion:
		if es_pantalla_menu():
			return
		var escena := get_tree().current_scene
		if escena != null and not escena.scene_file_path.is_empty():
			var ruta := escena.scene_file_path
			if ruta in ESCENAS_MENU:
				return
			if ruta in ESCENAS_NO_REANUDABLES:
				# Cinemática final: "Continuar" debe llevar al pueblo, no repetirla.
				escena_guardada = ESCENA_INICIAL
				pos_guardada = Vector2.ZERO
				hay_pos_guardada = false
			else:
				escena_guardada = ruta
				var jugador := escena.get_node_or_null("Jugador")
				if jugador is Node2D and _posicion_valida(jugador, (jugador as Node2D).global_position):
					pos_guardada = (jugador as Node2D).global_position
					hay_pos_guardada = true
				else:
					# Sin jugador o fuera de límites (p. ej. en el globo): no se guarda posición.
					hay_pos_guardada = false

	if escena_guardada in ESCENAS_NO_REANUDABLES:
		escena_guardada = ESCENA_INICIAL
		pos_guardada = Vector2.ZERO
		hay_pos_guardada = false

	var cfg := ConfigFile.new()
	cfg.set_value("meta", "version", FORMATO_GUARDADO)
	for nombre in _tipos_guardables:
		cfg.set_value("progreso", nombre, get(nombre))
	cfg.set_value("progreso", "__escena", escena_guardada)
	cfg.set_value("progreso", "__pos_x", pos_guardada.x)
	cfg.set_value("progreso", "__pos_y", pos_guardada.y)
	cfg.set_value("progreso", "__hay_pos", hay_pos_guardada)
	cfg.set_value("vestuario", "desbloqueado", vestuario_desbloqueado.duplicate(true))
	cfg.set_value("vestuario", "equipado", vestuario_equipado.duplicate(true))

	# Se escribe primero a un temporal para no dejar un archivo a medias si el juego se cierra a mitad.
	if cfg.save(RUTA_GUARDADO_TMP) != OK:
		push_warning("GameState: no se pudo escribir %s" % RUTA_GUARDADO_TMP)
		return
	if FileAccess.file_exists(RUTA_GUARDADO):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RUTA_GUARDADO))
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(RUTA_GUARDADO_TMP),
			ProjectSettings.globalize_path(RUTA_GUARDADO)) != OK:
		if cfg.save(RUTA_GUARDADO) != OK:
			push_warning("GameState: no se pudo escribir %s" % RUTA_GUARDADO)
			return
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RUTA_GUARDADO_TMP))
	_guardado_valido = true
	partida_guardada.emit()


## Carga user://partida.cfg de forma defensiva: partidas corruptas, incompletas o antiguas
## nunca dejan tipos inválidos; lo que falta o no es válido queda en su valor inicial.
func cargar_partida() -> bool:
	if es_prueba_h0():
		return false
	var ruta := RUTA_GUARDADO
	if not FileAccess.file_exists(ruta):
		if not FileAccess.file_exists(RUTA_GUARDADO_TMP):
			return false
		ruta = RUTA_GUARDADO_TMP  # el cierre ocurrió entre borrar y renombrar
	var cfg := ConfigFile.new()
	if cfg.load(ruta) != OK or not cfg.has_section("progreso"):
		push_warning("GameState: partida ilegible o corrupta; se ignora y se empieza de cero.")
		_guardado_valido = false
		return false

	reiniciar_estado(false)
	for clave in cfg.get_section_keys("progreso"):
		_aplicar_valor_guardado(str(clave), cfg.get_value("progreso", clave, null))
	_cargar_escena_y_posicion(cfg)
	_cargar_vestuario(cfg)
	_normalizar_estado()
	_guardado_valido = true
	return true


## Asigna una variable de progreso solo si existe, es guardable y el tipo es coherente.
func _aplicar_valor_guardado(clave: String, valor: Variant) -> void:
	if not _tipos_guardables.has(clave):
		return  # clave desconocida (versión antigua/futura) o reservada (__*)
	var tipo: int = _tipos_guardables[clave]
	var tipo_valor := typeof(valor)
	var limpio: Variant = null
	var valido := false
	match tipo:
		TYPE_BOOL:
			if tipo_valor == TYPE_BOOL:
				limpio = valor
				valido = true
			elif tipo_valor == TYPE_INT and (int(valor) == 0 or int(valor) == 1):
				limpio = int(valor) == 1
				valido = true
		TYPE_INT:
			if tipo_valor == TYPE_INT:
				limpio = int(valor)
				valido = true
			elif tipo_valor == TYPE_FLOAT and is_finite(float(valor)):
				limpio = int(float(valor))
				valido = true
			if valido:
				limpio = clampi(int(limpio), 0, int(MAXIMOS.get(clave, 1000000)))
		TYPE_STRING:
			if tipo_valor == TYPE_STRING or tipo_valor == TYPE_STRING_NAME:
				limpio = String(valor)
				valido = true
	if valido:
		set(clave, limpio)


func _cargar_escena_y_posicion(cfg: ConfigFile) -> void:
	var escena_raw: Variant = cfg.get_value("progreso", "__escena",
			cfg.get_value("progreso", "escena_guardada", ""))  # "escena_guardada": formato v1
	escena_guardada = ""
	if typeof(escena_raw) == TYPE_STRING:
		var ruta: String = escena_raw
		if not ruta.is_empty() and not (ruta in ESCENAS_MENU) \
				and not (ruta in ESCENAS_NO_REANUDABLES) and ResourceLoader.exists(ruta):
			escena_guardada = ruta
	var px: Variant = cfg.get_value("progreso", "__pos_x", 0.0)
	var py: Variant = cfg.get_value("progreso", "__pos_y", 0.0)
	var hay: Variant = cfg.get_value("progreso", "__hay_pos", false)
	var nums_ok := (typeof(px) == TYPE_FLOAT or typeof(px) == TYPE_INT) \
			and (typeof(py) == TYPE_FLOAT or typeof(py) == TYPE_INT)
	if nums_ok and is_finite(float(px)) and is_finite(float(py)):
		pos_guardada = Vector2(float(px), float(py))
	else:
		pos_guardada = Vector2.ZERO
		nums_ok = false
	hay_pos_guardada = nums_ok and typeof(hay) == TYPE_BOOL and bool(hay) and not escena_guardada.is_empty()


func _cargar_vestuario(cfg: ConfigFile) -> void:
	if not cfg.has_section("vestuario"):
		return
	var desb: Variant = cfg.get_value("vestuario", "desbloqueado", {})
	if desb is Dictionary:
		for cat in vestuario_desbloqueado.keys():
			var lista: Variant = (desb as Dictionary).get(cat, null)
			if lista is Array:
				var limpia: Array = []
				for item in lista:
					if (typeof(item) == TYPE_STRING or typeof(item) == TYPE_STRING_NAME) \
							and not String(item).is_empty() and not limpia.has(String(item)):
						limpia.append(String(item))
				vestuario_desbloqueado[cat] = limpia
	var equip: Variant = cfg.get_value("vestuario", "equipado", {})
	if equip is Dictionary:
		for cat in vestuario_equipado.keys():
			var id_item: Variant = (equip as Dictionary).get(cat, "")
			if typeof(id_item) == TYPE_STRING or typeof(id_item) == TYPE_STRING_NAME:
				# Solo se equipa lo que de verdad está desbloqueado.
				if String(id_item).is_empty() or esta_desbloqueado(cat, String(id_item)):
					vestuario_equipado[cat] = String(id_item)


## Corrige incoherencias de partidas antiguas/incompletas (nunca quita progreso).
func _normalizar_estado() -> void:
	if vidas < 1:
		vidas = 3
	vidas = mini(vidas, 5)
	if leccion_doble_salto_completada:
		doble_salto_aprendido = true
	if leccion_patada_completada:
		patada_voladora_aprendida = true
	if leccion_grito_completada:
		grito_aprendido = true
	if leccion_hielo_completada:
		hielo_aprendido = true
	if mision_ali_completada:
		talisman_obtenido = true
	if boss_derrotado:
		juego_completado = true
	if genio_completado:
		lampara_obtenida = true
	if lampara_obtenida and not "lampara" in vestuario_desbloqueado["lampara"]:
		vestuario_desbloqueado["lampara"].append("lampara")
	if DESBLOQUEAR_TODO:
		cueva_abierta = true


## Guarda los valores por defecto de todas las variables de estado (los inicializadores del
## script) para que reiniciar_estado() restablezca el 100% sin listas manuales que se desfasen.
func _capturar_valores_iniciales() -> void:
	for dato in get_property_list():
		if (int(dato["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE) == 0:
			continue
		var nombre: String = dato["name"]
		if nombre.begins_with("_"):
			continue
		var tipo: int = dato["type"]
		if tipo == TYPE_DICTIONARY:
			_valores_iniciales[nombre] = (get(nombre) as Dictionary).duplicate(true)
		elif tipo in [TYPE_BOOL, TYPE_INT, TYPE_STRING, TYPE_VECTOR2]:
			_valores_iniciales[nombre] = get(nombre)
			if tipo != TYPE_VECTOR2 and not (nombre in NO_GUARDAR):
				_tipos_guardables[nombre] = tipo


func recoger_sello() -> void:
	if sellos_recogidos >= 3 or sellos_completados:
		return
	sellos_recogidos += 1
	mision_actualizada.emit()


func completar_sellos() -> void:
	if sellos_completados:
		return
	sellos_completados = true
	if vidas < 5:
		vidas += 1
		vidas_cambiadas.emit()
	mision_actualizada.emit()


func perder_vida() -> void:
	vidas = maxi(vidas - 1, 0)
	vidas_cambiadas.emit()


func reiniciar_vidas() -> void:
	vidas = 3
	vidas_cambiadas.emit()


func recoger_deseo() -> void:
	if deseos_recogidos >= 3 or genio_completado:
		return
	deseos_recogidos += 1
	mision_actualizada.emit()


func completar_genio() -> void:
	if genio_completado:
		return
	genio_completado = true
	lampara_obtenida = true
	if vidas < 5:
		vidas += 1
		vidas_cambiadas.emit()
	if not "lampara" in vestuario_desbloqueado["lampara"]:
		vestuario_desbloqueado["lampara"].append("lampara")
	vestuario_cambiado.emit()
	mision_actualizada.emit()


func borrar_guardado() -> void:
	escena_guardada = ""
	pos_guardada = Vector2.ZERO
	hay_pos_guardada = false
	_guardado_valido = false
	for ruta in [RUTA_GUARDADO, RUTA_GUARDADO_TMP]:
		if FileAccess.file_exists(ruta):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
	var gestor := GestorMisiones.obtener(get_tree())
	if gestor != null:
		gestor.reiniciar_misiones()


## Cambia de escena de forma segura. Devuelve true si se inició el cambio.
## - Ignora llamadas reentrantes/duplicadas (doble disparo de puerta o globo).
## - Comprueba que la escena de destino existe antes de cambiar.
## - punto_aparicion se limpia solo tras cargar la escena (ver _al_entrar_escena).
func ir_a_escena(ruta_escena: String, id_punto_aparicion: String = "") -> bool:
	if ruta_escena in ESCENAS_MENU:
		return ir_a_menu(ruta_escena)
	if not _puede_cambiar_escena():
		return false
	if ruta_escena.is_empty() or not ResourceLoader.exists(ruta_escena):
		push_warning("GameState.ir_a_escena: la escena no existe: '%s'" % ruta_escena)
		return false
	_marcar_cambio_escena()
	get_tree().paused = false
	dialogo_abierto = false
	punto_aparicion = id_punto_aparicion
	_en_transicion = true
	escena_guardada = ESCENA_INICIAL if ruta_escena in ESCENAS_NO_REANUDABLES else ruta_escena
	pos_guardada = Vector2.ZERO
	hay_pos_guardada = false
	guardar_partida()
	_en_transicion = false
	get_tree().call_deferred("change_scene_to_file", ruta_escena)
	return true


## Se ejecuta una vez por cada escena nueva (cambio de escena o reload_current_scene).
func _al_entrar_escena() -> void:
	_cambiando_escena = false
	# Un diálogo/cinemática de la escena anterior no debe bloquear al jugador en la nueva
	# (p. ej. morir hablando con un NPC y recargar).
	dialogo_abierto = false
	_pos_segura_valida = false
	_rescates.clear()
	# El jugador consume punto_aparicion en su _ready; unos frames después se descarta
	# por si la escena no tenía jugador o el marcador no existía (nunca queda sucio).
	_frames_limpieza = 3


func _process(delta: float) -> void:
	if es_prueba_h0():
		return
	var escena := get_tree().current_scene
	if escena == null:
		return
	var id_escena := escena.get_instance_id()
	if id_escena != _id_escena_vigilada:
		_id_escena_vigilada = id_escena
		_al_entrar_escena()
	if _frames_limpieza > 0:
		_frames_limpieza -= 1
		if _frames_limpieza == 0:
			punto_aparicion = ""
	_vigilar_jugador(delta)


## Red de seguridad anti-softlock: si el jugador cae muy por debajo del nivel (o sale lejos
## por los lados) se le devuelve al último suelo seguro; si no hay, se recarga la escena.
func _vigilar_jugador(delta: float) -> void:
	_t_vigilancia += delta
	if _t_vigilancia < 0.25:
		return
	_t_vigilancia = 0.0
	if get_tree().paused or _cambiando_escena or _restaurando or es_pantalla_menu():
		return
	var nodo := get_tree().get_first_node_in_group("jugador")
	if not (nodo is CharacterBody2D):
		return
	var jugador := nodo as CharacterBody2D
	if not jugador.is_physics_processing():
		return  # lo controla una animación (globo, cinemática)
	var pos := jugador.global_position
	var roto := not (is_finite(pos.x) and is_finite(pos.y))
	if not roto:
		var limites := _limites_nivel(jugador)
		if limites.size != Vector2.ZERO:
			roto = pos.y > limites.end.y + MARGEN_VACIO \
					or pos.x < limites.position.x - MARGEN_VACIO \
					or pos.x > limites.end.x + MARGEN_VACIO
	if not roto:
		if jugador.is_on_floor() and _posicion_valida(jugador, pos):
			_pos_segura = pos
			_pos_segura_valida = true
		return
	_rescatar_jugador(jugador)


func _rescatar_jugador(jugador: CharacterBody2D) -> void:
	var ahora := Time.get_ticks_msec()
	_rescates = _rescates.filter(func(t: int) -> bool: return ahora - t < 10000)
	_rescates.append(ahora)
	if _pos_segura_valida and _rescates.size() <= 2:
		push_warning("GameState: jugador fuera de límites; devuelto al último suelo seguro.")
		jugador.global_position = _pos_segura + Vector2(0, -4)
		jugador.velocity = Vector2.ZERO
	else:
		push_warning("GameState: jugador fuera de límites sin suelo seguro; se recarga la escena.")
		_rescates.clear()
		punto_aparicion = ""
		get_tree().reload_current_scene()


func registrar_charla_npc() -> void:
	if not hablo_con_npc:
		hablo_con_npc = true
		mision_actualizada.emit()


func recoger_estrella() -> void:
	if not estrella_recogida:
		estrella_recogida = true
		mision_actualizada.emit()


func completar_mision() -> void:
	if not mision_completada:
		mision_completada = true
		desbloquear_prenda("sombrero", "corona")
		desbloquear_prenda("camisa", "rayas")
		mision_actualizada.emit()


func registrar_charla_quesito() -> void:
	if not hablo_con_quesito:
		hablo_con_quesito = true
		mision_actualizada.emit()


func marcar_rayo_en_caja() -> void:
	if not rayo_en_caja:
		rayo_en_caja = true
		mision_actualizada.emit()


func completar_mision_quesito() -> void:
	if not mision_quesito_completada:
		mision_quesito_completada = true
		desbloquear_prenda("sombrero", "helice")
		desbloquear_prenda("gafas", "estrella")
		mision_actualizada.emit()


func desbloquear_prenda(categoria: String, id_item: String) -> void:
	if not vestuario_desbloqueado.has(categoria):
		vestuario_desbloqueado[categoria] = []
	var lista: Array = vestuario_desbloqueado[categoria]
	if not lista.has(id_item):
		lista.append(id_item)
		vestuario_cambiado.emit()
		guardar_partida()


func desbloquear_accesorio(categoria: String, id_item: String) -> void:
	desbloquear_prenda(categoria, id_item)


func esta_desbloqueado(categoria: String, id_item: String) -> bool:
	if id_item.is_empty():
		return true
	if not vestuario_desbloqueado.has(categoria):
		return false
	return (vestuario_desbloqueado[categoria] as Array).has(id_item)


func equipar_accesorio(categoria: String, id_item: String) -> void:
	if not esta_desbloqueado(categoria, id_item):
		return
	if vestuario_equipado.get(categoria, "") == id_item:
		vestuario_equipado[categoria] = ""
	else:
		vestuario_equipado[categoria] = id_item
		if categoria == "lampara":
			objeto_mano_sacado = true
	vestuario_cambiado.emit()


func alternar_objeto_mano() -> bool:
	if obtener_equipado("lampara").is_empty():
		return false
	objeto_mano_sacado = not objeto_mano_sacado
	vestuario_cambiado.emit()
	return objeto_mano_sacado


func obtener_equipado(categoria: String) -> String:
	return str(vestuario_equipado.get(categoria, ""))


func sumar_pieza_brillante() -> void:
	if piezas_brillantes < TOTAL_PIEZAS:
		piezas_brillantes += 1
		mision_actualizada.emit()


## Las recompensas extra (Alemania/Londres) suman piezas, pero nunca por encima del total
## (evita "16/4" en el HUD y en el mapa).
func _sumar_piezas(cantidad: int) -> void:
	piezas_brillantes = mini(piezas_brillantes + cantidad, TOTAL_PIEZAS)


func marcar_reloj_inglaterra() -> void:
	if not reloj_inglaterra_listo:
		reloj_inglaterra_listo = true
		mision_actualizada.emit()


func registrar_charla_alcalde() -> void:
	if not hablo_con_alcalde:
		hablo_con_alcalde = true
		mision_actualizada.emit()


func recoger_carta_tejados() -> void:
	if not carta_tejados_recogida:
		carta_tejados_recogida = true
		mision_actualizada.emit()


func completar_vecino1() -> void:
	if not vecino1_completado:
		vecino1_completado = true
		desbloquear_prenda("gafas", "sol")
		mision_actualizada.emit()


func completar_vecino2() -> void:
	if not vecino2_completado:
		vecino2_completado = true
		desbloquear_prenda("corbata", "corbata")
		desbloquear_prenda("guantes", "blancos")
		mision_actualizada.emit()


func recoger_pieza_austria() -> void:
	if not pieza_austria_recogida:
		pieza_austria_recogida = true
		sumar_pieza_brillante()


func registrar_charla_vaca() -> void:
	if not hablo_con_vaca:
		hablo_con_vaca = true
		mision_actualizada.emit()


func recoger_flor_vaca() -> void:
	if not flor_vaca_recogida:
		flor_vaca_recogida = true
		mision_actualizada.emit()


func completar_vaca() -> void:
	if not vaca_completada:
		vaca_completada = true
		desbloquear_prenda("sombrero", "tiroles")
		mision_actualizada.emit()


func recoger_pieza_selva() -> void:
	if not pieza_selva_recogida:
		pieza_selva_recogida = true
		sumar_pieza_brillante()


func registrar_charla_enanito() -> void:
	if not hablo_con_enanito:
		hablo_con_enanito = true
		mision_actualizada.emit()


func recoger_bellota() -> void:
	if not bellota_recogida:
		bellota_recogida = true
		mision_actualizada.emit()


func completar_enanito() -> void:
	if not enanito_completado:
		enanito_completado = true
		desbloquear_prenda("camisa", "rayas")
		desbloquear_prenda("sombrero", "copa")
		mision_actualizada.emit()


func recoger_pieza_inglaterra() -> void:
	if not pieza_inglaterra_recogida:
		pieza_inglaterra_recogida = true
		sumar_pieza_brillante()


func registrar_charla_ingles() -> void:
	if not hablo_con_ingles:
		hablo_con_ingles = true
		mision_actualizada.emit()


func marcar_oveja_en_redil() -> void:
	if not oveja_en_redil:
		oveja_en_redil = true
		mision_actualizada.emit()


func completar_ingles() -> void:
	if not ingles_completado:
		ingles_completado = true
		desbloquear_prenda("sombrero", "bombin")
		desbloquear_prenda("guantes", "blancos")
		mision_actualizada.emit()


func registrar_corgi_rescatado() -> void:
	if corgis_rescatados < 3:
		corgis_rescatados += 1
		mision_actualizada.emit()


func completar_mision_reina() -> void:
	if not mision_reina_completada:
		mision_reina_completada = true
		_sumar_piezas(2)
		desbloquear_prenda("sombrero", "corona_real")
		mision_actualizada.emit()


func recoger_patata_dorada() -> void:
	if not patata_dorada_recogida:
		patata_dorada_recogida = true
		mision_actualizada.emit()


func completar_mision_cocinero() -> void:
	if not mision_cocinero_completada:
		mision_cocinero_completada = true
		_sumar_piezas(2)
		desbloquear_prenda("gafas", "monoculo")
		mision_actualizada.emit()


func registrar_risa_guardia() -> void:
	if not guardia_reido:
		guardia_reido = true
		_sumar_piezas(3)
		mision_actualizada.emit()


func recoger_ingrediente_panadero() -> void:
	if ingredientes_panadero < 3:
		ingredientes_panadero += 1
		mision_actualizada.emit()


func completar_mision_panadero() -> void:
	if not mision_panadero_completada:
		mision_panadero_completada = true
		_sumar_piezas(2)
		desbloquear_prenda("sombrero", "sombrero_tiroles")
		mision_actualizada.emit()


func registrar_relojero_despertado() -> void:
	if not relojero_despertado:
		relojero_despertado = true
		_sumar_piezas(3)
		mision_actualizada.emit()


func recoger_pieza_japon() -> void:
	if not pieza_japon_recogida:
		pieza_japon_recogida = true
		sumar_pieza_brillante()


func registrar_charla_mono() -> void:
	if not hablo_con_mono:
		hablo_con_mono = true
		mision_actualizada.emit()


func recoger_onigiri() -> void:
	if not onigiri_recogido:
		onigiri_recogido = true
		mision_actualizada.emit()


func completar_mono() -> void:
	if not mono_completado:
		mono_completado = true
		desbloquear_prenda("sombrero", "ninja")
		desbloquear_prenda("gafas", "estrella")
		mision_actualizada.emit()


func registrar_charla_maestro() -> void:
	if not hablo_con_maestro:
		hablo_con_maestro = true
		mision_actualizada.emit()


func romper_tablon() -> void:
	if tablones_rotos >= TABLONES_MISION:
		return
	tablones_rotos += 1
	mision_actualizada.emit()
	if tablones_rotos >= TABLONES_MISION and not leccion_doble_salto_completada:
		# La lección se sella al volver a hablar con el maestro.
		pass


func golpear_diana() -> void:
	if dianas_golpeadas >= DIANAS_MISION:
		return
	dianas_golpeadas += 1
	mision_actualizada.emit()


func completar_leccion_doble_salto() -> void:
	if leccion_doble_salto_completada:
		return
	leccion_doble_salto_completada = true
	doble_salto_aprendido = true
	mision_actualizada.emit()


func completar_leccion_patada_voladora() -> void:
	if leccion_patada_completada:
		return
	leccion_patada_completada = true
	patada_voladora_aprendida = true
	mision_actualizada.emit()


func registrar_charla_lama() -> void:
	if not hablo_con_lama:
		hablo_con_lama = true
		mision_actualizada.emit()


func romper_roca() -> void:
	if rocas_rotas >= ROCAS_MISION:
		return
	rocas_rotas += 1
	mision_actualizada.emit()


func aprender_grito() -> void:
	if grito_aprendido:
		return
	grito_aprendido = true
	mision_actualizada.emit()


func aprender_hielo() -> void:
	if hielo_aprendido:
		return
	hielo_aprendido = true
	mision_actualizada.emit()


func completar_leccion_grito() -> void:
	if leccion_grito_completada:
		return
	leccion_grito_completada = true
	grito_aprendido = true
	mision_actualizada.emit()


func congelar_yeti() -> void:
	if yetis_congelados >= YETIS_MISION:
		return
	yetis_congelados += 1
	mision_actualizada.emit()


func completar_leccion_hielo() -> void:
	if leccion_hielo_completada:
		return
	leccion_hielo_completada = true
	hielo_aprendido = true
	mision_actualizada.emit()


func registrar_charla_ali() -> void:
	if not hablo_con_ali:
		hablo_con_ali = true
		mision_actualizada.emit()


func abrir_cueva() -> void:
	if not cueva_abierta:
		cueva_abierta = true
		mision_actualizada.emit()


func recoger_tesoro() -> void:
	if not tesoro_recogido:
		tesoro_recogido = true
		mision_actualizada.emit()


func completar_mision_ali() -> void:
	talisman_obtenido = true
	if mision_ali_completada:
		return
	mision_ali_completada = true
	mision_actualizada.emit()


func derrotar_boss() -> void:
	if not boss_derrotado:
		boss_derrotado = true
		juego_completado = true
		desbloquear_prenda("sombrero", "corona")
		mision_actualizada.emit()


## Restablece el 100% del estado en memoria (progreso, contadores, banderas, vestuario,
## escena/posición guardadas, punto de aparición...) a los valores iniciales del script.
## No toca el archivo en disco: para eso está borrar_guardado().
func reiniciar_estado(emitir: bool = true) -> void:
	for nombre in _valores_iniciales:
		var inicial: Variant = _valores_iniciales[nombre]
		if inicial is Dictionary:
			var actual: Dictionary = get(nombre)
			actual.clear()
			actual.merge((inicial as Dictionary).duplicate(true))
		else:
			set(nombre, inicial)
	if DESBLOQUEAR_TODO:
		cueva_abierta = true
	if emitir:
		vestuario_cambiado.emit()
		vidas_cambiadas.emit()
		mision_actualizada.emit()
