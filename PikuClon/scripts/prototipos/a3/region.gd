extends "res://scripts/prototipos/a2/demo.gd"

var hablado := false
var secreto := false

func _ready() -> void:
	if not GameState.es_prueba_h0():
		get_tree().quit()
		return
	super()
	$Objeto/CollisionShape2D.disabled = true
	$Interfaz/Controles.text = "A/D andar   W saltar   S rodar   Espacio patada   E hablar   Q grito   F hielo   T escudo   N noche   O/L luz"
	$Interfaz/Modo.text = "El colmenar"
	if "--a3" in OS.get_cmdline_user_args():
		add_child(preload("res://scripts/prototipos/a3/prueba.gd").new())

func _physics_process(dt: float) -> void:
	if not hablado and absf(jugador.position.x-180)<85 and Input.is_action_just_pressed("interactuar"):
		hablado = true
		$Objeto/CollisionShape2D.disabled = false
		_actualizar_estado()
	else:
		super(dt)
	if not secreto and jugador.position.distance_to(Vector2(1910,168)) < 54:
		secreto = true
		$Pradera.reina.hide()
		$Pradera.piku.celebrar()
		$Interfaz/Modo.text = "¡Reina hallada!"

func _actualizar_estado() -> void:
	if not hablado:
		estado.text = "E   ·   Habla con Miel, junto al obrador."
		return
	match gestor.obtener_estado(ID):
		GestorMisiones.EstadoMision.ACTIVA:
			estado.text = "Miel   «¡Mi estrella cayó tras el molino! ¿Me la traes?»   →"
		GestorMisiones.EstadoMision.LISTA_ENTREGAR:
			estado.text = "←   Devuelve la estrella a Miel con E."
		GestorMisiones.EstadoMision.COMPLETADA:
			estado.text = "Miel   «¡Ya puedo hornear soles de miel! Gracias, Piku».   R repetir"
