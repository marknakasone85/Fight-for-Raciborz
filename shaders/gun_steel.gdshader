// Steel, polymer and paint on a weapon near your eyes: worn bright along its edges (COLOR.r), scratches, fingerprints. From Cryptid Forest (gun_kit.gd, MIT, same owner)
shader_type spatial;
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
vec3 bump(vec3 n, vec3 v, float h, float s) {
	vec3 dx = dFdx(v), dy = dFdy(v);
	vec3 r1 = cross(dy, n), r2 = cross(n, dx);
	float det = dot(dx, r1);
	vec3 g = sign(det) * (dFdx(h) * r1 + dFdy(h) * r2);
	return normalize(abs(det) * n - s * g);
}
uniform vec3 base : source_color;
uniform vec3 worn : source_color;
uniform float rough = 0.35;
uniform float wear = 1.0;
uniform float metal = 0.75;
void fragment() {
	float n1 = texture(noise_tex, UV * 9.0).r;
	float n2 = texture(noise_tex, UV * vec2(60.0, 3.0) + 0.37).r;
	float n3 = texture(noise_tex, UV * 2.3 + 0.71).r;
	float w = smoothstep(0.93, 1.3, COLOR.r + (n1 - 0.42) * 0.95);
	w = clamp(w + smoothstep(0.68, 0.8, n2) * 0.18 + smoothstep(0.72, 0.85, n1) * 0.12, 0.0, 1.0) * wear;
	ALBEDO = mix(base * (0.8 + 0.4 * n3), worn, w);
	METALLIC = metal;
	SPECULAR = 0.6;
	ROUGHNESS = clamp(mix(rough + (n3 - 0.5) * 0.35, 0.38, w * 0.7), 0.08, 1.0);
}
