extends CharacterBody2D

@export_group("Movimiento")
@export var velocidad_maxima: float = 290.0
@export var velocidad_rodar: float = 440.0
@export var aceleracion_suelo: float = 1900.0
@export var friccion_suelo: float = 1700.0
@export var friccion_rodar: float = 190.0
@export var aceleracion_aire: float = 1200.0
@export var friccion_aire: float = 350.0

@export_group("Salto y Gravedad")
@export var velocidad_salto: float = -560.0
@export var gravedad_subida: float = 1200.0
@export var gravedad_bajada: float = 1650.0
@export var coyote_time: float = 0.10

@export_group("Interaccion Fisica")
@export var fuerza_empuje: float = 60.0
@export var fuerza_patada_x: float = 520.0
@export var fuerza_patada_y: float = -260.0
@export var enfriamiento_patada: float = 0.32

@export_group("Poderes")
@export var radio_grito: float = 320.0
@export var radio_hielo: float = 280.0
@export var enfriamiento_grito: float = 2.2
@export var enfriamiento_hielo: float = 1.4
@export var enfriamiento_talisman: float = 12.0
@export var duracion_escudo: float = 6.0

@export_group("Movimientos especiales")
@export var velocidad_doble_salto: float = -470.0
@export var impulso_patada_voladora: float = 780.0
@export var enfriamiento_voladora: float = 0.55

@export_group("Camara")
@export var camara_limite_izquierdo: int = 0
@export var camara_limite_superior: int = 0
@export var camara_limite_derecho: int = 1152
@export var camara_limite_inferior: int = 648
@export var camara_suavizado: float = 7.0

@export_group("Nivel")
@export var nombre_zona: String = "Pueblo"

@export_group("Game Feel")
@export var perfil_fisica: PerfilFisicaPiku

const CAPA_MUNDO := 1 << 0         # 1 (Mundo)
const CAPA_JUGADOR := 1 << 1       # 2 (Jugador)
const CAPA_ENEMIGOS := 1 << 2      # 4 (Enemigos)
const CAPA_INTERACTIVOS := 1 << 3  # 8 (Interactivos)
const CAPA_PELIGROS := 1 << 4      # 16 (Peligros)
const CAPA_ATAQUES := 1 << 5       # 32 (Ataques)

var direccion_mirada: float = 1.0
var tiempo_caminar: float = 0.0
var temporizador_patada: float = 0.0
var temporizador_anim_patada: float = 0.0
var temporizador_coyote: float = 0.0
var _temporizador_buffer_salto: float = 0.0
var _vel_y_previa: float = 0.0
var _salto_en_ascenso: bool = false
var _patada_activa_tipo: String = ""
var _patada_activa_tiempo: float = 0.0
var _muriendo: bool = false
var tiempo_aterrizaje: float = 0.0
var estaba_en_suelo: bool = false
var en_bolita: bool = false
var _en_rizo: bool = false
var _saltos_usados: int = 0
var _giro_pendiente: float = 0.0
var _estela_restante: float = 0.0
var _invulnerable: float = 0.0
var _sonido_doble_salto: AudioStreamPlayer
var _sonido_patada_voladora: AudioStreamPlayer
var _sonido_grito: AudioStreamPlayer
var _sonido_hielo: AudioStreamPlayer
var _sonido_escudo: AudioStreamPlayer
var _cd_grito: float = 0.0
var _cd_hielo: float = 0.0
var _cd_talisman: float = 0.0
var _escudo_restante: float = 0.0
var escudo_activo: bool = false
var _camara: Camera2D
var _camara_zoom_base: Vector2 = Vector2.ONE
var _burbuja: Polygon2D
var _polvo_correr: CPUParticles2D
var _estela_voladora: Line2D
var _puntos_estela: Array[Vector2] = []
var _forma_pie_check: CapsuleShape2D
var _cinematica: CinematicaElastica
var _sistema_patada: SistemaPatada

@onready var colision_cuerpo: CollisionShape2D = $CollisionShape2D
@onready var cuerpo_visual: Node2D = $CuerpoVisual
@onready var torso: Node2D = $CuerpoVisual/Torso
@onready var pierna_izq: Line2D = $CuerpoVisual/PiernaIzq
@onready var pierna_der: Line2D = $CuerpoVisual/PiernaDer
@onready var ojos: Node2D = $CuerpoVisual/Ojos
@onready var zona_patada: Area2D = $ZonaPatada
@onready var efecto_patada: Polygon2D = $ZonaPatada/EfectoPatada
@onready var sonido_salto: AudioStreamPlayer = get_node_or_null("SonidoSalto")
@onready var sonido_patada: AudioStreamPlayer = get_node_or_null("SonidoPatada")


const TEXTURAS_VESTUARIO := {
	"sombrero": {
		"copa": "res://recursos/vestuario/sombrero_copa.svg",
		"helice": "res://recursos/vestuario/sombrero_helice.svg",
		"corona": "res://recursos/vestuario/sombrero_corona.svg",
		"corona_real": "res://recursos/vestuario/sombrero_corona_real.svg",
		"tiroles": "res://recursos/vestuario/sombrero_tiroles.svg",
		"sombrero_tiroles": "res://recursos/vestuario/sombrero_tiroles.svg",
		"bombin": "res://recursos/vestuario/sombrero_bombin.svg",
		"ninja": "res://recursos/vestuario/banda_ninja.svg",
	},
	"gafas": {
		"sol": "res://recursos/vestuario/gafas_sol.svg",
		"estrella": "res://recursos/vestuario/gafas_estrella.svg",
		"monoculo": "res://recursos/vestuario/gafas_monoculo.svg",
	},
	"guantes": {
		"blancos": "res://recursos/vestuario/guantes_blancos.svg",
	},
	"corbata": {
		"corbata": "res://recursos/vestuario/corbata.svg",
	},
	"camisa": {
		"rayas": "res://recursos/vestuario/camisa_rayas.svg",
	},
}

