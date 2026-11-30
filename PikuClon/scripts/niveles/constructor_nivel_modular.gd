class_name ConstructorNivelModular
extends Node2D
## Raíz modular para nuevos niveles construidos con TileMapLayer moderno.
## Configura el TileSet, genera suelo inicial si está vacío, calcula límites
## automáticos de cámara y aplica el bioma visual.

@export var nombre_zona: String = "Zona Modular"
@export_enum("Pueblo", "Tíbet", "Arabia", "Cueva", "Bosque") var nombre_bioma: String = "Pueblo"
@export var bioma_visual: BiomaVisualData
@export var capa_terreno_path: NodePath
@export var margen_camara: Vector2i = Vector2i(64, 64)
@export var construir_ejemplo_si_vacio: bool = true

var _capa_terreno: TileMapLayer


func _ready() -> void:
	GameState.zona_actual = nombre_zona
	GameState.mision_actualizada.emit()

	_capa_terreno = _resolver_capa_terreno()
	if _capa_terreno != null:
		GeneradorTileSetPiku.configurar_capa(_capa_terreno, nombre_bioma)
		if construir_ejemplo_si_vacio and _capa_terreno.get_used_cells().is_empty():
			_construir_terreno_ejemplo(_capa_terreno)
		call_deferred("_ajustar_camara_jugador")

	var atm := AtmosferaBioma.asegurar(get_tree())
	if atm != null and bioma_visual != null:
		atm.call_deferred("aplicar_bioma", bioma_visual)


func _resolver_capa_terreno() -> TileMapLayer:
	if not capa_terreno_path.is_empty():
		var nodo := get_node_or_null(capa_terreno_path)
		if nodo is TileMapLayer:
			return nodo as TileMapLayer
	for hijo in get_children():
		if hijo is TileMapLayer:
			return hijo as TileMapLayer
	var nueva := TileMapLayer.new()
	nueva.name = "TerrenoTiles"
	add_child(nueva)
	return nueva


func _construir_terreno_ejemplo(capa: TileMapLayer) -> void:
	# Suelo horizontal principal (y = 9..10 -> y = 576..704 px)
	for x in range(0, 28):
		capa.set_cell(Vector2i(x, 9), 0, Vector2i(0, 0))
		capa.set_cell(Vector2i(x, 10), 0, Vector2i(1, 0))
	# Muros laterales
	for y in range(2, 9):
		capa.set_cell(Vector2i(0, y), 0, Vector2i(2, 0))
		capa.set_cell(Vector2i(27, y), 0, Vector2i(2, 0))
	# Escalón de roca y plataformas unidireccionales
	for x in range(11, 15):
		capa.set_cell(Vector2i(x, 7), 0, Vector2i(2, 0))
	for x in range(6, 10):
		capa.set_cell(Vector2i(x, 6), 0, Vector2i(3, 0))
	for x in range(17, 21):
		capa.set_cell(Vector2i(x, 5), 0, Vector2i(3, 0))


func _ajustar_camara_jugador() -> void:
	if _capa_terreno == null or _capa_terreno.tile_set == null:
		return
	var usado := _capa_terreno.get_used_rect()
	if not usado.has_area():
		return
	var tam_tile := _capa_terreno.tile_set.tile_size
	var min_px := usado.position * tam_tile - margen_camara
	var max_px := usado.end * tam_tile + margen_camara

	var jugador := get_tree().get_first_node_in_group("jugador")
	if jugador == null:
		return
	var camara := jugador.get_node_or_null("Camera2D") as Camera2D
	if camara == null:
		return
	camara.limit_left = min_px.x
	camara.limit_top = mini(0, min_px.y)
	camara.limit_right = maxi(1152, max_px.x)
	camara.limit_bottom = maxi(648, max_px.y)
