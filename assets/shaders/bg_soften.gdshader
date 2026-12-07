shader_type canvas_item;

uniform float blur_amount : hint_range(0.0, 6.0) = 2.0;
uniform float saturation : hint_range(0.0, 1.5) = 0.72;
uniform float brightness : hint_range(0.4, 1.2) = 0.84;
uniform float vignette_strength : hint_range(0.0, 0.8) = 0.24;

void fragment() {
	vec2 ps = TEXTURE_PIXEL_SIZE * blur_amount;
	vec4 col = texture(TEXTURE, UV) * 0.28;
	col += texture(TEXTURE, UV + vec2(ps.x, 0.0)) * 0.12;
	col += texture(TEXTURE, UV - vec2(ps.x, 0.0)) * 0.12;
	col += texture(TEXTURE, UV + vec2(0.0, ps.y)) * 0.12;
	col += texture(TEXTURE, UV - vec2(0.0, ps.y)) * 0.12;
	col += texture(TEXTURE, UV + vec2(ps.x, ps.y)) * 0.06;
	col += texture(TEXTURE, UV + vec2(-ps.x, ps.y)) * 0.06;
	col += texture(TEXTURE, UV + vec2(ps.x, -ps.y)) * 0.06;
	col += texture(TEXTURE, UV + vec2(-ps.x, -ps.y)) * 0.06;

	float luma = dot(col.rgb, vec3(0.299, 0.587, 0.114));
	vec3 desat = mix(vec3(luma), col.rgb, saturation);
	desat *= brightness;

	vec2 d = UV - vec2(0.5);
	float vig = smoothstep(0.32, 0.88, dot(d, d) * 1.45);
	desat = mix(desat, desat * 0.65, vig * vignette_strength);

	COLOR = vec4(desat, col.a);
}
