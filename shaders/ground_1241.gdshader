// The ground in January 1241: snow over grass, frozen mud on the tracks. pic: tracks, near houses, farmland (tools/old_town.py)
shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D pic : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D noise_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float half_size = 1200.0;
uniform float river = 0.0;
uniform float clouds = 0.0;        // the shadows of clouds (ground.gdshader)
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 uv = wp.xz / (half_size * 2.0) + 0.5;
	vec3 a = texture(pic, uv).rgb;
	vec4 n0 = texture(noise_tex, wp.xz * 0.013);
	vec4 n1 = texture(noise_tex, wp.xz * 0.11);
	vec4 n2 = texture(noise_tex, wp.xz * 0.9);
	float aa = max(fwidth(wp.x), fwidth(wp.z));
	float close = clamp(1.0 - aa * 6.0, 0.0, 1.0);
	vec3 snow = vec3(0.70, 0.745, 0.81) * (0.90 + 0.10 * n1.g + 0.05 * n2.r);
	vec3 grass = mix(vec3(0.115, 0.095, 0.045), vec3(0.075, 0.080, 0.030), n1.r) * (0.6 + 0.7 * n2.g);
	float thin = smoothstep(0.60, 0.80, n1.g * 0.55 + n2.b * 0.45 + 0.10 * n0.r);                 // where dry grass comes through
	float row = 0.5 + 0.5 * sin((wp.x * 0.8 + wp.z * 0.6) * 6.28 / 0.9);
	thin = max(thin * 0.8, smoothstep(0.4, 0.6, a.b) * row * 0.35 * close);                         // furrows in the fields
	vec3 col = mix(snow, grass, thin);
	float rough = 0.82;
	float trod = smoothstep(0.25, 0.9, a.g) * (0.45 + 0.55 * n1.r);                                  // trampled round the houses
	col = mix(col, vec3(0.40, 0.385, 0.37) * (0.75 + 0.4 * n2.g), trod * 0.75);
	float t = smoothstep(0.28, 0.62, a.r + (n2.g - 0.5) * 0.35);
	vec3 mud = mix(vec3(0.105, 0.078, 0.055), vec3(0.185, 0.150, 0.115), n1.g) * (0.65 + 0.6 * n2.r);
	float slush = smoothstep(0.50, 0.66, n1.b * 0.5 + n2.g * 0.5);
	mud = mix(mud, vec3(0.52, 0.54, 0.57), slush * 0.55);
	col = mix(col, mud, t * 0.92);
	rough = mix(rough, 0.55 + 0.35 * n2.b, t);
	float shore = smoothstep(river + 1.0, river + 0.1, wp.y);
	col = mix(col, vec3(0.42, 0.47, 0.52), shore * 0.7);
	float bump = (n2.g * 0.03 + n1.g * 0.05) * (1.0 - 0.4 * t);
	ALBEDO = col;
	ROUGHNESS = rough;
	SPECULAR = 0.3;
	vec3 N = normalize(NORMAL);
	vec3 vx = dFdx(VERTEX), vy = dFdy(VERTEX);
	vec3 r1 = cross(vy, N), r2 = cross(N, vx);
	float det = dot(vx, r1);
	NORMAL = normalize(abs(det) * N - sign(det) * (dFdx(bump) * r1 + dFdy(bump) * r2) * clamp(1.0 - aa * 8.0, 0.0, 1.0));
	float near = clamp(1.4 - aa * 60.0, 0.0, 1.0);
	if (near > 0.0) {                                        // close to: grain, clods, little stones (December 2026)
		vec4 r1 = texture(normal_tex, wp.xz * 0.43), r2 = texture(normal_tex, wp.xz * 1.9);
		vec4 gv = texture(noise_tex, wp.xz * 1.6);
		float peb = smoothstep(0.40, 0.20, gv.b) * smoothstep(0.45, 0.62, gv.r) * clamp(t, 0.0, 1.0);
		ALBEDO = mix(ALBEDO * (1.0 + (r2.g - 0.5) * 0.5 * near), vec3(0.22, 0.20, 0.17) * (0.6 + 0.8 * gv.g), peb * near * 0.7);
		vec2 sl = (r1.rg - 0.5) * 0.7 + (r2.rg - 0.5) * 0.32 + (r2.ba - 0.5) * 0.28 * clamp(t, 0.0, 1.0);
		vec3 M = normalize(NORMAL);
		vec3 g3 = (VIEW_MATRIX * vec4(sl.x, 0.0, sl.y, 0.0)).xyz;
		NORMAL = normalize(M - (g3 - M * dot(g3, M)) * near);
	}
	if (clouds > 0.0) {                                     // the clouds' shadows, drifting over the fields and the squares
		vec2 cp = wp.xz / 640.0 + TIME * vec2(0.0052, 0.0021);
		float cs = texture(noise_tex, cp).r * 0.62 + texture(noise_tex, cp * 2.7 + 0.4).g * 0.38;
		ALBEDO *= 1.0 - clouds * 0.42 * smoothstep(0.46, 0.60, cs);
	}
}
