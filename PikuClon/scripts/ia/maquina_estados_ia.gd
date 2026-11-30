class_name MaquinaEstadosIA
extends Node
## Máquina de estados finitos (FSM) reutilizable para enemigos y jefes.

signal estado_cambiado(anterior: String, actual: String)

var estado_actual: EstadoIA
var nombre_actual: String = ""
var _estados: Dictionary = {}
var _enemigo: CharacterBody2D


func iniciar(enemigo_ref: CharacterBody2D, estado_inicial: String) -> void:
	_enemigo = enemigo_ref
	_estados.clear()
	for hijo in get_children():
		if hijo is EstadoIA:
			var estado := hijo as EstadoIA
			estado.enemigo = _enemigo
			var clave := estado.name.to_lower()
			_estados[clave] = estado
			if not estado.transicion_solicitada.is_connected(_on_transicion_solicitada):
				estado.transicion_solicitada.connect(_on_transicion_solicitada)

	if not estado_inicial.is_empty():
		cambiar_estado(estado_inicial)


func _physics_process(delta: float) -> void:
	if estado_actual != null:
		estado_actual.actualizar_fisica(delta)


func cambiar_estado(nombre_estado: String, datos: Dictionary = {}) -> void:
	var clave := nombre_estado.to_lower()
	if not _estados.has(clave):
		return
	var siguiente: EstadoIA = _estados[clave]
	if siguiente == estado_actual and datos.is_empty():
		return

	var anterior := nombre_actual
	if estado_actual != null:
		estado_actual.salir()
	estado_actual = siguiente
	nombre_actual = clave
	estado_actual.entrar(datos)
	estado_cambiado.emit(anterior, nombre_actual)


func _on_transicion_solicitada(nombre_estado: String, datos: Dictionary) -> void:
	cambiar_estado(nombre_estado, datos)
