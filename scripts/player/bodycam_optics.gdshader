shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float distortion_amount : hint_range(0.0, 1.0) = 1.0;
uniform float chromatic_amount : hint_range(0.0, 0.01) = 0.0012;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.24;
uniform float grain_strength : hint_range(0.0, 0.08) = 0.018;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 centered = SCREEN_UV - vec2(0.5);
	float r2 = dot(centered, centered);
	float k1 = -0.045 * distortion_amount;
	vec2 warped_uv = vec2(0.5) + centered * (1.0 + k1 * r2);

	if (warped_uv.x < 0.0 || warped_uv.x > 1.0 || warped_uv.y < 0.0 || warped_uv.y > 1.0) {
		COLOR = vec4(0.0, 0.0, 0.0, 1.0);
	} else {
		float ca = chromatic_amount * distortion_amount * (0.4 + r2 * 2.5);
		vec2 dir = normalize(centered + vec2(0.0001));
		float r = texture(screen_tex, clamp(warped_uv + dir * ca, 0.0, 1.0)).r;
		float g = texture(screen_tex, warped_uv).g;
		float b = texture(screen_tex, clamp(warped_uv - dir * ca, 0.0, 1.0)).b;
		vec3 col = vec3(r, g, b);

		// Mild edge vignette
		float vig = smoothstep(0.95, 0.28, length(centered) * (1.1 + 0.35 * vignette_strength));
		col *= mix(1.0 - vignette_strength, 1.0, vig);

		// Restrained analog film grain
		float n = (hash12(warped_uv * vec2(1280.0, 720.0) + fract(TIME * 37.0)) - 0.5) * grain_strength;
		col += vec3(n);

		COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
	}
}
