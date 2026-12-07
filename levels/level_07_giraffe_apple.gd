extends BasePuzzle
## Level 07: High Apple — Drag the giraffe's head upward to stretch its neck to the high apple!

@onready var _giraffe_art: Control = $GiraffeArt
@onready var _head_prop: DraggableProp = $GiraffeHead
@onready var _apple_prop: DraggableProp = $AppleProp
@onready var _stool_prop: DraggableProp = $StoolProp

var _sc: float = 1.0
var _org: Vector2 = Vector2.ZERO
var _neck_base: Vector2 = Vector2.ZERO
var _head_rest_pos: Vector2 = Vector2.ZERO


func _ready() -> void:
	_giraffe_art.draw.connect(_draw_scene)

	_apple_prop.set_texture_path("res://assets/puzzles/food_drinks/apple.png")
	_apple_prop.draggable = false
	_apple_prop.show_visual_backdrop = false
	_apple_prop.tapped.connect(func(_p): notify_wrong("The branch is way up high! Help the giraffe reach it."))

	_stool_prop.set_texture_path("res://assets/puzzles/furniture/step_stool.png")
	_stool_prop.dropped.connect(func(_p, _g): notify_wrong("Even standing on the stool isn't tall enough!"))

	_head_prop.set_texture_path("res://assets/puzzles/animals/giraffe_head.png")
	_head_prop.show_visual_backdrop = false
	_head_prop.clamp_to_parent = false
	_head_prop.dragged.connect(_on_head_dragged)
	_head_prop.dropped.connect(_on_head_dropped)
	_head_prop.tapped.connect(func(_p): notify_wrong("Try stretching the giraffe's neck upward!"))

	resized.connect(_relayout)
	_relayout()


func _relayout() -> void:
	if size.x < 40.0 or size.y < 40.0:
		return
	var r := PuzzleInteractionController.compute_uniform_stage_rect(size, Vector2(1000.0, 1400.0), 12.0)
	_sc = r.size.x / 1000.0
	_org = r.position

	_apple_prop.size = Vector2(175.0, 175.0) * _sc
	_apple_prop.position = _org + Vector2(655.0, 225.0) * _sc

	_stool_prop.size = Vector2(240.0, 200.0) * _sc
	_stool_prop.position = _org + Vector2(695.0, 1020.0) * _sc

	_neck_base = _org + Vector2(465.0, 910.0) * _sc
	_head_prop.size = Vector2(220.0, 200.0) * _sc
	_head_rest_pos = _org + Vector2(365.0, 620.0) * _sc
	if not is_solved:
		_head_prop.position = _head_rest_pos

	_giraffe_art.queue_redraw()


func _on_head_dragged(_prop: DraggableProp, global_center: Vector2) -> void:
	_giraffe_art.queue_redraw()
	if is_solved:
		return
	var apple_center := _apple_prop.global_position + _apple_prop.size * 0.5
	if global_center.distance_to(apple_center) <= 135.0 * _sc:
		_apple_prop.visible = false
		AudioManager.play_sfx("pop")
		InteractionFeedback.spawn_burst(self, apple_center - global_position)
		mark_solved()


func _on_head_dropped(_prop: DraggableProp, _global_center: Vector2) -> void:
	if is_solved:
		return
	var tw := create_tween()
	tw.tween_property(_head_prop, "position", _head_rest_pos, 0.25).set_trans(Tween.TRANS_BACK)
	tw.tween_callback(func(): _giraffe_art.queue_redraw())


func _process(_delta: float) -> void:
	if _head_prop._dragging:
		_giraffe_art.queue_redraw()


