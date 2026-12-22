extends "res://scripts/prototipos/a3_m2/region.gd"

func _ready():
	super()
	if "--ribera" in OS.get_cmdline_user_args():
		add_child(preload("res://scripts/prototipos/a3_m3_2/verificar.gd").new())
