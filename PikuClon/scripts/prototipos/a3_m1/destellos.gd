extends "res://scripts/prototipos/a2/efectos.gd"

# Triangular alrededor del origen evita pérdida de precisión lejos del inicio.
func _estrella(p: Vector2,r: float,c: Color) -> void:
	draw_set_transform(p)
	super(Vector2.ZERO,r,c)
	draw_set_transform(Vector2.ZERO)
