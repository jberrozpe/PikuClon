extends Node
## Pone el juego en pantalla completa nativa del sistema al arrancar.
##
## Usa el modo "fullscreen" del propio sistema operativo (en macOS, el espacio
## de pantalla completa nativo), así que el juego siempre ocupa la resolución
## real del monitor. Con F11 se alterna entre pantalla completa y una ventana
## de 1152x648 centrada.

const ANCHO_VENTANA := 1152
const ALTO_VENTANA := 648
const TECLA_ALTERNAR := KEY_F11

var pantalla_completa := true


func _es_entorno_sin_ventana() -> bool:
	return (
		DisplayServer.get_name() == "headless"
		or OS.has_feature("android")
		or OS.has_feature("ios")
		or OS.has_feature("mobile")
	)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if _es_entorno_sin_ventana():
		return
	_ir_a_pantalla_completa()
	call_deferred("_ir_a_pantalla_completa")


func _input(evento: InputEvent) -> void:
	if _es_entorno_sin_ventana():
		return
	var tecla := evento as InputEventKey
	if tecla != null and tecla.pressed and not tecla.echo:
		var es_f11: bool = tecla.keycode == TECLA_ALTERNAR
		var es_alt_enter: bool = tecla.keycode == KEY_ENTER and tecla.alt_pressed
		if es_f11 or es_alt_enter:
			pantalla_completa = not pantalla_completa
			if pantalla_completa:
				_ir_a_pantalla_completa()
			else:
				_ir_a_ventana()
			get_viewport().set_input_as_handled()


func _ir_a_pantalla_completa() -> void:
	var ventana := get_window()
	if not OS.has_feature("macos"):
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	ventana.current_screen = DisplayServer.window_get_current_screen()
	pantalla_completa = true


func _ir_a_ventana() -> void:
	var ventana := get_window()
	var tamano := Vector2i(ANCHO_VENTANA, ALTO_VENTANA)
	var indice := ventana.current_screen
	var pantalla := DisplayServer.screen_get_size(indice)
	var origen := DisplayServer.screen_get_position(indice)

	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(tamano)
	DisplayServer.window_set_position(origen + (pantalla - tamano) / 2)
	pantalla_completa = false
