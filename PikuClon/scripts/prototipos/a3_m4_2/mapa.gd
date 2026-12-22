extends Control

func _process(_dt):
	if visible:
		queue_redraw()

func punto42(p: Vector2) -> Vector2:
	return Vector2(102.,226.)+p*.137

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
	for x in [2100,6580]:
		draw_dashed_line(punto42(Vector2(x,227 if x==2100 else 306)),punto42(Vector2(x,721 if x==2100 else 1110)),Color("7ed9f4"),3.,6.)
	draw_line(punto42(Vector2(5710,407)),punto42(Vector2(6450,407)),Color("54b8db"),6.)
	for etiqueta in [[101,284,"Miel"],[207,248,"Puente"],[318,226,"Molino"],[282,362,"Gruta"],[502,132,"Cumbres"],[858,238,"Lago y noria"],[662,484,"Taller"],[922,411,"Montacargas"]]:
		texto42(Vector2(etiqueta[0],etiqueta[1]),etiqueta[2])
	for i in 3:
		if not [n.recogido_m41,n.hallazgos42[0],n.hallazgos42[1]][i]:
			draw_circle(punto42([v.PIEZA_M41,v.NORIA42,v.TALLER42][i]),7,Color("ffcc47"))
	draw_circle(punto42(n.jugador.position),9,Color.WHITE)
	draw_circle(punto42(n.jugador.position),6,Color("fd4251"))
	texto42(Vector2(90,552),"Rojo   ·   Piku       Amarillo   ·   Engranajes       Líneas azules   ·   Ascensores con E",17)
