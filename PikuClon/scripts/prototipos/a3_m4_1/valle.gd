extends "res://scripts/prototipos/a3_m3_7/valle.gd"

const MIEL_M41 := Vector2(235,570)
const PIEZA_M41 := Vector2(1884,172)
var panadera_m41: Node3D
var alas_m41: Array[Node3D] = []
var rueda_m41: MeshInstance3D
var insignia_m41: Label3D
var halo_m41: Node3D
var saludo_m41 := 0.0

func _personajes():
	super()
	get_window().title = "Piku Chispazo · A3-M4.1 · El encargo de Miel"
	_cargar(preload("res://recursos/prototipos/a3_m4_1/Miel.glb"))
	panadera_m41 = _grupo(mundo,lugar(MIEL_M41.x,MIEL_M41.y-3,-48))
	_modelo(panadera_m41,"Miel41")
	alas_m41.append(_modelo(panadera_m41,"AlaIzq41",Vector3(-16,42,-13)))
	alas_m41.append(_modelo(panadera_m41,"AlaDer41",Vector3(16,42,-13)))
	var apoyo := _sombra(mundo,0,0,66,40)
	apoyo.position = lugar(MIEL_M41.x,566,-47)
	insignia_m41 = rotulo(235,425,"!")
	insignia_m41.font_size = 42
	insignia_m41.outline_size = 10
	insignia_m41.modulate = Color("ffdb54")
	rueda_m41 = _modelo(mundo,"Rueda41",lugar(PIEZA_M41.x,PIEZA_M41.y,21))
	halo_m41 = lamina(PIEZA_M41.x,PIEZA_M41.y,5,157,157,3,"ffca45")

func responder_m41():
	saludo_m41 = .72

func _process(dt):
	super(dt)
	saludo_m41 = maxf(0.,saludo_m41-dt)
	var salto_miel := sin(PI*saludo_m41/.72)
	var lado := clampf((jugador.position.x-MIEL_M41.x)*.007,-.54,.54)
	panadera_m41.rotation.y = lerp_angle(panadera_m41.rotation.y,lado,1.-exp(-dt*6.))
	panadera_m41.position = lugar(MIEL_M41.x,567-12*salto_miel,-48)
	panadera_m41.scale.y = 1.+.014*sin(tiempo*3.1)
	for i in alas_m41.size():
		alas_m41[i].rotation.y = (-1. if i==0 else 1.)*(.44+.36*sin(tiempo*19.)+.34*salto_miel)
	insignia_m41.position = lugar(235,424+4*sin(tiempo*2.7),19)
	insignia_m41.visible = not nivel.entregado_m41 and (not nivel.hablado_m41 or nivel.recogido_m41)
	insignia_m41.text = "✓" if nivel.recogido_m41 else "!"
	rueda_m41.visible = not nivel.recogido_m41 or nivel.entregado_m41
	halo_m41.visible = not nivel.recogido_m41
	if nivel.entregado_m41:
		rueda_m41.position = lugar(153,468,-53)
		rueda_m41.scale = Vector3.ONE*.65
		rueda_m41.rotation = Vector3(0,.32,tiempo*.46)
	else:
		rueda_m41.position = lugar(PIEZA_M41.x,PIEZA_M41.y+5*sin(tiempo*2.8),21)
		rueda_m41.rotation = Vector3(0,.48*sin(tiempo*2.),tiempo*.65)