var _capas_vestuario: Dictionary = {}


func _ready() -> void:
	floor_max_angle = deg_to_rad(65.0)
	floor_snap_length = 12.0
	_configurar_capas_fisica()
	_configurar_controles()
	_crear_sonidos_nuevos()
	add_to_group("jugador")
	efecto_patada.visible = false
	_aplicar_punto_aparicion()
	_configurar_camara()
	_configurar_game_feel()
	_configurar_vestuario()
	GameState.zona_actual = nombre_zona
	GameState.mision_actualizada.emit()
	GameState.vestuario_cambiado.connect(_actualizar_vestuario)
	GameState.vestuario_cambiado.connect(_actualizar_lampara)
	_crear_lampara()
	_actualizar_vestuario()
	_actualizar_lampara()


func _exit_tree() -> void:
	if _sistema_patada != null and is_instance_valid(_sistema_patada):
		_sistema_patada.cancelar_hitstop()
	if Engine.time_scale != 1.0:
		Engine.time_scale = 1.0


func _configurar_capas_fisica() -> void:
	# Jugador en capa 2 (Jugador) manteniendo compatibilidad con capa 1 (Mundo) para los 51 niveles actuales.
	collision_layer = CAPA_MUNDO | CAPA_JUGADOR
	collision_mask = CAPA_MUNDO | CAPA_ENEMIGOS | CAPA_INTERACTIVOS | CAPA_PELIGROS
	if zona_patada != null:
		zona_patada.collision_layer = CAPA_ATAQUES
		zona_patada.collision_mask = CAPA_MUNDO | CAPA_ENEMIGOS | CAPA_INTERACTIVOS | CAPA_PELIGROS
	if colision_cuerpo != null and colision_cuerpo.shape != null:
		colision_cuerpo.shape = colision_cuerpo.shape.duplicate()


func _configurar_game_feel() -> void:
	if perfil_fisica == null:
		var ruta_defecto := "res://recursos/datos/fisica_piku_default.tres"
		if ResourceLoader.exists(ruta_defecto):
			perfil_fisica = load(ruta_defecto) as PerfilFisicaPiku
		if perfil_fisica == null:
			perfil_fisica = PerfilFisicaPiku.new()

	if torso != null and torso.material == null:
		var ruta_shader := "res://recursos/shaders/brillo_impacto.gdshader"
		if ResourceLoader.exists(ruta_shader):
			var mat := ShaderMaterial.new()
			mat.shader = load(ruta_shader) as Shader
			torso.material = mat

	_crear_efectos_jugador()

	_cinematica = get_node_or_null("CinematicaElastica") as CinematicaElastica
	if _cinematica == null:
		_cinematica = CinematicaElastica.new()
		_cinematica.name = "CinematicaElastica"
		add_child(_cinematica)
	_cinematica.configurar(self, cuerpo_visual, torso, ojos, pierna_izq, pierna_der, perfil_fisica)

	_sistema_patada = get_node_or_null("SistemaPatada") as SistemaPatada
	if _sistema_patada == null:
		_sistema_patada = SistemaPatada.new()
		_sistema_patada.name = "SistemaPatada"
		add_child(_sistema_patada)
	_sistema_patada.configurar(self, zona_patada, _camara, perfil_fisica)


func _crear_efectos_jugador() -> void:
	_polvo_correr = CPUParticles2D.new()
	_polvo_correr.name = "PolvoCorrer"
	_polvo_correr.position = Vector2(0.0, 34.0)
	_polvo_correr.amount = 8
	_polvo_correr.lifetime = 0.28
	_polvo_correr.local_coords = false
	_polvo_correr.emitting = false
	_polvo_correr.direction = Vector2(0.0, -1.0)
	_polvo_correr.spread = 55.0
	_polvo_correr.gravity = Vector2(0.0, -24.0)
	_polvo_correr.initial_velocity_min = 16.0
	_polvo_correr.initial_velocity_max = 38.0
	_polvo_correr.scale_amount_min = 3.5
	_polvo_correr.scale_amount_max = 6.0
	_polvo_correr.color = Color(0.95, 0.92, 0.85, 0.85)
	_polvo_correr.z_index = 3
	add_child(_polvo_correr)

	_estela_voladora = Line2D.new()
	_estela_voladora.name = "EstelaVoladora"
	_estela_voladora.top_level = true
	_estela_voladora.width = 16.0
	_estela_voladora.default_color = Color(0.55, 0.91, 1.0, 0.82)
	_estela_voladora.begin_cap_mode = Line2D.LINE_CAP_ROUND
	_estela_voladora.end_cap_mode = Line2D.LINE_CAP_ROUND
	_estela_voladora.joint_mode = Line2D.LINE_JOINT_ROUND
	_estela_voladora.z_index = 3
	var curva := Curve.new()
	curva.add_point(Vector2(0.0, 0.15))
	curva.add_point(Vector2(1.0, 1.0))
	_estela_voladora.width_curve = curva
	add_child(_estela_voladora)


