// Oiled wood: long wavy grain, pores, chequering where COLOR.g says so. From Cryptid Forest (gun_kit.gd, MIT, same owner)
shader_type spatial;
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
vec3 bump(vec3 n, vec3 v, float h, float s) {
	vec3 dx = dFdx(v), dy = dFdy(v);
	vec3 r1 = cross(dy, n), r2 = cross(n, dx);
	float det = dot(dx, r1);
	vec3 g = sign(det) * (dFdx(h) * r1 + dFdy(h) * r2);
	return normalize(abs(det) * n - s * g);
}
uniform vec3 dark_c : source_color;
uniform vec3 light_c : source_color;
uniform float rough = 0.5;
uniform bool along_y = false;
varying vec3 op;
void vertex() { op = along_y ? VERTEX.xzy : VERTEX; }
void fragment() {
	float warp = texture(noise_tex, vec2(op.x * 3.0 + op.z * 1.1, op.y * 5.0)).r;
	float ring = sin((op.y * 260.0 + op.x * 90.0) + warp * 26.0) * 0.5 + 0.5;
	float pore = texture(noise_tex, vec2((op.y + op.x * 0.7) * 34.0, op.z * 1.6)).r;
	float fig = texture(noise_tex, vec2(op.z * 4.0, op.y * 2.0 + op.x)).r;
	float t = clamp(0.5 + (ring - 0.5) * 0.26 + (pore - 0.5) * 0.50 + (fig - 0.5) * 0.42, 0.0, 1.0);          // (calmer since 31 December 2026: from this near it had looked like a tiger)
	vec3 col = mix(dark_c, light_c, smoothstep(0.15, 0.85, t));
	col *= 1.0 - 0.26 * smoothstep(0.40, 0.28, pore);
	float h = pore * 0.0006;
	float r = rough + (pore - 0.5) * 0.25;
	if (COLOR.g > 0.5) {
		vec2 q = vec2(op.z + op.y, op.z - op.y) * 520.0;
		float d = abs(sin(q.x)) * abs(sin(q.y));
		h += d * 0.0012;
		col *= 0.45 + 0.5 * d;
		r = 0.75;
	}
	NORMAL = bump(NORMAL, VERTEX, h, 1.0);
	ALBEDO = col;
	ROUGHNESS = clamp(r, 0.2, 1.0);
	SPECULAR = 0.32;
}
