shader_type canvas_item;
// Dec 4 (Part A4): the Path-ology sleeve's holo shimmer, in the sleeve picker and on the draw pile. One texture read and a few
// trig terms per pixel on a card-back-sized rectangle; no extra passes, no screen reads. `speed` 0 holds it still (Reduce motion).
uniform float strength : hint_range(0.0, 1.0) = 0.32;
uniform float speed : hint_range(0.0, 2.0) = 1.0;

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	float t = TIME * speed;
	// a soft rainbow that drifts across the card...
	float sweep = UV.x * 1.1 + UV.y * 0.7 + t * 0.07;
	vec3 holo = 0.5 + 0.5 * cos(6.28318 * (sweep + vec3(0.0, 0.33, 0.67)));
	// ...and a narrow bright band that crosses it every few seconds
	float band = fract(UV.x * 0.6 + UV.y * 0.9 - t * 0.16);
	float glint = smoothstep(0.42, 0.5, band) * (1.0 - smoothstep(0.5, 0.58, band));
	float lum = dot(base.rgb, vec3(0.299, 0.587, 0.114));
	vec3 lit = base.rgb + holo * strength * (0.35 + 0.65 * lum) + vec3(glint) * strength * 0.55;
	COLOR = vec4(mix(base.rgb, lit, 0.85), base.a) * COLOR;
}
