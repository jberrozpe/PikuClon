extends "res://scripts/prototipos/a2/pradera.gd"

const PANAL := [Vector2(1510,187),Vector2(1910,205),Vector2(2310,153),Vector2(2670,88),Vector2(1910,365)]
var reina: Node3D
var apoyos := []

func _cargar(escena: PackedScene) -> void:
	var lote := escena.instantiate()
	for pieza in lote.find_children("*","MeshInstance3D",true,false):
		var copia: ArrayMesh = pieza.mesh.duplicate()
		for i in copia.get_surface_count():
			var base: StandardMaterial3D = copia.surface_get_material(i)
			copia.surface_set_material(i,_esmalte(base.albedo_color,0.08))
		mallas[pieza.name] = copia
	lote.free()

func _paisaje() -> void:
	super()
	_cargar(preload("res://recursos/prototipos/a3/Colmenar.glb"))
	_cargar(preload("res://recursos/prototipos/a1/VallaPradera.glb"))
	for x in [360,3400]:
		var casa := _modelo(mundo,"Obrador",Vector3(x,0,-238))
		casa.rotation.y = -0.32 if x==360 else 0.55
		if x==3400:
			casa.scale *= 0.73
		_sombra(mundo,x,-238,460,310)
	for x in [605,1690,2090,3020]:
		_modelo(mundo,"VallaPradera",Vector3(x,0,-109))
		_sombra(mundo,x,-109,475,74)
	for i in 26:
		var x := 85+i*137
		_relieve(mundo,Vector3(x,-51,146),Vector3(175,46+18*sin(i),28),"418c69")
		_relieve(mundo,Vector3(x+48,-41,161),Vector3(28,14,12),"93d77d")
	

func _recorrido() -> void:
	_modelo(mundo,"Pasarela",Vector3(1090,0,0))
	apoyos.append(Vector3(1090,105,250))
	for x in [880,1300]:
		_sombra(mundo,x,-68,88,84)
	for x in [790,1350,2270]:
		_modelo(mundo,"Caja",Vector3(x,0,0))
		_sombra(mundo,x,0,174,145)
		apoyos.append(Vector3(x,60,50))
	for p in PANAL:
		_modelo(mundo,"Panal",Vector3(p.x,p.y/cos(ANGULO)-32-74*tan(ANGULO),-74))
		var cuerpo_2d := StaticBody2D.new()
		var forma := CollisionShape2D.new()
		forma.shape = RectangleShape2D.new()
		forma.shape.size = Vector2(300,32)
		forma.one_way_collision = true
		cuerpo_2d.add_child(forma)
		cuerpo_2d.position = Vector2(p.x,570-p.y+16)
		nivel.add_child.call_deferred(cuerpo_2d)
		apoyos.append(Vector3(p.x,p.y,150))
	reina = _modelo(mundo,"Reina",Vector3(1910,380,0))

func _process(dt: float) -> void:
	super(dt)
	for hijo in nivel.get_children():
		if hijo is Label:
			hijo.hide()
	reina.position.y = 382+6*sin(tiempo*4)
	reina.rotation.y = 0.65*sin(tiempo*2)
	var altura := 0.0
	for p in apoyos:
		if absf(jugador.position.x-p.x)<p.z and jugador.position.y<550-p.y:
			altura = maxf(altura,p.y)
	var z := -74.0 if altura in [187.0,205.0,153.0,88.0,365.0] else 0.0
	sombra.position = Vector3(jugador.position.x,altura/cos(ANGULO)+1+z*tan(ANGULO),z)
