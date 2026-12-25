// Weapons from very near: wood with its grain, steel with fine scratches and worn edges, leather. What it is comes in `kind`: 0 anything, 1 wood, 2 metal, 3 leather and cloth. (arms.gd _mat; December 2026)
shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D noise_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 colour = vec3(0.5);
uniform float rough = 0.6;
uniform float metal = 0.0;
uniform int kind = 0;
varying vec3 op;
varying vec3 on;
void vertex() { op = VERTEX; on = NORMAL; }

void fragment() {
	vec3 c = pow(colour, vec3(2.2));
	float px = max(fwidth(op.y), max(fwidth(op.x), fwidth(op.z)));
	float near = clamp(1.0 - px * 220.0, 0.0, 1.0);
	vec3 a = abs(on);
	vec2 uv = a.y > a.x && a.y > a.z ? op.xz : (a.x > a.z ? vec2(op.y, op.z) : op.xy);          // (z, the length of a weapon, is always the second one but at its ends)
	float r = rough;
	vec2 g = vec2(0.0);
	vec4 big = texture(noise_tex, uv * 2.3 + 0.17);
	if (kind == 1) {
		float wave = texture(noise_tex, vec2(uv.x * 3.0, uv.y * 0.9)).r;
		float grain = texture(noise_tex, vec2(uv.x * 26.0 + wave * 1.3, uv.y * 1.5)).g;
		float pore = texture(noise_tex, vec2(uv.x * 90.0, uv.y * 5.0)).g;
		c *= mix(0.95, 0.52 + 0.78 * grain, 0.35 + 0.65 * near) * (0.85 + 0.30 * big.r);
		c *= 1.0 - 0.30 * near * smoothstep(0.62, 0.80, pore);
		r = rough - 0.12 + 0.30 * grain;
		g.x = (grain - 0.5) * 0.22 * near;
	} else if (kind == 2) {
		float s = texture(noise_tex, vec2(uv.x * 60.0, uv.y * 2.5)).g;
		float wear = smoothstep(0.56, 0.78, big.r * 0.55 + texture(noise_tex, uv * 11.0).g * 0.5);
		c *= 0.86 + 0.26 * s;
		c = mix(c, vec3(0.36, 0.34, 0.32), wear * 0.22 * (0.4 + 0.6 * near));
		r = clamp(rough + (s - 0.5) * 0.28 * near - wear * 0.12, 0.12, 1.0);
		g.x = (s - 0.5) * 0.06 * near;
	} else if (kind == 3) {
		float k = texture(noise_tex, uv * 14.0).a, f = texture(noise_tex, uv * 40.0).g;
		c *= mix(1.0, (0.70 + 0.45 * smoothstep(0.0, 0.12, k)) * (0.85 + 0.30 * f), near);
		r = rough - 0.15 * k;
	} else {
		c *= 0.88 + 0.24 * big.g;
		r = clamp(rough + (big.r - 0.5) * 0.2, 0.1, 1.0);
	}
	if (dot(g, g) > 0.0) {
		mat3 m = mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX);
		vec3 across = normalize(a.x > a.z && a.x > a.y ? m[1] : m[0]);
		NORMAL = normalize(NORMAL - (across - NORMAL * dot(across, NORMAL)) * g.x);
	}
	ALBEDO = c;
	METALLIC = metal;
	ROUGHNESS = r;
	SPECULAR = 0.5;
}