func _draw_scene() -> void:
	var outline := Color(0.18, 0.09, 0.05)

	# Ground patch
	var gr := PackedVector2Array()
	for i in range(28):
		var a := float(i) * TAU / 28.0
		gr.append(_org + Vector2(500.0 + cos(a) * 440.0, 1215.0 + sin(a) * 44.0) * _sc)
	_giraffe_art.draw_colored_polygon(gr, Color(0.76, 0.90, 0.62, 0.72))

	# High tree trunk & leafy branch on right side
	var trunk := PackedVector2Array([
		_org + Vector2(840.0, 1210.0) * _sc,
		_org + Vector2(930.0, 1210.0) * _sc,
		_org + Vector2(915.0, 190.0) * _sc,
		_org + Vector2(835.0, 190.0) * _sc,
	])
	_giraffe_art.draw_colored_polygon(trunk, Color(0.64, 0.42, 0.22))
	_giraffe_art.draw_polyline(trunk + PackedVector2Array([trunk[0]]), outline, 6.0 * _sc, true)

	# Branch stretching leftward for the apple
	var branch := PackedVector2Array([
		_org + Vector2(860.0, 235.0) * _sc,
		_org + Vector2(675.0, 210.0) * _sc,
		_org + Vector2(685.0, 175.0) * _sc,
		_org + Vector2(870.0, 185.0) * _sc,
	])
	_giraffe_art.draw_colored_polygon(branch, Color(0.64, 0.42, 0.22))
	_giraffe_art.draw_polyline(branch + PackedVector2Array([branch[0]]), outline, 5.5 * _sc, true)

	# Canopy puffs
	for cx_off in [750.0, 865.0, 680.0, 800.0]:
		var cy_off := 115.0 if cx_off < 820.0 else 135.0
		var cc := _org + Vector2(cx_off, cy_off) * _sc
		_giraffe_art.draw_circle(cc, 96.0 * _sc, Color(0.32, 0.76, 0.38))
		_giraffe_art.draw_arc(cc, 96.0 * _sc, 0, TAU, 24, outline, 6.0 * _sc)

	# Giraffe standing body + tail + 4 legs
	var body_c := _org + Vector2(360.0, 965.0) * _sc
	# Legs
	for lx in [260.0, 318.0, 415.0, 472.0]:
		var lr := Rect2(_org + Vector2(lx, 1020.0) * _sc, Vector2(36.0, 185.0) * _sc)
		_giraffe_art.draw_rect(lr, Color(0.98, 0.76, 0.28))
		_giraffe_art.draw_rect(lr, outline, false, 5.5 * _sc)
	# Oval spotted body
	var bp := PackedVector2Array()
	for i in range(24):
		var a := float(i) * TAU / 24.0
		bp.append(body_c + Vector2(cos(a) * 145.0, sin(a) * 95.0) * _sc)
	_giraffe_art.draw_colored_polygon(bp, Color(0.99, 0.80, 0.30))
	_giraffe_art.draw_polyline(bp + PackedVector2Array([bp[0]]), outline, 6.5 * _sc, true)
	for sx, sy, sr in [[-55.0, -10.0, 24.0], [20.0, 18.0, 28.0], [-10.0, -35.0, 18.0]]:
		_giraffe_art.draw_circle(body_c + Vector2(sx, sy) * _sc, sr * _sc, Color(0.68, 0.40, 0.14))

	# Live stretching spotted neck connecting _neck_base -> head center!
	var head_c := _head_prop.position + Vector2(_head_prop.size.x * 0.45, _head_prop.size.y * 0.62)
	var dir := (head_c - _neck_base).normalized()
	if dir.length_squared() < 0.01:
		dir = Vector2.UP
	var perp := Vector2(-dir.y, dir.x)
	var neck_pts := PackedVector2Array([
		_neck_base - perp * 38.0 * _sc,
		_neck_base + perp * 38.0 * _sc,
		head_c + perp * 26.0 * _sc,
		head_c - perp * 26.0 * _sc,
	])
	_giraffe_art.draw_colored_polygon(neck_pts, Color(0.99, 0.80, 0.30))
	_giraffe_art.draw_line(neck_pts[0], neck_pts[3], outline, 6.5 * _sc, true)
	_giraffe_art.draw_line(neck_pts[1], neck_pts[2], outline, 6.5 * _sc, true)

	# Draw spots dynamically along the stretched neck!
	var neck_len := _neck_base.distance_to(head_c)
	var steps := maxi(2, int(neck_len / (64.0 * _sc)))
	for k in range(1, steps):
		var t := float(k) / float(steps)
		var pt := _neck_base.lerp(head_c, t) + perp * (10.0 if k % 2 == 0 else -10.0) * _sc
		_giraffe_art.draw_circle(pt, 16.0 * _sc, Color(0.68, 0.40, 0.14))
