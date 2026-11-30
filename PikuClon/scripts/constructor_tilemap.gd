@tool
class_name ConstructorTilemap
extends Node2D
## Constructor modular de niveles por texto ASCII (@tool).
## Pinta tiles en CapaFondo (z_index = -2) y CapaTerreno (z_index = 0)
## usando res://recursos/tileset_piku.tres.

const GeneradorTilesetScript := preload("res://scripts/generador_tileset.gd")

const MAPA_TERRENO := {
	"=": GeneradorTilesetScript.TILE_HIERBA,
	"#": GeneradorTilesetScript.TILE_TIERRA,
	"S": GeneradorTilesetScript.TILE_PIEDRA,
	"M": GeneradorTilesetScript.TILE_MADERA,
	"H": Vector2i(3, 0),
	"L": GeneradorTilesetScript.TILE_LADRILLO,
	"T": Vector2i(4, 0),
	"-": GeneradorTilesetScript.TILE_PLATAFORMA,
}

const MAPA_FONDO := {
	"C": GeneradorTilesetScript.TILE_FONDO_CUEVA,
}

@export_multiline var mapa_ascii: String = ""
@export var regenerar_mapa: bool = false:
	set(valor):
		regenerar_mapa = valor
		if valor:
			if is_inside_tree():
				construir_desde_ascii()
			regenerar_mapa = false
			notify_property_list_changed()


func _ready() -> void:
	var capas := _asegurar_capas()
	var capa_terreno: TileMapLayer = capas["terreno"]
	if not Engine.is_editor_hint() and capa_terreno.get_used_cells().is_empty():
		construir_desde_ascii()


func construir_desde_ascii() -> void:
	var capas := _asegurar_capas()
	var capa_fondo: TileMapLayer = capas["fondo"]
	var capa_terreno: TileMapLayer = capas["terreno"]

	capa_fondo.clear()
	capa_terreno.clear()

	if mapa_ascii.is_empty():
		return

	var es_londres := capa_terreno.tile_set != null \
			and capa_terreno.tile_set.resource_path.ends_with("tileset_londres.tres")

	var lineas := mapa_ascii.replace("\r\n", "\n").split("\n")
	for y in range(lineas.size()):
		var linea := lineas[y]
		for x in range(linea.length()):
			var ch := linea.substr(x, 1)
			var celda := Vector2i(x, y)
			if MAPA_FONDO.has(ch):
				capa_fondo.set_cell(celda, 0, MAPA_FONDO[ch])
			elif MAPA_TERRENO.has(ch):
				var coords: Vector2i = Vector2i(2, 0) if (es_londres and ch == "M") else MAPA_TERRENO[ch]
				capa_terreno.set_cell(celda, 0, coords)


func _asegurar_capas() -> Dictionary:
	var ts: TileSet = GeneradorTilesetScript.obtener_o_crear()

	var capa_fondo := get_node_or_null("CapaFondo") as TileMapLayer
	if capa_fondo == null:
		capa_fondo = TileMapLayer.new()
		capa_fondo.name = "CapaFondo"
		add_child(capa_fondo)
		if Engine.is_editor_hint() and owner != null:
			capa_fondo.owner = owner
	capa_fondo.z_index = -2
	if capa_fondo.tile_set == null:
		capa_fondo.tile_set = ts

	var capa_terreno := get_node_or_null("CapaTerreno") as TileMapLayer
	if capa_terreno == null:
		capa_terreno = TileMapLayer.new()
		capa_terreno.name = "CapaTerreno"
		add_child(capa_terreno)
		if Engine.is_editor_hint() and owner != null:
			capa_terreno.owner = owner
	capa_terreno.z_index = 0
	if capa_terreno.tile_set == null:
		capa_terreno.tile_set = ts

	return {
		"fondo": capa_fondo,
		"terreno": capa_terreno,
	}
