class_name PerfilEnemigo
extends Resource
## Configuración modular de comportamiento y estadísticas para EnemigoModular.

@export var nombre: String = "Enemigo"
@export_range(1, 20, 1) var vida_maxima: int = 2
@export var color_cuerpo: Color = Color("e8434a")

@export_group("Movimiento y Detección")
@export var velocidad_patrulla: float = 70.0
@export var velocidad_persecucion: float = 135.0
@export var velocidad_embestida: float = 340.0
@export var rango_deteccion: float = 300.0
@export var rango_embestida: float = 160.0

@export_group("Tiempos")
@export_range(0.05, 1.5, 0.05) var tiempo_aviso_embestida: float = 0.35
@export_range(0.1, 2.0, 0.05) var duracion_embestida: float = 0.45
@export_range(0.2, 4.0, 0.1) var duracion_aturdido: float = 1.1

@export_group("Combate y Misiones")
@export var fuerza_empuje_jugador: float = 320.0
@export var quita_vida: bool = false
@export var vulnerable_a_patada: bool = true
@export var vulnerable_a_hielo: bool = true
@export var clave_mision_derrota: String = ""
