// Roofs. UV = metres along the ridge and up the slope, COLOR.rgb = colour, COLOR.a: 0 tiles, 0.12 slate, 0.25 metal sheet, 0.5 flat roofing, 0.75 plaster.
shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D noise_tex : filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 wp;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 col = pow(COLOR.rgb, vec3(2.2));
	float aa = max(fwidth(UV.x), fwidth(UV.y));
	float close = clamp(1.0 - aa * 5.0, 0.0, 1.0);
	vec4 n = texture(noise_tex, wp.xz * 0.06);
	vec4 nf = texture(noise_tex, wp.xz * 0.7);
	float rough = 0.9;
	if (COLOR.a < 0.18) {
		bool slate = COLOR.a > 0.06;
		vec2 t = UV / (slate ? vec2(0.24, 0.20) : vec2(0.21, 0.31));
		t.x += 0.5 * mod(floor(t.y), 2.0);
		vec2 f = fract(t);
		float v = hash(floor(t));
		col *= mix(1.0, 0.78 + 0.42 * v, close);
		float edge = smoothstep(0.16, 0.0, f.y) * 0.45 + smoothstep(0.10, 0.0, min(f.x, 1.0 - f.x)) * 0.22;
		col *= 1.0 - edge * close;
		col = mix(col, vec3(0.075, 0.075, 0.04), smoothstep(0.55, 0.85, n.r) * (slate ? 0.1 : 0.35));
		rough = slate ? 0.55 : 0.82;
	} else if (COLOR.a < 0.37) {
		float s = abs(fract(UV.x / 0.55) - 0.5);
		col *= 1.0 - 0.3 * smoothstep(0.44, 0.49, s) * close;
		rough = 0.5;
	} else if (COLOR.a < 0.62) {
		col *= 0.85 + 0.3 * nf.g;
	}
	col *= 0.86 + 0.28 * n.g;
	ALBEDO = col;
	ROUGHNESS = rough;
	SPECULAR = 0.3;
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
}
