shader_type canvas_item;

// Накладка «видеосвязи» для портрета командира: тонкие тёмные строки,
// медленная светлая полоса, идущая сверху вниз, и затемнение по краям окошка.

uniform float line_count = 53.0;
uniform float line_strength : hint_range(0.0, 1.0) = 0.2;
uniform float band_strength : hint_range(0.0, 1.0) = 0.06;
uniform float band_speed = 0.2;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.38;

void fragment() {
	float wave = 0.5 + 0.5 * sin(UV.y * line_count * 6.2831853);
	float a = smoothstep(0.4, 0.95, wave) * line_strength;

	float d = abs(UV.y - fract(TIME * band_speed));
	d = min(d, 1.0 - d);
	float b = smoothstep(0.14, 0.0, d) * band_strength;

	float v = smoothstep(0.45, 1.05, length((UV - vec2(0.5)) * vec2(1.0, 0.85)) * 1.55);
	a = clamp(a + v * vignette_strength, 0.0, 1.0);

	float alpha = a + b - a * b;
	vec3 col = (vec3(1.0, 0.82, 0.58) * b * (1.0 - a)) / max(alpha, 0.0001);
	COLOR = vec4(col, alpha);
}
