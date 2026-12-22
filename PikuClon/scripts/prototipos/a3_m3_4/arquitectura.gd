extends "res://scripts/prototipos/a3_m3_3/flora.gd"

const EDIFICIOS_M34 = {
	"Taller": [
		preload("res://recursos/prototipos/a3_m3_4/Taller.glb"),
		preload("res://recursos/prototipos/a3_m3_4/TallerSol.png"),
		preload("res://recursos/prototipos/a3_m3_4/TallerLuna.png")
	],
	"Torre": [
		preload("res://recursos/prototipos/a3_m3_4/Torre.glb"),
		preload("res://recursos/prototipos/a3_m3_4/TorreSol.png"),
		preload("res://recursos/prototipos/a3_m3_4/TorreLuna.png")
	],
	"Velas": [
		preload("res://recursos/prototipos/a3_m3_4/Velas.glb"),
		preload("res://recursos/prototipos/a3_m3_4/VelasSol.png"),
		preload("res://recursos/prototipos/a3_m3_4/VelasLuna.png")
	],
	"Pasarela": [
		preload("res://recursos/prototipos/a3_m3_4/Pasarela.glb"),
		preload("res://recursos/prototipos/a3_m3_4/PasarelaSol.png"),
		preload("res://recursos/prototipos/a3_m3_4/PasarelaLuna.png")
	]
}
var acabados_m34: Array[ShaderMaterial] = []

func _instalar_m34(pieza: MeshInstance3D, nombre: String):
	var recursos: Array = EDIFICIOS_M34[nombre]
	var acabado := ShaderMaterial.new()
	acabado.shader = preload("res://recursos/prototipos/a3_m3_2/suelo.gdshader")
	acabado.set_shader_parameter("sol", recursos[1])
	acabado.set_shader_parameter("luna", recursos[2])
	acabado.set_shader_parameter("rugosidad_visual", 0.12 if nombre=="Pasarela" else 0.0)
	pieza.mesh = _extraer(recursos[0])
	pieza.material_override = acabado
	pieza.name = nombre
	acabados_m34.append(acabado)

func _paisaje():
	super()
	get_window().title = "Piku Chispazo · A3-M3.4 · Puente, casa y molino"
	# El obrador heredado ya usa una malla con UV de M3.2.
	for nodo in mundo.get_children():
		if not nodo is MeshInstance3D:
			continue
		var pieza := nodo as MeshInstance3D
		if pieza.material_override == obrador:
			_instalar_m34(pieza,"Taller")
		elif pieza.mesh == mallas["Puente"]:
			_instalar_m34(pieza,"Pasarela")
		elif pieza.mesh == mallas["Molino"]:
			_instalar_m34(pieza,"Torre")
	# Se conserva el rotor enlazado al controlador original.
	for rotor_m34 in aspas:
		_instalar_m34(rotor_m34,"Velas")
		rotor_m34.position = Vector3(0,182,124)
		rotor_m34.rotation.z = -0.36
	luz(145,491,-30,"ffac48",147,0.65)
	luz(309,486,-94,"ffb550",132,0.58)
	luz(1885,122,-131,"ffb64e",160,0.7)

func _process(dt):
	super(dt)
	for acabado in acabados_m34:
		acabado.set_shader_parameter("mezcla",efectos.noche)
