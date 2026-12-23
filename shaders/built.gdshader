// What landmarks.gd and the eras build by hand (the castle's gallery, gates, stalls, palisades): painted by vertex, with a surface of its own close to (December 2026):
// planks have grain along them, everything else is rough like plaster and stone.
shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D noise_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 wp;
varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = mat3(MODEL_MATRIX) * NORMAL; }
void fragment() {
	vec3 c = pow(COLOR.rgb, vec3(2.2));
	vec3 a = abs(wn);
	vec2 uv; vec3 ax, ay;                                    // the flattest way to look at it, and which way across and up are
	if (a.y > a.x && a.y > a.z) { uv = wp.xz; ax = vec3(1, 0, 0); ay = vec3(0, 0, 1); }
	else if (a.x > a.z) { uv = wp.zy; ax = vec3(0, 0, 1); ay = vec3(0, 1, 0); }
	else { uv = wp.xy; ax = vec3(1, 0, 0); ay = vec3(0, 1, 0); }
	float px = max(fwidth(uv.x), fwidth(uv.y));
	float near = clamp(1.4 - px * 90.0, 0.0, 1.0);
	c *= 0.92 + 0.16 * texture(noise_tex, uv * 0.13).r;
	if (near > 0.0) {
		float lum = dot(c, vec3(0.3, 0.6, 0.1));
		float wood = smoothstep(1.25, 1.6, c.r / max(c.b, 0.001)) * smoothstep(0.16, 0.10, lum) * smoothstep(1.9, 1.6, c.r / max(c.g, 0.001));
		vec4 r1 = texture(normal_tex, uv * 0.6), r2 = texture(normal_tex, uv * 2.3);
		float gr = texture(noise_tex, vec2(uv.x * 0.4 + uv.y * 5.0, uv.y * 0.4 + uv.x * 5.0) * 0.5).g;
		vec2 sl = mix((r1.rg - 0.5) * 0.38 + (r2.rg - 0.5) * 0.45, vec2(gr - 0.5) * 0.5 + (r2.rg - 0.5) * 0.2, wood);
		c *= 1.0 + mix((r2.r - 0.5) * 0.20 + (r1.g - 0.5) * 0.12, (gr - 0.5) * 0.7, wood) * near;
		vec3 N = normalize(NORMAL);
		vec3 g3 = (VIEW_MATRIX * vec4(ax * sl.x + ay * sl.y, 0.0)).xyz;
		NORMAL = normalize(N - (g3 - N * dot(g3, N)) * near);
	}
	ALBEDO = c;
	ROUGHNESS = 0.9;
	SPECULAR = 0.35;
}
