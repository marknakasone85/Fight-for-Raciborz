// People and horses: painted by vertex. What it's made of is in the alpha (folk.gd): 1 cloth, 0.965 hair and fur, 0.90 skin, 0.85 leather; 0.75 the bands and flags that say whose they are (marks.gd),
// which shine a little; 0.57 mail, 0.5 plate; 0.25 wet. Close to, each has its own surface (December 2026): cloth is woven and falls in folds, leather creases, hair has strands; further off it's all left out.
shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
instance uniform float flash = 0.0;
instance uniform vec4 knees = vec4(0.0);          // a long coat goes with the legs under it (folk.gd _drape)
instance uniform vec4 bend = vec4(0.0, 0.0, 0.0, 1.0);          // how this half of an arm or a leg has turned against the half above it (a quaternion), and
instance uniform vec3 bend_at = vec3(0.0);                     // where: the joint's height, from where up it goes wholly with the half above, from where down not at all (folk.gd _bends)
varying vec3 op;
varying vec3 on;
void vertex() {
	op = VERTEX;
	on = NORMAL;
	if (bend_at.y > bend_at.z) {                       // a sleeve or a trouser leg goes round the joint in one piece
		float w = smoothstep(bend_at.z, bend_at.y, VERTEX.y);
		vec4 q = normalize(vec4(-bend.xyz * w, mix(1.0, bend.w, w)));
		vec3 p = VERTEX - vec3(0.0, bend_at.x, 0.0);
		VERTEX += 2.0 * cross(q.xyz, cross(q.xyz, p) + q.w * p);
		NORMAL += 2.0 * cross(q.xyz, cross(q.xyz, NORMAL) + q.w * NORMAL);
	}
	if (UV.y > 0.0) {
		// round the hip with the thigh under it, and straight down from the knee
		vec2 k = mix(knees.zw, knees.xy, smoothstep(-0.05, 0.05, VERTEX.x));
		vec2 t = vec2(k.x, k.y - 0.43) / 0.43;
		float d = max(0.90 - VERTEX.y, 0.0), a = min(d, 0.43), z = VERTEX.z;
		vec2 across = normalize(mix(vec2(1.0, 0.0), vec2(-t.y, t.x), smoothstep(0.0, 0.15, d) * smoothstep(0.12, 0.0, d - a)));
		z += sign(k.x) * 0.030 * smoothstep(0.04, 0.20, abs(k.x)) * smoothstep(0.0, 0.05, z * sign(k.x)) * smoothstep(0.0, 0.15, d);
		if (d > 0.0) { VERTEX.zy = vec2(0.0, 0.90) + t * a - vec2(0.0, d - a) + across * z; }
	}
}

// Camouflage out of whatever colour the uniform is: the same cloth, a darker, a warmer and a nearly black blotch. Big blotches with ragged edges, so it can be seen from across a street.
vec3 camo(vec3 c, vec2 uv) {
	float a = texture(noise_tex, uv * 1.15 + 0.13).r + (texture(noise_tex, uv * 5.0).g - 0.5) * 0.22;
	float b = texture(noise_tex, uv * 1.45 + vec2(0.61, 0.27)).r + (texture(noise_tex, uv * 5.6 + 0.3).g - 0.5) * 0.22;
	float d = texture(noise_tex, uv * 1.9 + vec2(0.27, 0.71)).r + (texture(noise_tex, uv * 6.4 + 0.6).g - 0.5) * 0.24;
	float w = max(fwidth(a) * 0.8, 0.010);
	vec3 o = c * 1.12;
	o = mix(o, c * vec3(0.50, 0.55, 0.46), smoothstep(0.52 - w, 0.52 + w, a));
	o = mix(o, c * vec3(1.30, 1.02, 0.74) * 0.92, smoothstep(0.56 - w, 0.56 + w, b));
	return mix(o, c * 0.22, smoothstep(0.63 - w, 0.63 + w, d));
}

