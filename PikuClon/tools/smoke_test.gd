extends SceneTree

var _fallos: PackedStringArray = []
var _scripts_ok: int = 0
var _scripts_total: int = 0
var _escenas_ok: int = 0
var _escenas_total: int = 0


func _initialize() -> void:
	print("=== SMOKE TEST: PikuClon ===")

	var scripts := _listar_archivos("res://scripts", ".gd")
	scripts.sort()
	_scripts_total = scripts.size()
	for ruta in scripts:
		var res := ResourceLoader.load(ruta)
		if res == null or not (res is Script):
			_fallos.append("[SCRIPT] No se pudo cargar: %s" % ruta)
		else:
			_scripts_ok += 1

	var escenas := _listar_archivos("res://escenas", ".tscn")
	escenas.sort()
	_escenas_total = escenas.size()
	for ruta in escenas:
		var res := ResourceLoader.load(ruta)
		if res == null or not (res is PackedScene):
			_fallos.append("[ESCENA] No se pudo cargar: %s" % ruta)
			continue
		var inst: Node = (res as PackedScene).instantiate()
		if inst == null:
			_fallos.append("[ESCENA] No se pudo instanciar: %s" % ruta)
			continue
		inst.free()
		_escenas_ok += 1

	print("Scripts OK: %d / %d" % [_scripts_ok, _scripts_total])
	print("Escenas OK: %d / %d" % [_escenas_ok, _escenas_total])

	if _fallos.is_empty():
		print("RESULTADO: PASS (0 fallos)")
		quit(0)
	else:
		print("RESULTADO: FAIL (%d fallos)" % _fallos.size())
		for f in _fallos:
			print("  - " + f)
		quit(1)


func _listar_archivos(dir_path: String, extension: String) -> PackedStringArray:
	var resultado: PackedStringArray = []
	var dir := DirAccess.open(dir_path)
	if dir == null:
		_fallos.append("[DIR] No se pudo abrir: %s" % dir_path)
		return resultado

	dir.list_dir_begin()
	var nombre := dir.get_next()
	while nombre != "":
		if not nombre.begins_with("."):
			var ruta_completa := dir_path.path_join(nombre)
			if dir.current_is_dir():
				resultado.append_array(_listar_archivos(ruta_completa, extension))
			elif nombre.ends_with(extension):
				resultado.append(ruta_completa)
		nombre = dir.get_next()
	dir.list_dir_end()
	return resultado
