class_name AtmosferaBioma
extends Node
## Controlador dinámico de atmósfera 2D: CanvasModulate, WorldEnvironment (glow/color),
## partículas ambientales GPU y material de viento en vegetación sin tocar .tscn.

@export var bioma: BiomaVisualData
@export var detectar_zona_automatica: bool = true
@export var aplicar_viento_a_vegetacion: bool = true

const PRESETS_POR_ESCENA := {
	"cueva_ali": "res://recursos/biomas/bioma_cueva.tres",
	"nivel_tibet": "res://recursos/biomas/bioma_tibet.tres",
	"nivel_austria": "res://recursos/biomas/bioma_tibet.tres",
	"nivel_arabia": "res://recursos/biomas/bioma_arabia.tres",
	"nivel_selva_negra": "res://recursos/biomas/bioma_bosque.tres",
	"nivel_japon": "res://recursos/biomas/bioma_japon.tres",
	"interior_volcan": "res://recursos/biomas/bioma_volcan.tres",
	"nivel_inglaterra": "res://recursos/biomas/bioma_inglaterra.tres",
	"interior_casa_amarilla": "res://recursos/biomas/bioma_interior.tres",
	"interior_casa_queso": "res://recursos/biomas/bioma_interior.tres",
	"interior_casa_roja": "res://recursos/biomas/bioma_interior.tres",
}

const PRESET_DEFECTO := "res://recursos/biomas/bioma_pueblo.tres"
const RUTA_MAT_VIENTO := "res://recursos/materiales/mat_viento_vegetacion.tres"

var _modulador: CanvasModulate
var _world_env: WorldEnvironment
var _capa_particulas: CanvasLayer
var _particulas: GPUParticles2D
var _textura_particula: Texture2D
var _ultima_escena: Node
var _tween_tinte: Tween
var _es_movil: bool = false


static func asegurar(arbol: SceneTree) -> AtmosferaBioma:
	if arbol == null or arbol.root == null:
		return null
	var autoload := arbol.root.get_node_or_null("AtmosferaBioma") as AtmosferaBioma
	if autoload != null:
		return autoload
	var runtime := arbol.root.get_node_or_null("AtmosferaBiomaRuntime") as AtmosferaBioma
	if runtime != null:
		return runtime
	runtime = AtmosferaBioma.new()
	runtime.name = "AtmosferaBiomaRuntime"
	arbol.root.call_deferred("add_child", runtime)
	return runtime


func _ready() -> void:
	_es_movil = OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")
	_construir_nodos()
	_actualizar_escena_actual()


func _exit_tree() -> void:
	if _tween_tinte != null and _tween_tinte.is_running():
		_tween_tinte.kill()
	_tween_tinte = null
	if _particulas != null and is_instance_valid(_particulas):
		_particulas.emitting = false
	if _modulador != null and is_instance_valid(_modulador):
		_modulador.color = Color.WHITE


func _process(_delta: float) -> void:
	var escena := get_tree().current_scene
	if escena != _ultima_escena:
		_actualizar_escena_actual()


func aplicar_bioma(datos: BiomaVisualData) -> void:
	if datos == null:
		return
	if _tween_tinte != null and _tween_tinte.is_running():
		_tween_tinte.kill()
	_tween_tinte = create_tween()
	_tween_tinte.tween_property(_modulador, "color", datos.tinte_ambiente, 0.45) \
			.set_ease(Tween.EASE_OUT)

	_configurar_entorno(datos)
	_configurar_particulas(datos)


func _actualizar_escena_actual() -> void:
	var escena := get_tree().current_scene
	_ultima_escena = escena
	if escena == null:
		return
	if GameState.es_pantalla_menu():
		if _tween_tinte != null and _tween_tinte.is_running():
			_tween_tinte.kill()
		if _modulador != null:
			_modulador.color = Color.WHITE
		if _particulas != null:
			_particulas.emitting = false
		if _world_env != null:
			if _world_env.environment == null:
				var nuevo_env := Environment.new()
				nuevo_env.background_mode = Environment.BG_CANVAS
				_world_env.environment = nuevo_env
			var env := _world_env.environment
			env.glow_enabled = true
			env.glow_intensity = 0.45
			env.glow_hdr_threshold = 0.9
			env.glow_bloom = 0.2
			env.adjustment_enabled = true
			env.adjustment_saturation = 1.05
			env.adjustment_contrast = 1.02
		return

	if aplicar_viento_a_vegetacion:
		_aplicar_viento_vegetacion(escena)

	var datos := bioma
	if datos == null and detectar_zona_automatica:
		datos = _resolver_preset_escena(escena)
	if datos != null:
		aplicar_bioma(datos)


