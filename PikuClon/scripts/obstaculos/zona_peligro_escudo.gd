@tool
extends Area2D
## Zona de peligro (vapor hirviendo o rayos) pensada para superarse con el Talismán Protector.

@export_enum("vapor", "rayos") var tipo: String = "vapor":
	set(valor):
		tipo = valor
		if is_inside_tree():
			_reconstruir_visual()

@export var tamano: Vector2 = Vector2(96.0, 96.0):
	set(valor):
		tamano = Vector2(maxf(24.0, valor.x), maxf(24.0, valor.y))
		if is_inside_tree():
			_actualizar_forma()
			_reconstruir_visual()

@export var intervalo_dano: float = 0.65

var _jugador_dentro: Node2D = null
var _temporizador_dano: float = 0.0
var _tiempo: float = 0.0
var _aviso_restante: float = 0.0
var _piezas_animadas: Array[Node2D] = []

@onready var _colision: CollisionShape2D = $CollisionShape2D
@onready var _visual: Node2D = $Visual
@onready var _aviso: Label = $Aviso


func _ready() -> void:
	_actualizar_forma()
	_reconstruir_visual()
	if _aviso != null:
		_aviso.visible = false
	if not Engine.is_editor_hint():
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	_tiempo += delta
	_animar_visual()

	if Engine.is_editor_hint():
		return

	if _aviso != null and _aviso_restante > 0.0:
		_aviso_restante = maxf(0.0, _aviso_restante - delta)
		_aviso.modulate.a = clampf(_aviso_restante / 0.35, 0.0, 1.0)
		if _aviso_restante <= 0.0:
			_aviso.visible = false

	if _jugador_dentro != null:
		if is_instance_valid(_jugador_dentro):
			_temporizador_dano -= delta
			if _temporizador_dano <= 0.0:
				_temporizador_dano = intervalo_dano
				_intentar_danar(_jugador_dentro)
		else:
			_jugador_dentro = null


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("jugador"):
		return
	_jugador_dentro = body
	_temporizador_dano = 0.0
	_intentar_danar(body)


func _on_body_exited(body: Node2D) -> void:
	if body == _jugador_dentro:
		_jugador_dentro = null


func _intentar_danar(jugador: Node2D) -> void:
	var tiene_escudo := bool(jugador.get("escudo_activo"))
	if jugador.has_method("recibir_dano"):
		jugador.recibir_dano(global_position)
	if not tiene_escudo:
		_mostrar_aviso_sin_escudo()


func _mostrar_aviso_sin_escudo() -> void:
	if _aviso == null:
		return
	_aviso.text = "¡Usa el Talismán!" if tipo == "rayos" else "¡Quema! Usa Talismán"
	_aviso.visible = true
	_aviso.modulate.a = 1.0
	_aviso_restante = 1.2


func _actualizar_forma() -> void:
	if _colision == null:
		return
	var rect := _colision.shape as RectangleShape2D
	if rect == null:
		rect = RectangleShape2D.new()
		_colision.shape = rect
	rect.size = tamano


func _reconstruir_visual() -> void:
	if _visual == null:
		return
	for hijo in _visual.get_children():
		hijo.queue_free()
	_piezas_animadas.clear()

	var hw := tamano.x * 0.5
	var hh := tamano.y * 0.5

	if tipo == "vapor":
		var base := Polygon2D.new()
		base.color = Color(0.95, 0.45, 0.28, 0.85)
		base.polygon = PackedVector2Array([
			Vector2(-hw, hh - 10.0), Vector2(hw, hh - 10.0),
			Vector2(hw, hh), Vector2(-hw, hh),
		])
		_visual.add_child(base)

		var num_nubes := maxi(3, int(tamano.x / 28.0))
		for i in range(num_nubes):
			var nube := Polygon2D.new()
			var r := 14.0 + float(i % 2) * 5.0
			nube.polygon = _crear_circulo(r, 12)
			nube.color = Color(0.94, 0.97, 1.0, 0.72) if i % 2 == 0 else Color(0.78, 0.90, 0.96, 0.65)
			var px := -hw + 14.0 + (tamano.x - 28.0) * (float(i) / maxf(1.0, float(num_nubes - 1)))
			nube.position = Vector2(px, hh - 20.0 - float(i % 3) * 16.0)
			nube.set_meta("base_y", nube.position.y)
			nube.set_meta("fase", float(i) * 1.1)
			_visual.add_child(nube)
			_piezas_animadas.append(nube)
	else:
		var fondo := Polygon2D.new()
		fondo.color = Color(0.36, 0.88, 0.95, 0.16)
		fondo.polygon = PackedVector2Array([
			Vector2(-hw, -hh), Vector2(hw, -hh),
			Vector2(hw, hh), Vector2(-hw, hh),
		])
		_visual.add_child(fondo)

		var num_rayos := maxi(2, int(tamano.x / 36.0))
		for i in range(num_rayos):
			var rayo := Line2D.new()
			var px := -hw + 18.0 + (tamano.x - 36.0) * (float(i) / maxf(1.0, float(num_rayos - 1)))
			rayo.points = PackedVector2Array([
				Vector2(px, -hh + 4.0),
				Vector2(px - 8.0, -hh * 0.25),
				Vector2(px + 9.0, hh * 0.2),
				Vector2(px - 4.0, hh - 4.0),
			])
			rayo.width = 4.5
			rayo.default_color = Color("FFE14D") if i % 2 == 0 else Color("5CE1E6")
			rayo.joint_mode = Line2D.LINE_JOINT_ROUND
			rayo.begin_cap_mode = Line2D.LINE_CAP_ROUND
			rayo.end_cap_mode = Line2D.LINE_CAP_ROUND
			rayo.set_meta("fase", float(i) * 1.7)
			_visual.add_child(rayo)
			_piezas_animadas.append(rayo)


func _animar_visual() -> void:
	for pieza in _piezas_animadas:
		if not is_instance_valid(pieza):
			continue
		var fase := float(pieza.get_meta("fase", 0.0))
		if tipo == "vapor":
			var base_y := float(pieza.get_meta("base_y", 0.0))
			var ciclo := fmod(_tiempo * 1.1 + fase, 2.0) / 2.0
			pieza.position.y = base_y - ciclo * (tamano.y * 0.45)
			var s := 0.85 + 0.35 * sin(ciclo * PI)
			pieza.scale = Vector2(s, s)
			pieza.modulate.a = sin(ciclo * PI)
		else:
			var pulso := 0.5 + 0.5 * sin(_tiempo * 22.0 + fase)
			pieza.modulate.a = 0.45 + 0.55 * pulso
			pieza.scale.x = 0.85 + 0.3 * cos(_tiempo * 18.0 + fase)


func _crear_circulo(radio: float, pasos: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(pasos):
		var a := TAU * float(i) / float(pasos)
		pts.append(Vector2(cos(a) * radio, sin(a) * radio))
	return pts
