extends "res://scripts/prototipos/a3_m2/region.gd"

const DIR="res://recursos/prototipos/a3_m3_1/"
const OUT="res://docs/prototipos/flujo/evidencias/A3-M3-1-"
var metodo:=RenderingServer.get_current_rendering_method()
var hibrido:bool="ciclos" in OS.get_cmdline_user_args()
var captura:bool="foto" in OS.get_cmdline_user_args()
@onready var v=$Pradera

func matriz(t:Transform3D)->Array:
	var a:=[]
	for vector in [t.basis.x,t.basis.y,t.basis.z,t.origin]:
		a.append([vector.x,vector.y,vector.z])
	return a

func encuadre():
	v.camara.set_perspective(22.8,0.1,85)
	v.camara.position=v._plano(Vector2(790,440))*0.01+v.camara.basis.z*21
	v.alpes.position.x=935
	v.valle.position.x=-65
	for m in v.capas:
		m.set_shader_parameter("noche",0.0)

func _ready():
	super()
	$Interfaz.hide()
	process_priority=12
	v.get_node("Sol").rotation_degrees=Vector3(-44,-32,0)
	v.get_node("Sol").light_color=Color("fff0d6")
	v.get_node("Sol").light_energy=1.05 if metodo=="forward_plus" else 0.79
	v.get_node("Sol").light_angular_distance=2.2
	v.get_node("Sol").directional_shadow_max_distance=32
	v.get_node("Sol").shadow_blur=1.8
	var env:Environment=v.camara.environment
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("d9e7ff")
	env.ambient_light_energy=0.57 if metodo=="forward_plus" else 0.39
	env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	if metodo=="forward_plus":
		for i in v.piku.tonos.size():
			var c:Vector3=v.piku.tonos[i]
			var lineal:=Color(c.x,c.y,c.z).srgb_to_linear()
			v.piku.tonos[i]=Vector3(lineal.r,lineal.g,lineal.b)
			v.piku.piel.mesh.surface_get_material(i).set_shader_parameter("color_base",v.piku.tonos[i])
		for m in v.esmaltes.values()+v.materiales.values():
			var c:Vector3=m.get_shader_parameter("color_base")
			var lineal:=Color(c.x,c.y,c.z).srgb_to_linear()
			m.set_shader_parameter("color_base",Vector3(lineal.r,lineal.g,lineal.b))
		env.ssao_enabled=true
		env.ssao_radius=0.52
		env.ssao_intensity=3.0
		env.ssao_light_affect=0.68
		env.ssil_enabled=true
		env.ssil_radius=1.35
		env.ssil_intensity=1.5
		RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	for par in v.luces:
		par[0].visible=false
	if captura:
		for m in v.capas:
			var sh:Shader=m.shader.duplicate()
			sh.code=sh.code.replace("TIME","1.25")
			m.shader=sh
	encuadre()
	var datos={"camara":matriz(v.camara.global_transform),"fov":v.camara.fov,"objetos":[]}
	var ids={}
	for id in ["Frutal","Ribera","Gruta","Piedra","Helecho","Mata","Obrador","Puente"]:
		ids[v.mallas[id]]=id
	var proyeccion:=ShaderMaterial.new()
	if hibrido:
		proyeccion.shader=Shader.new()
		proyeccion.shader.code="shader_type spatial; render_mode unshaded; uniform sampler2D placa: source_color, filter_linear; void fragment(){ ALBEDO=texture(placa,SCREEN_UV).rgb; }"
		var img:=Image.load_from_file(ProjectSettings.globalize_path(DIR+"fuentes/placa.png"))
		if img==null or img.is_empty():
			get_tree().quit(2)
			return
		proyeccion.set_shader_parameter("placa",ImageTexture.create_from_image(img))
	var comunes={}
	for o in v.mundo.find_children("*","MeshInstance3D",true,false):
		if not ids.has(o.mesh): continue
		var id=ids[o.mesh]
		datos.objetos.append([id,matriz(o.global_transform)])
		if hibrido and id!="Puente":
			o.material_override=proyeccion
		else:
			if not comunes.has(o.mesh):
				var copia=o.mesh.duplicate()
				for i in copia.get_surface_count():
					var m=copia.surface_get_material(i)
					var c:Vector3=m.get_shader_parameter("color_base")
					if metodo=="forward_plus":
						var srgb:=Color(c.x,c.y,c.z).linear_to_srgb()
						c=Vector3(srgb.r,srgb.g,srgb.b)
					var p:=ShaderMaterial.new()
					p.shader=preload("res://recursos/prototipos/a3_m3_1/materia.gdshader")
					p.set_shader_parameter("pigmento",Color(c.x,c.y,c.z))
					p.set_shader_parameter("rugosidad",0.48 if id in ["Puente","Obrador"] else 0.8)
					p.set_shader_parameter("metal",0.32 if id=="Puente" and c.x>0.95 and c.y>0.56 else 0.0)
					p.set_shader_parameter("veta",1.0 if id=="Puente" else 0.0)
					copia.surface_set_material(i,p)
				comunes[o.mesh]=copia
			o.mesh=comunes[o.mesh]
	if "plano" in OS.get_cmdline_user_args():
		var file=FileAccess.open(DIR+"fuentes/plano.json",FileAccess.WRITE)
		file.store_string(JSON.stringify(datos))
		file.close()
	print("M31 ",metodo," ",RenderingServer.get_video_adapter_name()," ciclos=",hibrido," instancias=",datos.objetos.size())
	if captura: guardar()

func _process(_dt):
	encuadre()

func _unhandled_key_input(ev):
	if ev is InputEventKey and ev.keycode==KEY_R:
		super(ev)

func guardar():
	for i in 25:
		await RenderingServer.frame_post_draw
	var foto=get_viewport().get_texture().get_image()
	var id="ciclos" if hibrido else metodo
	var err=foto.save_png(OUT+id+".png")
	print("M31 ",id," ",foto.get_size()," ",jugador.position," ",err)
	get_tree().quit(err)
