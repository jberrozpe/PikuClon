extends "res://scripts/prototipos/visual_h3.gd"
## La física y las transformaciones 2D siguen en H0. H3-R1 proyecta la pose.
const LOTE = preload("res://recursos/prototipos/h3_m1/Pradera.glb")
const ESMALTE = preload("res://recursos/prototipos/h3_m1/esmalte.gdshader")
const CONTACTO = preload("res://recursos/prototipos/h3_m1/contacto.gdshader")
var mallas := {}
var esmaltes := {}
var plano := PlaneMesh.new()
var giro := 0.65
var sombra_bicho: Node3D
var sombra_estrella: Node3D

func _ready() -> void:
	var lote := LOTE.instantiate()
	for pieza: MeshInstance3D in lote.get_children():
		var malla := pieza.mesh.duplicate() as ArrayMesh
		for i in malla.get_surface_count():
			var base: StandardMaterial3D = malla.surface_get_material(i)
			malla.surface_set_material(i, _esmalte(base.albedo_color, 0.22 if base.roughness < 0.45 else 0.08))
		mallas[pieza.name] = malla
	lote.free()
	plano.size = Vector2.ONE
	plano.material = ShaderMaterial.new()
	plano.material.shader = CONTACTO
	super()

func _esmalte(color: Color, brillo := 0.04) -> ShaderMaterial:
	var clave := color.to_html() + str(brillo)
	if not esmaltes.has(clave):
		var mat := ShaderMaterial.new()
		mat.shader = ESMALTE
		mat.set_shader_parameter("color_base", Vector3(color.r,color.g,color.b))
		mat.set_shader_parameter("brillo", brillo)
		esmaltes[clave] = mat
	return esmaltes[clave]

func _modelo(padre: Node3D, id: String, pos := Vector3.ZERO) -> MeshInstance3D:
	var pieza := MeshInstance3D.new()
	pieza.mesh = mallas[id]
	padre.add_child(pieza)
	pieza.position = pos
	return pieza

func _sombra(padre: Node3D, x: float, z: float, ancho: float, fondo: float) -> Node3D:
	var mancha := MeshInstance3D.new()
	padre.add_child(mancha)
	mancha.mesh = plano
	mancha.position = Vector3(x,0.65,z)
	mancha.scale = Vector3(ancho,1,fondo)
	return mancha

func _relieve(padre: Node3D, pos: Vector3, medidas: Vector3, tono: String, caja := false) -> void:
	_pieza(padre,pos,medidas,tono,caja).material_override = _esmalte(Color(tono))

func _paisaje() -> void:
	nubes = _grupo(mundo,Vector3.ZERO)
	lejanas = _grupo(mundo,Vector3.ZERO)
	medias = _grupo(mundo,Vector3.ZERO)
	valle = _grupo(mundo,Vector3.ZERO)
	var azar := RandomNumberGenerator.new()
	azar.seed = 303
	for i in 19:
		var x := i * 451
		_relieve(lejanas,Vector3(x,-94,-1150),Vector3(895,azar.randf_range(340,550),450),"a3dcd4")
		_relieve(medias,Vector3(x+167,-65,-680),Vector3(790,azar.randf_range(260,410),350),"92d79f")
		if i % 2 == 0:
			var nube := _grupo(nubes,Vector3(x+230,azar.randf_range(183,257),-1020))
			for j in [-1,0,1]:
				_relieve(nube,Vector3(j*46,15 if j==0 else 0,0),Vector3(104,88 if j==0 else 50,78),"ffffff")
	_relieve(mundo,Vector3(3900,-42,-239),Vector3(7800,84,750),"83c779",true)
	_relieve(mundo,Vector3(3900,-54,137),Vector3(7800,65,6),"4ba176",true)
	for i in 35:
		var x := i*232 + azar.randi_range(-45,45)
		if i == 5:
			x += 133
		if i % 6 == 3:
			_molino(x)
		else:
			var arbol := _modelo(valle,"Manzano" if i%2 else "Peral",Vector3(x,0,-344))
			arbol.scale *= azar.randf_range(0.62,1.18)
			arbol.rotation.y = sin(i*4.2)*0.7
			_sombra(valle,x+23,-344,211,140)
		_modelo(valle,"Seto",Vector3(x+87,0,-156)).scale *= 0.78
		_sombra(valle,x+93,-156,185,107)
		for j in 3:
			var flor := _modelo(mundo,"Flor",Vector3(x+25*j,0,azar.randf_range(112,127)))
			flor.scale *= 0.52 + 0.16*sin(i+j)
			flor.rotation.z = 0.28*cos(i+j)
		_relieve(mundo,Vector3(x, -19,135),Vector3(295,24,17),"74c36a")

