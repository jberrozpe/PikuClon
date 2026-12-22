extends "res://scripts/prototipos/a4_m4/jugador.gd"


func cerrar_acciones_transicion_m5() -> void:
	# Los transportes suspenden el paso físico y los portales cambian de espacio.
	# Una acción iniciada en la salida no debe reaparecer en el destino.
	cancelar_patada_m4()
	_puntos_estela.clear()
	if _estela_voladora != null:
		_estela_voladora.clear_points()
	_temporizador_buffer_salto = 0.0
	_salto_en_ascenso = false