var _objeto_mano: Sprite2D
var _luz_mano: Sprite2D
const TEXTURAS_MANO := {
	"lampara": "res://recursos/sprites/lampara_maravillas.svg",
	"antorcha": "res://recursos/sprites/antorcha.svg",
}


func _crear_lampara() -> void:
	_objeto_mano = Sprite2D.new()
	_objeto_mano.name = "ObjetoMano"
	_objeto_mano.scale = Vector2(0.32, 0.32)
	_objeto_mano.position = Vector2(0, -2)
	_objeto_mano.visible = false
	add_child(_objeto_mano)

	_luz_mano = Sprite2D.new()
	_luz_mano.name = "LuzMano"
	_luz_mano.set_script(load("res://scripts/luz_portatil.gd"))
	_luz_mano.visible = false
	add_child(_luz_mano)
	_actualizar_lampara()


func _actualizar_lampara() -> void:
	if _objeto_mano == null:
		return
	var equipado := GameState.obtener_equipado("lampara")
	var visible_mano := TEXTURAS_MANO.has(equipado) and GameState.objeto_mano_sacado
	_objeto_mano.visible = visible_mano
	_luz_mano.visible = visible_mano
	if visible_mano:
		_objeto_mano.texture = load(TEXTURAS_MANO[equipado])
		var desfase := Vector2(direccion_mirada * 20.0, -2)
		_objeto_mano.position = desfase
		_objeto_mano.flip_h = direccion_mirada < 0.0
		_luz_mano.position = desfase
		_luz_mano.scale = Vector2.ONE * (0.9 if equipado == "antorcha" else 0.7)


func _crear_burbuja() -> void:
	_burbuja = Polygon2D.new()
	_burbuja.name = "EscudoBurbuja"
	var puntos := PackedVector2Array()
	for i in range(28):
		var a := TAU * float(i) / 28.0
		puntos.append(Vector2(cos(a) * 48.0, sin(a) * 54.0))
	_burbuja.polygon = puntos
	_burbuja.color = Color(0.55, 0.9, 1.0, 0.3)
	_burbuja.position = Vector2(0, -8)
	_burbuja.z_index = 4
	_burbuja.visible = false
	add_child(_burbuja)


func _crear_sonidos_nuevos() -> void:
	_sonido_doble_salto = AudioStreamPlayer.new()
	_sonido_doble_salto.stream = load("res://recursos/sonidos/doble_salto.wav")
	add_child(_sonido_doble_salto)

	_sonido_patada_voladora = AudioStreamPlayer.new()
	_sonido_patada_voladora.stream = load("res://recursos/sonidos/patada_voladora.wav")
	add_child(_sonido_patada_voladora)

	_sonido_grito = AudioStreamPlayer.new()
	_sonido_grito.stream = load("res://recursos/sonidos/grito.wav")
	add_child(_sonido_grito)

	_sonido_hielo = AudioStreamPlayer.new()
	_sonido_hielo.stream = load("res://recursos/sonidos/hielo.wav")
	add_child(_sonido_hielo)

	_sonido_escudo = AudioStreamPlayer.new()
	_sonido_escudo.stream = load("res://recursos/sonidos/escudo.wav")
	add_child(_sonido_escudo)

	_crear_burbuja()


func _configurar_vestuario() -> void:
	var capa_camisa := Sprite2D.new()
	capa_camisa.name = "CapaCamisa"
	capa_camisa.position = Vector2(0.0, 5.0)
	cuerpo_visual.add_child(capa_camisa)
	cuerpo_visual.move_child(capa_camisa, torso.get_index() + 1)

	var capa_corbata := Sprite2D.new()
	capa_corbata.name = "CapaCorbata"
	capa_corbata.position = Vector2(0.0, 5.0)
	cuerpo_visual.add_child(capa_corbata)
	cuerpo_visual.move_child(capa_corbata, capa_camisa.get_index() + 1)

	var capa_guantes := Sprite2D.new()
	capa_guantes.name = "CapaGuantes"
	capa_guantes.position = Vector2(0.0, 2.0)
	cuerpo_visual.add_child(capa_guantes)

	var capa_gafas := Sprite2D.new()
	capa_gafas.name = "CapaGafas"
	capa_gafas.position = Vector2(0.0, 0.0)
	ojos.add_child(capa_gafas)

	var capa_sombrero := Sprite2D.new()
	capa_sombrero.name = "CapaSombrero"
	capa_sombrero.position = Vector2(0.0, -40.0)
	cuerpo_visual.add_child(capa_sombrero)

	_capas_vestuario = {
		"camisa": capa_camisa,
		"corbata": capa_corbata,
		"guantes": capa_guantes,
		"gafas": capa_gafas,
		"sombrero": capa_sombrero,
	}


func _actualizar_vestuario() -> void:
	for categoria in _capas_vestuario.keys():
		var sprite: Sprite2D = _capas_vestuario[categoria]
		var id_equipado := GameState.obtener_equipado(categoria)
		if id_equipado.is_empty():
			sprite.texture = null
			sprite.visible = false
		else:
			var rutas: Dictionary = TEXTURAS_VESTUARIO.get(categoria, {})
			var ruta: String = rutas.get(id_equipado, "")
			if ruta.is_empty():
				sprite.texture = null
				sprite.visible = false
			else:
				sprite.texture = load(ruta)
				sprite.visible = true


