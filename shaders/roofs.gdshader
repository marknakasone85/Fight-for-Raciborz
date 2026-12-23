// Roofs. UV = metres along the ridge and up the slope, COLOR.rgb = colour, COLOR.a: 0 tiles, 0.12 slate, 0.25 metal sheet, 0.5 flat roofing, 0.75 plaster, 0.88 thatch.
shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D noise_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float snow = 0.0;
varying vec3 wp;
varying vec3 wn;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = NORMAL; }
void fragment() {
	vec3 col = pow(COLOR.rgb, vec3(2.2));
	float aa = max(fwidth(UV.x), fwidth(UV.y));
	float close = clamp(1.0 - aa * 5.0, 0.0, 1.0);
	vec4 n = texture(noise_tex, wp.xz * 0.06);
	vec4 nf = texture(noise_tex, wp.xz * 0.7);
	float rough = 0.9;
	vec2 sl = vec2(0.0);
	if (COLOR.a < 0.18) {
		bool slate = COLOR.a > 0.06;
		vec2 t = UV / (slate ? vec2(0.24, 0.20) : vec2(0.21, 0.31));
		t.x += 0.5 * mod(floor(t.y), 2.0);
		vec2 f = fract(t);
		float v = hash(floor(t));
		col *= mix(1.0, 0.78 + 0.42 * v, close);
		float edge = smoothstep(0.16, 0.0, f.y) * 0.45 + smoothstep(0.10, 0.0, min(f.x, 1.0 - f.x)) * 0.22;
		col *= 1.0 - edge * close;
		sl = vec2(cos(f.x * 6.283) * (slate ? 0.05 : 0.45), -0.10 - 0.9 * smoothstep(0.14, 0.04, f.y)) * close;          // (each lies over the one below)
		col = mix(col, vec3(0.075, 0.075, 0.04), smoothstep(0.55, 0.85, n.r) * (slate ? 0.1 : 0.35));
		rough = slate ? 0.55 : 0.82;
	} else if (COLOR.a < 0.37) {
		float s = abs(fract(UV.x / 0.55) - 0.5);
		col *= 1.0 - 0.3 * smoothstep(0.44, 0.49, s) * close;
		rough = 0.5;
		sl.x = (fract(UV.x / 0.55) - 0.5 > 0.0 ? 1.0 : -1.0) * smoothstep(0.42, 0.47, s) * 0.8 * close;
	} else if (COLOR.a < 0.62) {
		col *= 0.85 + 0.3 * nf.g;
	} else if (COLOR.a > 0.82) {                             // straw, laid in thick courses
		vec4 st = texture(noise_tex, vec2(UV.x * 1.9, UV.y * 0.16));
		col *= 0.55 + 0.9 * st.g;
		float cs = fract(UV.y / 0.62 + 0.10 * n.r);
		col *= 1.0 - 0.35 * smoothstep(0.16, 0.0, cs) * close;
		rough = 1.0;
	}
	col *= 0.86 + 0.28 * n.g;
	if (snow > 0.0) {                                        // it lies on the slopes, thinner near the ridge and where it has slid off
		float s_ = smoothstep(0.30, 0.55, wn.y) * smoothstep(0.30, 0.42, n.r * 0.6 + nf.g * 0.35 + wn.y * 0.12);
		col = mix(col, vec3(0.70, 0.75, 0.82) * (0.9 + 0.14 * nf.r), s_ * snow);
		rough = mix(rough, 0.75, s_ * snow);
	}
	ALBEDO = col;
	ROUGHNESS = rough;
	SPECULAR = 0.3;
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	if (close > 0.0) {
		vec3 N = normalize(NORMAL);
		vec3 T = normalize(dFdx(VERTEX) * dFdy(UV.y) - dFdy(VERTEX) * dFdx(UV.y) + 1e-9), B = normalize(dFdy(VERTEX) * dFdx(UV.x) - dFdx(VERTEX) * dFdy(UV.x) + 1e-9);
		float s_ = sign(dFdx(UV.x) * dFdy(UV.y) - dFdy(UV.x) * dFdx(UV.y));
		NORMAL = normalize(N - (T * sl.x + B * sl.y) * s_ * (1.0 - snow * 0.8));
	}
}
