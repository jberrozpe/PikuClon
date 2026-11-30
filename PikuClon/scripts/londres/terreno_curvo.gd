@tool
class_name TerrenoCurvo
extends Path2D
## Terreno curvo reutilizable basado en Path2D (Curve2D) con bordes redondeados,
## sombra interior suave, Line2D grueso con tapas redondas y CollisionPolygon2D exacto.

@export_enum("cesped", "adoquin", "selva", "nieve", "arena", "japon", "espana") var estilo: String = "cesped":
	set(valor):
		estilo = valor
		if is_inside_tree():
			reconstruir()

@export var profundidad: float = 360.0:
	set(valor):
		profundidad = maxf(64.0, valor)
		if is_inside_tree():
			reconstruir()

@export var grosor_borde: float = 24.0:
	set(valor):
		grosor_borde = clampf(valor, 8.0, 48.0)
		if is_inside_tree():
			reconstruir()

@export var intervalo_muestreo: float = 14.0:
	set(valor):
		intervalo_muestreo = maxf(4.0, valor)
		if is_inside_tree():
			reconstruir()

@export var regenerar: bool = false:
	set(valor):
		regenerar = valor
		if valor:
			if is_inside_tree():
				reconstruir()
			regenerar = false
			notify_property_list_changed()

var _reconstruyendo: bool = false

@onready var _relleno: Polygon2D = $Relleno
@onready var _sombra_interior: Line2D = get_node_or_null("SombraInterior")
@onready var _borde_superior: Line2D = get_node_or_null("BordeSuperior")
@onready var _contorno: Line2D = $Contorno
@onready var _cuerpo: StaticBody2D = $Cuerpo
@onready var _colision: CollisionPolygon2D = $Cuerpo/CollisionPolygon2D


func _ready() -> void:
	if Engine.is_editor_hint() and curve != null and not curve.changed.is_connected(reconstruir):
		curve.changed.connect(reconstruir)
	reconstruir()


func reconstruir() -> void:
	if _reconstruyendo or curve == null or curve.point_count < 2:
		return
	if _relleno == null or _colision == null:
		return

	_reconstruyendo = true
	if not is_equal_approx(curve.bake_interval, intervalo_muestreo):
		curve.bake_interval = intervalo_muestreo
	var superficie := curve.get_baked_points()
	if superficie.size() < 2:
		_reconstruyendo = false
		return

	var max_y := superficie[0].y
	for p in superficie:
		if p.y > max_y:
			max_y = p.y
	var base_y := max_y + profundidad

	var poligono := PackedVector2Array(superficie)
	poligono.append(Vector2(superficie[superficie.size() - 1].x, base_y))
	poligono.append(Vector2(superficie[0].x, base_y))

	var paleta := _obtener_paleta()
	var color_relleno: Color = paleta["relleno"]
	var color_borde: Color = paleta["borde"]
	var color_sombra: Color = paleta["sombra"]
	var color_linea: Color = paleta["linea"]

	_relleno.polygon = poligono
	_relleno.color = color_relleno

	if _sombra_interior != null:
		var pts_sombra := PackedVector2Array()
		for p in superficie:
			pts_sombra.append(p + Vector2(0.0, grosor_borde * 0.72))
		_sombra_interior.points = pts_sombra
		_sombra_interior.width = grosor_borde * 0.65
		_sombra_interior.default_color = color_sombra
		_sombra_interior.joint_mode = Line2D.LINE_JOINT_ROUND
		_sombra_interior.begin_cap_mode = Line2D.LINE_CAP_ROUND
		_sombra_interior.end_cap_mode = Line2D.LINE_CAP_ROUND

	if _borde_superior != null:
		var pts_borde := PackedVector2Array()
		for p in superficie:
			pts_borde.append(p + Vector2(0.0, grosor_borde * 0.35))
		_borde_superior.points = pts_borde
		_borde_superior.width = grosor_borde
		_borde_superior.default_color = color_borde
		_borde_superior.joint_mode = Line2D.LINE_JOINT_ROUND
		_borde_superior.begin_cap_mode = Line2D.LINE_CAP_ROUND
		_borde_superior.end_cap_mode = Line2D.LINE_CAP_ROUND

	if _contorno != null:
		_contorno.points = superficie
		_contorno.default_color = color_linea
		_contorno.width = 4.5
		_contorno.joint_mode = Line2D.LINE_JOINT_ROUND
		_contorno.begin_cap_mode = Line2D.LINE_CAP_ROUND
		_contorno.end_cap_mode = Line2D.LINE_CAP_ROUND

	if _cuerpo != null:
		_cuerpo.collision_layer = 1
		_cuerpo.collision_mask = 0
	_colision.polygon = poligono
	_reconstruyendo = false


func _obtener_paleta() -> Dictionary:
	match estilo:
		"adoquin":
			return {
				"relleno": Color("343E4F"), "borde": Color("6C7E96"),
				"sombra": Color(0.1, 0.13, 0.18, 0.48), "linea": Color("181C26"),
			}
		"selva":
			return {
				"relleno": Color("3E2A1E"), "borde": Color("3F7A48"),
				"sombra": Color(0.1, 0.18, 0.1, 0.44), "linea": Color("16281B"),
			}
		"nieve":
			return {
				"relleno": Color("5E738A"), "borde": Color("F4FAFF"),
				"sombra": Color(0.55, 0.72, 0.88, 0.55), "linea": Color("36495E"),
			}
		"arena":
			return {
				"relleno": Color("B87E46"), "borde": Color("F2CB85"),
				"sombra": Color(0.62, 0.4, 0.18, 0.42), "linea": Color("5E3E1D"),
			}
		"japon":
			return {
				"relleno": Color("47312B"), "borde": Color("699E4E"),
				"sombra": Color(0.18, 0.24, 0.14, 0.42), "linea": Color("1F291A"),
			}
		"espana":
			return {
				"relleno": Color("8C4832"), "borde": Color("E3A14D"),
				"sombra": Color(0.45, 0.2, 0.12, 0.42), "linea": Color("451E14"),
			}
		_:
			return {
				"relleno": Color("4D312C"), "borde": Color("5B9E47"),
				"sombra": Color(0.14, 0.08, 0.07, 0.42), "linea": Color("1D331B"),
			}
