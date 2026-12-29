shader_type canvas_item;
render_mode unshaded, blend_add;

// Купол щита здания: аддитивный слой из 3 стадий (целый / 60% / 25%),
// бегущая снизу вверх волна, круглая вспышка попадания и растяжение по высоте
// только части выше центра нижнего эллипса.

uniform sampler2D tex_a : filter_linear_mipmap, repeat_disable;
uniform sampler2D tex_b : filter_linear_mipmap, repeat_disable;
uniform float stage_mix = 1.0;
uniform float brightness = 1.0;
uniform float wave_enabled = 0.0;
uniform float time_s = 0.0;
uniform float wave_period = 3.5;
uniform float wave_half_width = 130.0;
uniform float wave_alpha = 0.38;
uniform float flash_progress = -1.0;
uniform float flash_alpha = 0.8;
uniform vec2 flash_center = vec2(627.0, 640.0);
uniform float height_scale = 1.0;
uniform float scale_x = 1.0;
uniform float scale_y = 1.0;

const float TEX = 1254.0;
const float TEX_CY = 775.0;

float sample_lum(vec4 c) {
	return max(max(c.r, c.g), c.b);
}

void fragment() {
	float u = UV.x * TEX;
	float y = (UV.y * TEX - TEX_CY) * scale_y;
	float v;
	if (y < 0.0) {
		v = TEX_CY + y / max(scale_x * height_scale, 0.0001);
	} else {
		v = TEX_CY + y / max(scale_x, 0.0001);
	}
	if (v < 0.0 || v > TEX) {
		discard;
	}
	vec2 tuv = vec2(u, v) / TEX;
	// 036c: вне перехода стадий (почти всегда) вторая текстура не читается — вдвое меньше выборок на пиксель.
	vec4 tex;
	if (stage_mix >= 0.999) {
		tex = texture(tex_b, tuv);
	} else {
		tex = mix(texture(tex_a, tuv), texture(tex_b, tuv), clamp(stage_mix, 0.0, 1.0));
	}
	vec3 col = tex.rgb;
	float lum = sample_lum(tex);

	if (wave_enabled > 0.5) {
		float phase = fract(time_s / max(wave_period, 0.01));
		float center = mix(1100.0, 200.0, phase);
		float d = abs(v - center);
		float band = 1.0 - smoothstep(wave_half_width * 0.45, wave_half_width, d);
		col += vec3(0.75, 0.92, 1.0) * band * lum * wave_alpha;
	}

	if (flash_progress >= 0.0) {
		float rad = mix(80.0, 460.0, clamp(flash_progress, 0.0, 1.0));
		float dist = distance(vec2(u, v), flash_center);
		float flash = 1.0 - smoothstep(rad * 0.55, rad, dist);
		col += vec3(0.85, 0.97, 1.0) * flash * lum * flash_alpha;
	}

	COLOR = vec4(col * brightness, 1.0);
}
