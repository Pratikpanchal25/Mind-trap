@tool
class_name HeroCharacter
extends Control
## Consistent Mind Trap hero character: young boy with messy brown hair and yellow hoodie.

enum Mood {
	CURIOUS,
	THINKING,
	HAPPY,
	SURPRISED,
	EUREKA,
	SLEEPY,
}

@export var expression: Mood = Mood.CURIOUS:
	set(value):
		expression = value
		queue_redraw()

@export var show_pencil_behind_ear: bool = false:
	set(value):
		show_pencil_behind_ear = value
		queue_redraw()

@export var show_thought_bubble: bool = false:
	set(value):
		show_thought_bubble = value
		queue_redraw()

@export var show_lightbulb: bool = false:
	set(value):
		show_lightbulb = value
		queue_redraw()

var _time: float = 0.0
var _blink_timer: float = 2.5
var _is_blinking: bool = false


func _ready() -> void:
	custom_minimum_size = Vector2(360, 360)


func _process(delta: float) -> void:
	_time += delta
	_blink_timer -= delta
	if _blink_timer <= 0.0:
		if _is_blinking:
			_is_blinking = false
			_blink_timer = randf_range(2.2, 4.5)
		else:
			_is_blinking = true
			_blink_timer = 0.12
	queue_redraw()


func set_expression(new_expr: Mood, with_bubble: bool = false, with_bulb: bool = false) -> void:
	expression = new_expr
	show_thought_bubble = with_bubble
	show_lightbulb = with_bulb
	# Cute squash-and-stretch bounce on expression change
	var tw := create_tween()
	pivot_offset = size * 0.5
	tw.tween_property(self, "scale", Vector2(1.06, 0.94), 0.09).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "scale", Vector2(0.97, 1.04), 0.10).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK)
	queue_redraw()


