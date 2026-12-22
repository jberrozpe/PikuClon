extends "res://scripts/prototipos/a3_m3_6/gruta.gd"

const ENTORNO_M37 := preload("res://recursos/prototipos/a3_m3_7/Paisaje.glb")
const COLOR_M37 := preload("res://recursos/prototipos/a3_m3_7/valle.gdshader")
const DISTANCIA_M37 := 23.5
var horizonte_m37: Array[Node3D] = []
var colinas_m37: Array[Node3D] = []

func _paisaje():
	super()
	get_window().title = "Piku Chispazo · A3-M3.7 · Valle del Colmenar"
	# El plano lejano anterior agrupaba los troncos y las colinas provisionales.
	valle.visible = false
	for pieza in mundo.get_children():
		if pieza is MeshInstance3D and pieza.position.z in [-737.0,-718.0]:
			pieza.free()
	var conjunto := ENTORNO_M37.instantiate()
	mundo.add_child(conjunto)
	for pieza in conjunto.find_children("*","MeshInstance3D",true,false):
		var clave := str(pieza.name).get_slice(".",0)
		var base_color := pieza.mesh.surface_get_material(0) as StandardMaterial3D
		var material_valle := _material_m35(COLOR_M37,0)
		material_valle.set_shader_parameter("tono",base_color.albedo_color if base_color else Color("75a48d"))
		var profundidad := .0
		var tipo := 0
		match clave:
			"Cumbre37","Abeto37":
				horizonte_m37.append(pieza)
				profundidad = .47
			"Loma37","Pino37":
				colinas_m37.append(pieza)
				profundidad = .23
			"Risco37":
				profundidad = .10
				tipo = 4
			"Prado37":
				profundidad = .08
			"Labio37":
				tipo = 3
			"Espiga37","Juncos37":
				tipo = 1
			"Corazon37","Lirio37":
				tipo = 2
			"Hojas37":
				tipo = 5
		material_valle.set_shader_parameter("bruma",profundidad)
		material_valle.set_shader_parameter("modo",tipo)
		pieza.material_override = material_valle
		pieza.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _process(dt):
	super(dt)
	# Proyección en perspectiva con el mismo tamaño sobre el plano de juego.
	var seguimiento := jugador.get_node("Camera2D") as Camera2D
	var centro_m37 := seguimiento.get_screen_center_position()
	var ventana := get_viewport().get_visible_rect().size
	var alto_m37 := ventana.y/(100.0*seguimiento.zoom.y)
	camara.set_perspective(rad_to_deg(2.0*atan(alto_m37/(2.0*DISTANCIA_M37))),.1,85.)
	camara.position = _plano(centro_m37)*.01+camara.basis.z*DISTANCIA_M37
	var avance := centro_m37.x-1115.
	alpes.position.x = 1115.+avance*.76
	# Cubrir ambos extremos también con relaciones de aspecto panorámicas.
	alpes.scale.x = maxf(1.,(ventana.x/seguimiento.zoom.x*1.86+520.)/3890.)
	for pieza in horizonte_m37:
		pieza.position.x = avance*.52
	for pieza in colinas_m37:
		pieza.position.x = avance*.25
