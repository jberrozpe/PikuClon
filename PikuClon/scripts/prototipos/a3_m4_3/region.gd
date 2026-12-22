extends "res://scripts/prototipos/a3_m4_2/region.gd"

var abierto43:=false
var estrella43:=false
var surtidor43:=-1
var vuelo43:=0.
var duracion43:=0.
var arco43:=0.
var inicio43:=Vector2.ZERO
var fin43:=Vector2.ZERO

func _ready():
	super()
	$Jugador/Camera2D.limit_right=12100
	$Jugador/Camera2D.limit_top=-2190
	mapa42.set_script(preload("res://scripts/prototipos/a3_m4_3/mapa.gd"))

func piezas43()->int:
	return int(recogido_m41)+int(hallazgos42[0])+int(hallazgos42[1])

func _conversar_m41():
	if estrella43:
		$Pradera.responder_m41()
		_aviso_m41("Miel   «¡Has rescatado mi estrella!»   ·   Entrega final pendiente")
		return
	super()
	if hablado_m41 and piezas43()>=2:
		_aviso_m41("Miel   «¡Ya tienes dos piezas! Busca el observatorio al este del lago».",4.)
	elif hablado_m41 and not recogido_m41:
		_aviso_m41("Miel   «Busca dos engranajes entre el molino, la noria y el taller».",4.)

func _impulso43(meta:Vector2,segundos:float,altura:float,chorro:int=-1):
	surtidor43=chorro
	inicio43=jugador.position
	fin43=meta
	arco43=altura
	duracion43=segundos
	vuelo43=segundos
	jugador.velocity=Vector2.ZERO
	jugador.set_physics_process(false)

func _physics_process(dt):
	if vuelo43>0.:
		vuelo43=maxf(0.,vuelo43-dt)
		var t:=1.-vuelo43/duracion43
		jugador.position=inicio43.lerp(fin43,t)+Vector2.UP*4.*arco43*t*(1.-t)
		estado.text="¡Impulso de vapor!" if surtidor43>=0 else ("Rumbo al observatorio" if fin43.x>inicio43.x else "Regreso al lago")
		if vuelo43<=0.:
			jugador.set_physics_process(true)
			surtidor43=-1
		return
	super(dt)
	var p:=jugador.position
	if p.x<$Pradera.eje_lago42+110.:
		if p.x>4700. and p.y<540. and p.x<6470. and reloj_m41<=0. and (freno42 or p.x<5680. or p.x>6240.):
			estado.text="Lago   ·   Sigue hacia el este para subir al volcán   →"
		elif p.x<420. and hablado_m41 and reloj_m41<=0. and piezas43()>=2:
			estado.text="¡Estrella recuperada!   ·   M para ver el valle" if estrella43 else "Dos piezas listas   ·   Sigue al este del lago   →"
		return
	var e:=Input.is_action_just_pressed("interactuar") and jugador.is_on_floor()
	var pista:="←   Lago     ·     Cañón, géiseres y observatorio   →"
	if absf(p.x-7240.)<142.:
		pista="E   ·   Disparar el cañón al cráter     →   Senda de los géiseres"
		if e:
			_impulso43(Vector2(10970,-670),2.85,833.)
	elif absf(p.x-10810.)<102.:
		pista="E   ·   Cañón de regreso al lago     →   Observatorio"
		if e:
			_impulso43(Vector2(7240,260),2.85,833.)
	elif p.x>11335.:
		if estrella43:
			pista="¡Estrella recuperada!     ←   Cañón de regreso al lago"
		elif abierto43:
			pista="Acércate a la estrella de Miel"
			if $Pradera.apertura43>=.8 and p.distance_to(Vector2(11710,-909))<88.:
				estrella43=true
				$Pradera.piku.celebrar()
				_aviso_m41("¡Has recuperado la estrella del observatorio!",3.)
		elif not hablado_m41:
			pista="Habla con Miel en el obrador     ←   Cañón de regreso"
		elif piezas43()<2:
			pista="Observatorio cerrado   ·   Engranajes %d / 2     ←   Regresa al lago"%piezas43()
		elif absf(p.x-11710.)<139.:
			pista="E   ·   Encajar dos engranajes y abrir el observatorio"
			if e:
				abierto43=true
		else:
			pista="Acércate a la puerta del observatorio"
	elif p.x>7630.:
		pista="←   Lago     ·     Sigue la senda o usa los géiseres   →"
		for i in 4:
			var f:Vector2=$Pradera.FUENTES43[i]
			if absf(p.x-f.x)<97.:
				pista="E   ·   Impulso de vapor hasta el siguiente nivel"
				if e:
					var destino:Vector2=$Pradera.FUENTES43[i+1] if i<3 else Vector2(11440,-829)
					_impulso43(destino+Vector2.UP*46.,1.42,335.,i)
				break
	estado.text=mensaje_m41 if reloj_m41>0. else pista
	estado.reset_size()
