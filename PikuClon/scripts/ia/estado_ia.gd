class_name EstadoIA
extends Node
## Clase base para estados de MaquinaEstadosIA.

signal transicion_solicitada(nombre_estado: String, datos: Dictionary)

var enemigo: CharacterBody2D


func entrar(_datos: Dictionary = {}) -> void:
	pass


func salir() -> void:
	pass


func actualizar_fisica(_delta: float) -> void:
	pass
