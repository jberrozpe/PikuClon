extends "res://scripts/prototipos/a3_m4_3/mapa.gd"

func _draw():
	super()
	var nivel=get_parent().get_parent()
	var aviso:="Busca dos engranajes"
	if not nivel.hablado_m41:
		aviso="Habla con Miel"
	elif nivel.entrega44:
		aviso="Encargo cumplido"
	elif nivel.estrella43:
		aviso="Vuelve con Miel"
	elif nivel.piezas43()>=2:
		aviso="Abre el observatorio"
	if nivel.sala44>=0:
		aviso="Campana" if nivel.sala44==0 else "Gruta del eco"
		draw_circle(punto42(nivel.ENTRADAS44[nivel.sala44]),8,Color("fd4251"))
	texto42(Vector2(86,123),aviso,18,Color("ffdf83"))
	texto42(Vector2(345,91),"Abejas %d/4"%nivel.total44(),17,Color("ffe07b"))
	for i in 2:
		var sitio:=punto42(nivel.ENTRADAS44[i])
		draw_circle(sitio,6,Color("7ed9f4") if not nivel.accesos44[i] else Color("92ef8c"))
		texto42(sitio+Vector2(-28,46 if i==0 else -26),"F · Campana" if i==0 else "Q · Eco",15)
	if nivel.piezas43()==3:
		draw_dashed_line(punto42(Vector2(11450,-1037)),punto42(Vector2(3990,-1059)),Color("ffc359"),2.,7.)
		draw_dashed_line(punto42(Vector2(3990,-1059)),punto42(Vector2(2280,19)),Color("ffc359"),2.,7.)
		texto42(Vector2(572,126),"Cable al molino",15)

func punto42(p:Vector2)->Vector2:
	if p.x>13000.:
		return super(Vector2(6880,306) if p.x<17000. else Vector2(9210,107))
	return super(p)
