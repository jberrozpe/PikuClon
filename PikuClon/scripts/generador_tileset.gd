@tool
class_name GeneradorTileset
extends RefCounted
## Genera un TileSet 2D de 64x64 px estilo Pikuniku (colores planos vibrantes,
## bordes limpios y estética geométrica coherente con decorar_terreno.gd).

const TAM_TILE := 64
const RUTA_TILESET := "res://recursos/tileset_piku.tres"

# Coordenadas dentro del atlas (fuente 0)
const TILE_HIERBA := Vector2i(0, 0)      # '=' Suelo superior con hierba (sólido)
const TILE_TIERRA := Vector2i(1, 0)      # '#' Tierra / relleno subterráneo (sólido)
const TILE_PIEDRA := Vector2i(2, 0)      # 'S' Piedra oscura de cueva (sólido)
const TILE_MADERA := Vector2i(3, 0)      # 'M' Madera / casa o torre (sólido)
const TILE_LADRILLO := Vector2i(4, 0)    # 'L' Ladrillo (sólido)
const TILE_PLATAFORMA := Vector2i(5, 0)  # '-' Plataforma atravesable (one-way)
const TILE_FONDO_CUEVA := Vector2i(6, 0) # 'C' Pared de fondo de cueva (sin colisión)

const NUM_TILES := 7


static func crear_tileset() -> TileSet:
	var img := _generar_atlas_imagen()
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

	var mitad := float(TAM_TILE) * 0.5
	var poly_solido := PackedVector2Array([
		Vector2(-mitad, -mitad),
		Vector2(mitad, -mitad),
		Vector2(mitad, mitad),
		Vector2(-mitad, mitad),
	])
	var poly_plataforma := PackedVector2Array([
		Vector2(-mitad, -mitad),
		Vector2(mitad, -mitad),
		Vector2(mitad, -mitad + 22.0),
		Vector2(-mitad, -mitad + 22.0),
	])

	for i in range(NUM_TILES):
		var coords := Vector2i(i, 0)
		atlas.create_tile(coords)
		var datos := atlas.get_tile_data(coords, 0)

		if coords == TILE_FONDO_CUEVA:
			# Pared de fondo de cueva: sin colisión
			continue

		datos.add_collision_polygon(0)
		if coords == TILE_PLATAFORMA:
			datos.set_collision_polygon_points(0, 0, poly_plataforma)
			datos.set_collision_polygon_one_way(0, 0, true)
			datos.set_collision_polygon_one_way_margin(0, 0, 4.0)
		else:
			datos.set_collision_polygon_points(0, 0, poly_solido)

	return ts


static func generar_y_guardar(ruta: String = RUTA_TILESET) -> TileSet:
	var ts := crear_tileset()
	var err := ResourceSaver.save(ts, ruta)
	if err != OK:
		push_error("GeneradorTileset: No se pudo guardar el TileSet en %s (error %d)" % [ruta, err])
	return ts


static func obtener_o_crear(ruta: String = RUTA_TILESET) -> TileSet:
	if ResourceLoader.exists(ruta):
		var cargado := ResourceLoader.load(ruta) as TileSet
		if cargado != null:
			return cargado
	return generar_y_guardar(ruta)


