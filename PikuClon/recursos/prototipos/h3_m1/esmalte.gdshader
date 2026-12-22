shader_type spatial;
render_mode ambient_light_disabled;
uniform vec3 color_base;
uniform float brillo = 0.1;
void fragment() {
	ALBEDO = color_base;
}
void light() {
	vec3 n = normalize(NORMAL);
	float luz = dot(n, LIGHT);
	float vista = clamp(dot(n, VIEW), 0.0, 1.0);
	float curva = smoothstep(-0.65, 0.98, luz);
	vec3 relleno = vec3(0.55,0.56,0.69) + vec3(0.57,0.55,0.42) * curva;
	float borde = pow(1.0 - vista, 3.0);
	vec3 reflejo = vec3(0.28,0.44,0.54) * borde * smoothstep(0.0,0.85,n.y);
	DIFFUSE_LIGHT += (relleno * (1.0 - 0.23*borde) + reflejo) * LIGHT_COLOR / PI;
	float especular = pow(max(dot(n,normalize(LIGHT+VIEW)),0.0),24.0);
	SPECULAR_LIGHT += vec3(brillo * especular) * LIGHT_COLOR / PI;
}