func _configurar_camara() -> void:
	var camara: Camera2D = get_node_or_null("Camera2D")
	if camara == null:
		camara = Camera2D.new()
		camara.name = "Camera2D"
		add_child(camara)
	_camara_zoom_base = camara.zoom
	camara.limit_left = camara_limite_izquierdo
	camara.limit_top = camara_limite_superior
	camara.limit_right = camara_limite_derecho
	camara.limit_bottom = camara_limite_inferior
	camara.position_smoothing_enabled = true
	camara.position_smoothing_speed = camara_suavizado
	camara.enabled = true
	_camara = camara
	_ajustar_zoom_camara_a_limites()
	camara.reset_smoothing()
	var vp := get_viewport()
	if vp != null and not vp.size_changed.is_connected(_ajustar_zoom_camara_a_limites):
		vp.size_changed.connect(_ajustar_zoom_camara_a_limites)


func _ajustar_zoom_camara_a_limites() -> void:
	if _camara == null or not is_inside_tree():
		return
	var vp_size := get_viewport_rect().size
	if vp_size.x < 320.0 or vp_size.y < 240.0:
		return
	var span_x := float(camara_limite_derecho - camara_limite_izquierdo)
	var span_y := float(camara_limite_inferior - camara_limite_superior)
	var z_req := maxf(_camara_zoom_base.x, _camara_zoom_base.y)
	if span_x > 0.0:
		z_req = maxf(z_req, vp_size.x / span_x)
	if span_y > 0.0:
		z_req = maxf(z_req, vp_size.y / span_y)
	_camara.zoom = Vector2(z_req, z_req)


var _tiempo_bloqueo_lanzamiento: float = 0.0


func _aplicar_punto_aparicion() -> void:
	if GameState.punto_aparicion.is_empty():
		return
	var escena_actual: Node = get_parent()
	if escena_actual == null:
		escena_actual = get_tree().current_scene
	if escena_actual == null:
		return
	var marcador := escena_actual.find_child(GameState.punto_aparicion, true, false)
	if marcador is Node2D:
		global_position = (marcador as Node2D).global_position
	GameState.punto_aparicion = ""


func _unhandled_input(event: InputEvent) -> void:
	if OS.is_debug_build() and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		get_tree().reload_current_scene()


