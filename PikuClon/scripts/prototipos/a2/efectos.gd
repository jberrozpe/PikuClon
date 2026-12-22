extends Node2D
## Capa del mundo de A2. Los pulsos nacen en el punto de activación.
var pradera
var j
var piku
var filtro := ShaderMaterial.new()
var noche := 0.0
var nocturno := false
var tiempo := 0.0
var anterior := Vector3.ZERO
var foco := Vector2.ZERO
var eventos: Array[Dictionary] = []
var grito := 1.0
var hielo := 1.0
var origen := Vector2.ZERO
var escarcha := Vector2.ZERO
var sentido := 1.0
var cristal := ArrayMesh.new()
var cintas: Array[Line2D] = []

func _ready() -> void:
	pradera = get_parent()
	piku = pradera.piku
	j = pradera.jugador
	process_priority = 5
	z_index = 4
	pradera.nivel.child_entered_tree.connect(_filtrar_duplicados)
	for i in 5:
		var cinta := Line2D.new()
		cinta.width = [24,12,4,2,2][i]
		cinta.default_color = [Color("287aff"),Color("67edff"),Color.WHITE,Color("3dcaff"),Color("3dcaff")][i]
		cinta.width_curve = Curve.new()
		cinta.width_curve.add_point(Vector2(0,0.07))
		cinta.width_curve.add_point(Vector2(1,1))
		cinta.gradient = Gradient.new()
		cinta.gradient.colors = PackedColorArray([Color(cinta.default_color,0),Color(cinta.default_color,0.95)])
		cinta.antialiased = true
		cinta.joint_mode = Line2D.LINE_JOINT_ROUND
		cinta.end_cap_mode = Line2D.LINE_CAP_ROUND
		add_child(cinta)
		cintas.append(cinta)
	var pantalla := CanvasLayer.new()
	pantalla.layer = -1
	add_child(pantalla)
	var plano := ColorRect.new()
	pantalla.add_child(plano)
	plano.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	plano.mouse_filter = Control.MOUSE_FILTER_IGNORE
	filtro.shader = preload("res://recursos/prototipos/a2/atmosfera.gdshader")
	plano.material = filtro
	j._sistema_patada.patada_impactada.connect(_impacto)
	# Prisma de seis caras con punta y normales planas.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 6:
		var a := Vector3(cos(i*PI/3),0,sin(i*PI/3))
		var b := a.rotated(Vector3.UP,-PI/3)
		for v in [a,b,a+Vector3.UP*2,b,b+Vector3.UP*2,a+Vector3.UP*2,a+Vector3.UP*2,b+Vector3.UP*2,Vector3.UP*3.4]:
			st.add_vertex(v)
	st.generate_normals()
	cristal = st.commit()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("7fe9ff")
	mat.emission_enabled = true
	mat.emission = Color("225e91")
	mat.roughness = 0.2
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	cristal.surface_set_material(0,mat)
	for i in 7:
		var punta := _punta(pradera.hielo)
		punta.position = Vector3(i*9-27,-17,16)
		punta.rotation.z = (3-i)*0.20
		punta.scale = Vector3(7,9+4*sin(i*7.7),7)

# Efectos.gd genera anillos escalados que llegan a ocultar al personaje.
# Solo se filtra la representación transitoria de esta escena.
func _filtrar_duplicados(nodo: Node) -> void:
	if nodo is Line2D and nodo.closed and nodo.z_index == 5 and nodo.get_point_count() == 20:
		nodo.hide()
	elif nodo is Polygon2D and nodo.z_index == 6:
		if nodo.polygon.size() == 4:
			nodo.hide()
		elif nodo.polygon.size() == 28 and nodo.color.b > 0.9:
			nodo.hide()

func _punta(padre: Node3D) -> MeshInstance3D:
	var pieza := MeshInstance3D.new()
	pieza.mesh = cristal
	padre.add_child(pieza)
	return pieza

