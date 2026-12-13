extends StaticBody2D
## Mecanismo del Reloj de la Torre en Inglaterra.
## Al recibir una patada, ajusta las manecillas a las 5:00 (Hora del Té).

signal reloj_en_hora

var _en_hora: bool = false
var _aviso_restante: float = 0.0

@onready var _manecilla_hora: ColorRect = $Esfera/ManecillaHora
@onready var _manecilla_minuto: ColorRect = $Esfera/ManecillaMinuto
@onready var _aviso: Label = $Aviso
@onready var _sonido: AudioStreamPlayer2D = $SonidoCampana


func _ready() -> void:
	_en_hora = GameState.ingles_completado or GameState.reloj_inglaterra_listo
	_actualizar_manecillas()
	if _aviso != null:
		_aviso.visible = false


func _process(delta: float) -> void:
	if _aviso != null and _aviso_restante > 0.0:
		_aviso_restante = maxf(0.0, _aviso_restante - delta)
		_aviso.modulate.a = clampf(_aviso_restante / 0.35, 0.0, 1.0)
		if _aviso_restante <= 0.0:
			_aviso.visible = false


func recibir_patada(_tipo: String = "normal") -> void:
	if _en_hora:
		_mostrar_aviso("¡Las 5:00 en punto! ¡Hora del té!", 2.0)
		return

	_en_hora = true
	GameState.marcar_reloj_inglaterra()
	_actualizar_manecillas()
	if _sonido != null and _sonido.stream != null:
		Efectos.reproducir_sfx_nodo(_sonido, true)
	Efectos.onda(global_position, Color("FFD166"), 170.0, 0.6)
	Efectos.chispas(global_position, Color("FFF3B0"), 16, 110.0, 0.5)
	if GameState.oveja_en_redil:
		_mostrar_aviso("¡DONG! ¡Las 5:00! Vuelve con Sir Reginald.", 3.5)
	else:
		_mostrar_aviso("¡DONG! ¡Las 5:00! Ahora busca la Tetera en el Metro.", 3.5)
	reloj_en_hora.emit()


func _actualizar_manecillas() -> void:
	if _manecilla_hora != null:
		# 5 en punto = 150 grados respecto a las 12
		_manecilla_hora.rotation_degrees = 150.0 if _en_hora else -45.0
	if _manecilla_minuto != null:
		_manecilla_minuto.rotation_degrees = 0.0 if _en_hora else 110.0


func _mostrar_aviso(texto: String, duracion: float) -> void:
	if _aviso == null:
		return
	_aviso.text = texto
	_aviso.visible = true
	_aviso.modulate.a = 1.0
	_aviso_restante = duracion
