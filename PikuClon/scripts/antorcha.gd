extends Node2D
## Antorcha con halo cálido que parpadea.

@export var radio: float = 150.0
@export var color: Color = Color(1.0, 0.62, 0.25, 0.55)

var _halo: Sprite2D
var _luz: PointLight2D
var _tiempo: float = 0.0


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

	_halo = Sprite2D.new()
	_halo.texture = textura
	_halo.position = Vector2(0, -40)
	_halo.scale = Vector2.ONE * (radio / 128.0)
	var material := CanvasItemMaterial.new()
	material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_halo.material = material
	add_child(_halo)
	move_child(_halo, 0)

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
	_luz.position = Vector2(0, -40)
	_luz.texture_scale = (radio * 1.35) / 128.0
	_luz.color = Color(color.r, color.g, color.b, 1.0)
	_luz.energy = 0.95
	_luz.blend_mode = Light2D.BLEND_MODE_ADD
	add_child(_luz)


func _process(delta: float) -> void:
	_tiempo += delta
	var pulso := 1.0 + sin(_tiempo * 7.0) * 0.05 + sin(_tiempo * 13.0) * 0.03
	if _halo != null:
		_halo.scale = Vector2.ONE * (radio / 128.0) * pulso
		_halo.modulate.a = 0.75 + 0.25 * sin(_tiempo * 9.0)
	if _luz != null:
		_luz.energy = 0.85 + 0.18 * sin(_tiempo * 9.0)
		_luz.texture_scale = ((radio * 1.35) / 128.0) * pulso
