@tool
extends Node2D
## Noria gigante London Eye con 8 cabinas AnimatableBody2D que giran suavemente.

const TEX_CABINA := preload("res://assets/londres/noria_cabina.svg")

@export var radio: float = 280.0
@export var num_cabinas: int = 8
@export var velocidad_angular: float = 0.35

var _angulo: float = 0.0
var _cabinas: Array[AnimatableBody2D] = []

@onready var _rueda: Node2D = $Rueda


func _ready() -> void:
	_construir_noria()


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_angulo = fmod(_angulo + velocidad_angular * delta, TAU)
	if _rueda != null:
		_rueda.rotation = _angulo
	for i in range(_cabinas.size()):
		var cabina := _cabinas[i]
		if cabina == null or not is_instance_valid(cabina):
			continue
		var a := _angulo + TAU * float(i) / float(_cabinas.size())
		cabina.position = Vector2(cos(a) * radio, sin(a) * radio)


func _construir_noria() -> void:
	if _rueda == null:
		return
	for h in _rueda.get_children():
		h.queue_free()
	for c in _cabinas:
		if is_instance_valid(c):
			c.queue_free()
	_cabinas.clear()

	# Aros y radios de la noria
	var aro_ext := Line2D.new()
	var aro_int := Line2D.new()
	var pts_ext := PackedVector2Array()
	var pts_int := PackedVector2Array()
	for i in range(49):
		var a := TAU * float(i) / 48.0
		pts_ext.append(Vector2(cos(a) * radio, sin(a) * radio))
		pts_int.append(Vector2(cos(a) * (radio * 0.82), sin(a) * (radio * 0.82)))
	aro_ext.points = pts_ext
	aro_ext.width = 7.0
	aro_ext.default_color = Color("F4F8FC")
	_rueda.add_child(aro_ext)

	aro_int.points = pts_int
	aro_int.width = 3.5
	aro_int.default_color = Color("8EA3B8")
	_rueda.add_child(aro_int)

	for i in range(num_cabinas):
		var a := TAU * float(i) / float(num_cabinas)
		var radio_linea := Line2D.new()
		radio_linea.points = PackedVector2Array([Vector2.ZERO, Vector2(cos(a) * radio, sin(a) * radio)])
		radio_linea.width = 2.0
		radio_linea.default_color = Color("B8C9DB")
		_rueda.add_child(radio_linea)

		var cabina := AnimatableBody2D.new()
		cabina.name = "Cabina_%d" % i
		cabina.collision_layer = 1
		cabina.collision_mask = 0
		cabina.position = Vector2(cos(a) * radio, sin(a) * radio)
		add_child(cabina)

		var col := CollisionShape2D.new()
		var forma := RectangleShape2D.new()
		forma.size = Vector2(68.0, 16.0)
		col.shape = forma
		col.position = Vector2(0.0, 16.0)
		col.one_way_collision = true
		col.one_way_collision_margin = 4.0
		cabina.add_child(col)

		var sprite := Sprite2D.new()
		sprite.texture = TEX_CABINA
		cabina.add_child(sprite)

		_cabinas.append(cabina)
