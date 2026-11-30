shader_type canvas_item;

uniform float velocidad : hint_range(0.2, 8.0, 0.1) = 2.2;
uniform float fuerza : hint_range(0.0, 24.0, 0.5) = 6.5;
uniform float sesgo_viento : hint_range(-12.0, 12.0, 0.5) = 1.5;

void vertex() {
	float altura = clamp(1.0 - UV.y, 0.0, 1.0);
	float fase = MODEL_MATRIX[3].x * 0.05;
	VERTEX.x += (sin(TIME * velocidad + fase) * fuerza + sesgo_viento) * altura * altura;
}