func _resolver_preset_escena(escena: Node) -> BiomaVisualData:
	var ruta := escena.scene_file_path.get_file().get_basename()
	if PRESETS_POR_ESCENA.has(ruta):
		return load(PRESETS_POR_ESCENA[ruta]) as BiomaVisualData
	var zona := GameState.zona_actual.to_lower()
	if "tibet" in zona or "tíbet" in zona or "austria" in zona:
		return load("res://recursos/biomas/bioma_tibet.tres") as BiomaVisualData
	if "arabia" in zona:
		return load("res://recursos/biomas/bioma_arabia.tres") as BiomaVisualData
	if "volcan" in zona or "volcán" in zona:
		return load("res://recursos/biomas/bioma_volcan.tres") as BiomaVisualData
	if "cueva" in zona:
		return load("res://recursos/biomas/bioma_cueva.tres") as BiomaVisualData
	if "selva" in zona or "bosque" in zona:
		return load("res://recursos/biomas/bioma_bosque.tres") as BiomaVisualData
	if "japon" in zona or "japón" in zona:
		return load("res://recursos/biomas/bioma_japon.tres") as BiomaVisualData
	if "inglaterra" in zona or "londres" in zona:
		return load("res://recursos/biomas/bioma_inglaterra.tres") as BiomaVisualData
	return load(PRESET_DEFECTO) as BiomaVisualData


func _construir_nodos() -> void:
	_modulador = CanvasModulate.new()
	_modulador.name = "ModuladorAmbiente"
	_modulador.color = Color.WHITE
	add_child(_modulador)

	_world_env = WorldEnvironment.new()
	_world_env.name = "Entorno2D"
	var env := Environment.new()
	env.background_mode = Environment.BG_CANVAS
	env.adjustment_enabled = true
	_world_env.environment = env
	add_child(_world_env)

	_capa_particulas = CanvasLayer.new()
	_capa_particulas.name = "CapaParticulasBioma"
	_capa_particulas.layer = 1
	add_child(_capa_particulas)

	_textura_particula = _crear_textura_circulo()
	_particulas = GPUParticles2D.new()
	_particulas.name = "ParticulasAmbiente"
	_particulas.position = Vector2(576.0, 324.0)
	_particulas.visibility_rect = Rect2(-720.0, -420.0, 1440.0, 840.0)
	_particulas.texture = _textura_particula
	_particulas.lifetime = 6.0
	_particulas.preprocess = 2.0
	_particulas.emitting = false
	_capa_particulas.add_child(_particulas)


func _configurar_entorno(datos: BiomaVisualData) -> void:
	if _world_env == null:
		return
	var escena := get_tree().current_scene
	if escena != null:
		var externos := escena.find_children("*", "WorldEnvironment", true, false)
		if not externos.is_empty():
			_world_env.environment = null
			return
	if _world_env.environment == null:
		var nuevo := Environment.new()
		nuevo.background_mode = Environment.BG_CANVAS
		nuevo.adjustment_enabled = true
		_world_env.environment = nuevo

	var env := _world_env.environment
	env.glow_enabled = datos.usar_glow
	env.glow_intensity = datos.intensidad_glow
	env.glow_hdr_threshold = datos.umbral_glow
	env.glow_bloom = 0.15
	env.adjustment_enabled = true
	env.adjustment_saturation = datos.saturacion
	env.adjustment_contrast = datos.contraste