func _molino(x: float) -> void:
	var torre := _modelo(valle,"Molino",Vector3(x,0,-445))
	torre.rotation.y = -0.32
	aspas.append(_modelo(torre,"Aspas",Vector3(0,182,98)))
	_sombra(valle,x+27,-445,260,210)

func _recorrido() -> void:
	_modelo(mundo,"Pasarela",Vector3(1250,0,0))
	for x in [1040,1460]:
		_sombra(mundo,x,-68,88,84)
	for x in [2250,3500,4900]:
		_modelo(mundo,"Caja",Vector3(x,0,0))
		_sombra(mundo,x+10,0,183,148)
	_modelo(mundo,"Salida",Vector3(50,0,-73)).rotation.y = 0.23
	_sombra(mundo,57,-73,142,107)

func _personajes() -> void:
	heroe = _grupo(mundo,Vector3.ZERO)
	heroe.rotation.x = -ANGULO
	cuerpo = _grupo(heroe,Vector3.ZERO)
	torso = _modelo(cuerpo,"Piku")
	mirada = _modelo(cuerpo,"Mirada")
	for linea: Line2D in [jugador.pierna_izq,jugador.pierna_der]:
		var pierna := _grupo(cuerpo,Vector3.ZERO)
		piernas.append(pierna)
		for i in 3:
			_modelo(pierna,"Junta").scale *= linea.width
		for i in 2:
			_modelo(pierna,"Tramo")
	sombra = _sombra(mundo,0,0,87,68)
	bicho = _modelo(mundo,"Escarabajo")
	sombra_bicho = _sombra(mundo,0,0,93,67)
	_modelo(mundo,"Vecino",Vector3(180,0,-134)).rotation.y = 0.27
	_sombra(mundo,185,-134,118,92)
	# Referencia H3, con el material y las puntas originales.
	sombra_estrella = _sombra(mundo,7600,0,65,40)
	estrella = _grupo(mundo,Vector3.ZERO)
	_pieza(estrella,Vector3.ZERO,Vector3.ONE*35,ORO)
	for i in 5:
		var punta := _grupo(estrella,Vector3.ZERO)
		punta.rotation.z = TAU*i/5
		_pieza(punta,Vector3(0,15,0),Vector3(18,35,16),"ffda48")
	_ojos(estrella,6,1,16)

func _process(delta: float) -> void:
	super(delta)
	# El giro ocurre dentro de la pose inclinada. No girar los pies fuera
	# de su proyección: solo cambia su orden de profundidad.
	giro = lerpf(giro, jugador.direccion_mirada*0.65, 1.0-exp(-14.0*delta))
	torso.rotation = Vector3(0,giro,-jugador.torso.rotation)
	mirada.rotation.y = giro
	mirada.position.x *= 0.22
	for i in 2:
		piernas[i].position.z = (1-2*i)*sin(giro)*7.0
	sombra_bicho.position.x = bicho.position.x
	sombra_estrella.visible = estrella.visible
	for x in [2250,3500,4900]:
		if absf(heroe.position.x-x) < 50 and heroe.position.y > 85:
			sombra.position.y = 61

