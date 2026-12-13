extends StaticBody2D
## Campana del Reloj Cuco en la cima de la Torre del Reloj.
## Al recibir una patada (con el Pretzel Gigante recogido), despierta al cuco,
## marca enanito_completado = true y desbloquea Inglaterra.

signal cuco_despertado

var _despierto: bool = false
var _tiempo: float = 0.0
var _aviso_restante: float = 0.0

@onready var _campana_visual: Node2D = $CampanaVisual
@onready var _cuco: Node2D = $Cuco
@onready var _aviso: Label = $Aviso
@onready var _sonido: AudioStreamPlayer2D = $SonidoCampana


func _ready() -> void:
	if GameState.enanito_completado:
		_despierto = true
		if _cuco != null:
			_cuco.visible = true
	else:
		if _cuco != null:
			_cuco.visible = false
	if _aviso != null:
		_aviso.visible = false


func _process(delta: float) -> void:
	_tiempo += delta
	if _despierto and _cuco != null:
		_cuco.position.y = -44.0 + sin(_tiempo * 6.0) * 4.0
		_cuco.rotation = sin(_tiempo * 4.5) * 0.08
	if _aviso != null and _aviso_restante > 0.0:
		_aviso_restante = maxf(0.0, _aviso_restante - delta)
		if not _despierto:
			_aviso.modulate.a = clampf(_aviso_restante / 0.35, 0.0, 1.0)
			if _aviso_restante <= 0.0:
				_aviso.visible = false


func recibir_patada(_tipo: String = "normal") -> void:
	if _despierto:
		_mostrar_aviso("¡CU-CÚ! ¡A volar!", 1.8)
		return

	if not GameState.bellota_recogida:
		_balancear_campana(0.18)
		_mostrar_aviso("Zzz... ¡Sin mi Pretzel no me despierto!", 2.0)
		return

	_despierto = true
	_balancear_campana(-0.28)
	if _cuco != null:
		_cuco.visible = true
	if _sonido != null and _sonido.stream != null:
		Efectos.reproducir_sfx_nodo(_sonido, true)
	Efectos.onda(global_position, Color("FFD166"), 180.0, 0.65)
	Efectos.chispas(global_position, Color("FFF3B0"), 18, 120.0, 0.55)
	_mostrar_aviso("¡CU-CÚ! ¡Reloj en marcha! (Inglaterra desbloqueada)", 4.0)
	GameState.completar_enanito()
	cuco_despertado.emit()


func _balancear_campana(angulo_inicial: float) -> void:
	if _campana_visual == null:
		return
	var tw := create_tween()
	tw.tween_property(_campana_visual, "rotation", angulo_inicial, 0.08).set_ease(Tween.EASE_OUT)
	tw.tween_property(_campana_visual, "rotation", -angulo_inicial * 0.55, 0.14).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_campana_visual, "rotation", 0.0, 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)


func _mostrar_aviso(texto: String, duracion: float) -> void:
	if _aviso == null:
		return
	_aviso.text = texto
	_aviso.visible = true
	_aviso.modulate.a = 1.0
	_aviso_restante = duracion
