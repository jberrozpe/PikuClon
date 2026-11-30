class_name SecuenciaDialogoData
extends Resource
## Secuencia ordenada de líneas para un diálogo o mini-cinemática.

@export var id: String = ""
@export var bloquear_jugador: bool = true
@export var lineas: Array[LineaDialogoData] = []
