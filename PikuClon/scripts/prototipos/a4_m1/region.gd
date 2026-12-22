extends "res://scripts/prototipos/a3_m4_revision/region.gd"


func _ready() -> void:
	super()
	get_window().title = "Piku Chispazo · A4-M1 · Valle del Colmenar"


func _paso44(i: int) -> void:
	super(i)
	$Jugador/Camera2D.call("cambiar_espacio", sala44 >= 0)
