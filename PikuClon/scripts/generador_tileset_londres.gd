@tool
class_name GeneradorTilesetLondres
extends RefCounted
## Genera el TileSet 2D exclusivo de Londres usando el atlas vectorial .svg
## de alta resolución (128x128 por tile, escalado a 0.5 en TileMapLayer para
## obtener 64x64 px en el mundo con bordes totalmente suaves).

const TAM_TILE := 128
const RUTA_TILESET := "res://recursos/tileset_londres.tres"
const RUTA_ATLAS_SVG := "res://assets/londres/tileset_londres_atlas.svg"

const TILE_ADOQUIN := Vector2i(0, 0)      # '=' Adoquín victoriano redondeado
const TILE_LADRILLO_OSC := Vector2i(1, 0) # '#' Ladrillo londinense oscuro
const TILE_METRO := Vector2i(2, 0)        # 'M' Azulejo blanco/azul del Metro
const TILE_HIERRO := Vector2i(3, 0)       # 'H' Hierro forjado ornamental
const TILE_PIZARRA := Vector2i(4, 0)      # 'T' Tejado de pizarra redondeado
const TILE_VIGA := Vector2i(5, 0)         # '-' Viga victoriana atravesable (one-way)
const TILE_FONDO_METRO := Vector2i(6, 0)  # 'C' Fondo de túnel con arcos

const NUM_TILES := 7


static func crear_tileset() -> TileSet:
	var tex := ResourceLoader.load(RUTA_ATLAS_SVG) as Texture2D
	if tex == null:
		push_error("GeneradorTilesetLondres: No se pudo cargar %s" % RUTA_ATLAS_SVG)
		return null

	var ts := TileSet.new()
	ts.tile_size = Vector2i(TAM_TILE, TAM_TILE)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)

	var atlas := TileSetAtlasSource.new()
	atlas.texture = tex
	atlas.texture_region_size = Vector2i(TAM_TILE, TAM_TILE)
	ts.add_source(atlas, 0)

	var mitad := float(TAM_TILE) * 0.5
	var poly_solido := PackedVector2Array([
		Vector2(-mitad, -mitad),
		Vector2(mitad, -mitad),
		Vector2(mitad, mitad),
		Vector2(-mitad, mitad),
	])
	var poly_viga := PackedVector2Array([
		Vector2(-mitad, -mitad),
		Vector2(mitad, -mitad),
		Vector2(mitad, -mitad + 38.0),
		Vector2(-mitad, -mitad + 38.0),
	])

	for i in range(NUM_TILES):
		var coords := Vector2i(i, 0)
		atlas.create_tile(coords)
		var datos := atlas.get_tile_data(coords, 0)

		if coords == TILE_FONDO_METRO:
			continue

		datos.add_collision_polygon(0)
		if coords == TILE_VIGA:
			datos.set_collision_polygon_points(0, 0, poly_viga)
			datos.set_collision_polygon_one_way(0, 0, true)
			datos.set_collision_polygon_one_way_margin(0, 0, 8.0)
		else:
			datos.set_collision_polygon_points(0, 0, poly_solido)

	return ts


static func generar_y_guardar(ruta: String = RUTA_TILESET) -> TileSet:
	var ts := crear_tileset()
	if ts == null:
		return null
	var err := ResourceSaver.save(ts, ruta)
	if err != OK:
		push_error("GeneradorTilesetLondres: No se pudo guardar en %s (error %d)" % [ruta, err])
	return ts
