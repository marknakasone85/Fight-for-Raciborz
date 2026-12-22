// The ground: what lies where comes from three pictures painted by tools/build_map.py, the detail is made here.
shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D pic0 : filter_linear_mipmap_anisotropic, repeat_disable;   // asphalt, cobbles, dirt and gravel
uniform sampler2D pic1 : filter_linear_mipmap_anisotropic, repeat_disable;   // pavement, farmland, woodland floor
uniform sampler2D pic2 : filter_linear_mipmap_anisotropic, repeat_disable;   // allotments, yards, railway
uniform sampler2D noise_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float half_size = 1200.0;
uniform float river = 3.0;
uniform float snow = 0.0;          // the season (scripts/town.gd set_season): snow lying, and grass gone dry
uniform float dry = 0.0;
uniform float rynek = 0.0;         // the market square as rebuilt in 2026 (scripts/rynek.gd): sandstone in the middle, dark bands
uniform float old_streets = 0.0;   // before asphalt (1920 to 1945): stone setts instead
varying vec3 wp;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

// stones laid in courses: x = joint, y = this stone's own shade
vec2 setts(vec2 p, vec2 size, float joint, float aa) {
	vec2 b = p / size;
	b.x += 0.5 * mod(floor(b.y), 2.0) + 0.18 * sin(floor(b.y) * 3.7);
	vec2 f = fract(b);
	vec2 e = min(f, 1.0 - f) * size;
	return vec2((1.0 - smoothstep(joint, joint + 0.012 + aa, min(e.x, e.y))) * clamp(1.0 - aa * 7.0, 0.0, 1.0), hash(floor(b)));
}