func _draw() -> void:
	var s := minf(size.x, size.y) / 360.0
	var center := size * 0.5
	var bob := sin(_time * 2.2) * 3.5 * s
	var cx := center.x
	var cy := center.y + bob

	var outline := Color(0.20, 0.10, 0.06, 1.0)
	var hoodie_main := Color(1.0, 0.80, 0.16, 1.0)
	var hoodie_shadow := Color(0.88, 0.62, 0.08, 1.0)
	var hoodie_light := Color(1.0, 0.88, 0.34, 1.0)
	var skin := Color(0.99, 0.80, 0.67, 1.0)
	var skin_shadow := Color(0.92, 0.67, 0.53, 1.0)
	var hair_main := Color(0.41, 0.23, 0.14, 1.0)
	var hair_dark := Color(0.28, 0.15, 0.09, 1.0)
	var hair_hi := Color(0.55, 0.34, 0.22, 1.0)

	# --- 1. Back Hair & Hood ---
	# Hood collar behind neck
	_draw_ellipse(Vector2(cx, cy + 88 * s), Vector2(102 * s, 44 * s), hoodie_shadow, outline, 3.5 * s)
	_draw_ellipse(Vector2(cx, cy + 82 * s), Vector2(96 * s, 38 * s), hoodie_main, Color.TRANSPARENT, 0.0)

	# Shoulders / Torso (Yellow Hoodie)
	var torso_pts := PackedVector2Array([
		Vector2(cx - 118 * s, cy + 162 * s),
		Vector2(cx - 104 * s, cy + 96 * s),
		Vector2(cx - 56 * s, cy + 78 * s),
		Vector2(cx + 56 * s, cy + 78 * s),
		Vector2(cx + 104 * s, cy + 96 * s),
		Vector2(cx + 118 * s, cy + 162 * s),
	])
	draw_colored_polygon(torso_pts, hoodie_main)
	# Hoodie shading on sides
	var left_shade := PackedVector2Array([
		Vector2(cx - 118 * s, cy + 162 * s),
		Vector2(cx - 104 * s, cy + 96 * s),
		Vector2(cx - 64 * s, cy + 90 * s),
		Vector2(cx - 72 * s, cy + 162 * s),
	])
	draw_colored_polygon(left_shade, hoodie_shadow)
	draw_polyline(torso_pts, outline, 5.5 * s, true)

	# White hoodie drawstrings
	draw_line(Vector2(cx - 22 * s, cy + 94 * s), Vector2(cx - 24 * s, cy + 146 * s), Color(0.98, 0.96, 0.92), 5.5 * s, true)
	draw_line(Vector2(cx + 22 * s, cy + 94 * s), Vector2(cx + 24 * s, cy + 146 * s), Color(0.98, 0.96, 0.92), 5.5 * s, true)
	draw_circle(Vector2(cx - 24 * s, cy + 148 * s), 4.5 * s, Color(0.95, 0.92, 0.86))
	draw_circle(Vector2(cx + 24 * s, cy + 148 * s), 4.5 * s, Color(0.95, 0.92, 0.86))

	# Neck
	_draw_ellipse(Vector2(cx, cy + 68 * s), Vector2(26 * s, 22 * s), skin_shadow, outline, 3.0 * s)

	# --- 2. Ears & Optional Pencil ---
	_draw_ellipse(Vector2(cx - 82 * s, cy + 8 * s), Vector2(18 * s, 23 * s), skin, outline, 3.5 * s)
	_draw_ellipse(Vector2(cx - 80 * s, cy + 10 * s), Vector2(9 * s, 12 * s), skin_shadow, Color.TRANSPARENT, 0.0)
	_draw_ellipse(Vector2(cx + 82 * s, cy + 8 * s), Vector2(18 * s, 23 * s), skin, outline, 3.5 * s)
	_draw_ellipse(Vector2(cx + 80 * s, cy + 10 * s), Vector2(9 * s, 12 * s), skin_shadow, Color.TRANSPARENT, 0.0)

	if show_pencil_behind_ear:
		var p1 := Vector2(cx - 114 * s, cy + 18 * s)
		var p2 := Vector2(cx - 64 * s, cy - 28 * s)
		draw_line(p1, p2, Color(0.96, 0.68, 0.18), 10.0 * s, true)
		draw_line(p1, p1.lerp(p2, 0.18), Color(0.96, 0.78, 0.58), 9.0 * s, true)
		draw_circle(p1, 3.5 * s, Color(0.25, 0.22, 0.24))

	# --- 3. Head ---
	_draw_ellipse(Vector2(cx, cy - 6 * s), Vector2(82 * s, 76 * s), skin, outline, 5.5 * s)

	# Rosy cheeks
	draw_circle(Vector2(cx - 46 * s, cy + 20 * s), 14 * s, Color(0.98, 0.56, 0.48, 0.45))
	draw_circle(Vector2(cx + 46 * s, cy + 20 * s), 14 * s, Color(0.98, 0.56, 0.48, 0.45))

	# --- 4. Messy Brown Hair ---
	var hair_pts := PackedVector2Array([
		Vector2(cx - 84 * s, cy - 10 * s),
		Vector2(cx - 96 * s, cy - 46 * s),
		Vector2(cx - 72 * s, cy - 72 * s),
		Vector2(cx - 80 * s, cy - 96 * s),
		Vector2(cx - 40 * s, cy - 86 * s),
		Vector2(cx - 26 * s, cy - 114 * s),
		Vector2(cx + 8 * s, cy - 94 * s),
		Vector2(cx + 38 * s, cy - 110 * s),
		Vector2(cx + 54 * s, cy - 84 * s),
		Vector2(cx + 88 * s, cy - 82 * s),
		Vector2(cx + 76 * s, cy - 52 * s),
		Vector2(cx + 92 * s, cy - 26 * s),
		Vector2(cx + 78 * s, cy - 6 * s),
		Vector2(cx + 66 * s, cy - 38 * s),
		Vector2(cx + 28 * s, cy - 58 * s),
		Vector2(cx - 8 * s, cy - 42 * s),
		Vector2(cx - 44 * s, cy - 56 * s),
		Vector2(cx - 72 * s, cy - 34 * s),
	])
	draw_colored_polygon(hair_pts, hair_main)
	draw_polyline(hair_pts, outline, 5.2 * s, true)
	# Hair shine tuft
	draw_arc(Vector2(cx - 10 * s, cy - 72 * s), 28 * s, PI * 1.1, PI * 1.75, 14, hair_hi, 5.0 * s, true)
	draw_arc(Vector2(cx + 30 * s, cy - 68 * s), 18 * s, PI * 1.2, PI * 1.8, 10, hair_dark, 4.0 * s, true)

	# --- 5. Eyes ---
	var look_offset := Vector2.ZERO
	if expression == Mood.THINKING or expression == Mood.CURIOUS:
		look_offset = Vector2(4 * s, -3 * s)
	elif expression == Mood.EUREKA:
		look_offset = Vector2(3 * s, -4 * s)

	_draw_eye(Vector2(cx - 30 * s, cy - 4 * s), s, look_offset)
	_draw_eye(Vector2(cx + 30 * s, cy - 4 * s), s, look_offset)

	# --- 6. Eyebrows ---
	var brow_col := hair_dark
	match expression:
		Mood.THINKING:
			draw_line(Vector2(cx - 48 * s, cy - 30 * s), Vector2(cx - 14 * s, cy - 36 * s), brow_col, 6.5 * s, true)
			draw_line(Vector2(cx + 14 * s, cy - 28 * s), Vector2(cx + 48 * s, cy - 34 * s), brow_col, 6.5 * s, true)
		Mood.SURPRISED, Mood.EUREKA:
			draw_arc(Vector2(cx - 30 * s, cy - 28 * s), 18 * s, PI * 1.15, PI * 1.85, 10, brow_col, 6.5 * s, true)
			draw_arc(Vector2(cx + 30 * s, cy - 28 * s), 18 * s, PI * 1.15, PI * 1.85, 10, brow_col, 6.5 * s, true)
		_:
			draw_arc(Vector2(cx - 30 * s, cy - 24 * s), 18 * s, PI * 1.15, PI * 1.85, 10, brow_col, 6.0 * s, true)
			draw_arc(Vector2(cx + 30 * s, cy - 24 * s), 18 * s, PI * 1.15, PI * 1.85, 10, brow_col, 6.0 * s, true)

	# --- 7. Nose ---
	_draw_ellipse(Vector2(cx, cy + 12 * s), Vector2(9 * s, 6.5 * s), Color(0.94, 0.65, 0.52), Color(0.76, 0.45, 0.34), 2.0 * s)

	# --- 8. Mouth ---
	match expression:
		Mood.HAPPY, Mood.EUREKA:
			draw_arc(Vector2(cx, cy + 28 * s), 20 * s, 0.15, PI - 0.15, 16, outline, 4.5 * s, true)
			var smile_fill := PackedVector2Array([
				Vector2(cx - 18 * s, cy + 31 * s),
				Vector2(cx + 18 * s, cy + 31 * s),
				Vector2(cx + 12 * s, cy + 44 * s),
				Vector2(cx, cy + 47 * s),
				Vector2(cx - 12 * s, cy + 44 * s),
			])
			draw_colored_polygon(smile_fill, Color(0.75, 0.25, 0.24))
			draw_line(Vector2(cx - 16 * s, cy + 31 * s), Vector2(cx + 16 * s, cy + 31 * s), Color(1, 1, 1), 4.0 * s, true)
		Mood.SURPRISED:
			_draw_ellipse(Vector2(cx, cy + 36 * s), Vector2(10 * s, 13 * s), Color(0.65, 0.22, 0.22), outline, 3.5 * s)
		Mood.THINKING:
			draw_arc(Vector2(cx + 4 * s, cy + 40 * s), 12 * s, PI * 1.15, PI * 1.75, 12, outline, 4.0 * s, true)
		Mood.SLEEPY:
			draw_line(Vector2(cx - 10 * s, cy + 36 * s), Vector2(cx + 10 * s, cy + 36 * s), outline, 4.0 * s, true)
		_:
			# Warm curious smile
			draw_arc(Vector2(cx, cy + 26 * s), 18 * s, 0.25, PI - 0.25, 14, outline, 4.2 * s, true)

	# --- 9. Thinking Hand on Chin + Watch ---
	if expression in [Mood.CURIOUS, Mood.THINKING]:
		# Forearm in yellow sleeve coming from right/bottom
		var arm_pts := PackedVector2Array([
			Vector2(cx + 88 * s, cy + 148 * s),
			Vector2(cx + 38 * s, cy + 92 * s),
			Vector2(cx + 62 * s, cy + 78 * s),
			Vector2(cx + 112 * s, cy + 132 * s),
		])
		draw_colored_polygon(arm_pts, hoodie_light)
		draw_polyline(arm_pts, outline, 3.5 * s, true)
		# Wristwatch
		_draw_ellipse(Vector2(cx + 46 * s, cy + 86 * s), Vector2(14 * s, 9 * s), Color(0.24, 0.18, 0.16), outline, 2.5 * s)
		draw_circle(Vector2(cx + 46 * s, cy + 86 * s), 5 * s, Color(0.96, 0.85, 0.45))
		# Hand resting on chin
		_draw_ellipse(Vector2(cx + 24 * s, cy + 66 * s), Vector2(18 * s, 14 * s), skin, outline, 3.2 * s)

	# --- 10. Optional Thought Bubble ("?") ---
	if show_thought_bubble:
		var bx := cx + 104 * s
		var by := cy - 92 * s + sin(_time * 3.0) * 4.0 * s
		draw_circle(Vector2(bx - 32 * s, by + 36 * s), 8 * s, Color.WHITE)
		draw_arc(Vector2(bx - 32 * s, by + 36 * s), 8 * s, 0, TAU, 16, outline, 3.5 * s)
		_draw_ellipse(Vector2(bx, by), Vector2(38 * s, 32 * s), Color.WHITE, outline, 4.8 * s)
		var font := MindTrapTheme.get_bold_font()
		draw_string(font, Vector2(bx - 12 * s, by + 14 * s), "?", HORIZONTAL_ALIGNMENT_CENTER, 24 * s, int(42 * s), outline)

	# --- 11. Optional Floating Lightbulb ---
	if show_lightbulb:
		var lx := cx + 96 * s
		var ly := cy - 104 * s + sin(_time * 2.8) * 5.0 * s
		# Warm glow
		draw_circle(Vector2(lx, ly), 34 * s, Color(1.0, 0.88, 0.25, 0.28))
		draw_circle(Vector2(lx, ly), 22 * s, Color(1.0, 0.90, 0.35, 0.95))
		draw_arc(Vector2(lx, ly), 22 * s, 0, TAU, 24, outline, 3.0 * s)
		draw_rect(Rect2(lx - 9 * s, ly + 18 * s, 18 * s, 12 * s), Color(0.55, 0.56, 0.62))
		draw_rect(Rect2(lx - 9 * s, ly + 18 * s, 18 * s, 12 * s), outline, false, 2.5 * s)
		# Spark rays
		for i in range(5):
			var ang := -PI * 0.85 + i * (PI * 0.425)
			var p_in := Vector2(lx, ly) + Vector2(cos(ang), sin(ang)) * 28 * s
			var p_out := Vector2(lx, ly) + Vector2(cos(ang), sin(ang)) * 38 * s
			draw_line(p_in, p_out, Color(1.0, 0.86, 0.22), 3.5 * s, true)


