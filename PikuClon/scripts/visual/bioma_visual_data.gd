class_name BiomaVisualData
extends Resource
## Configuración atmosférica y de postprocesado 2D por bioma.

@export var nombre_bioma: String = "Pueblo"
@export var tinte_ambiente: Color = Color.WHITE

@export_group("Postprocesado")
@export var usar_glow: bool = true
@export_range(0.0, 1.5, 0.05) var intensidad_glow: float = 0.35
@export_range(0.8, 2.0, 0.05) var umbral_glow: float = 1.08
@export_range(0.5, 1.5, 0.05) var saturacion: float = 1.08
@export_range(0.7, 1.4, 0.05) var contraste: float = 1.03

@export_group("Partículas Ambientales")
@export_enum("ninguna", "polen", "nieve", "arena", "luciernagas", "ceniza", "petalos", "brasas", "lluvia", "hojas") var tipo_particulas: String = "polen"
@export var color_particulas: Color = Color("fff3d6")
@export_range(0, 300, 4) var cantidad_particulas: int = 24
@export var velocidad_viento: Vector2 = Vector2(18.0, 8.0)
