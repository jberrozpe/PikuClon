shader_type spatial;
render_mode unshaded, cull_back;
uniform float fase;
uniform float viento;
varying float altura;
void vertex() {
	float h = clamp(VERTEX.y+0.5,0.0,1.0);
	altura = h;
	VERTEX.xz *= 1.25 - h*h;
	VERTEX.x += h*h*(0.24*sin(TIME*9.0+fase+5.0*h)+0.12*sin(17.0*TIME+fase)-viento);
	VERTEX.y += h*h*(0.12*sin(TIME*11.0+fase)+0.055*sin(TIME*23.0+fase));
}
void fragment() {
	float borde = 1.0 - clamp(dot(NORMAL,VIEW),0.0,1.0);
	float t = clamp(altura+0.46*borde-0.18,0.0,1.0);
	ALBEDO = mix(vec3(1.0,1.0,0.81),vec3(1.0,0.78,0.09),smoothstep(0.0,0.45,t));
	ALBEDO = mix(ALBEDO, vec3(1.0,0.24,0.045),smoothstep(0.4,1.0,t));
}
