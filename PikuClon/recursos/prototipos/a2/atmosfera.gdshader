shader_type canvas_item;
render_mode unshaded;
uniform sampler2D escena : hint_screen_texture, repeat_disable, filter_linear;
uniform vec2 tam;
uniform float noche;
uniform vec2 foco;
uniform float fuerza;
uniform bool fuego;
uniform vec2 origen;
uniform float grito = 1.0;
uniform float radio;
uniform vec2 escarcha;
uniform float direccion;
uniform float hielo = 1.0;

float azar(vec2 p){
	return fract(sin(dot(p,vec2(37.4,109.3)))*4375.3);
}
float banda(float x, float ancho){
	return 1.0-smoothstep(0.0,ancho,abs(x));
}
void fragment(){
	vec2 p = UV*tam;
	vec2 d = p-origen;
	float r = length(d);
	float dist = r-radio*(1.0-pow(1.0-grito,2.0));
	float frente = banda(dist,24.0)*(1.0-grito);
	vec2 uv = SCREEN_UV + d/max(r,1.0)*frente*0.006;
	vec3 c = texture(escena,uv).rgb;
	if (noche>0.0) {
		// El fondo plano de la cámara delimita el cielo tras las siluetas.
		float cielo = 1.0-smoothstep(0.008,0.035,distance(c,vec3(0.83137,0.92941,0.98039)));
		vec3 azul = mix(vec3(0.056,0.083,0.235),vec3(0.29,0.47,0.73),smoothstep(0.0,0.78,UV.y));
		vec2 celda = floor(p/47.0);
		float semilla = azar(celda);
		vec2 estrella = mod(p,47.0)-vec2(6.0+34.0*semilla,6.0+34.0*azar(celda.yx+10.0));
		azul += (1.0-smoothstep(0.15,0.75+semilla,length(estrella)))*(0.55+0.28*sin(TIME*2.0+semilla*30.0));
		vec2 luna = p-tam*vec2(0.785,0.225);
		azul += vec3(0.16,0.18,0.22)*exp(-length(luna)*0.019);
		float disco = 1.0-smoothstep(25.0,26.0,length(luna));
		azul = mix(azul,vec3(1.0,0.96,0.77),disco*smoothstep(23.0,24.0,length(luna-vec2(10.0,-7.0))));
		c = mix(c,azul,noche*cielo);
	}
	if (fuerza>0.0){
		float l = length(p-foco);
		vec3 tono = fuego ? vec3(1.0,0.38,0.065) : vec3(1.0,0.69,0.16);
		float velo = 0.39*exp(-l/48.0)+0.91*exp(-l/13.0);
		c += (1.0-c)*tono*velo*fuerza;
		c += vec3(1.0,0.96,0.59)*exp(-l/8.5)*0.65*fuerza;
	}
	if (grito < 1.0){
		float eco = banda(dist,4.0)+0.45*banda(dist+13.0,2.5);
		c = mix(c,vec3(1.0,0.89,0.39),frente*0.43);
		float interior = banda(dist+radio*grito*0.65,3.0);
		c = mix(c,vec3(1.0,0.61,0.06),clamp((1.0-grito)*(eco+interior),0.0,1.0));
		c += vec3(1.0,0.84,0.42)*(1.0-grito)*banda(dist-3.0,2.0);
	}
	if (hielo < 1.0){
		vec2 q = p-escarcha;
		q.x *= direccion;
		float bruma = 0.0;
		for(int i=0;i<6;i++){
			float k = float(i);
			vec2 local = q-vec2(32.0+220.0*hielo+sin(k*8.0)*56.0,cos(k*3.4)*29.0+sin(k+TIME*4.0)*14.0);
			bruma += exp(-length(local*vec2(0.6,1.0))/20.0);
		}
		c = mix(c,vec3(0.76,0.98,1.0),min(0.68,bruma*0.78*sin(hielo*PI)));
	}
	COLOR = vec4(c,1.0);
}

