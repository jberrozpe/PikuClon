extends Sprite2D
## Halo de luz cálida que se cuelga del personaje (antorcha o lámpara).
## Optimizado para gl_compatibility (PC y Android) compartiendo una textura radial 128x128.

@export var radio: float = 150.0
@export var color: Color = Color(1.0, 0.68, 0.3, 0.5)

var _tiempo: float = 0.0
var _luz: PointLight2D


func _crear_textura_luz() -> GradientTexture2D:
	var grad_luz := Gradient.new()
	grad_luz.offsets = PackedFloat32Array([0.0, 0.45, 0.82, 1.0])
	grad_luz.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 1.0),
		Color(1.0, 0.96, 0.88, 0.72),
		Color(1.0, 0.88, 0.72, 0.22),
		Color(1.0, 0.85, 0.65, 0.0),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad_luz
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 128
	tex.height = 128
	return tex


func _ready() -> void:
	var tex := _crear_textura_luz()
	texture = tex
	self_modulate = color
	scale = Vector2.ONE * (radio / 64.0)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	self.material = mat

	_luz = PointLight2D.new()
	_luz.name = "LuzReal"
	_luz.texture = tex
	_luz.texture_scale = 1.65
	_luz.color = Color(color.r, color.g, color.b, 1.0)
	_luz.energy = 1.02
	_luz.blend_mode = Light2D.BLEND_MODE_ADD
	_luz.enabled = is_visible_in_tree()
	add_child(_luz)
	visibility_changed.connect(_sincronizar_visibilidad)


func _sincronizar_visibilidad() -> void:
	if _luz != null and is_instance_valid(_luz):
		_luz.enabled = is_visible_in_tree()


func _process(delta: float) -> void:
	var activo := is_visible_in_tree()
	if not activo:
		if _luz != null and _luz.enabled:
			_luz.enabled = false
		return
	_tiempo += delta
	var pulso := sin(_tiempo * 7.5)
	modulate.a = 0.82 + 0.18 * pulso
	if _luz != null:
		_luz.enabled = true
		_luz.energy = 0.96 + 0.14 * pulso


func _exit_tree() -> void:
	if _luz != null and is_instance_valid(_luz):
		_luz.enabled = false
