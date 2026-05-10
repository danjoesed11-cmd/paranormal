shader_type canvas_item;

uniform float sanity : hint_range(0.0, 1.0) = 1.0;
uniform float time_offset : hint_range(0.0, 100.0) = 0.0;
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;

void fragment() {
	float insanity = 1.0 - sanity;
	float t = TIME + time_offset;

	// Vignette — deepens as sanity drops
	vec2 uv = SCREEN_UV;
	vec2 center = uv - 0.5;
	float vignette = 1.0 - dot(center, center) * (2.0 + insanity * 4.0);
	vignette = clamp(vignette, 0.0, 1.0);

	// Chromatic aberration
	float aberration = insanity * 0.012;
	vec2 r_offset = vec2(aberration, 0.0);
	vec2 b_offset = vec2(-aberration, 0.0);

	// Warp / distortion at low sanity
	float warp_str = insanity * insanity * 0.03;
	vec2 warp = vec2(
		sin(uv.y * 8.0 + t * 1.5) * warp_str,
		cos(uv.x * 6.0 + t * 1.2) * warp_str
	);

	vec2 warped = uv + warp;
	float r = texture(SCREEN_TEXTURE, warped + r_offset).r;
	float g = texture(SCREEN_TEXTURE, warped).g;
	float b = texture(SCREEN_TEXTURE, warped + b_offset).b;
	vec3 col = vec3(r, g, b);

	// Desaturate at low sanity
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(col, vec3(lum), insanity * 0.7);

	// Film grain
	float grain = fract(sin(dot(uv + fract(t * 0.1), vec2(12.9898, 78.233))) * 43758.5453);
	col += (grain - 0.5) * insanity * 0.08;

	// Pulse flicker at very low sanity
	if (insanity > 0.7) {
		float flicker = sin(t * 23.0) * sin(t * 7.3) * insanity * 0.05;
		col += flicker;
	}

	COLOR = vec4(col * vignette, 1.0);
}