void fragment() {
	vec2 uv = wp.xz / (half_size * 2.0) + 0.5;
	vec2 wob = (texture(noise_tex, wp.xz * 0.23).rg - 0.5) * 0.00005;
	vec3 a = texture(pic0, uv + wob).rgb, b = texture(pic1, uv + wob).rgb, c = texture(pic2, uv + wob).rgb;
	a.g = max(a.g, a.r * old_streets);
	a.r *= 1.0 - old_streets;
	float aa = max(fwidth(wp.x), fwidth(wp.z));
	vec4 n0 = texture(noise_tex, wp.xz * 0.013);
	vec4 n1 = texture(noise_tex, wp.xz * 0.12);
	vec4 n2 = texture(noise_tex, wp.xz * 1.1);
	float w = clamp(aa * 0.35, 0.03, 0.3);

	vec3 col = mix(vec3(0.042, 0.082, 0.018), vec3(0.085, 0.128, 0.030), n1.r) * (0.75 + 0.5 * n2.g);
	col = mix(col, vec3(0.16, 0.145, 0.055), smoothstep(0.55, 0.8, n0.r) * 0.5);
	float rough = 0.96, bump = n2.g * 0.012;

	float f = smoothstep(0.5 - w, 0.5 + w, b.g);                                    // farmland: strips of different crops
	vec2 strip = vec2(floor((wp.x * 0.8 + wp.z * 0.6) / 46.0), floor((wp.x * -0.6 + wp.z * 0.8) / 210.0));
	float crop = hash(strip);
	float row = 0.5 + 0.5 * sin((wp.x * 0.8 + wp.z * 0.6) * 6.28 / 0.6);
	vec3 fc = crop < 0.4 ? vec3(0.085, 0.13, 0.025) : (crop < 0.72 ? vec3(0.32, 0.24, 0.085) : vec3(0.075, 0.048, 0.030));
	col = mix(col, fc * (0.8 + 0.25 * n2.g) * mix(1.0, 0.8 + 0.4 * row, clamp(1.0 - aa * 4.0, 0.0, 1.0)), f);
	col = mix(col, mix(vec3(0.075, 0.055, 0.028), vec3(0.095, 0.105, 0.035), n1.g) * (0.7 + 0.6 * n2.b), smoothstep(0.35, 0.65, b.b));

	float g = smoothstep(0.5 - w, 0.5 + w, c.r);                                    // allotments: little beds
	vec2 bed = floor(wp.xz / vec2(5.0, 3.4));
	vec2 bf = abs(fract(wp.xz / vec2(5.0, 3.4)) - 0.5);
	float hb = hash(bed);
	vec3 gc = hb < 0.4 ? vec3(0.055, 0.035, 0.022) : (hb < 0.75 ? vec3(0.045, 0.10, 0.018) : vec3(0.10, 0.14, 0.035));
	gc = mix(gc, vec3(0.14, 0.115, 0.075), smoothstep(0.42, 0.46, max(bf.x, bf.y)));
	col = mix(col, gc * (0.75 + 0.5 * n2.g), g);

	float y = smoothstep(0.5 - w, 0.5 + w, c.g);                                    // yards
	vec2 sl = setts(wp.xz, vec2(0.5, 0.5), 0.004, aa);
	col = mix(col, vec3(0.150, 0.142, 0.128) * (0.8 + 0.3 * n1.g + 0.10 * sl.y) * (1.0 - 0.25 * sl.x), y * (0.72 + 0.28 * step(0.45, n0.g + n1.r * 0.3)));
	float d = smoothstep(0.5 - w, 0.5 + w, a.b + (n1.g - 0.5) * 0.25);
	col = mix(col, mix(vec3(0.120, 0.088, 0.055), vec3(0.200, 0.168, 0.120), n1.r) * (0.75 + 0.5 * n2.b), d);
	float k = smoothstep(0.5 - w, 0.5 + w, b.r);                                    // pavement slabs with a kerb
	vec2 pv = setts(wp.xz, vec2(0.35, 0.35), 0.003, aa);
	col = mix(col, vec3(0.215, 0.205, 0.188) * (0.86 + 0.18 * pv.y) * (1.0 - 0.35 * pv.x) * (0.85 + 0.3 * n1.g), k);
	rough = mix(rough, 0.85, max(k, y));
	float rl = smoothstep(0.35, 0.65, c.b);
	col = mix(col, mix(vec3(0.070, 0.060, 0.052), vec3(0.150, 0.132, 0.115), n2.b) * (0.6 + 0.7 * n2.a), rl);

	float as = smoothstep(0.5 - w, 0.5 + w, a.r);
	float kerb = smoothstep(0.33 - w, 0.33 + w, a.r) * (1.0 - as) * k;                // a kerbstone, 20 cm wide, with a dark gutter beside it
	col = mix(col, vec3(0.245, 0.238, 0.225) * (0.8 + 0.3 * n2.g), kerb * 0.9);
	col = mix(col, vec3(0.050, 0.050, 0.052) * (0.8 + 0.35 * n2.g) * (0.82 + 0.36 * n1.r), as);
	col *= 1.0 - 0.45 * smoothstep(0.50, 0.53, a.r) * smoothstep(0.66, 0.54, a.r) * k;
	rough = mix(rough, 0.88, as);
	float cb = smoothstep(0.5 - w, 0.5 + w, a.g);                                   // cobbles
	vec2 st = setts(wp.xz * mat2(vec2(0.97, 0.24), vec2(-0.24, 0.97)), vec2(0.20, 0.15), 0.006, aa);
	vec3 cc = mix(vec3(0.110, 0.102, 0.092), vec3(0.235, 0.215, 0.190), st.y) * (0.82 + 0.3 * n1.g);
	if (rynek > 0.5) {
		vec2 o = wp.xz - vec2(-1.0, 3.5);
		vec2 l = vec2(dot(o, vec2(0.971, 0.24)), dot(o, vec2(-0.24, 0.971)));      // across the square, and along it
		float on = step(abs(l.x), 40.0) * step(abs(l.y - 2.0), 62.0);
		cc = mix(cc, cc * 1.22 + vec3(0.02, 0.018, 0.014), on);
		float mid = length(vec2(l.x, l.y + 7.0 - clamp(l.y + 7.0, -25.0, 25.0))) - 6.4;      // the long oval in the middle
		vec2 sb = setts(l, vec2(1.20, 0.60), 0.005, aa);
		vec3 sand = mix(vec3(0.44, 0.355, 0.245), vec3(0.53, 0.44, 0.32), sb.y) * (0.90 + 0.18 * n1.g);
		float inside = smoothstep(aa, -aa, mid);
		cc = mix(cc, sand, inside * on);
		st.x = mix(st.x, sb.x * 0.6, inside * on);
		float band = smoothstep(0.30 + aa, 0.30 - aa, abs(mid - 0.3));
		vec2 g2 = vec2(abs(abs(l.x) - 8.7), abs(fract(l.y / 10.5 + 0.5) - 0.5) * 10.5);
		band = max(band, (1.0 - inside) * max(smoothstep(0.34 + aa, 0.34 - aa, g2.x), smoothstep(0.26 + aa, 0.26 - aa, g2.y)));
		cc = mix(cc, vec3(0.050, 0.049, 0.050) * (0.8 + 0.5 * st.y), band * on);
	}
	col = mix(col, mix(cc, vec3(0.030, 0.026, 0.020), st.x * 0.8), cb);
	rough = mix(rough, 0.72, cb);
	bump += cb * (1.0 - st.x) * 0.02;

	float shore = smoothstep(river + 1.6, river + 0.2, wp.y);
	col = mix(col, vec3(0.060, 0.046, 0.028) * (0.7 + 0.5 * n2.g), shore);
	float green = clamp((col.g - max(col.r, col.b)) * 14.0, 0.0, 1.0);             // grass and crops: browner when the season's dry
	col = mix(col, col.ggg * vec3(1.45, 1.05, 0.55) + vec3(0.025, 0.012, 0.0), green * dry);
	float lies = snow * smoothstep(0.25, 0.55, n1.r * 0.6 + n0.g * 0.6 - as * 0.55 - k * 0.25 + 0.2);          // snow: thinner where people walk and drive
	col = mix(col, vec3(0.70, 0.74, 0.80) * (0.88 + 0.14 * n2.g), lies);
	rough = mix(rough, 0.8, lies);
	ALBEDO = col;
	ROUGHNESS = rough;
	SPECULAR = 0.25;
	vec3 dp = dFdx(wp), dq = dFdy(wp);
	float bx = dFdx(bump), by = dFdy(bump);
	vec3 N = normalize(NORMAL);
	vec3 vx = dFdx(VERTEX), vy = dFdy(VERTEX);
	vec3 r1 = cross(vy, N), r2 = cross(N, vx);
	float det = dot(vx, r1);
	NORMAL = normalize(abs(det) * N - sign(det) * (bx * r1 + by * r2) * clamp(1.0 - aa * 12.0, 0.0, 1.0));
}
