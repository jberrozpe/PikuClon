extends "res://scripts/prototipos/a3_m4_revision/paisaje.gd"


func _process(dt):
	super(dt)
	# is_on_floor conserva el resultado del último move_and_slide durante el vuelo.
	# La sombra de apoyo solo corresponde al suelo, no al arco guiado.
	if nivel.vuelo43 > 0.0:
		sombra.hide()
