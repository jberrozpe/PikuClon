extends Control

func _process(_dt):
	if visible:
		queue_redraw()

func punto(p: Vector2):
	return Vector2(88,300)+p*0.081

func _draw():
	var n=get_parent().get_parent()
	draw_rect(Rect2(36,89,1080,524),Color("202940f8"))
	for a in n.v.tramos:
		var color:=Color("8ce59e") if a[2]<820 else Color("eaad85")
		draw_line(punto(Vector2(a[0],a[2])),punto(Vector2(a[1],a[3])),color,4,true)
	for p in n.v.CHORROS:
		draw_line(punto(p),punto(p)+Vector2.UP*37,Color.SKY_BLUE,3)
	for i in 3:
		if i not in n.piezas:
			draw_circle(punto(n.v.RUEDAS[i]),8,Color.GOLD)
	for a in [[120,480,"Miel"],[1110,1080,"Pozo ↓"],[3120,-1770,"Molino"],[5750,155,"Noria"],[4600,2270,"Taller"],[9970,-1810,"Observatorio"],[8450,1170,"Vapor"],[6090,1190,"Lago"],[3010,1550,"Ascensor"],[750,3310,"● Piku en rojo     ● Engranajes en amarillo      M cerrar"]]:
		draw_string(ThemeDB.fallback_font,punto(Vector2(a[0],a[1])),a[2],HORIZONTAL_ALIGNMENT_LEFT,-1,18)
	draw_circle(punto(n.jugador.position),10,Color.WHITE)
	draw_circle(punto(n.jugador.position),7,Color("fa384f"))
