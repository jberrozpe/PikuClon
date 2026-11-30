extends Area2D
## Reenvía impactos de SistemaPatada hacia el nodo padre.


func recibir_patada(tipo: String = "normal") -> void:
	var padre := get_parent()
	if padre != null and padre.has_method("recibir_patada"):
		padre.recibir_patada(tipo)
