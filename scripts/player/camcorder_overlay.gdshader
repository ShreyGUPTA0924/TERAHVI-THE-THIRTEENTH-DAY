shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform bool night_vision_enabled = false;
uniform float scanline_strength : hint_range(0.0, 0.4) = 0.08;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 col = texture(screen_tex, uv).rgb;
	if (night_vision_enabled) {
		float luma = dot(col, vec3(0.299, 0.587, 0.114));
		luma = pow(clamp(luma * 2.35, 0.0, 1.0), 0.85);
		float n = (hash12(uv * vec2(640.0, 480.0) + fract(TIME * 43.0)) - 0.5) * 0.09;
		col = vec3(luma * 0.36, luma * 0.96, luma * 0.42) + vec3(n * 0.35, n, n * 0.35);
	}
	float scan = sin(uv.y * 480.0 * 3.14159) * 0.5 + 0.5;
	col *= 1.0 - scan * scanline_strength;
	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
