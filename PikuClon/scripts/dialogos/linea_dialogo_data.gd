class_name LineaDialogoData
extends Resource
## Una línea individual dentro de una secuencia de diálogo o cinemática.

@export var hablante: String = ""
@export_multiline var texto: String = ""
@export var color_acento: Color = Color("3e8de3")
@export_range(10.0, 120.0, 1.0) var velocidad_caracteres: float = 42.0
@export_range(0.0, 15.0, 0.25) var pausa_automatica: float = 0.0
@export_range(0.85, 1.35, 0.02) var zoom_camara: float = 1.06
@export var sonido_voz: AudioStream