func _rafaga() -> void:
	for i in 15:
		var punta := _punta(pradera.mundo)
		punta.position = pradera._plano(escarcha)+Vector3.BACK*14
		var dir := Vector2(sentido,0).rotated(sin(i*9.1)*0.53)
		punta.rotation.z = dir.angle()-PI/2
		punta.scale = Vector3(4.0,6+i%4,4.0)
		var fin: Vector3 = punta.position+Vector3(dir.x,dir.y,0)*(85+float(i%5)*41)
		var tw := punta.create_tween()
		tw.tween_interval(i*0.009)
		tw.tween_property(punta,"position",fin,0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(punta,"scale",Vector3.ONE*0.001,0.24).set_delay(0.14)
		tw.tween_callback(punta.queue_free)

func _impacto(_objetivo, pos, _tipo, _intensidad) -> void:
	_evento("golpe",pos,0.32)

func _evento(tipo: String,pos: Vector2,duracion: float) -> void:
	eventos.append({"tipo":tipo,"pos":pos,"vida":duracion,"duracion":duracion})

func _process(dt: float) -> void:
	tiempo += dt
	visible = pradera.vista == 0
	noche = move_toward(noche,1.0 if nocturno and visible else 0.0,dt*1.7)
	pradera.get_node("Sol").light_color = Color.WHITE.lerp(Color("546ab2"),noche)
	for etiqueta in pradera.nivel.get_node("Interfaz").get_children():
		if etiqueta is Label:
			etiqueta.add_theme_color_override("font_color",Color("2b2e42").lerp(Color("fff6d7"),noche))
	for ev in eventos:
		ev.vida -= dt
	while not eventos.is_empty() and eventos.front().vida <= 0:
		eventos.pop_front()
	var actual := Vector3(j._cd_grito,j._cd_hielo,j._saltos_usados)
	grito = minf(1,grito+dt/0.7)
	hielo = minf(1,hielo+dt/0.65)
	if actual.x > anterior.x:
		grito = 0
		origen = j.global_position+Vector2.UP*6
		_evento("polvo",origen+Vector2.DOWN*37,0.58)
	if actual.y > anterior.y:
		hielo = 0
		sentido = j.direccion_mirada
		escarcha = j.global_position+Vector2(sentido*28,-4)
		_rafaga()
	if actual.z > anterior.z and actual.z >= 2:
		_evento("doble" if actual.z == 2 else "triple",j.global_position+Vector2.DOWN*26,0.49)
	anterior = actual
	var lienzo := get_canvas_transform()
	var fuente: Vector3 = piku.mecha.global_position if piku.antorcha.visible else piku.lampara.to_global(Vector3(18,6,0))
	var centro: Vector2 = pradera.camara.unproject_position(fuente)
	foco = lienzo.affine_inverse()*centro
	filtro.set_shader_parameter("tam",get_viewport_rect().size)
	filtro.set_shader_parameter("noche",noche)
	filtro.set_shader_parameter("foco",centro)
	filtro.set_shader_parameter("fuerza",piku.intensidad*(0.68+0.32*noche) if visible else 0.0)
	filtro.set_shader_parameter("fuego",piku.antorcha.visible)
	filtro.set_shader_parameter("origen",lienzo*origen)
	filtro.set_shader_parameter("grito",grito if visible else 1.0)
	filtro.set_shader_parameter("radio",j.radio_grito)
	filtro.set_shader_parameter("escarcha",lienzo*escarcha)
	filtro.set_shader_parameter("direccion",sentido)
	filtro.set_shader_parameter("hielo",hielo if visible else 1.0)
	for i in cintas.size():
		var puntos := PackedVector2Array()
		for punto in j._puntos_estela:
			if punto.distance_to(j.global_position) > 24:
				var desplazamiento := 0.0
				if i >= 3:
					desplazamiento = (1 if i == 3 else -1)*(19-0.8*puntos.size())
				puntos.append(punto+Vector2.DOWN*desplazamiento)
		cintas[i].points = puntos
	queue_redraw()

func _estrella(p: Vector2,r: float,c: Color) -> void:
	if r < 0.6:
		return
	draw_circle(p,r*1.6,Color(c,0.12*c.a),true,-1,true)
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r*1.45,p+Vector2(0.22,-0.24)*r,
		p+Vector2.RIGHT*r,p+Vector2(0.22,0.24)*r,p+Vector2.DOWN*r*1.45,p+Vector2(-0.22,0.24)*r,
		p+Vector2.LEFT*r,p+Vector2(-0.22,-0.24)*r]),c)

func _draw() -> void:
	if piku.intensidad > 0:
		for i in 12:
			var u := fmod(tiempo*(0.62+0.08*(i%4))+i*0.381,1.0)
			var k := sin(PI*u)
			if piku.antorcha.visible:
				var pos := foco+Vector2(sin(i*29+u*5)*(6+u*11)-j.velocity.x*u*0.09,-u*69)
				draw_line(pos,pos+Vector2(1,4),Color(1,0.62+0.32*k,0.16,k),1.8,true)
			else:
				var pos := foco+Vector2(cos(i*9+u*5)*17,sin(i*24+u*3)*12-u*32)
				_estrella(pos,k*(2+i%3),Color(1,0.95,0.55,k))
	if hielo < 0.78:
		for i in 23:
			var u := clampf(hielo*1.7-i%4*0.06,0.0,1.0)
			var pos := escarcha+Vector2(sentido*(42+u*(118+i%6*20)),sin(i*32.1)*u*96)
			_estrella(pos,(4+i%4)*sin(u*PI),Color(0.94,1,1,1-u*u))
	for ev in eventos:
		if ev.vida <= 0:
			continue
		var u: float = 1.0-ev.vida/ev.duracion
		var p: Vector2 = ev.pos
		var k := 1.0-u
		match ev.tipo:
			"polvo":
				for i in 22:
					var v := Vector2((1 if i%2 else -1)*(26+u*(60+9*i)), -sin(PI*u)*(4+i%6*5))
					draw_circle(p+v,(3+i%5)*k,Color(1,0.9,0.65,k*0.8),true,-1,true)
			"golpe":
				for i in 12:
					var dir := Vector2.RIGHT.rotated(i*TAU/12)
					draw_line(p+dir*(9+u*44),p+dir*(23+u*(50+i%3*8)),Color(1,0.93,0.53,k),4*k,true)
				_estrella(p,24*k,Color(1,1,0.9,k))
			_:
				var tono := Color("ffcd33") if ev.tipo == "doble" else Color("8cffff")
				for n in 2:
					draw_set_transform(p+Vector2.DOWN*(n*9+u*28),0,Vector2(1,0.38))
					draw_arc(Vector2.ZERO,14+(75-16*n)*(1-k*k),0,TAU,64,Color(tono,k),7*k,true)
				draw_set_transform(Vector2.ZERO)
				for i in 13:
					var dir := Vector2.RIGHT.rotated(i*TAU/13)
					var v := Vector2(dir.x*74,dir.y*32+55)*u
					_estrella(p+v,5*k,Color(tono,k))
