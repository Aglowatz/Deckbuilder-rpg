// Nov 28 (Part B.2): the twinkle on the Endless Buffet's silverware. A camera-facing four-point star per MultiMesh instance; each one flashes
// briefly once per period (INSTANCE_CUSTOM.g seconds, offset by its phase in .r) and is invisible the rest of the time. Additive, unshaded.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

varying float v_glint;

void vertex() {
	float period = max(INSTANCE_CUSTOM.g, 1.0);
	float t = fract(TIME / period + INSTANCE_CUSTOM.r) * period;
	// a 0.45 s glint: up and down, slightly turning
	float glint = clamp(1.0 - abs(t - 0.22) / 0.22, 0.0, 1.0);
	v_glint = glint * glint;
	float size = INSTANCE_CUSTOM.b * (0.35 + 0.65 * v_glint);
	float turn = t * 1.6;
	vec2 corner = vec2(cos(turn) * VERTEX.x - sin(turn) * VERTEX.y, sin(turn) * VERTEX.x + cos(turn) * VERTEX.y) * size;
	// billboard: the card faces the camera
	vec3 world_centre = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec3 right = INV_VIEW_MATRIX[0].xyz;
	vec3 up = INV_VIEW_MATRIX[1].xyz;
	vec3 world_pos = world_centre + right * corner.x + up * corner.y;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(world_pos, 1.0);
}

void fragment() {
	vec2 p = abs(UV - vec2(0.5)) * 2.0;
	// a four-point star with a soft core
	float star = max(0.0, 1.0 - (sqrt(p.x) + sqrt(p.y)) * 0.75);
	float core = max(0.0, 1.0 - length(UV - vec2(0.5)) * 3.2);
	float a = clamp(star * 1.6 + core, 0.0, 1.0) * v_glint;
	ALBEDO = vec3(1.0, 0.98, 0.9) * a * 1.6;
	ALPHA = a;
}
