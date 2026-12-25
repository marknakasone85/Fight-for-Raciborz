// Draws the puffs of fx_puff_process.gdshader: lit, soft smoke and dust. The texture (made in code by
// effects_gen.gd) holds 4 puffs in a 2x2 grid: RGB = the puff's surface normal, A = its density. The sun and
// the sky light each puff as a lumpy ball (with light wrapping round and shining through thin edges); hot
// puffs glow orange. Soft edges where a puff meets the ground, and puffs fade away when the camera is inside them.
shader_type spatial;
// (Here it lights itself, from the sun and the haze that fx.gd tells it about: lit by the engine, with every lamp for every dot, a grenade a second cost 11 ms a frame; this way 3.)
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled, world_vertex_coords, unshaded;

uniform sampler2D puff_tex : filter_linear_mipmap, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform float soft_scale = 0.3;
uniform float light_wrap = 0.55;
uniform float back_light = 0.45;
uniform float normal_strength = 1.0;
uniform vec3 sun_way = vec3(0.4, 0.6, 0.5);          // towards the sun, in the world
uniform vec3 sun_light = vec3(1.0);
uniform vec3 sky_light = vec3(0.4);
uniform vec3 fire_at = vec3(0.0, -1000.0, 0.0);      // the nearest fire or explosion, and how bright
uniform float fire_light = 0.0;
// Near the camera (in puff sizes): fully gone closer than near_start, fully there beyond near_end.
// Trails use bigger values: seen end-on, a trail would stack dozens of screen-filling puffs.
uniform float near_start = 0.4;
uniform float near_end = 1.1;

varying vec3 v_t;
varying vec3 v_b;
varying vec3 v_n;
varying vec3 v_fire;
varying vec4 v_misc;   // age, glow, size, near fade

void vertex() {
	vec3 c = MODEL_MATRIX[3].xyz;
	float s = length(MODEL_MATRIX[0].xyz);
	float ang = INSTANCE_CUSTOM.x;
	float ca = cos(ang);
	float sa = sin(ang);
	vec3 r = INV_VIEW_MATRIX[0].xyz;
	vec3 u = INV_VIEW_MATRIX[1].xyz;
	vec3 n = INV_VIEW_MATRIX[2].xyz;
	if (INSTANCE_CUSTOM.z >= 2.0) {
		r = vec3(1.0, 0.0, 0.0);
		u = vec3(0.0, 0.0, -1.0);
		n = vec3(0.0, 1.0, 0.0);
	}
	vec3 tr = r * ca + u * sa;
	vec3 tu = u * ca - r * sa;
	vec2 k = vec2(UV.x - 0.5, 0.5 - UV.y);
	float dist = length(INV_VIEW_MATRIX[3].xyz - c);
	// Puffs the camera is inside are faded out, and once invisible they are not drawn at all
	// (a puff around the camera would otherwise cover the whole screen for nothing).
	float near = smoothstep(near_start * s, near_end * s + 0.5, dist);
	VERTEX = c + (tr * k.x + tu * k.y) * s * step(0.001, near);
	NORMAL = n;
	v_t = tr;
	v_b = tu;
	v_n = n;
	float f = floor(fract(INSTANCE_CUSTOM.z) * 4.0);
	UV = UV * 0.5 + vec2(mod(f, 2.0), floor(f * 0.5)) * 0.5;
	v_fire = vec3(1.0, 0.45, 0.15) * fire_light / (1.0 + dot(c - fire_at, c - fire_at) * 0.12);
	v_misc = vec4(INSTANCE_CUSTOM.y, INSTANCE_CUSTOM.w, s, near);
}

void fragment() {
	vec4 tx = texture(puff_tex, UV);
	float t = v_misc.x;
	// Older smoke thins out from its edges inwards rather than fading evenly.
	float er = 0.5 * t * t;
	float d = smoothstep(er, 1.0, tx.a);
	vec3 nm = tx.rgb * 2.0 - 1.0;
	nm.xy *= normal_strength;
	vec3 wn = normalize(v_t * nm.x + v_b * nm.y + v_n * max(nm.z, 0.1));
	float ndl = dot(wn, sun_way);
	float wrap = clamp((ndl + light_wrap) / (1.0 + light_wrap), 0.0, 1.0);
	float through = pow(clamp(dot(normalize((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz - INV_VIEW_MATRIX[3].xyz), sun_way), 0.0, 1.0), 4.0) * back_light;
	vec3 lit = sun_light * (wrap * wrap + through) + sky_light * (0.75 + 0.35 * wn.y) + v_fire;
	float glow = v_misc.y * d * d;
	ALBEDO = COLOR.rgb * lit + mix(vec3(1.0, 0.25, 0.03), vec3(1.0, 0.62, 0.25), clamp(glow * 0.5, 0.0, 1.0)) * glow;
	float depth = textureLod(depth_tex, SCREEN_UV, 0.0).r;
	vec4 sp = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	sp.xyz /= sp.w;
	float soft = clamp((VERTEX.z - sp.z) / max(v_misc.z * soft_scale, 0.15), 0.0, 1.0);
	ALPHA = clamp(d * COLOR.a * soft * v_misc.w, 0.0, 1.0);
}