func _draw_eye(pos: Vector2, s: float, look_offset: Vector2) -> void:
	var outline := Color(0.24, 0.13, 0.09, 1.0)
	if _is_blinking or expression == Mood.SLEEPY:
		draw_arc(pos + Vector2(0, 2 * s), 16 * s, 0.15, PI - 0.15, 12, outline, 4.5 * s, true)
		return
	if expression == Mood.HAPPY:
		draw_arc(pos + Vector2(0, 6 * s), 16 * s, PI + 0.2, TAU - 0.2, 12, outline, 5.0 * s, true)
		return

	# Sclera
	_draw_ellipse(pos, Vector2(18 * s, 21 * s), Color.WHITE, outline, 3.2 * s)
	# Iris
	var iris_pos := pos + look_offset
	draw_circle(iris_pos, 11 * s, Color(0.26, 0.14, 0.08))
	# Pupil
	draw_circle(iris_pos, 6 * s, Color(0.08, 0.05, 0.05))
	# Glossy catchlights
	draw_circle(iris_pos + Vector2(-4 * s, -4 * s), 4.0 * s, Color.WHITE)
	draw_circle(iris_pos + Vector2(3.5 * s, 3.5 * s), 2.0 * s, Color(1, 1, 1, 0.8))


func _draw_ellipse(center: Vector2, radii: Vector2, fill: Color, stroke: Color, stroke_w: float) -> void:
	var pts := PackedVector2Array()
	var steps := 28
	for i in range(steps):
		var a := float(i) / float(steps) * TAU
		pts.append(center + Vector2(cos(a) * radii.x, sin(a) * radii.y))
	draw_colored_polygon(pts, fill)
	if stroke_w > 0.0 and stroke.a > 0.0:
		pts.append(pts[0])
		draw_polyline(pts, stroke, stroke_w, true)
