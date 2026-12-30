// The front of every house in Racibórz. UV = metres along and up the wall, UV2 = the wall's length and the height of
// its eaves, COLOR.rgb = plaster, COLOR.a = kind of building / 16 (0 shed, 1 house, 2 tenement, 3 flats, 4 works, 5 church, 6 castle, 7 a house with arches, 8 flats with balconies, 9 the old hospital, 10 ribbed metal,
// 11 the prison, 12 the court, 13 the post office, 14 logs, 15 timber frame and daub: the houses of 1241).
shader_type spatial;
render_mode cull_disabled, diffuse_burley;

uniform sampler2D noise_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;          // slopes: how rough a wall is close to (look.gd normal_texture)
uniform float night = 0.0;
uniform float worn = 0.12;         // how long since anybody painted it: today a little, in the war years a lot (town.gd)
uniform float snow = 0.0;

varying vec3 wp;
varying flat vec4 base;
varying flat vec2 wall;

float hash(vec2 p) { return fract(sin(dot(floor(p + 0.5), vec2(127.1, 311.7))) * 43758.5453); }
float box(vec2 p, vec2 half_size, float aa) { vec2 d = abs(p) - half_size; return 1.0 - smoothstep(-aa, aa, max(d.x, d.y)); }

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	base = vec4(pow(COLOR.rgb, vec3(2.2)), COLOR.a);
	wall = UV2;
}

// Close to, a wall isn't flat (December 2026): sl is its slope along and up, in metres to a metre; it only turns the light (the end of fragment).
// The edge of something that stands out (amount > 0) or lies back (< 0) by that much: p from its middle
vec2 edge(vec2 p, vec2 half_size, float wide, float amount) {
	vec2 d = abs(p) - half_size;
	vec2 b = max(vec2(0.0), 1.0 - abs(d) / wide);
	return -sign(p) * amount * (d.x > d.y ? vec2(b.x * step(d.y, wide), 0.0) : vec2(0.0, b.y * step(d.x, wide)));
}

vec4 bricks(vec2 p, float aa, out vec2 slope) {           // x = this brick's own shade, y = how burnt it is, a = mortar
	vec2 b = p / vec2(0.26, 0.077);
	b.x += 0.5 * mod(floor(b.y), 2.0);
	vec2 f = fract(b), id = floor(b);
	vec2 e = min(f, 1.0 - f) * vec2(0.26, 0.077);
	float m = min(e.x, e.y);
	float k = 1.0 - smoothstep(0.004, 0.009 + aa, m);
	float s = 1.0 - smoothstep(0.0, 0.007, abs(m - 0.0075));
	slope = (e.x < e.y ? vec2(f.x < 0.5 ? 1.0 : -1.0, 0.0) : vec2(0.0, f.y < 0.5 ? 1.0 : -1.0)) * s * 0.75;
	slope += (vec2(hash(id + 7.0), hash(id + 13.0)) - 0.5) * 0.10 * (1.0 - k);
	return vec4(hash(id), hash(id * 1.7 + 3.0), 0.0, k * clamp(1.0 - aa * 12.0, 0.0, 1.0));
}

// Blocks of stone at the foot of a wall: x = joint, y = its own shade
vec2 blocks(vec2 p, vec2 size, float aa, out vec2 slope) {
	vec2 b = p / size;
	b.x += 0.5 * mod(floor(b.y), 2.0) + 0.3 * hash(vec2(floor(b.y), 3.0));
	vec2 f = fract(b), e = min(f, 1.0 - f) * size;
	float m = min(e.x, e.y);
	slope = (e.x < e.y ? vec2(f.x < 0.5 ? 1.0 : -1.0, 0.0) : vec2(0.0, f.y < 0.5 ? 1.0 : -1.0)) * (1.0 - smoothstep(0.0, 0.016, abs(m - 0.010))) * 0.7;
	return vec2((1.0 - smoothstep(0.006, 0.013 + aa, m)) * clamp(1.0 - aa * 9.0, 0.0, 1.0), hash(floor(b)));
}

