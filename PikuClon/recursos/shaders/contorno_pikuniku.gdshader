shader_type canvas_item;

uniform vec4 color_contorno : source_color = vec4(0.114, 0.118, 0.149, 1.0);
uniform float grosor_contorno : hint_range(0.0, 6.0, 0.25) = 2.0;
uniform float amplitud_wobble : hint_range(0.0, 0.015, 0.0005) = 0.0025;
uniform float fps_wobble : hint_range(1.0, 24.0, 1.0) = 6.0;
uniform float intensidad_flash : hint_range(0.0, 1.0, 0.05) = 0.0;
uniform vec4 color_flash : source_color = vec4(1.0, 1.0, 1.0, 1.0);

varying vec4 v_modulate;

float sample_alpha(sampler2D tex_sampler, vec2 uv_pos) {
	vec2 dentro = step(vec2(0.0), uv_pos) * step(uv_pos, vec2(1.0));
	return texture(tex_sampler, clamp(uv_pos, vec2(0.0), vec2(1.0))).a * dentro.x * dentro.y;
}

void vertex() {
	v_modulate = COLOR;
}

void fragment() {
	float t = floor(TIME * fps_wobble);
	vec2 wobble = vec2(
		sin(UV.y * 18.0 + t * 2.1),
		cos(UV.x * 18.0 + t * 1.7)
	) * amplitud_wobble;
	vec2 uv = clamp(UV + wobble, vec2(0.0), vec2(1.0));

	vec4 tex = texture(TEXTURE, uv) * v_modulate;
	vec2 px = TEXTURE_PIXEL_SIZE * grosor_contorno;
	vec2 diag = px * 0.7071;

	float max_alpha = 0.0;
	max_alpha = max(max_alpha, sample_alpha(TEXTURE, uv + vec2(px.x, 0.0)));
	max_alpha = max(max_alpha, sample_alpha(TEXTURE, uv + vec2(-px.x, 0.0)));
	max_alpha = max(max_alpha, sample_alpha(TEXTURE, uv + vec2(0.0, px.y)));
	max_alpha = max(max_alpha, sample_alpha(TEXTURE, uv + vec2(0.0, -px.y)));
	max_alpha = max(max_alpha, sample_alpha(TEXTURE, uv + vec2(diag.x, diag.y)));
	max_alpha = max(max_alpha, sample_alpha(TEXTURE, uv + vec2(-diag.x, diag.y)));
	max_alpha = max(max_alpha, sample_alpha(TEXTURE, uv + vec2(diag.x, -diag.y)));
	max_alpha = max(max_alpha, sample_alpha(TEXTURE, uv + vec2(-diag.x, -diag.y)));

	float borde = clamp(max_alpha - tex.a, 0.0, 1.0);
	vec3 rgb_final = mix(color_contorno.rgb, tex.rgb, tex.a);
	float alpha_final = max(tex.a, borde * color_contorno.a * v_modulate.a);
	rgb_final = mix(rgb_final, color_flash.rgb, intensidad_flash * step(0.01, alpha_final));
	COLOR = vec4(rgb_final, alpha_final);
}