func _configurar_particulas(datos: BiomaVisualData) -> void:
	if _particulas == null:
		return
	if datos.tipo_particulas == "ninguna" or datos.cantidad_particulas <= 0:
		_particulas.emitting = false
		return

	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	mat.emission_box_extents = Vector3(640.0, 380.0, 1.0)
	mat.color = datos.color_particulas

	match datos.tipo_particulas:
		"nieve":
			mat.gravity = Vector3(datos.velocidad_viento.x, 75.0, 0.0)
			mat.initial_velocity_min = 24.0
			mat.initial_velocity_max = 58.0
			mat.scale_min = 0.65
			mat.scale_max = 1.35
			_particulas.lifetime = 5.5
		"arena":
			mat.gravity = Vector3(datos.velocidad_viento.x * 3.0, 12.0, 0.0)
			mat.initial_velocity_min = 85.0
			mat.initial_velocity_max = 175.0
			mat.scale_min = 0.50
			mat.scale_max = 1.05
			_particulas.lifetime = 2.6
		"luciernagas":
			mat.gravity = Vector3(0.0, -4.0, 0.0)
			mat.initial_velocity_min = 6.0
			mat.initial_velocity_max = 18.0
			mat.scale_min = 0.4
			mat.scale_max = 0.9
			_particulas.lifetime = 5.5
		"ceniza":
			mat.gravity = Vector3(datos.velocidad_viento.x, -12.0, 0.0)
			mat.initial_velocity_min = 6.0
			mat.initial_velocity_max = 16.0
			mat.scale_min = 0.25
			mat.scale_max = 0.6
			_particulas.lifetime = 6.0
		"petalos":
			mat.gravity = Vector3(datos.velocidad_viento.x, 34.0, 0.0)
			mat.initial_velocity_min = 18.0
			mat.initial_velocity_max = 42.0
			mat.angular_velocity_min = -45.0
			mat.angular_velocity_max = 45.0
			mat.scale_min = 0.65
			mat.scale_max = 1.25
			_particulas.lifetime = 6.0
		"brasas":
			mat.gravity = Vector3(datos.velocidad_viento.x, -42.0, 0.0)
			mat.initial_velocity_min = 16.0
			mat.initial_velocity_max = 44.0
			mat.scale_min = 0.35
			mat.scale_max = 0.85
			_particulas.lifetime = 4.2
		"lluvia":
			mat.gravity = Vector3(datos.velocidad_viento.x * 1.4, 290.0, 0.0)
			mat.initial_velocity_min = 90.0
			mat.initial_velocity_max = 160.0
			mat.scale_min = 0.30
			mat.scale_max = 0.55
			_particulas.lifetime = 1.8
		"hojas":
			mat.gravity = Vector3(datos.velocidad_viento.x, 42.0, 0.0)
			mat.initial_velocity_min = 16.0
			mat.initial_velocity_max = 38.0
			mat.angular_velocity_min = -60.0
			mat.angular_velocity_max = 60.0
			mat.scale_min = 0.7
			mat.scale_max = 1.3
			_particulas.lifetime = 5.5
		_: # "polen"
			mat.gravity = Vector3(datos.velocidad_viento.x, datos.velocidad_viento.y, 0.0)
			mat.initial_velocity_min = 14.0
			mat.initial_velocity_max = 32.0
			mat.scale_min = 0.55
			mat.scale_max = 1.15
			_particulas.lifetime = 6.0

	var cantidad := datos.cantidad_particulas
	if _es_movil:
		cantidad = maxi(10, int(round(cantidad * 0.55)))
	_particulas.amount = cantidad
	_particulas.process_material = mat
	_particulas.emitting = true


func _aplicar_viento_vegetacion(escena: Node) -> void:
	if not ResourceLoader.exists(RUTA_MAT_VIENTO):
		return
	var mat_viento := load(RUTA_MAT_VIENTO) as ShaderMaterial
	if mat_viento == null:
		return
	for nodo in escena.find_children("*", "Sprite2D", true, false):
		var sprite := nodo as Sprite2D
		if sprite == null or sprite.material != null:
			continue
		var nombre := sprite.name.to_lower()
		if nombre.begins_with("hierba") or nombre.begins_with("flor") \
				or nombre.begins_with("planta") or nombre.begins_with("arbusto"):
			sprite.material = mat_viento


func _crear_textura_circulo() -> Texture2D:
	var grad := Gradient.new()
	grad.set_color(0, Color.WHITE)
	grad.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.95, 0.5)
	tex.width = 16
	tex.height = 16
	return tex
