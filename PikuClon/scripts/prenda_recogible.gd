class_name PrendaRecogible
extends Area2D
## Recompensa secreta de vestuario flotante (para sótanos, interiores y volcán).

@export var categoria: String = "sombrero"
@export var item_id: String = "bombin"
@export var texto_aviso: String = "¡Prenda desbloqueada!"
@export var color_brillo: Color = Color("ffd166")

var _recogida: bool = false
var _tiempo: float = 0.0
var _visual: Node2D
var _sonido: AudioStreamPlayer


func _ready() -> void:
	if GameState.esta_desbloqueado(categoria, item_id):
		queue_free()
		return
	collision_layer = 0
	collision_mask = 1
	_construir_visual()
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_tiempo += delta
	if _visual != null:
		_visual.position.y = sin(_tiempo * 3.0) * 5.0
		_visual.rotation = sin(_tiempo * 2.0) * 0.08


func _on_body_entered(body: Node2D) -> void:
	if _recogida or not (body is CharacterBody2D):
		return
	_recogida = true
	GameState.desbloquear_prenda(categoria, item_id)
	Efectos.anillo(global_position, color_brillo, 85.0, 5.0, 0.5)
	Efectos.chispas(global_position, Color.WHITE, 14, 70.0, 0.45)
	_mostrar_aviso_flotante()
	if _sonido != null and _sonido.stream != null:
		Efectos.reproducir_sfx_nodo(_sonido, false)
		if _visual != null:
			_visual.visible = false
		await _sonido.finished
	if is_inside_tree():
		queue_free()


func _construir_visual() -> void:
	if get_node_or_null("CollisionShape2D") == null:
		var col := CollisionShape2D.new()
		var forma := CircleShape2D.new()
		forma.radius = 24.0
		col.shape = forma
		add_child(col)

	_visual = Node2D.new()
	add_child(_visual)

	var aura := Polygon2D.new()
	aura.color = Color(color_brillo.r, color_brillo.g, color_brillo.b, 0.35)
	var pts := PackedVector2Array()
	for i in range(16):
		var a := TAU * float(i) / 16.0
		pts.append(Vector2(cos(a) * 24.0, sin(a) * 24.0))
	aura.polygon = pts
	_visual.add_child(aura)

	var icono := Sprite2D.new()
	var ruta := _ruta_sprite()
	if ResourceLoader.exists(ruta):
		icono.texture = load(ruta)
	icono.scale = Vector2(0.85, 0.85)
	_visual.add_child(icono)

	_sonido = AudioStreamPlayer.new()
	if ResourceLoader.exists("res://recursos/sonidos/estrella.wav"):
		_sonido.stream = load("res://recursos/sonidos/estrella.wav")
	add_child(_sonido)


func _mostrar_aviso_flotante() -> void:
	var raiz := get_parent()
	if raiz == null:
		return
	var lbl := Label.new()
	lbl.text = texto_aviso
	lbl.position = global_position + Vector2(-90.0, -56.0)
	lbl.size = Vector2(180.0, 28.0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.z_index = 20
	lbl.add_theme_font_size_override("font_size", 16)
	lbl.add_theme_color_override("font_color", color_brillo)
	lbl.add_theme_color_override("font_outline_color", Color("1d1e26"))
	lbl.add_theme_constant_override("outline_size", 5)
	raiz.add_child(lbl)
	var tw := lbl.create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 42.0, 1.1).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 1.1).set_delay(0.35)
	tw.chain().tween_callback(lbl.queue_free)


func _ruta_sprite() -> String:
	match item_id:
		"bombin":
			return "res://recursos/vestuario/sombrero_bombin.svg"
		"helice":
			return "res://recursos/vestuario/sombrero_helice.svg"
		"estrella":
			return "res://recursos/vestuario/gafas_estrella.svg"
		"ninja":
			return "res://recursos/vestuario/banda_ninja.svg"
		"sol":
			return "res://recursos/vestuario/gafas_sol.svg"
		"corbata":
			return "res://recursos/vestuario/corbata.svg"
		"copa":
			return "res://recursos/vestuario/sombrero_copa.svg"
		"tiroles":
			return "res://recursos/vestuario/sombrero_tiroles.svg"
		"corona":
			return "res://recursos/vestuario/sombrero_corona.svg"
		"blancos":
			return "res://recursos/vestuario/guantes_blancos.svg"
		"rayas":
			return "res://recursos/vestuario/camisa_rayas.svg"
	return "res://recursos/sprites/pieza_brillante.svg"
