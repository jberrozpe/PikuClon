extends Sprite2D
## Halo de luz cálida que se cuelga del personaje (antorcha o lámpara).

@export var radio: float = 150.0
@export var color: Color = Color(1.0, 0.68, 0.3, 0.5)

var _tiempo: float = 0.0
var _luz: PointLight2D


func _ready() -> void:
	var gradiente := Gradient.new()
	gradiente.set_color(0, color)
	gradiente.set_color(1, Color(color.r, color.g, color.b, 0.0))
	var textura := GradientTexture2D.new()
	textura.gradient = gradiente
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(1.0, 0.5)
	textura.width = 256
	textura.height = 256
	texture = textura
	scale = Vector2.ONE * (radio / 128.0)
	var material := CanvasItemMaterial.new()
	material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	self.material = material

	var grad_luz := Gradient.new()
	grad_luz.set_color(0, Color.WHITE)
	grad_luz.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	var tex_luz := GradientTexture2D.new()
	tex_luz.gradient = grad_luz
	tex_luz.fill = GradientTexture2D.FILL_RADIAL
	tex_luz.fill_from = Vector2(0.5, 0.5)
	tex_luz.fill_to = Vector2(1.0, 0.5)
	tex_luz.width = 256
	tex_luz.height = 256

	_luz = PointLight2D.new()
	_luz.name = "LuzReal"
	_luz.texture = tex_luz
	_luz.texture_scale = 1.65
	_luz.color = Color(color.r, color.g, color.b, 1.0)
	_luz.energy = 0.95
	_luz.blend_mode = Light2D.BLEND_MODE_ADD
	_luz.enabled = is_visible_in_tree()
	add_child(_luz)
	visibility_changed.connect(func() -> void:
		if _luz != null:
			_luz.enabled = is_visible_in_tree()
	)


func _process(delta: float) -> void:
	_tiempo += delta
	modulate.a = 0.8 + 0.2 * sin(_tiempo * 8.0)
	if _luz != null:
		_luz.enabled = is_visible_in_tree()
		_luz.energy = 0.85 + 0.16 * sin(_tiempo * 8.0)
