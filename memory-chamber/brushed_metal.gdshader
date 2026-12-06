shader_type canvas_item;

varying vec2 surface_point;

void vertex() {
	surface_point = VERTEX;
}

// Fixed in object space so the brushed finish stays still as the window scales.
float grain(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

void fragment() {
	vec2 p = surface_point;
	float brush = grain(vec2(0.0, floor(p.y))) - 0.5;
	float fine = grain(floor(p)) - 0.5;
	float light = cos((p.x + p.y * 0.6) * 0.012);
	float amount = mix(1.0, 0.35, smoothstep(0.38, 0.8, COLOR.r));
	COLOR.rgb *= 1.0 + amount * (0.065 * light + 0.08 * brush + 0.03 * fine);
}
