extends Node
## Frames a second, every two seconds (--test=fpslog --level=X --stage=N [--nofolk]): is it the game that crawls, or the screen that sleeps?
var town: Node3D
var t := 0.0
var n := 0
var worst := 0.0
var k := 0
func _process(dt: float) -> void:
	t += dt
	n += 1
	worst = maxf(worst, dt)
	if t > 2.0:
		var f: Node = town.level.get_node_or_null("Townsfolk") if town.level else null
		print("%d frames in %.1f s, slowest %.0f ms, scripts %.1f ms, people %s" % [n, t, worst * 1000.0, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, str(f._busy()) + ", " + str(f.groups.size()) + " groups" if f and f._most > 0 else "-"], ", %d draws (%d for shadows)" % [RenderingServer.viewport_get_render_info(get_viewport().get_viewport_rid(), RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME), RenderingServer.viewport_get_render_info(get_viewport().get_viewport_rid(), RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)])
		t = 0.0
		n = 0
		worst = 0.0
		k += 1
		if k > int(Settings.arg("times", "7")):
			get_tree().quit()
