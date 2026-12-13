class_name TrampillaSuelo
extends Node2D
## Trampilla física en el suelo que se abre al activar un Interruptor
## para descubrir sótanos, pasadizos o cámaras secretas.

@export var ancho: float = 160.0
@export var grosor: float = 24.0
@export var permanecer_abierta: bool = true
@export var abierta_por_defecto: bool = false
@export var color_tapa: Color = Color("8c5a32")
@export var interruptor_path: NodePath

var esta_abierta: bool = false

var _cuerpo: AnimatableBody2D
var _colision: CollisionShape2D
var _sonido: AudioStreamPlayer2D
var _tween: Tween


func _ready() -> void:
	_construir_trampilla()
	esta_abierta = abierta_por_defecto
	if esta_abierta:
		_cuerpo.rotation_degrees = 82.0
		_colision.disabled = true

	if not interruptor_path.is_empty():
		var interruptor := get_node_or_null(interruptor_path)
		if interruptor != null:
			if interruptor.has_signal("estado_cambiado"):
				interruptor.estado_cambiado.connect(_on_interruptor_estado)
			elif interruptor.has_signal("activado"):
				interruptor.activado.connect(abrir)


func abrir() -> void:
	establecer_abierta(true)


func cerrar() -> void:
	if permanecer_abierta and esta_abierta:
		return
	establecer_abierta(false)


func establecer_abierta(abierta: bool) -> void:
	if esta_abierta == abierta:
		return
	esta_abierta = abierta
	if _sonido != null and _sonido.stream != null:
		Efectos.reproducir_sfx_nodo(_sonido, false)
	_colision.set_deferred("disabled", abierta)

	if _tween != null and _tween.is_running():
		_tween.kill()
	_tween = create_tween()
	var angulo_obj := 82.0 if abierta else 0.0
	_tween.tween_property(_cuerpo, "rotation_degrees", angulo_obj, 0.35) \
			.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


func _on_interruptor_estado(activo: bool) -> void:
	if activo:
		abrir()
	elif not permanecer_abierta:
		cerrar()


func _construir_trampilla() -> void:
	_cuerpo = AnimatableBody2D.new()
	_cuerpo.name = "CuerpoTrampilla"
	_cuerpo.position = Vector2(-ancho * 0.5, 0.0)
	_cuerpo.sync_to_physics = false
	add_child(_cuerpo)

	_colision = CollisionShape2D.new()
	_colision.position = Vector2(ancho * 0.5, grosor * 0.5)
	var forma := RectangleShape2D.new()
	forma.size = Vector2(ancho, grosor)
	_colision.shape = forma
	_cuerpo.add_child(_colision)

	var tabla := Polygon2D.new()
	tabla.color = color_tapa
	tabla.polygon = PackedVector2Array([
		Vector2(0, 0), Vector2(ancho, 0), Vector2(ancho, grosor), Vector2(0, grosor),
	])
	_cuerpo.add_child(tabla)

	var sombra := Polygon2D.new()
	sombra.color = color_tapa.darkened(0.24)
	sombra.polygon = PackedVector2Array([
		Vector2(2, grosor - 6.0), Vector2(ancho - 2, grosor - 6.0),
		Vector2(ancho - 2, grosor - 1.0), Vector2(2, grosor - 1.0),
	])
	_cuerpo.add_child(sombra)

	var brillo := Polygon2D.new()
	brillo.color = color_tapa.lightened(0.24)
	brillo.polygon = PackedVector2Array([
		Vector2(4, 2), Vector2(ancho - 4, 2), Vector2(ancho - 4, 7), Vector2(4, 7),
	])
	_cuerpo.add_child(brillo)

	var color_linea := color_tapa.darkened(0.45)
	for pos_x in [ancho * 0.25, ancho * 0.5, ancho * 0.75]:
		var junta := Line2D.new()
		junta.width = 2.0
		junta.default_color = color_linea
		junta.begin_cap_mode = Line2D.LINE_CAP_ROUND
		junta.end_cap_mode = Line2D.LINE_CAP_ROUND
		junta.points = PackedVector2Array([Vector2(pos_x, 2), Vector2(pos_x, grosor - 2)])
		_cuerpo.add_child(junta)

	var borde := Line2D.new()
	borde.closed = true
	borde.width = 2.4
	borde.default_color = color_linea
	borde.joint_mode = Line2D.LINE_JOINT_ROUND
	borde.points = tabla.polygon
	_cuerpo.add_child(borde)

	var bisagra := Polygon2D.new()
	bisagra.color = Color("ffd166")
	var pts_b := PackedVector2Array()
	for i in range(10):
		var a := TAU * float(i) / 10.0
		pts_b.append(Vector2(cos(a) * 6.0, sin(a) * 6.0))
	bisagra.polygon = pts_b
	bisagra.position = Vector2(6.0, grosor * 0.5)
	_cuerpo.add_child(bisagra)

	var borde_bisagra := Line2D.new()
	borde_bisagra.closed = true
	borde_bisagra.width = 1.8
	borde_bisagra.default_color = Color("8c5a14")
	borde_bisagra.joint_mode = Line2D.LINE_JOINT_ROUND
	borde_bisagra.points = pts_b
	bisagra.add_child(borde_bisagra)

	var remache := Polygon2D.new()
	remache.color = Color("b88218")
	var pts_r := PackedVector2Array()
	for i in range(8):
		var a := TAU * float(i) / 8.0
		pts_r.append(Vector2(cos(a) * 2.4, sin(a) * 2.4))
	remache.polygon = pts_r
	remache.position = Vector2(ancho - 10.0, grosor * 0.5)
	_cuerpo.add_child(remache)

	var borde_remache := Line2D.new()
	borde_remache.closed = true
	borde_remache.width = 1.6
	borde_remache.default_color = Color("5e3a1e")
	borde_remache.joint_mode = Line2D.LINE_JOINT_ROUND
	borde_remache.points = pts_r
	remache.add_child(borde_remache)

	_sonido = AudioStreamPlayer2D.new()
	if ResourceLoader.exists("res://recursos/sonidos/puerta.wav"):
		_sonido.stream = load("res://recursos/sonidos/puerta.wav")
	add_child(_sonido)
