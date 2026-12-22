shader_type spatial;
render_mode ambient_light_disabled;
uniform vec3 color_base;
uniform float brillo = 0.1;
varying vec3 pos;
void vertex(){pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float ruido(vec2 x){
 vec2 p=floor(x);vec2 f=fract(x); f=f*f*(3.-2.*f);
 vec4 h=fract(sin(dot(p,vec2(13.917,71.57))+vec4(0.,13.917,71.57,85.487))*4579.);
 return mix(mix(h.x,h.y,f.x),mix(h.z,h.w,f.x),f.y);
}
void fragment() {
	vec2 p=pos.xy+pos.z*.37;
	float grano=ruido(p*78.);
	float veta=ruido(vec2(p.x*3.,p.y*11.+ruido(p*2.)*1.6));
	float ocre=step(color_base.g*1.28,color_base.r)*step(color_base.b*1.3,color_base.g);
	float borde=1.-abs(dot(normalize(NORMAL),normalize(VIEW)));
	ALBEDO=color_base*(.83+.155*ruido(p*5.)+.11*ruido(p*26.)+.096*grano+ocre*.15*(veta-.5));
	ALBEDO+=vec3(.034,.042,.026)*borde*borde;
}
void light() {
	vec3 n = normalize(NORMAL);
	float luz = dot(n, LIGHT);
	// La luz puntual aporta color solo donde incide y pierde fuerza con la distancia.
	if (!LIGHT_IS_DIRECTIONAL) {
		float aporte = ATTENUATION * smoothstep(-0.25, 1.0, luz);
		DIFFUSE_LIGHT += aporte * LIGHT_COLOR / PI;
		SPECULAR_LIGHT += aporte * LIGHT_COLOR / PI * (0.11 + brillo*pow(max(dot(n,normalize(LIGHT+VIEW)),0.0),18.0));
		} else {
		float vista = clamp(dot(n, VIEW), 0.0, 1.0);
		float curva = smoothstep(-0.65, 0.98, luz);
		vec3 relleno = vec3(0.55,0.56,0.69) + vec3(0.57,0.55,0.42) * curva;
		float borde = pow(1.0 - vista, 3.0);
		vec3 reflejo = vec3(0.28,0.44,0.54) * borde * smoothstep(0.0,0.85,n.y);
		DIFFUSE_LIGHT += (relleno * (1.0 - 0.23*borde) + reflejo) * mix(vec3(.48,.53,.65),vec3(1.),ATTENUATION) * LIGHT_COLOR / PI;
		float especular = pow(max(dot(n,normalize(LIGHT+VIEW)),0.0),24.0);
		SPECULAR_LIGHT += vec3(brillo * especular) * LIGHT_COLOR / PI;
	}
}