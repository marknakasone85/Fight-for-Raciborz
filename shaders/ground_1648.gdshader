// The ground in June 1648, east of the town: meadows, strips of rye and barley going gold, dusty tracks, trodden earth by the cottages,
// the forest floor. pic: tracks, near houses, fields, woods (tools/old_east.py)
shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D pic : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D noise_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float half_size = 2000.0;
uniform float river = 0.0;
uniform float tropic = 0.0;          // Saint-Domingue: red earth, cane, white sand
uniform float places = 0.0;          // the GROM chapter: Haiti north-west, green Slavonia north-east, sand and dust in the south
uniform float clouds = 0.0;        // the shadows of clouds (ground.gdshader)
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	vec2 uv = wp.xz / (half_size * 2.0) + 0.5;
	float hot = max(tropic, places * step(wp.x, 0.0));
	float dry = places * smoothstep(-20.0, 20.0, wp.z);
	vec4 a = texture(pic, uv);
	vec4 n0 = texture(noise_tex, wp.xz * 0.013);
	vec4 n1 = texture(noise_tex, wp.xz * 0.11);
	vec4 n2 = texture(noise_tex, wp.xz * 0.9);
	float aa = max(fwidth(wp.x), fwidth(wp.z));
	float close = clamp(1.0 - aa * 4.0, 0.0, 1.0);
	float w = clamp(aa * 0.006, 0.03, 0.25);
	// the meadow: lush in June, with flowers here and there
	vec3 col = mix(vec3(0.050, 0.095, 0.020), vec3(0.095, 0.140, 0.032), n1.r) * (0.75 + 0.5 * n2.g);
	col = mix(col, vec3(0.15, 0.14, 0.05), smoothstep(0.58, 0.85, n0.r) * 0.45);
	col = mix(col, vec3(0.55, 0.50, 0.12), smoothstep(0.86, 0.95, n2.r) * 0.35 * close);
	col = mix(col, mix(vec3(0.30, 0.23, 0.145), vec3(0.42, 0.34, 0.225), n1.r) * (0.72 + 0.5 * n2.g) * mix(1.0, 0.62, smoothstep(0.45, 0.8, n0.r)), dry);
	float rough = 0.95, bump = n2.g * 0.015;
	// the fields: long strips, rye and barley going gold, some still green, some fallow
	float f = smoothstep(0.5 - w, 0.5 + w, a.b + (n1.g - 0.5) * 0.12);
	vec2 strip = vec2(floor((wp.x * 0.8 + wp.z * 0.6) / 34.0), floor((wp.x * -0.6 + wp.z * 0.8) / 260.0));
	float crop = hash(strip);
	float row = 0.5 + 0.5 * sin((wp.x * 0.8 + wp.z * 0.6) * 6.28 / 0.5);
	vec3 fc = crop < 0.45 ? vec3(0.30, 0.25, 0.075) : (crop < 0.75 ? vec3(0.15, 0.17, 0.045) : (crop < 0.9 ? vec3(0.36, 0.30, 0.11) : vec3(0.09, 0.07, 0.035)));
	fc = mix(fc, mix(vec3(0.16, 0.075, 0.035), vec3(0.10, 0.09, 0.03), n1.g), hot);
	fc *= (0.8 + 0.25 * n2.g + 0.1 * n1.b);
	col = mix(col, fc * mix(1.0, 0.86 + 0.26 * row, close * close), f);
	bump += f * row * 0.03 * close;
	// the forest floor
	float wd = smoothstep(0.35, 0.65, a.a);
	col = mix(col, mix(vec3(0.060, 0.050, 0.026), vec3(0.070, 0.085, 0.030), n1.g) * (0.7 + 0.6 * n2.b), wd);
	// trodden earth round the cottages
	float trod = smoothstep(0.25, 0.9, a.g) * (0.45 + 0.55 * n1.r);
	col = mix(col, mix(vec3(0.13, 0.11, 0.075), vec3(0.20, 0.17, 0.11), n2.g), trod * 0.7);
	// the tracks: dry dust between two ruts, grass down the middle
	float t = smoothstep(0.30, 0.62, a.r + (n2.g - 0.5) * 0.3);
	vec3 dust = mix(vec3(0.17, 0.135, 0.085), vec3(0.27, 0.22, 0.15), n1.g) * (0.7 + 0.5 * n2.r);
	col = mix(col, dust, t * 0.95);
	rough = mix(rough, 0.85, t);
	float shore = smoothstep(river + 1.0, river + 0.1, wp.y);
	col = mix(col, vec3(0.07, 0.06, 0.035), shore * 0.7 * (1.0 - hot));
	float beach = hot * smoothstep(river + 2.7, river + 1.7, wp.y + (n1.r - 0.5) * 1.2);
	col = mix(col, vec3(0.62, 0.53, 0.38) * (0.82 + 0.3 * n2.g) * mix(0.62, 1.0, smoothstep(river + 0.1, river + 0.6, wp.y)), beach);
	float rig = places * step(-496.0, wp.x) * step(wp.x, -214.0) * step(262.0, wp.z) * step(wp.z, 398.0);          // (under the terminal: dark, like the sea it stands in)
	col = mix(col, vec3(0.030, 0.036, 0.042), rig);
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
		float peb = smoothstep(0.40, 0.20, gv.b) * smoothstep(0.45, 0.62, gv.r) * clamp(t + trod * 0.6, 0.0, 1.0);
		ALBEDO = mix(ALBEDO * (1.0 + (r2.g - 0.5) * 0.5 * near), vec3(0.22, 0.20, 0.17) * (0.6 + 0.8 * gv.g), peb * near * 0.7);
		vec2 sl = (r1.rg - 0.5) * 0.8 + (r2.rg - 0.5) * 0.40 + (r2.ba - 0.5) * 0.35 * clamp(t + trod * 0.6, 0.0, 1.0);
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
