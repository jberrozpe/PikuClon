shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform vec4 tono;
void fragment() {
	ALBEDO = tono.rgb;
}
void light() {
	float incidencia = dot(NORMAL, LIGHT);
	float banda = incidencia < 0.12 ? 0.78 : (incidencia > 0.83 ? 1.18 : 1.0);
	float borde = smoothstep(0.20, 0.28, dot(NORMAL, VIEW));
	DIFFUSE_LIGHT += mix(0.60, banda, borde) * LIGHT_COLOR / PI;
}
