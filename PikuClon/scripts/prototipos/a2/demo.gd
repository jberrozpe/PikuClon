extends "res://scripts/prototipos/base_h0.gd"

var poderes := true

func _ready() -> void:
	if not GameState.es_prueba_h0():
		push_error("A2 necesita arranque directo con F6")
		get_tree().quit()
		return
	super()
	$CartelBicho.hide()
	$CartelEstrella.hide()
	$Objeto.recogida.connect($Pradera.piku.celebrar)
	$Interfaz/Controles.text = "A/D mover · W saltar · S rodar · Espacio patada · E entregar · R repetir\nQ grito · F hielo · T escudo · L luz · O objeto · N día/noche · 1/2/3 vistas · 0 jugar"
	_configurar(true)
	if "--a2-noche" in OS.get_cmdline_user_args():
		$Pradera.efectos.nocturno = true
		GameState.alternar_objeto_mano()
	if "--a2" in OS.get_cmdline_user_args():
		add_child(preload("res://scripts/prototipos/a2/prueba.gd").new())

func _configurar(activo: bool) -> void:
	poderes = activo
	for clave in ["doble_salto_aprendido","genio_completado","patada_voladora_aprendida",
			"grito_aprendido","hielo_aprendido","talisman_obtenido","lampara_obtenida"]:
		GameState.set(clave,activo)
	GameState.vestuario_desbloqueado.lampara = ["lampara","antorcha"] if activo else []
	GameState.vestuario_equipado.lampara = "lampara" if activo else ""
	GameState.objeto_mano_sacado = false
	GameState.vestuario_cambiado.emit()
	$Interfaz/Modo.text = "B · Poderes " + ("disponibles" if activo else "bloqueados")

func _physics_process(dt: float) -> void:
	var antes := gestor.obtener_estado(ID)
	super(dt)
	if antes != gestor.obtener_estado(ID):
		$Pradera.piku.celebrar()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_B:
			_configurar(not poderes)
		elif event.keycode == KEY_N:
			$Pradera.efectos.nocturno = not $Pradera.efectos.nocturno
		elif event.keycode == KEY_O and poderes:
			var id := "antorcha" if GameState.obtener_equipado("lampara") == "lampara" else "lampara"
			GameState.equipar_accesorio("lampara",id)
		elif event.keycode >= KEY_0 and event.keycode <= KEY_3:
			$Pradera.vista = event.keycode-KEY_0
	super(event)
