extends "res://scripts/prototipos/a4_m4/region.gd"

const JUGADOR_M5 = preload("res://scripts/prototipos/a4_m5/jugador.gd")
@onready var piku_m5: JUGADOR_M5 = $Jugador


func _ready() -> void:
	super()
	get_window().title = "Piku Chispazo · A4-M5 · Valle del Colmenar"


func _physics_process(dt):
	var control_libre := jugador.is_physics_processing()
	super(dt)
	if control_libre and not jugador.is_physics_processing():
		piku_m5.cerrar_acciones_transicion_m5()


func _paso44(i: int) -> void:
	piku_m5.cerrar_acciones_transicion_m5()
	super(i)


func _interaccion_m4(p: Vector2) -> Dictionary:
	var eleccion := super(p)
	if eleccion.get("tipo") == "esperar" and p.distance_to(Vector2(11450, -867)) < 100.0:
		eleccion.texto = "Cable al molino   ·   Requiere tres engranajes   ·   ← Cañón al lago"
	return eleccion


func _orientacion_m4(p: Vector2) -> String:
	if entrega44 and p.x > 11335.0:
		return "Encargo cumplido   ·   ← Cañón al lago" if piezas43() < 3 else "Encargo cumplido   ·   ← Cable al molino o cañón al lago"
	return super(p)
