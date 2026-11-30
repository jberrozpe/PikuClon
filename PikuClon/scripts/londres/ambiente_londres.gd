extends Node2D
## Controla la iluminación 2D (PointLight2D) y animaciones ambientales de Londres:
## manecilla/luz del Big Ben, bandera Union Jack ondeando y tren del Metro.

@export var tren_x_inicio: float = 3280.0
@export var tren_x_fin: float = 8750.0
@export var tren_y_base: float = 1528.0
@export var tren_velocidad: float = 520.0
@export var tren_pausa: float = 3.2
@export var tren_zona_fundido: float = 320.0

var _tiempo: float = 0.0
var _espera_tren: float = 0.8
var _tren_activo: bool = false
var _tex_luz: GradientTexture2D

@onready var _bandera: Node2D = get_node_or_null("BanderaUnionJack")
@onready var _tren: Sprite2D = get_node_or_null("MetroTren")
@onready var _luz_big_ben: PointLight2D = get_node_or_null("LuzBigBen")


func _ready() -> void:
	_tex_luz = _crear_textura_luz()
	_configurar_luces()
	if _tren != null:
		_tren.position = Vector2(tren_x_inicio, tren_y_base)
		_tren.visible = false


func _process(delta: float) -> void:
	_tiempo += delta

	if _bandera != null:
		_bandera.rotation = sin(_tiempo * 3.4) * 0.05
		_bandera.scale.x = 1.0 + sin(_tiempo * 5.2) * 0.06
		_bandera.skew = sin(_tiempo * 4.1) * 0.08

	if _luz_big_ben != null:
		_luz_big_ben.energy = 0.85 + 0.12 * sin(_tiempo * 2.2)

	_actualizar_tren(delta)


func _actualizar_tren(delta: float) -> void:
	if _tren == null:
		return
	if not _tren_activo:
		_espera_tren -= delta
		if _espera_tren <= 0.0:
			_tren_activo = true
			_tren.visible = true
			_tren.position = Vector2(tren_x_inicio, tren_y_base)
		return

	_tren.position.x += tren_velocidad * delta
	_tren.position.y = tren_y_base + sin(_tiempo * 28.0) * 1.4
	var alpha_entrada := clampf((_tren.position.x - tren_x_inicio) / tren_zona_fundido, 0.0, 1.0)
	var alpha_salida := clampf((tren_x_fin - _tren.position.x) / tren_zona_fundido, 0.0, 1.0)
	_tren.modulate.a = minf(alpha_entrada, alpha_salida)
	if _tren.position.x > tren_x_fin:
		_tren_activo = false
		_tren.visible = false
		_espera_tren = tren_pausa


func _configurar_luces() -> void:
	for nodo in get_children():
		if nodo is PointLight2D:
			var luz := nodo as PointLight2D
			if luz.texture == null:
				luz.texture = _tex_luz
	if _tren != null:
		for hijo in _tren.get_children():
			if hijo is PointLight2D and (hijo as PointLight2D).texture == null:
				(hijo as PointLight2D).texture = _tex_luz


func _crear_textura_luz() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.set_color(0, Color.WHITE)
	grad.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 256
	tex.height = 256
	return tex
