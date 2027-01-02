shader_type spatial;
// What burns red in Harmonia's robots (asked, 2 January 2027: "red eyes, and they look like they're corrupted"): their eyes, and the cracks it has burnt into their plates (machines.gd _robot()).
// COLOR.r: how bright; COLOR.g: 0 an eye, 1 a crack; UV.x: 0 in the middle, 1 at the edge. hue.a: 1 corrupted, 0 as they left the factory (no cracks, steady eyes)
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

instance uniform vec4 hue = vec4(1.0, 0.035, 0.012, 1.0);
instance uniform float own = 0.0;          // so that they don't all stutter at once

void fragment() {
	float t = TIME + own;
	float beat = 0.72 + 0.28 * sin(t * 3.1 + UV.y * 9.0);
	float trip = step(0.0, sin(t * 2.3) + sin(t * 3.7 + 1.0) + 1.55);                       // now and then it stutters
	float shake = mix(0.25, 1.0, step(0.5, fract(sin(floor(t * 22.0)) * 437.5)));
	float on = mix(shake, 1.0, trip);
	float soft = pow(clamp(1.0 - UV.x, 0.0, 1.0), 1.7);
	float how = COLOR.g > 0.5 ? beat * on * hue.a : mix(1.0, on, hue.a * 0.8);
	vec3 c = hue.rgb * soft * COLOR.r * how * 3.2;
	ALBEDO = c + vec3(0.9, 0.55, 0.45) * hue.r * pow(soft, 5.0) * max(0.0, COLOR.r - 1.0) * how;          // white-hot in the middle
}