void fragment() {
	int kind = int(base.a * 16.0 + 0.5);
	vec2 p = UV;
	float len = wall.x, eave = wall.y;
	float aa = max(fwidth(p.x), fwidth(p.y)) * 0.7 + 0.004;
	vec4 n1 = texture(noise_tex, vec2(wp.x + wp.z, wp.y) * 0.11);
	vec4 n2 = texture(noise_tex, vec2(wp.x - wp.z, wp.y) * 0.9);
	vec3 col = base.rgb;
	float rough = 0.93, spec = 0.25;
	vec2 sl = vec2(0.0), sb = vec2(0.0);
	float px = max(fwidth(p.x), fwidth(p.y));
	float near = clamp(1.4 - px * 90.0, 0.0, 1.0);          // all of it at 6 m, nothing at 20 (at 1200 lines)
	vec4 r1 = vec4(0.5), r2 = vec4(0.5);
	if (near > 0.0) {
		r1 = texture(normal_tex, p * 0.55);
		r2 = texture(normal_tex, p * 2.3);
	}
	float glow = 0.0;
	vec3 lamp = vec3(1.0, 0.72, 0.38);
	vec3 seed = floor(base.rgb * 255.0 + 0.5);
	float h0 = hash(seed.xy + seed.z + floor(len * 3.0));

	if (kind >= 14) {                                        // a wooden house: boards in the gable, a low door, small windows with shutters
		float grain = texture(noise_tex, vec2(p.x * 0.35, p.y * 6.0)).g;
		vec3 wood = kind == 14 ? col : vec3(0.075, 0.048, 0.030);
		if (p.y > eave) {
			float bd = abs(fract(p.x / 0.24) - 0.5);
			col = mix(vec3(0.115, 0.080, 0.052), wood, 0.4) * (0.75 + 0.5 * hash(vec2(floor(p.x / 0.24), 7.0))) * (0.8 + 0.4 * grain);
			col *= 1.0 - 0.6 * smoothstep(0.44, 0.49, bd) * clamp(1.0 - aa * 5.0, 0.0, 1.0);
			float hatch = box(vec2(p.x - len * 0.5, p.y - eave - 0.75), vec2(0.32, 0.42), aa) * step(5.0, len);
			col = mix(col, vec3(0.02, 0.015, 0.012), hatch);
		} else if (kind == 14) {
			float ly = fract(p.y / 0.25) - 0.5;
			float round_ = sqrt(max(0.0, 1.0 - ly * ly * 3.4));
			col = col * (0.72 + 0.4 * hash(vec2(floor(p.y / 0.25), h0 * 9.0))) * (0.75 + 0.5 * grain) * mix(0.8, round_, clamp(1.0 - aa * 4.0, 0.0, 1.0));
			col = mix(col, vec3(0.16, 0.135, 0.10), smoothstep(0.44, 0.48, abs(ly)) * 0.35 * clamp(1.0 - aa * 5.0, 0.0, 1.0));            // moss between the logs
			float edge_ = min(p.x, len - p.x);
			col *= 1.0 - 0.45 * smoothstep(0.30, 0.24, edge_) * step(0.5, fract(p.y / 0.5));
			sl.y += ly * 2.2 * near;
		} else {
			float bays = max(1.0, floor(len / 1.55 + 0.5)), bw = len / bays;
			float bx = mod(p.x, bw), hh = p.y > 2.75 ? p.y - 2.75 : p.y;
			float top_ = p.y > 2.75 ? eave - 2.75 : min(eave, 2.75);
			float post_ = 1.0 - smoothstep(0.085, 0.085 + aa, min(bx, bw - bx));
			float beam_ = 1.0 - smoothstep(0.09, 0.09 + aa, min(abs(hh - 0.10), min(abs(hh - top_ * 0.55), abs(hh - top_ + 0.09))));
			float id_ = floor(p.x / bw), dg = hash(vec2(id_, floor(p.y / 2.75) + h0));
			float brace = dg < 0.35 ? 1.0 - smoothstep(0.07, 0.07 + aa, abs(bx - bw * clamp(hh / top_, 0.0, 1.0)) * 0.8) : 0.0;
			col *= 0.82 + 0.3 * n1.g;
			col = mix(col, wood * (0.7 + 0.6 * grain), clamp(post_ + beam_ + brace, 0.0, 1.0));
		}
		float n_ = max(1.0, floor((len - 0.8) / 2.6)), wb = len / n_;
		float cx = mod(p.x, wb) - wb * 0.5, ci = floor(p.x / wb);
		float fl = p.y > 2.75 ? 1.0 : 0.0;
		bool dr = fl < 0.5 && ci == floor(n_ * h0) && len > 4.0;
		if (p.y < eave && p.y < (fl > 0.5 ? 9.0 : 2.75) && len > 2.6) {
			if (dr) {
				float d = box(vec2(cx, p.y - 0.95), vec2(0.50, 0.95), aa), fr = box(vec2(cx, p.y - 0.98), vec2(0.64, 1.08), aa);
				col = mix(col, vec3(0.060, 0.038, 0.024), fr);
				float pl_ = abs(fract(cx / 0.25) - 0.5);
				col = mix(col, vec3(0.115, 0.072, 0.042) * (0.7 + 0.6 * grain) * (1.0 - 0.6 * smoothstep(0.42, 0.48, pl_)), d);
				col = mix(col, vec3(0.03), box(vec2(cx, abs(p.y - 0.95) - 0.55), vec2(0.46, 0.035), aa));
			} else {
				vec2 q_ = vec2(cx, p.y - (fl > 0.5 ? 4.0 : 1.45));
				float fr = box(q_, vec2(0.36, 0.38), aa), hl = box(q_, vec2(0.27, 0.29), aa);
				float sh = box(vec2(abs(q_.x) - 0.60, q_.y), vec2(0.23, 0.36), aa) * step(0.4, hash(vec2(ci, fl + h0)));
				col = mix(col, vec3(0.10, 0.065, 0.040) * (0.7 + 0.6 * grain), max(fr, sh));
				col = mix(col, vec3(0.012, 0.010, 0.009), hl);
				col = mix(col, vec3(0.075, 0.050, 0.030), hl * (1.0 - smoothstep(0.022, 0.022 + aa, min(abs(q_.x), abs(q_.y)))));
				glow = hl * step(0.35, hash(vec2(ci + 3.0, h0 * 5.0 + fl)));
			}
		}
		float drift = 1.0 - smoothstep(0.0, 0.10, p.y - 0.12 - 0.30 * n1.g);
		col = mix(col * (1.0 - 0.35 * smoothstep(1.2, 0.0, p.y)), vec3(0.72, 0.76, 0.82), drift * snow);
		sl += (vec2(0.0, grain - 0.5) * 0.9 + (r2.rg - 0.5) * 0.25) * near;
		ALBEDO = col;
		ROUGHNESS = 0.95;
		SPECULAR = 0.15;
		EMISSION = vec3(1.0, 0.52, 0.18) * glow * night * 1.3;
		if (!FRONT_FACING) { NORMAL = -NORMAL; }
	} else {
	bool arcade = kind == 7, balcony = kind == 8, arched = kind == 9, ribbed = kind == 10;
	bool jail = kind == 11, court = kind == 12, post = kind == 13;
	if (arched || court || post) kind = 2;
	if (jail) kind = 4;
	if (arcade) kind = 2;
	if (balcony) kind = 3;
	bool brick = arched || jail || post || (kind == 5 && base.r > base.g * 1.4) || (kind == 4 && base.r > base.g * 1.4) || (kind == 0 && base.r > base.g * 1.4) || ((kind == 2 || kind == 3) && base.r > base.g * 2.6);
	if (!brick && kind != 5 && kind != 6) {                  // old plaster is never a pure colour
		col = mix(vec3(dot(col, vec3(0.30, 0.55, 0.15))), col, kind == 3 ? 0.86 : 0.70) * 0.94;
	}
	bool plaster = !brick && !ribbed;
	if (plaster && near > 0.0) {                             // trowelled on by hand: lumps and grain, hair cracks, and here and there a piece has come off
		float much = kind == 6 ? 1.5 : (kind == 3 ? 0.75 : 1.0);
		sl += ((r1.rg - 0.5) * 0.34 + (r2.rg - 0.5) * 0.42) * much * near;
		col *= 1.0 + ((r2.r - 0.5) * 0.16 + (r1.g - 0.5) * 0.10) * near;
		vec4 cr = texture(noise_tex, p * 0.23 + h0 * 3.0);
		float hair = smoothstep(0.012, 0.002, cr.a + (r2.g - 0.5) * 0.008) * smoothstep(0.58 - 0.12 * worn, 0.70, n1.g) * near * (0.45 + 0.55 * worn);
		col *= 1.0 - 0.42 * hair;
		float off = cr.r + 0.16 * smoothstep(1.7, 0.2, p.y) + (r2.g - 0.5) * 0.05;
		float peel = mix(0.83, 0.715, worn);
		float bare = smoothstep(0.0, 0.010, off - peel) * step(0.55 - 0.40 * worn, h0) * (arcade && p.y < 4.1 ? 0.0 : 1.0) * (kind == 1 || kind == 2 || kind == 6 || kind == 0 ? 1.0 : 0.0) * near;
		if (bare > 0.0) {
			vec4 b = bricks(p, aa, sb);
			vec3 bc = mix(vec3(0.30, 0.115, 0.070), vec3(0.42, 0.18, 0.11), b.x) * (0.85 + 0.3 * r2.g);
			col = mix(col, mix(bc, vec3(0.36, 0.32, 0.26), b.a * 0.85), bare);
			sl = mix(sl, sb + (r2.rg - 0.5) * 0.3, bare);
		}
		col = mix(col, col * 1.25 + 0.02, smoothstep(-0.015, 0.0, off - peel) * (1.0 - bare) * step(0.55 - 0.40 * worn, h0) * near * 0.6);          // (the broken edge)
	}
	if (brick) {
		vec4 b = bricks(p, aa, sb);
		float nb = clamp(1.0 - aa * 8.0, 0.0, 1.0);
		col *= mix(0.78, 1.22, b.x * nb + 0.5 * (1.0 - nb));
		col = mix(col, col * vec3(0.52, 0.46, 0.48), step(b.y, 0.10) * nb * 0.8);          // some were burnt darker, some paler
		col = mix(col, col * vec3(1.18, 1.22, 1.15), step(0.88, b.y) * nb * 0.8);
		col *= 1.0 + ((r2.g - 0.5) * 0.55 + (r1.r - 0.5) * 0.3) * near;
		col = mix(col, vec3(0.34, 0.30, 0.24) * (1.0 + (r2.r - 0.5) * 0.4 * near), b.a * 0.75);
		sl += (sb + (r2.rg - 0.5) * 0.55) * near;
	}
	col *= 0.90 + 0.20 * n1.r;
	col *= 0.96 + 0.08 * n2.g;

	// windows
	float fh = kind == 2 ? 3.35 : (kind == 3 ? 2.8 : 2.95);
	float sp = kind == 2 ? 2.45 : (kind == 3 ? 2.9 : 3.1);
	vec2 win = kind == 2 ? vec2(0.52, 0.86) : (kind == 3 ? vec2(0.78, 0.68) : vec2(0.56, 0.66));
	float first = kind == 2 ? 0.95 : 0.55;
	if (arched) { fh = 4.3; sp = 2.7; win = vec2(0.62, 1.22); first = 1.1; }
	if (kind == 6) { fh = 4.0; sp = 4.4; win = vec2(0.5, 0.8); first = 1.4; }
	if (kind == 4) { fh = 4.6; sp = 3.6; win = vec2(1.3, 1.25); first = 1.0; }
	if (jail) { fh = 3.4; sp = 2.7; win = vec2(0.40, 0.52); first = 0.8; }
	if (court) { fh = 5.9; sp = 3.5; win = vec2(0.62, 1.22); first = -0.1; }
	if (post) { fh = 5.0; sp = 3.2; win = vec2(0.72, 1.30); first = 0.9; }
	float floors = floor((eave - first + 0.35) / fh);
	float cols = floor((len - 0.4) / sp + (kind == 6 ? 0.0 : 0.38));
	if (cols > 0.5 && kind != 6) sp = (len - 0.5) / cols;             // spread evenly, so no wall is left blank
	vec2 g = vec2(p.x - (len - cols * sp) * 0.5, p.y - first);
	vec2 id = floor(g / vec2(sp, fh));
	bool inside = id.x >= 0.0 && id.x < cols && id.y >= 0.0 && id.y < floors;
	vec2 q = g - (id + 0.5) * vec2(sp, fh);
	float r = hash(id + seed.xy * 0.37 + len);

	if (ribbed) {                                            // the station of 1979: ribbed metal, tall slits of glass, a dark ground floor
		if (p.y < 3.4) {
			col = vec3(0.045, 0.045, 0.05);
			float post = 1.0 - smoothstep(0.22, 0.22 + aa, abs(mod(p.x, 5.4) - 2.7));
			col = mix(col, vec3(0.20, 0.20, 0.19), post);
			float pane = box(vec2(mod(p.x, 2.7) - 1.35, p.y - 1.4), vec2(1.1, 1.2), aa) * (1.0 - post);
			col = mix(col, vec3(0.03, 0.04, 0.045), pane);
			rough = mix(0.8, 0.1, pane);
			glow = pane * step(0.5, hash(vec2(floor(p.x / 2.7), 3.0)));
		} else {
			float rib = 0.5 + 0.5 * sin(p.x * 6.283 / 0.30);
			col *= mix(0.92, 0.72 + 0.4 * rib, clamp(1.0 - aa * 5.0, 0.0, 1.0));
			rough = 0.42; spec = 0.5;
			sl.x += cos(p.x * 6.283 / 0.30) * 0.5 * near;
			float slit = box(vec2(mod(p.x, 6.2) - 3.1, p.y - eave + 3.4), vec2(0.62, 2.4), aa) * step(8.0, len);
			col = mix(col, vec3(0.018, 0.022, 0.026), slit);
			rough = mix(rough, 0.08, slit);
			glow = slit * 0.6;
		}
	} else if (arcade && len > 3.0 && p.y < 4.05) {                 // the arches along the ground floor
		float n_ = max(1.0, floor(len / 3.7));
		float w_ = len / n_;
		float ax = mod(p.x, w_) - w_ * 0.5;
		float hw = min(1.3, w_ * 0.36);
		float up_ = p.y - 1.95;
		float in_ = up_ < 0.0 ? hw - abs(ax) : hw - length(vec2(ax, up_));
		vec3 gf = mix(base.rgb, vec3(0.62, 0.55, 0.42), 0.45) * (0.9 + 0.2 * n1.r);
		col = mix(gf, gf * 1.25, smoothstep(-0.30 - aa, -0.30 + aa, in_));
		float hole = smoothstep(-aa, aa, in_);
		float shop = step(0.35, hash(vec2(floor(p.x / w_), h0 * 9.0)));
		vec3 deep = mix(vec3(0.05, 0.035, 0.025), vec3(0.03, 0.035, 0.04), shop);
		deep *= 0.6 + 0.8 * smoothstep(1.2, -1.0, up_);
		float bars = max(1.0 - smoothstep(0.03, 0.03 + aa, abs(abs(ax) - hw * 0.45)), 1.0 - smoothstep(0.035, 0.035 + aa, abs(p.y - 2.25)));
		deep = mix(deep, vec3(0.10, 0.055, 0.03), bars);
		col = mix(col, deep, hole);
		rough = mix(rough, 0.25, hole * shop);
		glow = hole * shop * (1.0 - bars);
		sl = mix(sl, (r1.rg - 0.5) * 0.035 * near, hole);
		float ledge = box(vec2(0.0, p.y - 3.92), vec2(1e4, 0.10), aa);
		col = mix(col, gf * 1.35, ledge);
	} else if (kind == 5 && len > 2.4 && eave > 5.0) {              // tall pointed church windows
		sp = min(4.6, len); cols = max(1.0, floor((len - 0.6) / sp));
		float gx = p.x - (len - cols * sp) * 0.5;
		float cx = floor(gx / sp);
		if (cols > 0.0 && cx >= 0.0 && cx < cols) {
			float x = gx - (cx + 0.5) * sp;
			bool tower = eave > 17.0 && len < 9.5;                 // a tower: a lower window, and louvres where the bells hang
			float lo = min(3.2, eave * 0.28), hi = eave - 2.2;
			if (tower) { bool bell = p.y > eave - 7.0; lo = bell ? eave - 6.2 : lo; hi = bell ? eave - 2.0 : min(hi, 12.0); }
			float w = min(0.62, len * 0.2);
			float top = hi - pow(abs(x) / w, 1.5) * 1.5;
			float inwin = (1.0 - smoothstep(w - aa, w + aa, abs(x))) * smoothstep(lo - aa, lo + aa, p.y) * (1.0 - smoothstep(top - aa, top + aa, p.y));
			float rim = (1.0 - smoothstep(w + 0.24, w + 0.24 + aa, abs(x))) * smoothstep(lo - 0.3, lo - 0.3 + aa, p.y) * (1.0 - smoothstep(top + 0.3, top + 0.3 + aa, p.y));
			col = mix(col, vec3(0.40, 0.34, 0.25) * (0.9 + 0.2 * n2.r), rim);
			vec2 pane = abs(fract(vec2(x * 1.6 + 0.5, p.y * 1.1)) - 0.5);
			float lead = smoothstep(0.43, 0.47, max(pane.x, pane.y));
			vec3 glass = mix(vec3(0.05, 0.07, 0.11), vec3(0.10, 0.05, 0.06), hash(floor(vec2(x * 1.6 + 0.5, p.y * 1.1)) + cx));
			if (tower && p.y > eave - 7.0) { glass = vec3(0.05, 0.035, 0.025) * (0.5 + fract(p.y * 3.2)); lead = 0.0; }
			col = mix(col, mix(glass, vec3(0.03), lead), inwin);
			rough = mix(rough, 0.22, inwin * (1.0 - lead));
			sl = mix(mix(sl, (r2.rg - 0.5) * 0.5, rim), vec2(hash(floor(vec2(x * 1.6 + 0.5, p.y * 1.1)) + 2.0) - 0.5, hash(floor(vec2(x * 1.6 + 0.5, p.y * 1.1)) + 9.0) - 0.5) * 0.10, inwin);          // (every pane set a little differently)
			spec = mix(spec, 0.6, inwin);
			glow = inwin * (1.0 - lead);
		}
		float butt = smoothstep(0.1, 0.0, abs(p.y - 1.1));
		col = mix(col, vec3(0.27, 0.23, 0.18), butt * 0.6 + (p.y < 1.1 ? 0.35 : 0.0));
	} else if (inside && len > 2.3 && kind != 0 && !(kind == 4 && !jail && r < 0.12)) {
		bool ground = id.y < 0.5;
		bool door = ground && kind != 6 && kind != 4 && abs(id.x - floor(cols * h0)) < 0.5 && len > 5.0;
		bool shop = ground && kind == 2 && !arched && !court && !post && len > 6.0 && h0 > 0.35 && !door;
		vec2 hs = win;
		vec2 c = q;
		if (shop) { hs = vec2(sp * 0.42, 1.12); c.y += 0.22; }
		if (door) { hs = vec2(kind == 2 ? 0.85 : 0.55, kind == 2 ? 1.42 : 1.12); c.y = p.y - hs.y - 0.05; }
		if (kind == 6 && ground) { hs *= 0.7; }
		if (kind == 2 || kind == 6 || shop) {                 // plaster surround and a sill
			float rim = box(c, hs + 0.16, aa);
			col = mix(col, min(col * 1.3 + 0.04, vec3(0.8)), rim * 0.85);
			sl = mix(sl, sl * 0.4, rim) + edge(c, hs + 0.16, 0.022, 0.9) * near;
		}
		float sill = box(c + vec2(0.0, hs.y + 0.09), vec2(hs.x + 0.14, 0.05), aa);
		col = mix(col, vec3(0.42, 0.40, 0.36), door ? 0.0 : sill);
		if (!door) { sl = mix(sl, (r2.rg - 0.5) * 0.2, sill) + edge(c + vec2(0.0, hs.y + 0.09), vec2(hs.x + 0.14, 0.05), 0.018, 1.0) * near; }
		col *= 1.0 - 0.35 * box(c + vec2(0.0, hs.y + 0.24), vec2(hs.x + 0.1, 0.10), 0.06) * (door ? 0.0 : 1.0);
		float hole = box(c, hs, aa);
		float crown = arched && !door ? 1.0 - smoothstep(-aa, aa, c.y - (hs.y - 0.30 * pow(abs(c.x) / hs.x, 2.0) * 1.0)) : 1.0;
		hole *= crown;
		sl = mix(sl, vec2(0.0), hole);
		if (door) {
			vec3 wood = mix(vec3(0.10, 0.05, 0.028), vec3(0.035, 0.07, 0.045), step(0.5, h0));
			vec2 pn = abs(fract(vec2(c.x / hs.x * 1.0, (c.y + hs.y) / 0.72)) - 0.5);
			wood *= 0.75 + 0.4 * smoothstep(0.42, 0.36, max(pn.x, pn.y));
			float gr = texture(noise_tex, vec2(p.x * 3.0, p.y * 0.35)).g;
			wood *= 1.0 + (gr - 0.5) * 0.7 * near;
			vec2 pq = (fract(vec2(c.x / hs.x, (c.y + hs.y) / 0.72)) - 0.5) * vec2(hs.x, 0.72);
			vec2 ds = edge(pq, vec2(hs.x, 0.72) * 0.39, 0.022, -0.9) + vec2(gr - 0.5, 0.0) * 0.25;
			float knob = 1.0 - smoothstep(0.022, 0.026 + aa, length(c - vec2(0.07, -0.30)));
			wood = mix(wood, vec3(0.45, 0.30, 0.09), knob);
			if (c.y > hs.y - 0.5) { wood = vec3(0.05, 0.06, 0.07); ds = vec2(0.0); }
			sl += ds * hole * near;
			col = mix(col, wood, hole);
			rough = mix(rough, 0.6, hole);
		} else {
			// a frame, a cross bar, and glass that sits back in the wall
			vec2 fr = vec2(0.055);
			float pane = box(c, hs - fr, aa) * (arched ? 1.0 - smoothstep(-aa, aa, c.y - (hs.y - 0.09 - 0.30 * pow(abs(c.x) / hs.x, 2.0))) : 1.0);
			float mull = 1.0 - smoothstep(0.028, 0.028 + aa, abs(c.x));
			float trans = 1.0 - smoothstep(0.028, 0.028 + aa, abs(c.y - hs.y * 0.38));
			if (jail) { mull = 1.0 - smoothstep(0.014, 0.014 + aa, abs(mod(c.x + 0.06, 0.12) - 0.06)); trans = 1.0 - smoothstep(0.014, 0.014 + aa, abs(c.y)); }
			if (shop) { mull = 1.0 - smoothstep(0.03, 0.03 + aa, abs(abs(c.x) - hs.x * 0.5)); trans = 0.0; }
			float gl = pane * (1.0 - max(mull, kind == 3 ? 0.0 : trans));
			vec3 frame = (kind == 4) ? vec3(0.06, 0.07, 0.075) : mix(vec3(0.70, 0.68, 0.64), vec3(0.12, 0.06, 0.03), arched ? 0.0 : step(0.62, h0));
			vec3 glass = mix(vec3(0.012, 0.016, 0.02), vec3(0.03, 0.035, 0.04), r);
			float curtain = smoothstep(0.0, 0.5, abs(c.x) / hs.x + (r - 0.62));
			if (!shop && kind != 4) glass = mix(glass, vec3(0.20, 0.19, 0.17), curtain * step(0.35, r) * 0.55);
			glass *= mix(1.0, 0.45, smoothstep(hs.y - 0.32, hs.y, c.y));      // the shadow of the wall on the glass
			col = mix(col, frame, hole);
			col = mix(col, glass, gl);
			sl += (edge(c, hs - fr, 0.020, -1.0) * hole * (1.0 - gl) + (r1.rg - 0.5) * 0.035 * gl) * near;          // the frame round the panes; old glass is never quite flat
			rough = mix(rough, 0.08, gl);
			spec = mix(spec, 0.75, gl);
			glow = gl * step(0.55, fract(r * 7.3));
		}
	} else if (kind == 0 && len > 2.6 && h0 > 0.45 && eave > 1.8) {          // shed and garage doors
		float d = box(vec2(p.x - len * 0.5, p.y - 1.05), vec2(min(1.25, len * 0.4), 1.05), aa);
		col = mix(col, vec3(0.09, 0.06, 0.04) * (0.8 + 0.3 * step(0.5, fract(p.x * 4.0))), d);
	}

	if (court) {                                            // a yellow ground floor cut like big stones, cream above, a cornice with teeth
		if (p.y < 5.7 && glow <= 0.0 && rough > 0.7) {
			float joint = 1.0 - smoothstep(0.02, 0.02 + aa, abs(mod(p.y, 0.62) - 0.31));
			col = mix(col * vec3(0.92, 0.80, 0.55), col * 0.45, joint * 0.5);
		}
		float ledge = box(vec2(0.0, p.y - 5.75), vec2(1e4, 0.16), aa) + box(vec2(0.0, p.y - eave + 0.35), vec2(1e4, 0.30), aa);
		float teeth = box(vec2(0.0, p.y - eave + 0.95), vec2(1e4, 0.16), aa) * step(0.5, fract(p.x / 0.5));
		col = mix(col, min(base.rgb * 1.15, vec3(0.85)), clamp(ledge + teeth, 0.0, 1.0) * 0.9);
	}
	if (post) {                                             // bands of pale stone between the floors
		float st = box(vec2(0.0, p.y - 0.8), vec2(1e4, 0.13), aa) + box(vec2(0.0, p.y - 5.35), vec2(1e4, 0.20), aa) + box(vec2(0.0, p.y - 6.3), vec2(1e4, 0.09), aa) + box(vec2(0.0, p.y - eave + 0.3), vec2(1e4, 0.26), aa);
		col = mix(col, vec3(0.42, 0.36, 0.25) * (0.85 + 0.3 * n2.r), clamp(st, 0.0, 1.0) * 0.9 * (glow > 0.0 ? 0.0 : 1.0));
	}
	if (kind == 2 && !arcade && !ribbed && !court && !post && floors > 1.5) {                             // cornice and a band between the shop and the flats
		float band = box(vec2(0.0, p.y - (first + fh - 0.08)), vec2(1e4, 0.10), aa) + box(vec2(0.0, p.y - eave + 0.22), vec2(1e4, 0.20), aa);
		col = mix(col, min(base.rgb * 1.25 + 0.03, vec3(0.8)), clamp(band, 0.0, 1.0) * 0.8 * step(4.0, eave));
	}
	if (balcony && len > 7.0 && p.y > 3.6 && p.y < eave - 0.3) {            // a column of balconies here and there
		float bw = 6.4;
		float bn = max(1.0, floor(len / bw));
		float bx = mod(p.x, len / bn) - len / bn * 0.5;
		float by = mod(p.y - 0.75, 2.8);
		float on_ = box(vec2(bx, by - 0.62), vec2(1.45, 0.52), aa);
		float pick = hash(vec2(floor(p.x / (len / bn)), floor((p.y - 0.75) / 2.8) + h0 * 7.0));
		vec3 pc = pick < 0.3 ? vec3(0.07, 0.24, 0.16) : (pick < 0.5 ? vec3(0.32, 0.09, 0.06) : base.rgb * 1.2);
		if (length(wp.xz - vec2(26.0, 20.0)) < 46.0) pc = vec3(0.58, 0.60, 0.60);          // (on the Rynek: milky glass)
		float slat = 0.8 + 0.2 * step(0.25, fract(bx * 7.0));
		float shade = box(vec2(bx, by - 1.75), vec2(1.45, 0.62), aa);
		col = mix(col, col * 0.45, shade * 0.7);
		col = mix(col, pc * slat, on_);
		rough = mix(rough, 0.85, on_);
		glow *= 1.0 - on_;
	}
	if (kind == 3) {                                        // the joints of a block of flats
		// most blocks were insulated and painted in two colours
		float hb = hash(seed.xy + seed.z * 0.7);
		vec3 two = hb < 0.25 ? vec3(0.60, 0.33, 0.13) : (hb < 0.5 ? vec3(0.27, 0.40, 0.22) : (hb < 0.75 ? vec3(0.62, 0.44, 0.14) : vec3(0.24, 0.33, 0.42)));
		float where_ = hb < 0.34 ? step(p.y, first + fh - 0.35) : (hb < 0.70 ? step(3.5, mod(id.x + 1.0, 5.0)) * step(0.0, id.x) * step(id.x, cols - 1.0) : step(eave - fh, p.y));
		if (glow <= 0.0 && rough > 0.85 && !balcony) col = mix(col, mix(base.rgb, two, 0.62) * (0.9 + 0.2 * n1.r), where_ * 0.85);
		col = mix(col, vec3(0.20, 0.205, 0.21), smoothstep(eave - 0.24 - aa, eave - 0.24 + aa, p.y) * step(5.0, eave));
		float jt = 1.0 - smoothstep(0.012, 0.012 + aa, min(abs(fract(p.y / 2.8 - 0.19) - 0.5) * 2.8, 1e3));
		col *= 1.0 - 0.18 * jt;
	}
	if (kind != 5) {                                        // the foot of the wall: blocks of stone (cement on the blocks of flats), a little proud of the rest
		float pl = (1.0 - smoothstep(0.55 - aa, 0.55 + aa, p.y)) * (glow > 0.0 ? 0.0 : 1.0);
		col = mix(col, vec3(0.17, 0.155, 0.135), pl * 0.7);
		if (near > 0.0 && pl > 0.0 && rough > 0.7) {
			vec2 bk = kind == 3 ? vec2(0.0, 0.5) : blocks(p + vec2(0.0, 0.01), vec2(0.62, 0.28), aa, sb);
			vec3 stone = mix(vec3(0.185, 0.165, 0.138), vec3(0.265, 0.240, 0.205), bk.y) * (1.0 + (r2.g - 0.5) * 0.5 + (r1.r - 0.5) * 0.3);
			col = mix(col, mix(stone, vec3(0.13, 0.12, 0.105), bk.x), pl * near * (kind == 3 ? 0.4 : 0.85));
			sl = mix(sl, (kind == 3 ? vec2(0.0) : sb) + (r2.rg - 0.5) * 0.75 + (r1.rg - 0.5) * 0.4, pl * near);
			sl.y -= 0.8 * max(0.0, 1.0 - abs(p.y - 0.55) / 0.02) * near;
		}
	}
	// rain and street dirt
	float dirt = smoothstep(2.0, 0.0, p.y + n1.g * 1.4) * 0.30 + smoothstep(eave - 1.8, eave + 0.2, p.y + n1.r * 0.8) * 0.25 + smoothstep(0.55, 0.9, texture(noise_tex, vec2((wp.x + wp.z) * 0.31, wp.y * 0.03)).r) * smoothstep(5.0, 0.0, eave - p.y) * 0.16;
	col *= 1.0 - dirt * (1.0 - glow * 0.6);
	col = mix(col, vec3(0.72, 0.76, 0.82), (1.0 - smoothstep(0.0, 0.12, p.y - 0.10 - 0.35 * n1.g)) * snow);
	ALBEDO = col;
	ROUGHNESS = rough;
	SPECULAR = spec;
	EMISSION = lamp * glow * night * (snow > 0.0 ? 0.35 : 1.6);
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	}
	if (near > 0.0) {
		vec3 N = normalize(NORMAL);
		vec3 up = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
		vec3 B = normalize(up - N * dot(up, N)), T = cross(B, N);
		if (dot(dFdx(VERTEX) * dFdx(UV.x) + dFdy(VERTEX) * dFdy(UV.x), T) < 0.0) { T = -T; }
		NORMAL = normalize(N - (T * sl.x + B * sl.y) * near);
	}
}
