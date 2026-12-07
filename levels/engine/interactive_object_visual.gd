class_name InteractiveObjectVisual
extends RefCounted
## Shared visual shadow & interaction state renderer (Normal shadow, Selected/Drag lift, and Lit halo — zero permanent rings).


static func draw_backdrop(
	canvas: CanvasItem,
	size: Vector2,
	is_interactive: bool,
	is_hovered: bool,
	is_dragging: bool,
	is_lit: bool,
	pulse_time: float
) -> void:
	var c := size * 0.5
	var rx := size.x * 0.40
	var ry := maxf(10.0, size.y * 0.14)
	var foot_y := size.y * 0.88

	# 1. Clean soft oval contact shadow directly beneath object
	if is_dragging:
		_draw_soft_ellipse(canvas, Vector2(c.x, foot_y + 18.0), rx * 1.04, ry * 1.12, Color(0.32, 0.22, 0.14, 0.24))
	elif is_interactive:
		_draw_soft_ellipse(canvas, Vector2(c.x, foot_y + 5.0), rx * 0.92, ry, Color(0.42, 0.31, 0.20, 0.20))
	else:
		_draw_soft_ellipse(canvas, Vector2(c.x, foot_y + 4.0), rx * 0.86, ry * 0.9, Color(0.42, 0.31, 0.20, 0.14))

	# 2. Subtle warm sparkle halo only when object is actively energized/lit
	if is_lit:
		var glow_r := minf(size.x, size.y) * (0.50 + sin(pulse_time * 3.8) * 0.03)
		canvas.draw_circle(c, glow_r, Color(1.0, 0.88, 0.34, 0.22))

	# 3. Gentle highlight only while actively hovered/dragged
	if is_hovered or is_dragging:
		var h_r := minf(size.x, size.y) * 0.44
		canvas.draw_circle(c, h_r, Color(1.0, 0.96, 0.82, 0.16))


static func _draw_soft_ellipse(canvas: CanvasItem, center: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(20):
		var a: float = float(i) * TAU / 20.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	canvas.draw_colored_polygon(pts, col)
