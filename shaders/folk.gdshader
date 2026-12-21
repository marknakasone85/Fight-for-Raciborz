// People and horses of 1241: painted by vertex. Alpha: 1 cloth, skin, leather; 0.5 iron; 0.25 wet.
shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
instance uniform float flash = 0.0;
varying vec3 op;
void vertex() { op = VERTEX; }
void fragment() {
	vec3 c = pow(COLOR.rgb, vec3(2.2));
	bool iron = COLOR.a > 0.4 && COLOR.a < 0.6, wet = COLOR.a < 0.3;
	vec4 n = texture(noise_tex, vec2(op.x + op.z, op.y) * 1.3);
	c *= 0.78 + 0.44 * n.g;
	if (iron) {                       // rings of mail, or small plates
		vec2 r = vec2((op.x + op.z * 0.8) * 62.0, op.y * 62.0);
		r.x += 0.5 * mod(floor(r.y), 2.0);
		float d = length(fract(r) - 0.5);
		float near = clamp(1.0 - fwidth(r.y) * 0.9, 0.0, 1.0);
		c *= mix(1.0, 0.45 + 0.9 * smoothstep(0.5, 0.25, d), near);
	}
	ALBEDO = mix(c, vec3(0.9, 0.85, 0.8), flash * 0.7);
	METALLIC = iron ? 0.65 : 0.0;
	ROUGHNESS = iron ? 0.42 : (wet ? 0.30 : 0.92);
	SPECULAR = wet ? 0.6 : 0.3;
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
}
