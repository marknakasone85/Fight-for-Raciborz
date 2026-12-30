extends RefCounted
## The small shaders that are written in code: flags in the wind, church windows, the pillar of light. Each is made once and shared, and getting_ready.gd can make them all before you play.

const CODES := {
	"bigflag": "shader_type spatial; render_mode cull_disabled; uniform sampler2D cloth : source_color, filter_linear_mipmap; void vertex(){ float k = 1.0 - UV.x; float t = TIME*4.2 + MODEL_MATRIX[3].x + MODEL_MATRIX[3].z; VERTEX.z += (sin(k*6.5 - t)*0.17 + sin(k*11.0 - t*1.7)*0.05)*k; VERTEX.y -= k*k*0.16; } void fragment(){ vec3 c = texture(cloth, FRONT_FACING ? UV : UV).rgb; float f = 0.86 + 0.14*sin(UV.x*19.0 - TIME*4.2); ALBEDO = c*f; ROUGHNESS = 0.92; BACKLIGHT = c*0.5; EMISSION = c*0.17; }",
	"flag1900": "shader_type spatial; render_mode cull_disabled; void vertex(){ float k = UV.x; VERTEX.z += sin(k*6.0 - TIME*3.0)*0.16*k; } void fragment(){ ALBEDO = UV.y < 0.5 ? vec3(0.86, 0.86, 0.84) : vec3(0.70, 0.04, 0.08); ROUGHNESS = 0.95; BACKLIGHT = ALBEDO*0.3; }",
	"pillar": "shader_type spatial; render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled; uniform float near = 1.0; void fragment(){ float up = 1.0 - UV.y * 2.0; float h = clamp(UV.y * 2.0, 0.0, 1.0); ALBEDO = vec3(1.0, 0.72, 0.18); ALPHA = pow(h, 1.6) * (0.30 + 0.06 * sin(TIME * 3.0)) * near; }",
	"banner": "shader_type spatial; render_mode cull_disabled; uniform sampler2D t : source_color, filter_linear_mipmap_anisotropic; void vertex(){ float k = UV.y; VERTEX.z += sin(k*5.0 - TIME*2.6 + UV.x*2.0)*0.13*k; } void fragment(){ ALBEDO = texture(t, UV).rgb; ROUGHNESS = 0.95; BACKLIGHT = ALBEDO*0.3; }",
	"flag": "shader_type spatial; render_mode cull_disabled; uniform vec3 c; void vertex(){ float k = UV.x; VERTEX.z += sin(k*7.0 - TIME*5.0)*0.28*k; VERTEX.y -= k*k*0.25; } void fragment(){ ALBEDO = c; ROUGHNESS = 0.9; BACKLIGHT = c*0.4; }",
	"glass": "shader_type spatial;\nrender_mode cull_disabled;\nuniform float day = 1.0;\nvoid fragment() { vec3 c = pow(COLOR.rgb, vec3(2.2)); ALBEDO = c * 0.25; EMISSION = c * day * 1.7; ROUGHNESS = 0.25; }",
}
static var _made := {}


static func shader(which: String) -> Shader:
	if not _made.has(which):
		var s := Shader.new()
		s.code = CODES[which]
		_made[which] = s
	return _made[which]
