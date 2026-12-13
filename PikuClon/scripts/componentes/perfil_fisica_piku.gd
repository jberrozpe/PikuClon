class_name PerfilFisicaPiku
extends Resource
## Perfil configurable de game feel, elasticidad y patadas estilo Pikuniku.
## Se puede ajustar en caliente desde el Inspector sin tocar escenas ni scripts.

@export_group("Salto y Respuesta")
@export_range(0.0, 0.35, 0.01) var jump_buffer_time: float = 0.12
@export_range(0.0, 0.35, 0.01) var coyote_time: float = 0.11
@export_range(0.2, 0.9, 0.02) var corte_salto_factor: float = 0.50
@export var gravedad_apice_umbral: float = 75.0
@export_range(0.3, 1.0, 0.05) var gravedad_apice_multiplicador: float = 0.65

@export_group("Bolita y Rampas")
@export var aceleracion_rampa_bolita: float = 880.0
@export var velocidad_rebote_bolita_min: float = 340.0
@export_range(0.0, 0.8, 0.02) var rebote_bolita_factor: float = 0.34

@export_group("Elasticidad")
@export var rigidez_escala: float = 260.0
@export var amortiguacion_escala: float = 16.0
@export var squash_aterrizaje: Vector2 = Vector2(1.30, 0.72)
@export var stretch_salto: Vector2 = Vector2(0.76, 1.28)
@export var stretch_doble_salto: Vector2 = Vector2(0.70, 1.34)
@export var squash_patada: Vector2 = Vector2(1.18, 0.86)
@export var squash_entrar_bolita: Vector2 = Vector2(1.26, 0.74)
@export var stretch_salir_bolita: Vector2 = Vector2(0.80, 1.24)
@export var amplitud_ojos_x: float = 7.5
@export var amplitud_ojos_y: float = 3.5
@export var longitud_segmento_pierna: float = 15.0
@export var altura_suelo_pie: float = 26.0

@export_group("Patada y Game Feel")
@export_range(0.0, 0.08, 0.002) var hitstop_normal: float = 0.032
@export_range(0.0, 0.08, 0.002) var hitstop_voladora: float = 0.044
@export_range(0.01, 0.5, 0.01) var hitstop_escala_tiempo: float = 0.06
@export var sacudida_patada_normal: float = 0.42
@export var sacudida_patada_voladora: float = 0.90
@export var trauma_decaimiento: float = 1.85
@export var camara_look_ahead_x: float = 48.0
@export var camara_look_ahead_suavizado: float = 5.5
@export var impulso_patada_y_arco: float = -310.0
@export var torque_patada_rigido: float = 420.0
@export var multiplicador_patada_aerea: float = 1.15
@export var retroceso_normal: float = 78.0
@export var retroceso_voladora: float = 280.0
@export var impulso_vertical_voladora: float = -200.0
