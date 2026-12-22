shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never;
uniform float intensidad = 1.0;
uniform float choque = 0.0;
uniform float lado = 1.0;
void vertex(){
	VERTEX *= 1.0 + 0.017*sin(TIME*5.0) + choque*0.08;
}
void fragment(){
	vec3 n = normalize(NORMAL);
	float borde = 1.0-clamp(dot(n,VIEW),0.0,1.0);
	float fase = TIME*1.7;
	vec3 tinte = mix(vec3(0.21,0.95,1.0),vec3(0.65,0.52,1.0),0.5+0.5*sin(fase+n.y*5.0+n.x*2.0));
	float reflejo = smoothstep(0.963,0.992,dot(n,normalize(vec3(-0.53+0.12*sin(fase),0.68,0.48))));
	reflejo += smoothstep(0.995,0.999,dot(n,normalize(vec3(-0.26,0.84,0.46))));
	float arco = smoothstep(0.33,0.52,borde)*(1.0-smoothstep(0.52,0.6,borde));
	float frente = distance(n,vec3(lado,0.0,0.0));
	float onda = choque*(1.0-smoothstep(0.02,0.23,abs(frente-(1.0-choque)*2.1)));
	float pulso = choque*pow(max(0.0,n.x*lado),4.0);
	float blanco = reflejo+0.8*arco+onda+pulso+smoothstep(0.68,0.95,borde);
	ALBEDO = mix(tinte,vec3(1.0),clamp(blanco,0.0,1.0));
	ALPHA = intensidad*clamp(0.055+borde*borde*1.4+blanco*0.86,0.0,1.0);
}
