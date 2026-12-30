// The ground: what lies where comes from three pictures painted by tools/build_map.py, the detail is made here.
shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D pic0 : filter_linear_mipmap_anisotropic, repeat_disable;   // asphalt, cobbles, dirt and gravel
uniform sampler2D pic1 : filter_linear_mipmap_anisotropic, repeat_disable;   // pavement, farmland, woodland floor
uniform sampler2D pic2 : filter_linear_mipmap_anisotropic, repeat_disable;   // allotments, yards, railway
uniform sampler2D noise_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;          // slopes: grain (look.gd normal_texture)
uniform float half_size = 1200.0;
uniform float river = 3.0;
uniform float snow = 0.0;          // the season (scripts/town.gd set_season): snow lying, and grass gone dry
uniform float dry = 0.0;
uniform float rynek = 0.0;         // the market square as rebuilt in 2026 (scripts/rynek.gd): sandstone in the middle, dark bands
uniform float wet = 0.0;           // it has been raining: dark stones, puddles with the sky in them (town.gd WET)
uniform float clouds = 0.0;        // the shadows of clouds, by how strong the sun is
uniform float old_streets = 0.0;   // before asphalt (1920 to 1945): stone setts instead
varying vec3 wp;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

// stones laid in courses: x = joint, y = this stone's own shade; slope = how its top falls away to the edges and leans (in the same directions as p). dome: 1 for worn cobbles, little for slabs
vec2 setts(vec2 p, vec2 size, float joint, float aa, float dome, out vec2 slope) {
	vec2 b = p / size;
	b.x += 0.5 * mod(floor(b.y), 2.0) + 0.18 * sin(floor(b.y) * 3.7);
	vec2 f = fract(b), id = floor(b);
	vec2 e = min(f, 1.0 - f) * size;
	vec2 q = (f - 0.5) * 2.0, q2 = q * q;
	float h = hash(id);
	slope = -q * q2 * q2 * dome * 1.1 - q * dome * 0.16 + (vec2(h, hash(id + 5.0)) - 0.5) * (0.05 + 0.16 * dome);
	return vec2((1.0 - smoothstep(joint, joint + 0.012 + aa, min(e.x, e.y))) * clamp(1.0 - aa * 7.0, 0.0, 1.0), h);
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
	float rough = 0.96;
	float near = clamp(1.4 - aa * 60.0, 0.0, 1.0);          // close to: grain, stones with round tops (December 2026). sl: the slope east and south
	vec2 sl = vec2(0.0), ss = vec2(0.0);
	vec4 r1 = vec4(0.5), r2 = vec4(0.5);
	if (near > 0.0) {
		r1 = texture(normal_tex, wp.xz * 0.43);
		r2 = texture(normal_tex, wp.xz * 1.9);
		sl = (r1.rg - 0.5) * 0.7 + (r2.rg - 0.5) * 0.5;
	}
	vec2 rag = (r2.rg - 0.5) * 0.020 * near;                 // no stone has straight edges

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
	vec2 sy = setts(wp.xz + rag * 0.4, vec2(0.5, 0.5), 0.004, aa, 0.10, ss);
	col = mix(col, vec3(0.150, 0.142, 0.128) * (0.8 + 0.3 * n1.g + 0.10 * sy.y) * (1.0 - 0.25 * sy.x) * (1.0 + (r2.g - 0.5) * 0.35), y * (0.72 + 0.28 * step(0.45, n0.g + n1.r * 0.3)));
	sl = mix(sl, ss + (r2.rg - 0.5) * 0.35, y);
	float d = smoothstep(0.5 - w, 0.5 + w, a.b + (n1.g - 0.5) * 0.25);
	col = mix(col, mix(vec3(0.120, 0.088, 0.055), vec3(0.200, 0.168, 0.120), n1.r) * (0.75 + 0.5 * n2.b), d);
	if (near > 0.0 && d > 0.0) {                             // gravel: little stones in the dust
		vec4 gv = texture(noise_tex, wp.xz * 1.7);
		float peb = smoothstep(0.42, 0.20, gv.b);
		col = mix(col, vec3(0.24, 0.22, 0.19) * (0.6 + 0.8 * gv.g), d * peb * near * 0.7);
		sl = mix(sl, (r2.ba - 0.5) * 1.1 + (r1.rg - 0.5) * 0.5, d);
	}
	float k = smoothstep(0.5 - w, 0.5 + w, b.r);                                    // pavement slabs with a kerb
	vec2 pv = setts(wp.xz + rag * 0.3, vec2(0.35, 0.35), 0.003, aa, 0.12, ss);
	col = mix(col, vec3(0.215, 0.205, 0.188) * (0.86 + 0.18 * pv.y) * (1.0 - 0.35 * pv.x) * (0.85 + 0.3 * n1.g) * (1.0 + (r2.g - 0.5) * 0.45 * near), k);
	col = mix(col, vec3(0.045, 0.060, 0.022), k * pv.x * smoothstep(0.52, 0.70, n1.r) * near * 0.8);          // moss in the joints
	col *= 1.0 - 0.13 * k * near * smoothstep(0.62, 0.74, texture(noise_tex, wp.xz * 0.61).r);          // old stains
	sl = mix(sl, ss + (r2.rg - 0.5) * 0.30, k);
	rough = mix(rough, 0.85, max(k, y));
	float rl = smoothstep(0.35, 0.65, c.b);
	col = mix(col, mix(vec3(0.070, 0.060, 0.052), vec3(0.150, 0.132, 0.115), n2.b) * (0.6 + 0.7 * n2.a), rl);

	float as = smoothstep(0.5 - w, 0.5 + w, a.r);
	float kerb = smoothstep(0.33 - w, 0.33 + w, a.r) * (1.0 - as) * k;                // a kerbstone, 20 cm wide, with a dark gutter beside it
	col = mix(col, vec3(0.245, 0.238, 0.225) * (0.8 + 0.3 * n2.g), kerb * 0.9);
	col = mix(col, vec3(0.050, 0.050, 0.052) * (0.8 + 0.35 * n2.g) * (0.82 + 0.36 * n1.r), as);
	if (near > 0.0 && as > 0.0) {                            // asphalt: grit, cracks, patches where it was dug up
		vec4 gt = texture(noise_tex, wp.xz * 4.3);
		vec4 ck = texture(noise_tex, wp.xz * 0.17 + 0.3);
		col = mix(col, vec3(0.135, 0.130, 0.125), as * near * smoothstep(0.60, 0.78, gt.g) * 0.55);
		col *= 1.0 - as * near * 0.55 * smoothstep(0.020, 0.004, ck.a) * smoothstep(0.42, 0.60, ck.r);
		col *= 1.0 - as * near * 0.22 * smoothstep(0.66, 0.68, texture(noise_tex, wp.xz * 0.05).r);
		sl = mix(sl, (r2.rg - 0.5) * 0.55, as);
	}
	col *= 1.0 - 0.45 * smoothstep(0.50, 0.53, a.r) * smoothstep(0.66, 0.54, a.r) * k;
	rough = mix(rough, 0.88, as);
	float cb = smoothstep(0.5 - w, 0.5 + w, a.g);                                   // cobbles
	mat2 lay = mat2(vec2(0.97, 0.24), vec2(-0.24, 0.97));
	vec2 st = setts((wp.xz + rag) * lay, vec2(0.20, 0.15), 0.006, aa, 1.0, ss);
	ss = lay * ss;
	vec3 cc = mix(vec3(0.110, 0.102, 0.092), vec3(0.235, 0.215, 0.190), st.y) * (0.82 + 0.3 * n1.g);
	float kind = fract(st.y * 17.0);                       // granite of all sorts: some reddish, some blue, some nearly black
	cc *= mix(vec3(1.0), kind < 0.16 ? vec3(1.09, 0.97, 0.92) : (kind < 0.30 ? vec3(0.93, 0.98, 1.05) : (kind < 0.38 ? vec3(0.72) : vec3(1.0))), clamp(1.0 - aa * 8.0, 0.0, 1.0));
	cc *= 1.0 + ((r2.g - 0.5) * 0.6 + (r1.r - 0.5) * 0.2) * near;
	if (rynek > 0.5) {
		vec2 o = wp.xz - vec2(-1.0, 3.5);
		vec2 l = vec2(dot(o, vec2(0.971, 0.24)), dot(o, vec2(-0.24, 0.971)));      // across the square, and along it
		float on = step(abs(l.x), 40.0) * step(abs(l.y - 2.0), 62.0);
		cc = mix(cc, cc * 1.22 + vec3(0.02, 0.018, 0.014), on);
		float mid = length(vec2(l.x, l.y - 5.0 - clamp(l.y - 5.0, -19.6, 19.6))) - 6.5;      // the long oval in the middle
		vec2 s2;
		vec2 sb = setts(l + rag * 0.15, vec2(1.20, 0.60), 0.005, aa, 0.05, s2);
		s2 = vec2(0.971, 0.24) * s2.x + vec2(-0.24, 0.971) * s2.y;
		vec3 sand = mix(vec3(0.44, 0.355, 0.245), vec3(0.53, 0.44, 0.32), sb.y) * (0.90 + 0.18 * n1.g);
		float inside = smoothstep(aa, -aa, mid);
		sand *= 1.0 + ((r2.g - 0.5) * 0.28 + (r1.g - 0.5) * 0.16) * near;
		cc = mix(cc, sand, inside * on);
		ss = mix(ss, s2 - (r2.rg - 0.5) * 0.25, inside * on);
		st.x = mix(st.x, sb.x * 0.6, inside * on);
		float band = smoothstep(0.30 + aa, 0.30 - aa, abs(mid - 0.3));
		vec2 g2 = vec2(abs(abs(l.x) - 8.7), abs(fract(l.y / 10.5 + 0.5) - 0.5) * 10.5);
		band = max(band, (1.0 - inside) * max(smoothstep(0.34 + aa, 0.34 - aa, g2.x), smoothstep(0.26 + aa, 0.26 - aa, g2.y)));
		cc = mix(cc, vec3(0.050, 0.049, 0.050) * (0.8 + 0.5 * st.y), band * on);
	}
	col = mix(col, mix(cc, vec3(0.030, 0.026, 0.020), st.x * 0.8), cb);
	col = mix(col, vec3(0.050, 0.062, 0.024), cb * st.x * smoothstep(0.55, 0.72, n1.r) * near * 0.7);
	rough = mix(rough, mix(0.62, 0.92, st.x), cb);          // (polished by feet, dull between)
	sl = mix(sl, ss * (1.0 - st.x) + (r2.rg - 0.5) * 0.45, cb);

	float shore = smoothstep(river + 1.6, river + 0.2, wp.y);
	col = mix(col, vec3(0.060, 0.046, 0.028) * (0.7 + 0.5 * n2.g), shore);
	float green = clamp((col.g - max(col.r, col.b)) * 14.0, 0.0, 1.0);             // grass and crops: browner when the season's dry
	col = mix(col, col.ggg * vec3(1.45, 1.05, 0.55) + vec3(0.025, 0.012, 0.0), green * dry);
	float lies = snow * smoothstep(0.25, 0.55, n1.r * 0.6 + n0.g * 0.6 - as * 0.55 - k * 0.25 + 0.2);          // snow: thinner where people walk and drive
	col = mix(col, vec3(0.70, 0.74, 0.80) * (0.88 + 0.14 * n2.g), lies);
	rough = mix(rough, 0.8, lies);
	float pool = 0.0;
	float shine = 0.25;
	if (wet > 0.0) {
		float hard = clamp(as + cb + k + y * 0.8, 0.0, 1.0);
		float soak = wet * (1.0 - lies);
		float flat_ = smoothstep(0.990, 0.998, normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz).y);          // (water doesn't stay on a slope)
		float low = textureLod(noise_tex, wp.xz * 0.021 + 0.17, 1.0).g * 0.72 + textureLod(noise_tex, wp.xz * 0.083 + 0.63, 1.5).r * 0.28;
		pool = smoothstep(0.625, 0.640, low + (n2.g - 0.5) * 0.012 - 0.02 * (1.0 - st.x) * cb) * clamp(hard + d, 0.0, 1.0) * flat_ * soak;
		pool = max(pool, smoothstep(0.50, 0.56, a.r) * smoothstep(0.80, 0.64, a.r) * k * flat_ * soak * smoothstep(0.40, 0.55, n1.g) * 0.8);          // along the kerb
		float ring = smoothstep(0.54, 0.63, low) * soak;                                // darkest round the edges
		col *= 1.0 - soak * (0.24 * hard + 0.30 * d) - 0.16 * ring * hard;
		rough = mix(rough, 0.52, soak * hard * 0.8);
		shine = mix(shine, 0.30, soak * hard);
		col = mix(col, col * 0.30 + vec3(0.004, 0.005, 0.006), pool);
		rough = mix(rough, 0.035, pool);
		shine = mix(shine, 0.75, pool);
	}
	ALBEDO = col;
	if (clouds > 0.0) {                                     // the clouds' shadows, drifting over the fields and the squares
		vec2 cp = wp.xz / 640.0 + TIME * vec2(0.0052, 0.0021);
		float cs = texture(noise_tex, cp).r * 0.62 + texture(noise_tex, cp * 2.7 + 0.4).g * 0.38;
		ALBEDO *= 1.0 - clouds * 0.42 * smoothstep(0.46, 0.60, cs);
	}
	ROUGHNESS = rough;
	SPECULAR = shine;
	if (near > 0.0) {
		sl = mix(sl, (r1.rg - 0.5) * 0.35, lies);
		vec3 N = normalize(NORMAL);
		vec3 g3 = (VIEW_MATRIX * vec4(sl.x, 0.0, sl.y, 0.0)).xyz;
		if (pool > 0.0) {                                    // a breath of wind on the water
			vec2 rp = (texture(normal_tex, wp.xz * 0.55 + TIME * vec2(0.05, 0.03)).rg + texture(normal_tex, wp.zx * 0.83 - TIME * vec2(0.04, 0.05)).rg - 1.0) * 0.035;
			g3 = mix(g3, (VIEW_MATRIX * vec4(rp.x, 0.0, rp.y, 0.0)).xyz, pool);
		}
		NORMAL = normalize(N - (g3 - N * dot(g3, N)) * near);
	}
}