func _physics_process(delta: float) -> void:
	if _en_rizo or _muriendo:
		return
	if _tiempo_bloqueo_lanzamiento > 0.0:
		_tiempo_bloqueo_lanzamiento = maxf(0.0, _tiempo_bloqueo_lanzamiento - delta)
	if _invulnerable > 0.0:
		_invulnerable = maxf(0.0, _invulnerable - delta)
		if cuerpo_visual != null:
			var fase_parpadeo := fmod(_invulnerable * 16.0, 2.0)
			cuerpo_visual.modulate.a = 0.38 if fase_parpadeo < 1.0 else 1.0
			if _invulnerable <= 0.0:
				cuerpo_visual.modulate = Color.WHITE
	if _cd_grito > 0.0:
		_cd_grito = maxf(0.0, _cd_grito - delta)
	if _cd_hielo > 0.0:
		_cd_hielo = maxf(0.0, _cd_hielo - delta)
	if _cd_talisman > 0.0:
		_cd_talisman = maxf(0.0, _cd_talisman - delta)
	if _escudo_restante > 0.0:
		_escudo_restante -= delta
		escudo_activo = true
		_burbuja.visible = true
		_burbuja.rotation += delta * 1.6
		_burbuja.color.a = 0.3 if _escudo_restante > 1.2 else 0.3 * maxf(_escudo_restante, 0.0) / 1.2
		if _escudo_restante <= 0.0:
			_escudo_restante = 0.0
			escudo_activo = false
			_burbuja.visible = false
			Efectos.anillo(global_position, Color(0.6, 0.9, 1.0), 74.0, 4.0, 0.4)

	if _sistema_patada != null:
		_sistema_patada.actualizar_camara(delta, direccion_mirada, velocity.x, velocidad_maxima)

	if temporizador_patada > 0.0:
		temporizador_patada = maxf(0.0, temporizador_patada - delta)
	if temporizador_anim_patada > 0.0:
		temporizador_anim_patada = maxf(0.0, temporizador_anim_patada - delta)
		if temporizador_anim_patada <= 0.0:
			efecto_patada.visible = false
			zona_patada.scale = Vector2(direccion_mirada, 1.0)
	if tiempo_aterrizaje > 0.0:
		tiempo_aterrizaje = maxf(0.0, tiempo_aterrizaje - delta)
	if _temporizador_buffer_salto > 0.0:
		_temporizador_buffer_salto = maxf(0.0, _temporizador_buffer_salto - delta)

	var salto_recien_pulsado := Input.is_action_just_pressed("saltar")
	if salto_recien_pulsado:
		_temporizador_buffer_salto = perfil_fisica.jump_buffer_time

	# Coyote time y aterrizaje elástico proporcional a la velocidad de caída
	var coyote_efectivo := perfil_fisica.coyote_time if perfil_fisica != null else coyote_time
	if is_on_floor():
		_salto_en_ascenso = false
		if not estaba_en_suelo:
			var fuerza_caida := maxf(_vel_y_previa, 0.0)
			if en_bolita and fuerza_caida >= perfil_fisica.velocidad_rebote_bolita_min:
				velocity.y = -fuerza_caida * perfil_fisica.rebote_bolita_factor
				if _cinematica != null:
					_cinematica.impulsar_deformacion(Vector2(1.24, 0.78), Vector2(-1.4, 1.4))
				Efectos.polvo(global_position + Vector2(0.0, 30.0), 0.0, 4,
						Color(0.95, 0.92, 0.85, 0.88), 30.0)
			else:
				if _cinematica != null:
					_cinematica.impulsar_aterrizaje(fuerza_caida)
				tiempo_aterrizaje = lerpf(0.06, 0.14, clampf(fuerza_caida / 620.0, 0.0, 1.0))
				if fuerza_caida > 220.0:
					Efectos.polvo(global_position + Vector2(0.0, 34.0), 0.0,
							4 if fuerza_caida < 450.0 else 6,
							Color(0.95, 0.92, 0.85, 0.88), 32.0)
		temporizador_coyote = coyote_efectivo
		_saltos_usados = 0
	else:
		temporizador_coyote = maxf(0.0, temporizador_coyote - delta)
		if estaba_en_suelo and _saltos_usados == 0:
			# Se cayó de una plataforma: consume el salto base, mantiene saltos aéreos.
			_saltos_usados = 1
	estaba_en_suelo = is_on_floor()

	# Gravedad diferenciada con flotación sutil en el ápice del salto
	if not is_on_floor():
		var grav := gravedad_subida if velocity.y < 0.0 else gravedad_bajada
		if absf(velocity.y) < perfil_fisica.gravedad_apice_umbral:
			grav *= perfil_fisica.gravedad_apice_multiplicador
		velocity.y += grav * delta
		if velocity.y >= 0.0:
			_salto_en_ascenso = false

	# Salto con jump buffer, coyote time, altura variable y doble/triple salto
	if _temporizador_buffer_salto > 0.0 and temporizador_coyote > 0.0:
		_hacer_salto(false)
		_temporizador_buffer_salto = 0.0
	elif salto_recien_pulsado and _saltos_usados < _max_saltos():
		_hacer_salto(true)
		_temporizador_buffer_salto = 0.0

	# Corte suave de salto variable al soltar "saltar" durante el ascenso
	if _salto_en_ascenso and not Input.is_action_pressed("saltar") \
			and velocity.y < -120.0 and _tiempo_bloqueo_lanzamiento <= 0.0 and _estela_restante <= 0.0:
		velocity.y *= perfil_fisica.corte_salto_factor
		_salto_en_ascenso = false

	# Estela limpia Line2D durante la patada voladora
	_actualizar_estela_voladora(delta)

	# Modo bolita / rodar (S o Flecha Abajo) con comprobación segura de techo bajo
	var era_bolita := en_bolita
	var quiere_bolita := Input.is_action_pressed("agacharse")
	if not quiere_bolita and en_bolita:
		if _tiene_techo_bajo():
			quiere_bolita = true
	en_bolita = quiere_bolita
	_actualizar_colision_bolita()
	if en_bolita != era_bolita and _cinematica != null:
		_cinematica.impulsar_cambio_bolita(en_bolita)

	# Movimiento lateral fluido y conservación de velocidad en rampas
	var entrada_x := Input.get_axis("mover_izquierda", "mover_derecha")
	var vel_objetivo := velocidad_rodar if en_bolita else velocidad_maxima
	if en_bolita and is_on_floor():
		var normal_suelo := get_floor_normal()
		if absf(normal_suelo.x) > 0.05:
			velocity.x += normal_suelo.x * perfil_fisica.aceleracion_rampa_bolita * delta

	if _tiempo_bloqueo_lanzamiento > 0.0:
		if entrada_x != 0.0:
			direccion_mirada = sign(entrada_x)
			velocity.x += entrada_x * aceleracion_aire * 0.35 * delta
	elif entrada_x != 0.0:
		direccion_mirada = sign(entrada_x)
		var accel := aceleracion_suelo if is_on_floor() else aceleracion_aire
		if en_bolita:
			accel *= 0.85
		if en_bolita and absf(velocity.x) > vel_objetivo and signf(velocity.x) == signf(entrada_x):
			pass
		else:
			velocity.x = move_toward(velocity.x, entrada_x * vel_objetivo, accel * delta)
	else:
		var fric := friccion_rodar if (en_bolita and is_on_floor()) else (friccion_suelo if is_on_floor() else friccion_aire)
		velocity.x = move_toward(velocity.x, 0.0, fric * delta)

	# Actualizar orientación de la zona de patada y objeto en mano
	zona_patada.position.x = direccion_mirada * 34.0
	if temporizador_anim_patada <= 0.0:
		zona_patada.scale = Vector2(direccion_mirada, 1.0)
	if _objeto_mano != null and _objeto_mano.visible:
		var desfase_mano := direccion_mirada * 20.0
		_objeto_mano.position.x = desfase_mano
		_objeto_mano.flip_h = direccion_mirada < 0.0
		if _luz_mano != null:
			_luz_mano.position.x = desfase_mano

	# Ventana activa de impacto de patada (evita fallos al girar o durante patada voladora)
	if _patada_activa_tiempo > 0.0:
		_patada_activa_tiempo = maxf(0.0, _patada_activa_tiempo - delta)
		if _golpear_zona(_patada_activa_tipo) and _patada_activa_tipo == "voladora":
			_patada_activa_tiempo = 0.0
			_estela_restante = 0.0
		if _patada_activa_tiempo <= 0.0:
			_patada_activa_tipo = ""

	# Acción de patada (E o Espacio)
	if Input.is_action_just_pressed("patada") and temporizador_patada <= 0.0 \
			and not en_bolita and not GameState.dialogo_abierto:
		_ejecutar_patada()

	# Poderes aprendidos
	if Input.is_action_just_pressed("grito") and GameState.grito_aprendido \
			and _cd_grito <= 0.0 and not GameState.dialogo_abierto:
		_ejecutar_grito()
	if Input.is_action_just_pressed("hielo") and GameState.hielo_aprendido \
			and _cd_hielo <= 0.0 and not GameState.dialogo_abierto:
		_ejecutar_hielo()
	if Input.is_action_just_pressed("talisman") and GameState.talisman_obtenido \
			and _cd_talisman <= 0.0 and not GameState.dialogo_abierto:
		_activar_talisman()
	if Input.is_action_just_pressed("alternar_luz") \
			and not GameState.obtener_equipado("lampara").is_empty() \
			and not GameState.dialogo_abierto:
		var sacado := GameState.alternar_objeto_mano()
		Efectos.chispas(global_position + Vector2(direccion_mirada * 18.0, -2.0),
				Color(1.0, 0.85, 0.42) if sacado else Color(0.75, 0.78, 0.85), 6, 36.0, 0.25)

	# Polvo ligero al correr en el suelo
	if _polvo_correr != null:
		var corriendo := is_on_floor() and absf(velocity.x) > 120.0
		_polvo_correr.emitting = corriendo
		if corriendo:
			_polvo_correr.direction.x = -signf(velocity.x) * 0.65

	_vel_y_previa = velocity.y
	move_and_slide()
	_empujar_cuerpos_fisicos()
	_animar_personaje(delta, entrada_x)


