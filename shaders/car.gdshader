// Parked cars and the one you drive (cars.gd), one surface for paint, tyres, plastic, chrome and lamps: vertex colour alpha over 0.75 is paint (the car's own colour: the crowd's custom data, or
// tint for one alone), 0 is a colour of its own; CUSTOM0: roughness, metal, how low down it is (road dirt), glow. After Hold the Line's paint shader.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec3 tint = vec3(0.6);                 // (sRGB, as everywhere in the map)
uniform float snow = 0.0;
uniform vec2 hole = vec2(99.0, 0.0);              // the car you sit in: its body is open from this z backwards, this far to each side (cars.gd inside())
varying vec3 opos;
varying vec3 onrm;
varying vec4 mat;
varying flat vec3 own;
float hash13(vec3 p3) { p3 = fract(p3 * 0.1031); p3 += dot(p3, p3.zyx + 31.32); return fract((p3.x + p3.y) * p3.z); }
float vnoise(vec3 p) {
	vec3 i = floor(p), f = fract(p), u = f * f * (3.0 - 2.0 * f);
	float a = mix(hash13(i), hash13(i + vec3(1, 0, 0)), u.x), b = mix(hash13(i + vec3(0, 1, 0)), hash13(i + vec3(1, 1, 0)), u.x);
	float c = mix(hash13(i + vec3(0, 0, 1)), hash13(i + vec3(1, 0, 1)), u.x), d = mix(hash13(i + vec3(0, 1, 1)), hash13(i + vec3(1, 1, 1)), u.x);
	return mix(mix(a, b, u.y), mix(c, d, u.y), u.z);
}
void vertex() {
	opos = VERTEX;
	onrm = NORMAL;
	mat = CUSTOM0;
	own = INSTANCE_CUSTOM.a > 0.5 ? INSTANCE_CUSTOM.rgb : tint;
}
void fragment() {
	bool paint = COLOR.a > 0.75;
	if (opos.z > hole.x && opos.y < 1.3 && abs(opos.x) < hole.y && onrm.y > 0.4) { discard; }
	vec3 c = pow(paint ? own : COLOR.rgb, vec3(2.2));
	if (paint) c *= COLOR.r;
	float rough = mat.r, metal = mat.g;
	float mud = smoothstep(0.30, 0.85, mat.b * (0.55 + 0.9 * vnoise(opos * vec3(3.0, 6.0, 3.0) + own * 9.0)));          // what the wheels throw up
	c = mix(c, vec3(0.115, 0.095, 0.070), mud * 0.55);
	rough = mix(rough, 0.92, mud);
	float lies = smoothstep(0.55, 0.85, onrm.y) * snow;
	c = mix(c, vec3(0.78, 0.80, 0.84), lies);
	rough = mix(rough, 0.9, lies);
	ALBEDO = c;
	ROUGHNESS = rough;
	METALLIC = metal * (1.0 - mud) * (1.0 - lies);
	if (paint) { CLEARCOAT = 0.7 * (1.0 - mud) * (1.0 - lies); CLEARCOAT_ROUGHNESS = 0.08; }
	EMISSION = pow(COLOR.rgb, vec3(2.2)) * mat.a * 6.0 * (paint ? 0.0 : 1.0);
}
