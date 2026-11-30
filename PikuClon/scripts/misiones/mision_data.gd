class_name MisionData
extends Resource
## Definición modular de una misión basada en Resource.

@export var id: String = ""
@export var titulo: String = ""
@export_multiline var descripcion: String = ""
@export var zona: String = "Pueblo"
@export var objetivos: Array[ObjetivoData] = []

@export_group("Recompensas")
@export var categoria_vestuario: String = ""
@export var item_vestuario: String = ""
@export var flag_gamestate_completada: String = ""

@export_group("Diálogos")
@export var dialogo_inicio: SecuenciaDialogoData
@export var dialogo_en_progreso: SecuenciaDialogoData
@export var dialogo_completar: SecuenciaDialogoData
@export var dialogo_completada: SecuenciaDialogoData
