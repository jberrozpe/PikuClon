extends Control

func _process(_dt):
	if visible:
		queue_redraw()

func punto42(p: Vector2) -> Vector2:
	return Vector2(85.,270.)+p*Vector2(.080,.127)

func texto42(pos: Vector2,txt: String,tam: int=17,color: Color=Color("f9edcd")):
	draw_string(ThemeDB.fallback_font,pos,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,tam,color)

func _draw():
	var n=get_parent().get_parent()
	var v=n.get_node("Pradera")
	var escala:=minf(size.x/1152.,size.y/648.)
	draw_set_transform((size-Vector2(1152,648)*escala)*.5,0.,Vector2.ONE*escala)
	var panel:=StyleBoxFlat.new()
	panel.bg_color=Color("162638fa")
	panel.set_corner_radius_all(24)
	draw_style_box(panel,Rect2(39,44,1074,550))
	texto42(Vector2(82,91),"VALLE DEL COLMENAR",24)
	texto42(Vector2(954,90),"M   ·   Cerrar")
	var total:=int(n.recogido_m41)+int(n.hallazgos42[0])+int(n.hallazgos42[1])
	texto42(Vector2(485,90),"Engranajes   %d / 3"%total,19,Color("ffd260"))
	for ruta in ["alta","baja"]:
		var linea:=PackedVector2Array()
		for x in range(0,2220,16):
			var y: float=v.baja(x) if ruta=="baja" or x<445 else v.alta(x)
			linea.append(punto42(Vector2(x,y)))
		for a in v.RUTAS42[ruta]:
			linea.append(punto42(Vector2(a[0],a[1])))
		draw_polyline(linea,Color("89df9b" if ruta=="alta" else "df9461"),5.,true)
	for r in v.RUTAS42.repisas:
		draw_line(punto42(Vector2(r[0]-r[2]*.5,r[1])),punto42(Vector2(r[0]+r[2]*.5,r[1])),Color("cae9ef"),3.)
	for x in [2100,v.eje_lago42]:
		draw_dashed_line(punto42(Vector2(x,227 if x==2100 else 306)),punto42(Vector2(x,721 if x==2100 else 1110)),Color("7ed9f4"),3.,6.)
	draw_line(punto42(Vector2(5710,407)),punto42(Vector2(6450,407)),Color("54b8db"),6.)
	var senda:=PackedVector2Array()
	for par in v.PERFIL43:
		senda.append(punto42(Vector2(par[0],par[1])))
	draw_polyline(senda,Color("ff9863"),5.,true)
	for fuente in v.FUENTES43:
		var sitio:=punto42(fuente)
		draw_line(sitio,sitio+Vector2.UP*17,Color("76f4ff"),5.)
	draw_dashed_line(punto42(Vector2(7240,306)),punto42(Vector2(10810,-537)),Color("ffc864"),2.,7.)
	draw_circle(punto42(Vector2(11710,-829)),8,Color("93eeaa") if n.abierto43 else Color("ffbf43"))
	for etiqueta in [[76,373,"Miel"],[129,294,"Puente"],[205,267,"Molino"],[206,408,"Gruta"],[346,143,"Cumbres"],[483,283,"Lago"],[424,513,"Taller"],[555,444,"Montacargas"],[643,291,"Cañón"],[755,355,"Géiseres"],[846,170,"Cráter"],[954,140,"Observatorio"]]:
		texto42(Vector2(etiqueta[0],etiqueta[1]),etiqueta[2])
	if n.estrella43:
		texto42(Vector2(692,90),"★ Recuperada",18,Color("ffd260"))
	
	for i in 3:
		if not [n.recogido_m41,n.hallazgos42[0],n.hallazgos42[1]][i]:
			draw_circle(punto42([v.PIEZA_M41,v.NORIA42,v.TALLER42][i]),7,Color("ffcc47"))
	draw_circle(punto42(n.jugador.position),9,Color.WHITE)
	draw_circle(punto42(n.jugador.position),6,Color("fd4251"))
	texto42(Vector2(90,552),"Rojo   ·   Piku       Amarillo   ·   Engranajes       Líneas azules   ·   Ascensores con E",17)
