shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
void fragment() {
	ALBEDO = vec3(0.08,0.21,0.26);
	ALPHA = 0.51 * (1.0-smoothstep(0.18,1.0,length(UV*2.0-1.0)));
}