func _hacer_salto(es_doble: bool) -> void:
	if es_doble:
		if _saltos_usados >= _max_saltos():
			return
		_saltos_usados += 1
		velocity.y = velocidad_doble_salto
		temporizador_coyote = 0.0
		_salto_en_ascenso = true
		if _cinematica != null:
			_cinematica.impulsar_deformacion(perfil_fisica.stretch_doble_salto, Vector2(1.4, -1.4))
		_giro_pendiente = TAU
		Efectos.anillo(global_position + Vector2(0, 18), Color(1.0, 0.86, 0.42),
				78.0, 5.0, 0.45)
		Efectos.chispas(global_position + Vector2(0, 20), Color(1.0, 0.95, 0.62),
				9, 46.0, 0.35)
		if _sonido_doble_salto:
			Efectos.reproducir_sfx_nodo(_sonido_doble_salto, true)
	else:
		_saltos_usados = 1
		velocity.y = velocidad_salto
		temporizador_coyote = 0.0
		_salto_en_ascenso = true
		if _cinematica != null:
			_cinematica.impulsar_deformacion(perfil_fisica.stretch_salto, Vector2(1.2, -1.2))
		Efectos.polvo(global_position + Vector2(0.0, 34.0), -direccion_mirada * 0.3, 4,
				Color(0.95, 0.92, 0.85, 0.88), 24.0)
		if sonido_salto:
			Efectos.reproducir_sfx_nodo(sonido_salto, true)


func _tiene_techo_bajo() -> bool:
	if colision_cuerpo == null or not (colision_cuerpo.shape is CapsuleShape2D):
		return test_move(global_transform, Vector2(0.0, -32.0))
	var cap := colision_cuerpo.shape as CapsuleShape2D
	if _forma_pie_check == null:
		_forma_pie_check = CapsuleShape2D.new()
	_forma_pie_check.radius = maxf(cap.radius - 2.0, 4.0)
	_forma_pie_check.height = 74.0
	var consulta := PhysicsShapeQueryParameters2D.new()
	consulta.shape = _forma_pie_check
	consulta.transform = global_transform
	consulta.collision_mask = CAPA_MUNDO | CAPA_INTERACTIVOS
	consulta.exclude = [get_rid()]
	return not get_world_2d().direct_space_state.intersect_shape(consulta, 1).is_empty()


func _actualizar_estela_voladora(delta: float) -> void:
	if _estela_voladora == null:
		return
	if _estela_restante > 0.0:
		_estela_restante = maxf(0.0, _estela_restante - delta)
		_puntos_estela.append(global_position + Vector2(0.0, -4.0))
		if _puntos_estela.size() > 10:
			_puntos_estela.pop_front()
		_estela_voladora.points = PackedVector2Array(_puntos_estela)
	elif not _puntos_estela.is_empty():
		_puntos_estela.pop_front()
		_estela_voladora.points = PackedVector2Array(_puntos_estela)


func _actualizar_colision_bolita() -> void:
	if colision_cuerpo and colision_cuerpo.shape is CapsuleShape2D:
		var cap := colision_cuerpo.shape as CapsuleShape2D
		if en_bolita:
			cap.height = 44.0
			colision_cuerpo.position.y = 16.0
		else:
			cap.height = 76.0
			colision_cuerpo.position.y = 0.0


func _empujar_cuerpos_fisicos() -> void:
	for i in get_slide_collision_count():
		var colision := get_slide_collision(i)
		var objeto := colision.get_collider()
		if objeto is RigidBody2D:
			var normal := colision.get_normal()
			var impulso := Vector2(-normal.x, 0.0) * fuerza_empuje
			if impulso.length() > 0.0:
				objeto.apply_central_impulse(impulso)


