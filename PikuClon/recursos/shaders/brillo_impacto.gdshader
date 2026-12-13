shader_type canvas_item;

uniform float intensidad_flash : hint_range(0.0, 1.0, 0.05) = 0.0;
uniform vec4 color_flash : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float nivel_escarcha : hint_range(0.0, 1.0, 0.05) = 0.0;
uniform vec4 color_escarcha : source_color = vec4(0.455, 0.875, 0.886, 1.0);

void fragment() {
	// En Godot 4 canvas_item, COLOR ya incluye texture(TEXTURE, UV) * modulate.
	vec4 tex = COLOR;
	vec3 rgb = mix(tex.rgb, color_escarcha.rgb, nivel_escarcha * 0.65);
	rgb = mix(rgb, color_flash.rgb, intensidad_flash);
	COLOR = vec4(rgb, tex.a);
}
