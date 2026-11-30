class_name ObjetivoData
extends Resource
## Objetivo individual dentro de una misión modular.

@export var id: String = ""
@export var descripcion: String = ""
@export_enum("hablar", "recoger", "derrotar", "llevar", "evento") var tipo: String = "evento"
@export var objetivo_clave: String = ""
@export_range(1, 99, 1) var cantidad_requerida: int = 1