static func _generar_atlas_imagen() -> Image:
	var img := Image.create(TAM_TILE * NUM_TILES, TAM_TILE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var tinta := Color("1D1E26")

	# (0, 0) '=' Suelo superior con hierba (coherente con paleta "hierba" de decorar_terreno.gd)
	var ox := 0
	var tierra_base := Color("8C5A32")
	var tierra_oscura := Color("734725")
	var hierba_cuerpo := Color("6FBF4A")
	var hierba_brillo := Color("8FD96A")
	var hierba_borde := Color("2C5A22")
	img.fill_rect(Rect2i(ox, 0, TAM_TILE, TAM_TILE), tierra_base)
	img.fill_rect(Rect2i(ox + 8, 32, 16, 10), tierra_oscura)
	img.fill_rect(Rect2i(ox + 38, 42, 14, 10), tierra_oscura)
	img.fill_rect(Rect2i(ox, 0, TAM_TILE, 18), hierba_cuerpo)
	img.fill_rect(Rect2i(ox, 0, TAM_TILE, 6), hierba_brillo)
	img.fill_rect(Rect2i(ox, 0, TAM_TILE, 2), hierba_borde)
	img.fill_rect(Rect2i(ox, 18, TAM_TILE, 2), hierba_borde)

	# (1, 0) '#' Tierra / relleno subterráneo
	ox = TAM_TILE * 1
	var tierra_clara := Color("A16B3E")
	img.fill_rect(Rect2i(ox, 0, TAM_TILE, TAM_TILE), tierra_base)
	img.fill_rect(Rect2i(ox + 7, 10, 18, 12), tierra_oscura)
	img.fill_rect(Rect2i(ox + 37, 16, 16, 11), tierra_clara)
	img.fill_rect(Rect2i(ox + 13, 38, 20, 12), tierra_clara)
	img.fill_rect(Rect2i(ox + 42, 40, 14, 13), tierra_oscura)

	# (2, 0) 'S' Piedra oscura de cueva (coherente con paleta "piedra" de decorar_terreno.gd)
	ox = TAM_TILE * 2
	var piedra_cuerpo := Color("4E4859")
	var piedra_luz := Color("6B647A")
	var piedra_sombra := Color("363142")
	img.fill_rect(Rect2i(ox, 0, TAM_TILE, TAM_TILE), piedra_cuerpo)
	img.fill_rect(Rect2i(ox + 2, 2, TAM_TILE - 4, 8), piedra_luz)
	img.fill_rect(Rect2i(ox + 8, 18, 24, 16), piedra_sombra)
	img.fill_rect(Rect2i(ox + 37, 36, 18, 18), piedra_sombra)
	img.fill_rect(Rect2i(ox, 0, TAM_TILE, 2), tinta)
	img.fill_rect(Rect2i(ox, TAM_TILE - 2, TAM_TILE, 2), tinta)
	img.fill_rect(Rect2i(ox, 0, 2, TAM_TILE), tinta)
	img.fill_rect(Rect2i(ox + TAM_TILE - 2, 0, 2, TAM_TILE), tinta)

	# (3, 0) 'M' Madera / estructura de casa o torre
	ox = TAM_TILE * 3
	var madera_base := Color("C87D44")
	var madera_luz := Color("DDA06B")
	var madera_sombra := Color("9E5E2E")
	var madera_borde := Color("5E371B")
	img.fill_rect(Rect2i(ox, 0, TAM_TILE, TAM_TILE), madera_base)
	img.fill_rect(Rect2i(ox + 2, 4, TAM_TILE - 4, 6), madera_luz)
	img.fill_rect(Rect2i(ox + 2, 24, TAM_TILE - 4, 6), madera_luz)
	img.fill_rect(Rect2i(ox + 2, 45, TAM_TILE - 4, 6), madera_luz)
	img.fill_rect(Rect2i(ox, 20, TAM_TILE, 2), madera_borde)
	img.fill_rect(Rect2i(ox, 42, TAM_TILE, 2), madera_borde)
	img.fill_rect(Rect2i(ox + 30, 0, 2, 20), madera_sombra)
	img.fill_rect(Rect2i(ox + 14, 22, 2, 20), madera_sombra)
	img.fill_rect(Rect2i(ox + 46, 44, 2, 20), madera_sombra)
	img.fill_rect(Rect2i(ox, 0, TAM_TILE, 2), madera_borde)
	img.fill_rect(Rect2i(ox, TAM_TILE - 2, TAM_TILE, 2), madera_borde)

	# (4, 0) 'L' Ladrillo (útil para Inglaterra)
	ox = TAM_TILE * 4
	var ladrillo_base := Color("C95543")
	var ladrillo_luz := Color("DF705E")
	var mortero := Color("8A3529")
	var ladrillo_borde := Color("4A1E18")
	img.fill_rect(Rect2i(ox, 0, TAM_TILE, TAM_TILE), ladrillo_base)
	img.fill_rect(Rect2i(ox + 2, 3, 27, 5), ladrillo_luz)
	img.fill_rect(Rect2i(ox + 35, 3, 27, 5), ladrillo_luz)
	img.fill_rect(Rect2i(ox + 18, 24, 28, 5), ladrillo_luz)
	img.fill_rect(Rect2i(ox + 2, 45, 27, 5), ladrillo_luz)
	img.fill_rect(Rect2i(ox + 35, 45, 27, 5), ladrillo_luz)
	img.fill_rect(Rect2i(ox, 19, TAM_TILE, 2), mortero)
	img.fill_rect(Rect2i(ox, 40, TAM_TILE, 2), mortero)
	img.fill_rect(Rect2i(ox, 62, TAM_TILE, 2), ladrillo_borde)
	img.fill_rect(Rect2i(ox + 31, 0, 2, 19), mortero)
	img.fill_rect(Rect2i(ox + 15, 21, 2, 19), mortero)
	img.fill_rect(Rect2i(ox + 47, 21, 2, 19), mortero)
	img.fill_rect(Rect2i(ox + 31, 42, 2, 20), mortero)

	# (5, 0) '-' Plataforma atravesable desde abajo (one-way)
	ox = TAM_TILE * 5
	var plat_base := Color("F4A261")
	var plat_luz := Color("FFD166")
	var plat_sombra := Color("D17B38")
	img.fill_rect(Rect2i(ox, 0, TAM_TILE, 22), plat_base)
	img.fill_rect(Rect2i(ox, 2, TAM_TILE, 6), plat_luz)
	img.fill_rect(Rect2i(ox, 16, TAM_TILE, 4), plat_sombra)
	img.fill_rect(Rect2i(ox, 0, TAM_TILE, 2), tinta)
	img.fill_rect(Rect2i(ox, 20, TAM_TILE, 2), tinta)

	# (6, 0) 'C' Pared de fondo de cueva (sin colisión, más oscura)
	ox = TAM_TILE * 6
	var fondo_base := Color("2A2535")
	var fondo_oscuro := Color("201C29")
	var fondo_medio := Color("342E42")
	img.fill_rect(Rect2i(ox, 0, TAM_TILE, TAM_TILE), fondo_base)
	img.fill_rect(Rect2i(ox + 6, 8, 24, 18), fondo_oscuro)
	img.fill_rect(Rect2i(ox + 35, 13, 21, 16), fondo_medio)
	img.fill_rect(Rect2i(ox + 10, 38, 22, 18), fondo_medio)
	img.fill_rect(Rect2i(ox + 38, 40, 18, 16), fondo_oscuro)

	return img
