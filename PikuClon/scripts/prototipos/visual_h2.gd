extends Node2D
## Solo presentación. La flotación y recogida siguen en Objeto/Visual.
const ESTRELLA = preload("res://recursos/prototipos/h2/estrella.png")
const MARGARITA = preload("res://recursos/prototipos/h2/margarita.png")

func _ready() -> void:
	var estrella: Sprite2D = get_node("../Objeto/Visual/EstrellaSprite")
	estrella.texture = ESTRELLA
	estrella.scale = Vector2.ONE * 0.45

	# Despejar la silueta de la estrella al llegar al límite de cámara.
	for capa in get_node("../ArteH1").get_children():
		if capa is Parallax2D and capa.z_index == -5:
			capa.scroll_offset.x = -90

	z_index = -1
	for x in [490, 870, 1710, 2480, 3160, 3770, 5150, 5820, 6510, 7110, 7740]:
		_plantar(x, 0.5)
		if x in [490, 2480, 5150, 7110]:
			_plantar(x + 62, 0.33)


func _plantar(x: float, escala: float) -> void:
	var flor := Sprite2D.new()
	flor.texture = MARGARITA
	flor.scale = Vector2.ONE * escala
	flor.flip_h = escala < 0.5
	# La última fila opaca queda a dos píxeles del borde inferior.
	flor.position = Vector2(x, 570 - (MARGARITA.get_height() * 0.5 - 2) * escala)
	add_child(flor)
