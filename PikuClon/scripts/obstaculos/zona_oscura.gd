@tool
extends Area2D
## Oscurece suavemente el entorno cuando el jugador entra, dejando que
## luz_portatil.gd (_luz_mano) ilumine la zona con su PointLight2D.

@export var tamano: Vector2 = Vector2(320.0, 240.0):
	set(valor):
		tamano = Vector2(maxf(32.0, valor.x), maxf(32.0, valor.y))
		if is_inside_tree():
			_actualizar_forma()

@export var color_oscuro: Color = Color(0.14, 0.14, 0.22, 1.0)
@export var velocidad_transicion: float = 4.0

var _jugador_dentro: bool = false

@onready var _colision: CollisionShape2D = $CollisionShape2D
@onready var _oscuridad: CanvasModulate = $Oscuridad
@onready var _indicador_editor: Polygon2D = $IndicadorEditor


func _ready() -> void:
	_actualizar_forma()
	if _indicador_editor != null:
		_indicador_editor.visible = Engine.is_editor_hint()
	if _oscuridad != null:
		_oscuridad.color = Color.WHITE
	if not Engine.is_editor_hint():
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _oscuridad == null:
		return
	var objetivo := color_oscuro if _jugador_dentro else Color.WHITE
	_oscuridad.color = _oscuridad.color.lerp(objetivo, clampf(velocidad_transicion * delta, 0.0, 1.0))


func _exit_tree() -> void:
	_jugador_dentro = false
	if _oscuridad != null and is_instance_valid(_oscuridad):
		_oscuridad.color = Color.WHITE


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		_jugador_dentro = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		_jugador_dentro = false


func _actualizar_forma() -> void:
	if _colision == null:
		return
	var rect := _colision.shape as RectangleShape2D
	if rect == null:
		rect = RectangleShape2D.new()
		_colision.shape = rect
	rect.size = tamano

	if _indicador_editor != null:
		var hw := tamano.x * 0.5
		var hh := tamano.y * 0.5
		_indicador_editor.polygon = PackedVector2Array([
			Vector2(-hw, -hh), Vector2(hw, -hh),
			Vector2(hw, hh), Vector2(-hw, hh),
		])