void fragment() {
	vec3 c = pow(COLOR.rgb, vec3(2.2));
	float a = COLOR.a;
	bool wet = a < 0.3, plate = a > 0.4 && a < 0.535, mail = a >= 0.535 && a < 0.62;
	bool mark = a > 0.68 && a < 0.80, hide = a >= 0.80 && a < 0.875, skin = a >= 0.875 && a < 0.94, hair = a >= 0.94 && a < 0.985;
	bool knit = a >= 0.985 && a < 0.990, blotched = a >= 0.990 && a < 0.994, plaid = a >= 0.994 && a < 0.998;
	bool iron = plate || mail;
	vec2 uv = abs(on.x) > abs(on.z) ? vec2(op.z, op.y) : vec2(op.x, op.y);
	float px = max(fwidth(op.y), max(fwidth(op.x), fwidth(op.z)));          // metres to a dot on the screen
	float close = clamp(1.0 - px * 160.0, 0.0, 1.0);
	vec4 n = texture(noise_tex, vec2(op.x + op.z, op.y) * 1.3);
	vec2 g = vec2(0.0);                                      // the slope of the surface, across and up
	float rough = 0.92, spec = 0.3, metal = 0.0;
	if (blotched) { c = camo(c, uv); }
	else if (plaid) {                                        // checks, dark across light, a thin pale line in each
		vec2 k = fract(uv * 13.0);
		float w = clamp(1.0 - max(fwidth(uv.x), fwidth(uv.y)) * 26.0, 0.0, 1.0);
		c *= mix(0.62, mix(1.10, 0.20, 0.5 * (step(0.5, k.x) + step(0.5, k.y))), w);
		c += vec3(0.10, 0.09, 0.06) * w * (smoothstep(0.03, 0.01, abs(k.x - 0.25)) + smoothstep(0.03, 0.01, abs(k.y - 0.25)));
	}
	c *= skin ? 0.92 + 0.16 * n.g : 0.80 + 0.40 * n.g;
	float mud = UV.x > 0.0 && !skin ? smoothstep(0.50, 0.82, UV.x * 0.62 + 0.62 * texture(noise_tex, uv * 2.3 + 0.4).r * (0.35 + UV.x)) : 0.0;
	if (mail) {                                              // rings
		vec2 r = vec2((op.x + op.z * 0.8) * 62.0, op.y * 62.0);
		r.x += 0.5 * mod(floor(r.y), 2.0);
		vec2 q = fract(r) - 0.5;
		float d = length(q);
		float near = clamp(1.0 - fwidth(r.y) * 0.9, 0.0, 1.0);
		c *= mix(1.0, 0.35 + 1.15 * smoothstep(0.5, 0.36, d) * smoothstep(0.12, 0.26, d), near);
		g = q / max(d, 0.05) * (smoothstep(0.18, 0.30, d) - 0.5) * 0.9 * near;
		rough = 0.40; metal = 0.7;
	} else if (plate) {                                      // hammered and scratched
		vec4 h = texture(noise_tex, uv * 3.1);
		float s = texture(noise_tex, vec2(uv.x * 1.2 + uv.y * 0.7, uv.y * 14.0)).g;
		c *= 0.86 + 0.28 * h.r;
		g = (h.rg - 0.5) * 0.10 * close;
		rough = 0.26 + 0.26 * s; metal = 0.75;
	} else if (wet) {
		rough = 0.12; spec = 0.6;
	} else if (close > 0.0 && !mark) {
		if (skin) {
			vec4 p = texture(noise_tex, uv * 9.0);
			c *= mix(vec3(1.0), vec3(1.03, 0.94, 0.92) * (0.93 + 0.14 * p.g), close);
			g = (p.gb - 0.5) * 0.10 * close;
		} else if (hair) {
			float turn = atan(op.x, op.z + 0.02);
			float s = texture(noise_tex, vec2(turn * 2.2 + op.y * 0.8, op.y * 1.1 + turn * 0.12)).g;
			float s2 = texture(noise_tex, vec2(turn * 6.0, op.y * 1.6)).b;
			c *= mix(1.0, 0.50 + 0.70 * s + 0.40 * s2, close);
			g.x = (s - 0.5) * 0.9 * close;
		} else {
			float e = 0.012;                                 // folds: long, soft, mostly up and down
			vec2 f = uv * vec2(1.05, 0.42) + 0.37;
			float h0 = texture(noise_tex, f).r, h1 = texture(noise_tex, f + vec2(e, 0.0)).r, h2 = texture(noise_tex, f + vec2(0.0, e)).r;
			g = vec2(h1 - h0, h2 - h0) * vec2(2.7, 1.7) * (hide ? 0.6 : 1.0) * close;
			c *= 1.0 + (h0 - 0.5) * 0.36 * close;
			if (hide) {
				float k = texture(noise_tex, uv * 5.0).a;
				c *= mix(1.0, 0.72 + 0.4 * smoothstep(0.0, 0.10, k), close);
			} else if (knit) {                               // ribs, with stitches slanting along them
				float r = fract(uv.x * 95.0) - 0.5, st = abs(fract(uv.y * 130.0 + abs(r) * 1.4) - 0.5);
				float fine = clamp(1.3 - fwidth(uv.x) * 95.0 * 2.0, 0.0, 1.0);
				c *= mix(1.0, 0.62 + 0.55 * (1.0 - r * r * 4.0) + 0.20 * st, fine);
				g.x += r * 1.3 * fine;
			} else {                                         // the weave: threads over and under, 4 mm
				vec2 w = uv * 250.0;
				float fine = clamp(1.3 - max(fwidth(w.x), fwidth(w.y)) * 2.2, 0.0, 1.0);
				vec2 t = fract(w) - 0.5;
				float over = mod(floor(w.x) + floor(w.y), 2.0);
				float th = over > 0.5 ? abs(t.y) : abs(t.x);
				c *= 1.0 - (th * 0.55 - 0.10) * fine;
				g += (over > 0.5 ? vec2(0.0, t.y) : vec2(t.x, 0.0)) * 0.55 * fine;
			}
		}
	}
	if (skin) { rough = 0.58; spec = 0.38; BACKLIGHT = c * vec3(0.13, 0.05, 0.04); }
	if (hair) { rough = 0.55; spec = 0.35; }
	if (hide) { rough = 0.46; spec = 0.45; }
	if (mud > 0.0) {
		c = mix(c, vec3(0.105, 0.078, 0.050) * (0.7 + 0.6 * n.g), mud * 0.88);
		rough = mix(rough, 0.95, mud); spec = mix(spec, 0.2, mud);
	}
	vec3 N = normalize(NORMAL);
	// (Godot has turned NORMAL round already on the back of a face: doing it again lit half of everybody, chests and faces, from the inside until 25 December 2026)
	if (dot(g, g) > 0.0) {
		mat3 m = mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX);
		vec3 across = normalize(abs(on.x) > abs(on.z) ? m[2] : m[0]), up = normalize(m[1]);
		vec3 q = across * g.x + up * g.y;
		N = normalize(N - (q - N * dot(q, N)));
	}
	NORMAL = N;
	ALBEDO = mix(c, vec3(0.9, 0.85, 0.8), flash * 0.7);
	METALLIC = metal;
	ROUGHNESS = rough;
	SPECULAR = spec;
	float edge = pow(1.0 - clamp(abs(dot(N, normalize(VIEW))), 0.0, 1.0), 3.0);          // a thin light edge, so nobody is just a black shape against a dark street
	EMISSION = mark ? c * 0.30 : c * 0.05 + vec3(0.040, 0.044, 0.052) * edge * (skin ? 0.4 : 1.0);
}
