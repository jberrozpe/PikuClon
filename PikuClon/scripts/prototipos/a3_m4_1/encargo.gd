extends "res://scripts/prototipos/a3_m2/region.gd"

const ENCARGO_M41 := "colmenar_engranaje_molino"
var hablado_m41 := false
var recogido_m41 := false
var entregado_m41 := false
var mensaje_m41 := ""
var reloj_m41 := 0.0
var vino_por_gruta_m41 := false

func _ready():
	super()
	# El filtro nocturno recolorea las etiquetas directas de Interfaz.
	# La placa mantiene contraste propio durante la transición.
	var soporte := Control.new()
	soporte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Interfaz.add_child(soporte)
	estado.reparent(soporte,false)
	var placa := StyleBoxFlat.new()
	placa.bg_color = Color("202e43ee")
	placa.set_corner_radius_all(15)
	placa.content_margin_left = 18
	placa.content_margin_right = 18
	placa.content_margin_top = 9
	placa.content_margin_bottom = 9
	placa.border_width_left = 5
	placa.border_color = Color("ffbf43")
	estado.add_theme_stylebox_override("normal",placa)
	estado.add_theme_constant_override("outline_size",0)
	estado.add_theme_color_override("font_color",Color("fff3cd"))
	estado.text = "E   ·   Hablar con Miel"

func _aviso_m41(texto: String, segundos: float = 4.0):
	mensaje_m41 = texto
	reloj_m41 = segundos

func _conversar_m41():
	$Pradera.responder_m41()
	if entregado_m41:
		_aviso_m41("Miel   «¡Gracias, Piku! Ya tenemos la primera pieza».")
		return
	if not hablado_m41:
		var objetivo := ObjetivoData.new()
		objetivo.id = "engranaje_molino"
		objetivo.descripcion = "Recupera el engranaje del molino"
		objetivo.tipo = "recoger"
		objetivo.objetivo_clave = "engranaje_molino"
		var encargo := MisionData.new()
		encargo.id = ENCARGO_M41
		encargo.titulo = "El encargo de Miel"
		encargo.objetivos.append(objetivo)
		hablado_m41 = gestor.iniciar_mision(encargo)
		if recogido_m41:
			gestor.notificar_evento("recoger","engranaje_molino")
			_aviso_m41("Miel   «¡Encontraste el engranaje del molino! ¿Me lo das?»   ·   E")
		else:
			_aviso_m41("Miel   «Mi estrella está en el observatorio. ¿Me traes el engranaje del molino?»",5.)
		return
	if gestor.entregar_mision(ENCARGO_M41):
		entregado_m41 = true
		$Pradera.piku.celebrar()
		_aviso_m41("Miel   «¡Encaja! Con otro engranaje podremos abrir el observatorio».",5.)
	else:
		_aviso_m41("Miel   «Salta hacia el puente o sigue el río hasta el ascensor».")

func _physics_process(dt):
	var antes_abeja := hallada
	var en_viaje := traslado>0.
	super(dt)
	reloj_m41 = maxf(0.,reloj_m41-dt)
	if traslado>0. or en_viaje:
		if llegada.y<400. and not recogido_m41:
			vino_por_gruta_m41 = true
		estado.text = "Subiendo al molino" if llegada.y<400. else "Bajando a la gruta"
		return
	var pos := jugador.position
	var junto_miel := pos.distance_to($Pradera.MIEL_M41+Vector2.UP*38.)<128.
	if hallada and not antes_abeja:
		_aviso_m41("¡Has encontrado la abeja escondida en la gruta!",2.6)
	if not recogido_m41 and pos.distance_to($Pradera.PIEZA_M41)<65.:
		recogido_m41 = true
		if hablado_m41:
			gestor.notificar_evento("recoger","engranaje_molino")
		$Pradera.piku.celebrar()
		_aviso_m41("¡Engranaje del molino!   ·   Vuelve al obrador de Miel",2.5)
	if junto_miel and Input.is_action_just_pressed("interactuar"):
		_conversar_m41()
	if pos.x>2000. and jugador.is_on_floor():
		estado.text = "E   ·   Bajar a la gruta" if pos.y<400. else "E   ·   Subir al molino"
	elif reloj_m41>0.:
		estado.text = mensaje_m41
	elif entregado_m41:
		estado.text = "Primer engranaje entregado   ·   R para repetir" if hallada else "Encargo cumplido   ·   Queda una abeja oculta en la gruta"
	elif junto_miel:
		estado.text = "E   ·   Entregar el engranaje a Miel" if hablado_m41 and recogido_m41 else "E   ·   Hablar con Miel"
	elif recogido_m41:
		if pos.y<400. and pos.x>1600.:
			estado.text = "←   Regresa por el puente" if vino_por_gruta_m41 else "Vuelve por la gruta   ·   Ascensor a la derecha   →"
		else:
			estado.text = "←   Vuelve junto a Miel en el obrador"
	elif not hablado_m41:
		estado.text = "Habla con Miel junto al obrador   ·   E"
	elif pos.y>595.:
		estado.text = "Sigue el río hasta el ascensor del molino   →"
	elif pos.x<540.:
		estado.text = "D + W   ·   Subir al puente      D   ·   Bajar al río"
	else:
		estado.text = "Busca el engranaje dorado junto al molino"
	estado.reset_size()

