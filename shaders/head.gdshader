// A real head in one piece (tools/heads.gd says what's in COLOR and CUSTOM0/1). Blinking and talking are done here, so they cost the processor nothing.
shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D pic : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 skin_was = vec3(0.7, 0.5, 0.4);     // the cheeks in the picture, linear
uniform vec3 hair_was = vec3(0.05, 0.03, 0.02);
instance uniform vec4 skin : source_color = vec4(0.87, 0.69, 0.56, 1.0);         // what they should be; a: how much of a beard (1 stubble, up to 0: a full one is 0.0)
instance uniform vec4 hair : source_color = vec4(0.25, 0.16, 0.10, 1.0);
instance uniform vec4 how = vec4(0.0, 9.0, 0.0, 0.0);  // when they blink, hair only below this (a hat), talking, a mask below this
instance uniform float beard = 0.0;                    // 0 shaved, 0.4 stubble, 1 a beard; -1 and below: the same with a moustache (-1.4: and stubble)
instance uniform float flash = 0.0;
varying vec3 op;
void vertex() {
	float t = TIME + how.x * 7.3;
	float turn = floor(t / 3.7), at = fract(t / 3.7) * 3.7 - fract(sin(turn * 12.9 + how.x) * 437.5) * 2.4;
	float lid = clamp(1.0 - abs(at - 0.09) / 0.09, 0.0, 1.0);
	if (how.z < 0.0) { lid = 1.0; }
	float full = beard < 0.0 ? -1.0 - beard : beard;
	float open = max(how.z, 0.0) * clamp(0.30 + 0.32 * sin(t * 17.0) + 0.22 * sin(t * 10.3 + 1.7), 0.0, 0.7) * (0.35 + 0.65 * abs(sin(t * 2.3)));
	op = VERTEX;
	VERTEX += CUSTOM0.xyz * lid + CUSTOM1.xyz * open;
	if (COLOR.r < 0.1) { VERTEX += NORMAL * 0.007 * smoothstep(0.05, 0.6, COLOR.g) * smoothstep(0.5, 1.0, full); }
	if (how.y < 1.0) {                                 // under a hat or a helmet the skull keeps out of its way
		float k = smoothstep(how.y - 0.01, how.y + 0.05, VERTEX.y);
		VERTEX.xz = mix(VERTEX.xz, (VERTEX.xz - vec2(0.0, -0.004)) * 0.90 + vec2(0.0, -0.004), k);
		VERTEX.y -= 0.012 * k;
	}
}
void fragment() {
	float part = COLOR.r;
	vec4 c = texture(pic, UV);
	vec3 a = c.rgb;
	float rough = 0.55, spec = 0.36;
	vec4 n = texture(noise_tex, vec2(op.x + op.z, op.y) * 9.0);
	if (part < 0.12) {
		a *= clamp(skin.rgb / max(skin_was, vec3(0.02)), vec3(0.0), vec3(2.2));
		BACKLIGHT = a * vec3(0.12, 0.05, 0.04);
		float strand = texture(noise_tex, vec2(op.x * 5.0 + op.z * 3.0, op.y * 0.8)).g;
		float full = beard < 0.0 ? -1.0 - beard : beard;
		float lips = 1.0 - smoothstep(0.75, 1.15, length(vec2(op.x / 0.027, (op.y - 0.0905) / 0.0105)));
		float b = smoothstep(0.30, 0.80, COLOR.g + (n.r - 0.5) * 0.45) * full * (1.0 - lips);
		if (beard < 0.0) {                               // under the nose, down past the corners of the mouth
			float down = op.y - 0.1065 + abs(op.x) * 0.28 + (n.r - 0.5) * 0.004;
			b = max(b, smoothstep(0.0075, 0.0045, abs(down)) * smoothstep(0.038, 0.028, abs(op.x)) * step(op.z, -0.05));
		}
		a = mix(a, hair.rgb * (0.45 + 1.1 * strand), clamp(b, 0.0, 0.94));
		rough = mix(rough, 0.85, b);
		if (op.y < how.w && op.y > -0.2) { a = vec3(0.012, 0.013, 0.015) * (0.8 + 0.5 * n.g); rough = 0.95; spec = 0.1; }
	} else if (part < 0.9) {
		float dots = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
		bool top = part > 0.6;
		if (c.a < (top ? 0.42 : 0.30 + 0.34 * dots)) { discard; }
		if (top && (op.y > how.y || hair.a < 0.5)) { discard; }
		if (part < 0.35 && op.y > how.y - 0.009) { discard; }        // (brows came through a helmet's rim)
		if (part > 0.6 || part < 0.35) { a = hair.rgb * mix(1.0, clamp(pow(dot(a, vec3(0.33)) / max(dot(hair_was, vec3(0.33)), 0.004), 0.55), 0.45, 1.5), top ? 1.0 : 0.4); }
		rough = 0.60; spec = 0.32;
	} else {
		a *= 0.84; rough = 0.08; spec = 0.6;
	}
	ALBEDO = mix(a, vec3(0.9, 0.85, 0.8), flash * 0.7);
	ROUGHNESS = rough;
	SPECULAR = spec;
	float edge = pow(1.0 - clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0), 3.0);
	EMISSION = a * 0.05 + vec3(0.040, 0.044, 0.052) * edge * 0.35;
}