func _ejecutar_patada() -> void:
	if not is_on_floor() and GameState.patada_voladora_aprendida:
		_ejecutar_patada_voladora()
		return

	temporizador_patada = enfriamiento_patada
	temporizador_anim_patada = 0.18
	efecto_patada.visible = false
	zona_patada.position.x = direccion_mirada * 34.0
	zona_patada.scale = Vector2(direccion_mirada, 1.0)
	if _sistema_patada != null:
		_sistema_patada.iniciar_ataque()
	if _cinematica != null and perfil_fisica != null:
		_cinematica.impulsar_deformacion(perfil_fisica.squash_patada)
	if sonido_patada:
		Efectos.reproducir_sfx_nodo(sonido_patada, true)
	var origen := global_position + Vector2(direccion_mirada * 30.0, 4.0)
	Efectos.corte(origen, direccion_mirada, Color(1.0, 0.92, 0.55, 0.95), 1.0, 0.22)
	Efectos.corte(origen + Vector2(direccion_mirada * 8.0, -6.0), direccion_mirada,
			Color(1.0, 1.0, 1.0, 0.7), 0.62, 0.18)
	Efectos.chispas(origen + Vector2(direccion_mirada * 18.0, 6.0),
			Color(1.0, 0.88, 0.45), 6, 34.0, 0.3)
	var tipo_golpe := "aereo" if not is_on_floor() else "normal"
	_patada_activa_tipo = tipo_golpe
	_patada_activa_tiempo = 0.09
	_golpear_zona(tipo_golpe)


func _ejecutar_patada_voladora() -> void:
	temporizador_patada = enfriamiento_voladora
	temporizador_anim_patada = 0.36
	efecto_patada.visible = false
	zona_patada.position.x = direccion_mirada * 34.0
	zona_patada.scale = Vector2(direccion_mirada * 1.7, 1.4)
	if _sistema_patada != null:
		_sistema_patada.iniciar_ataque()
	Efectos.corte(global_position + Vector2(direccion_mirada * 40.0, 4.0), direccion_mirada,
			Color(0.6, 0.95, 1.0, 0.95), 1.5, 0.3)
	velocity.x = direccion_mirada * impulso_patada_voladora
	velocity.y = minf(velocity.y, -150.0)
	_salto_en_ascenso = false
	_estela_restante = 0.36
	_puntos_estela.clear()
	_puntos_estela.append(global_position + Vector2(0.0, -4.0))
	if _cinematica != null:
		_cinematica.impulsar_deformacion(Vector2(1.24, 0.84), Vector2(-1.2, 1.0))
	if _sonido_patada_voladora:
		Efectos.reproducir_sfx_nodo(_sonido_patada_voladora, true)
	Efectos.anillo(global_position, Color(0.6, 0.92, 1.0), 56.0, 3.0, 0.3)
	Efectos.destello(global_position + Vector2(direccion_mirada * 30.0, 8.0),
			Color(0.9, 0.98, 1.0), 26.0)
	_patada_activa_tipo = "voladora"
	_patada_activa_tiempo = 0.34
	if _golpear_zona("voladora"):
		_patada_activa_tiempo = 0.0
		_patada_activa_tipo = ""
		_estela_restante = 0.0


func _ejecutar_grito() -> void:
	_cd_grito = enfriamiento_grito
	if _sistema_patada != null:
		_sistema_patada.sacudir_camara(0.85)
	if _cinematica != null:
		_cinematica.impulsar_deformacion(Vector2(0.76, 1.28), Vector2(1.5, -1.5))
	Efectos.flash_impacto(torso, Color(1.0, 0.84, 0.38), 0.22)
	if _sonido_grito:
		Efectos.reproducir_sfx_nodo(_sonido_grito, false)
	Efectos.onda(global_position + Vector2(0, -6), Color(1.0, 0.78, 0.32), radio_grito, 0.7)
	Efectos.anillo(global_position, Color(1, 1, 1, 0.85), radio_grito * 0.75, 5.0, 0.5)
	Efectos.chispas(global_position + Vector2(0, 6), Color(0.95, 0.9, 0.8), 14, 90.0, 0.5)

	for nodo in get_tree().get_nodes_in_group("destruible"):
		if nodo is Node2D and nodo.has_method("recibir_grito"):
			if (nodo as Node2D).global_position.distance_to(global_position) <= radio_grito:
				nodo.recibir_grito(direccion_mirada)
	for nodo in get_tree().get_nodes_in_group("enemigo"):
		if nodo is Node2D and nodo.has_method("recibir_grito"):
			if (nodo as Node2D).global_position.distance_to(global_position) <= radio_grito:
				nodo.recibir_grito(direccion_mirada)


func _ejecutar_hielo() -> void:
	_cd_hielo = enfriamiento_hielo
	if _sonido_hielo:
		Efectos.reproducir_sfx_nodo(_sonido_hielo, false)
	Efectos.flash_impacto(torso, Color(0.55, 0.90, 1.0), 0.20)
	Efectos.pulso_escarcha(torso, 0.72, 0.36)
	var centro := global_position + Vector2(direccion_mirada * 46.0, -4.0)
	Efectos.onda(centro, Color(0.55, 0.86, 1.0), radio_hielo * 0.75, 0.55)
	Efectos.destello(centro, Color(0.85, 0.97, 1.0), 42.0)
	Efectos.chispas(centro, Color(0.8, 0.95, 1.0), 16, 110.0, 0.5)

	for nodo in get_tree().get_nodes_in_group("enemigo"):
		if not (nodo is Node2D) or not nodo.has_method("congelar"):
			continue
		var delta_pos: Vector2 = (nodo as Node2D).global_position - global_position
		if delta_pos.length() > radio_hielo:
			continue
		if delta_pos.length() < 96.0 or signf(delta_pos.x) == direccion_mirada:
			nodo.congelar(4.5)


