shader_type canvas_item;

uniform vec4 color_contorno : source_color = vec4(0.114, 0.118, 0.149, 1.0);
uniform float grosor_contorno : hint_range(0.0, 6.0, 0.25) = 2.0;
uniform float amplitud_wobble : hint_range(0.0, 0.015, 0.0005) = 0.0025;
uniform float fps_wobble : hint_range(1.0, 24.0, 1.0) = 6.0;
uniform float intensidad_flash : hint_range(0.0, 1.0, 0.05) = 0.0;
uniform vec4 color_flash : source_color = vec4(1.0, 1.0, 1.0, 1.0);

void fragment() {
	float t = floor(TIME * fps_wobble);
	vec2 wobble = vec2(
		sin(UV.y * 18.0 + t * 2.1),
		cos(UV.x * 18.0 + t * 1.7)
	) * amplitud_wobble;
	vec2 uv = clamp(UV + wobble, vec2(0.0), vec2(1.0));

	vec4 tex = texture(TEXTURE, uv) * COLOR;
	vec2 px = TEXTURE_PIXEL_SIZE * grosor_contorno;

	float max_alpha = 0.0;
	max_alpha = max(max_alpha, texture(TEXTURE, uv + vec2(px.x, 0.0)).a);
	max_alpha = max(max_alpha, texture(TEXTURE, uv + vec2(-px.x, 0.0)).a);
	max_alpha = max(max_alpha, texture(TEXTURE, uv + vec2(0.0, px.y)).a);
	max_alpha = max(max_alpha, texture(TEXTURE, uv + vec2(0.0, -px.y)).a);
	max_alpha = max(max_alpha, texture(TEXTURE, uv + vec2(px.x, px.y) * 0.7071).a);
	max_alpha = max(max_alpha, texture(TEXTURE, uv + vec2(-px.x, px.y) * 0.7071).a);
	max_alpha = max(max_alpha, texture(TEXTURE, uv + vec2(px.x, -px.y) * 0.7071).a);
	max_alpha = max(max_alpha, texture(TEXTURE, uv + vec2(-px.x, -px.y) * 0.7071).a);

	float borde = clamp(max_alpha - tex.a, 0.0, 1.0);
	vec3 rgb_final = mix(color_contorno.rgb, tex.rgb, tex.a);
	float alpha_final = max(tex.a, borde * color_contorno.a * COLOR.a);
	rgb_final = mix(rgb_final, color_flash.rgb, intensidad_flash * step(0.01, alpha_final));
	COLOR = vec4(rgb_final, alpha_final);
}
