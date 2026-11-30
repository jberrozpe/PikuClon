class_name GeneradorTileSetPiku
extends RefCounted
## Genera un TileSet 2D moderno (para TileMapLayer) con física, plataformas
## unidireccionales y paleta oficial estilo Pikuniku según el bioma.

const TAM_TILE := 64

const PALETAS := {
	"Pueblo": { "top": Color("8CBE5E"), "base": Color("8C5A32"), "roca": Color("59955B"), "plat": Color("F4A261") },
	"Tíbet": { "top": Color("F7FDFD"), "base": Color("74DFE2"), "roca": Color("5C7A83"), "plat": Color("98C1D9") },
	"Arabia": { "top": Color("FAC262"), "base": Color("F4A450"), "roca": Color("D77746"), "plat": Color("FFD166") },
	"Cueva": { "top": Color("622E15"), "base": Color("3E1D0E"), "roca": Color("8C5A32"), "plat": Color("E9A825") },
	"Bosque": { "top": Color("588157"), "base": Color("2E6040"), "roca": Color("1F4327"), "plat": Color("9BB391") },
}


static func configurar_capa(capa: TileMapLayer, nombre_bioma: String = "Pueblo") -> void:
	if capa == null:
		return
	if capa.tile_set == null:
		capa.tile_set = crear_tileset_bioma(nombre_bioma)


static func crear_tileset_bioma(nombre_bioma: String = "Pueblo") -> TileSet:
	var paleta: Dictionary = PALETAS.get(nombre_bioma, PALETAS["Pueblo"])
	var img := _generar_atlas_imagen(paleta)
	var tex := ImageTexture.create_from_image(img)

	var ts := TileSet.new()
	ts.tile_size = Vector2i(TAM_TILE, TAM_TILE)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)

	var atlas := TileSetAtlasSource.new()
	atlas.texture = tex
	atlas.texture_region_size = Vector2i(TAM_TILE, TAM_TILE)
	ts.add_source(atlas, 0)

	var cuadro_completo := PackedVector2Array([
		Vector2(-32, -32), Vector2(32, -32), Vector2(32, 32), Vector2(-32, 32),
	])
	var cuadro_plataforma := PackedVector2Array([
		Vector2(-32, -32), Vector2(32, -32), Vector2(32, -10), Vector2(-32, -10),
	])

	for i in range(4):
		var coords := Vector2i(i, 0)
		atlas.create_tile(coords)
		var datos := atlas.get_tile_data(coords, 0)
		datos.add_collision_polygon(0)
		if i == 3:
			datos.set_collision_polygon_points(0, 0, cuadro_plataforma)
			datos.set_collision_polygon_one_way(0, 0, true)
			datos.set_collision_polygon_one_way_margin(0, 0, 4.0)
		else:
			datos.set_collision_polygon_points(0, 0, cuadro_completo)

	return ts


static func _generar_atlas_imagen(paleta: Dictionary) -> Image:
	var img := Image.create(TAM_TILE * 4, TAM_TILE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var tinta := Color("1D1E26")
	var col_top: Color = paleta["top"]
	var col_base: Color = paleta["base"]
	var col_roca: Color = paleta["roca"]
	var col_plat: Color = paleta["plat"]

	# Tile (0, 0): Superficie con banda superior y borde de tinta
	img.fill_rect(Rect2i(0, 0, TAM_TILE, TAM_TILE), col_base)
	img.fill_rect(Rect2i(0, 0, TAM_TILE, 16), col_top)
	img.fill_rect(Rect2i(0, 16, TAM_TILE, 2), tinta)

	# Tile (1, 0): Relleno sólido de terreno
	img.fill_rect(Rect2i(TAM_TILE, 0, TAM_TILE, TAM_TILE), col_base)

	# Tile (2, 0): Bloque de roca / muro plano
	img.fill_rect(Rect2i(TAM_TILE * 2, 0, TAM_TILE, TAM_TILE), col_roca)
	img.fill_rect(Rect2i(TAM_TILE * 2 + 8, 8, TAM_TILE - 16, 10), col_roca.lightened(0.18))
	img.fill_rect(Rect2i(TAM_TILE * 2, 0, TAM_TILE, 3), tinta)

	# Tile (3, 0): Plataforma unidireccional superior
	img.fill_rect(Rect2i(TAM_TILE * 3, 0, TAM_TILE, 22), col_plat)
	img.fill_rect(Rect2i(TAM_TILE * 3, 0, TAM_TILE, 3), tinta)
	img.fill_rect(Rect2i(TAM_TILE * 3, 20, TAM_TILE, 2), tinta)

	return img