func _activar_talisman() -> void:
	_cd_talisman = enfriamiento_talisman
	_escudo_restante = duracion_escudo
	escudo_activo = true
	_burbuja.visible = true
	Efectos.flash_impacto(torso, Color(0.65, 0.96, 1.0), 0.24)
	if _cinematica != null:
		_cinematica.impulsar_deformacion(Vector2(0.84, 1.20), Vector2(0.8, -0.8))
	if _sonido_escudo:
		Efectos.reproducir_sfx_nodo(_sonido_escudo, false)
	Efectos.anillo(global_position, Color(0.55, 0.9, 1.0), 96.0, 6.0, 0.6)
	Efectos.chispas(global_position, Color(0.75, 0.95, 1.0), 12, 60.0, 0.4)


func recibir_dano(origen: Vector2) -> void:
	if _invulnerable > 0.0 or escudo_activo or _muriendo:
		return
	_invulnerable = 1.2
	# Garantiza que un golpe nunca deje bloqueado movimiento, patada o estela.
	_tiempo_bloqueo_lanzamiento = 0.0
	_estela_restante = 0.0
	_patada_activa_tiempo = 0.0
	_patada_activa_tipo = ""
	temporizador_anim_patada = 0.0
	temporizador_patada = minf(temporizador_patada, 0.15)
	_salto_en_ascenso = false
	if efecto_patada != null:
		efecto_patada.visible = false
	if zona_patada != null:
		zona_patada.scale = Vector2(direccion_mirada, 1.0)

	GameState.perder_vida()
	var dir := signf(global_position.x - origen.x)
	if dir == 0.0:
		dir = 1.0
	velocity = Vector2(dir * 260.0, -240.0)
	if _sistema_patada != null:
		_sistema_patada.sacudir_camara(0.65, Vector2(dir, -0.4))
	if _cinematica != null:
		_cinematica.impulsar_deformacion(Vector2(1.26, 0.74), Vector2(-1.5, 1.5))
	Efectos.flash_impacto(torso, Color(1.0, 0.42, 0.42), 0.22)

	if GameState.vidas <= 0:
		_muriendo = true
		if _sistema_patada != null:
			_sistema_patada.cancelar_hitstop()
		Engine.time_scale = 1.0
		await get_tree().create_timer(0.35, true, false, true).timeout
		if not is_inside_tree():
			return
		Engine.time_scale = 1.0
		GameState.reiniciar_vidas()
		get_tree().reload_current_scene()


## Impulsa al jugador en arco balístico (cañón volcánico / catapulta).
func lanzar_en_arco(velocidad_inicial: Vector2, tiempo_control_bloqueado: float = 0.5) -> void:
	_tiempo_bloqueo_lanzamiento = tiempo_control_bloqueado
	en_bolita = false
	_actualizar_colision_bolita()
	_saltos_usados = 1
	temporizador_coyote = 0.0
	velocity = velocidad_inicial
	if absf(velocidad_inicial.x) > 5.0:
		direccion_mirada = signf(velocidad_inicial.x)
	_giro_pendiente = TAU
	if _cinematica != null:
		_cinematica.impulsar_deformacion(Vector2(0.70, 1.34), Vector2(1.5, -1.5))
	if _sistema_patada != null:
		_sistema_patada.sacudir_camara(0.75, velocidad_inicial.normalized())
	if _sonido_patada_voladora != null:
		Efectos.reproducir_sfx_nodo(_sonido_patada_voladora, true)
	elif sonido_salto != null:
		Efectos.reproducir_sfx_nodo(sonido_salto, true)


func _max_saltos() -> int:
	var extra := 0
	if GameState.doble_salto_aprendido:
		extra += 1
	if GameState.genio_completado:
		extra += 1
	return 1 + extra


func _golpear_zona(tipo: String) -> bool:
	if _sistema_patada == null:
		return false
	var resultado := _sistema_patada.golpear_zona(tipo, direccion_mirada, fuerza_patada_x, fuerza_patada_y)
	if not bool(resultado.get("golpeo", false)):
		return false
	var retroceso: Vector2 = resultado.get("retroceso", Vector2.ZERO)
	velocity.x += retroceso.x
	if tipo == "voladora":
		velocity.y = retroceso.y
	return true


func _animar_personaje(delta: float, entrada_x: float) -> void:
	if _cinematica == null:
		return
	_giro_pendiente = _cinematica.actualizar(
		delta,
		entrada_x,
		direccion_mirada,
		en_bolita,
		tiempo_aterrizaje,
		temporizador_anim_patada,
		_giro_pendiente,
		velocidad_maxima
	)


func _configurar_controles() -> void:
	_asegurar_accion("mover_izquierda", [KEY_A, KEY_LEFT])
	_asegurar_accion("mover_derecha", [KEY_D, KEY_RIGHT])
	_asegurar_accion("saltar", [KEY_W, KEY_UP])
	_asegurar_accion("patada", [KEY_SPACE])
	_asegurar_accion("agacharse", [KEY_S, KEY_DOWN])
	_asegurar_accion("grito", [KEY_Q])
	_asegurar_accion("hielo", [KEY_F])
	_asegurar_accion("talisman", [KEY_T])
	_asegurar_accion("alternar_luz", [KEY_L])


func _asegurar_accion(nombre: String, teclas: Array[Key]) -> void:
	if InputMap.has_action(nombre):
		return
	InputMap.add_action(nombre)
	for tecla in teclas:
		var evento := InputEventKey.new()
		evento.keycode = tecla
		InputMap.action_add_event(nombre, evento)
