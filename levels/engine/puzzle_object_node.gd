class_name PuzzleObjectNode
extends Control
## Interactive cartoon puzzle object with drag, tap, hold, cycle, rotate, connect, lens reveal, and memory visuals.

signal tapped(obj: PuzzleObjectNode)
signal held_completed(obj: PuzzleObjectNode)
signal state_changed(obj: PuzzleObjectNode, new_state: String)
signal drag_started(obj: PuzzleObjectNode)
signal dragged(obj: PuzzleObjectNode, global_center: Vector2)
signal dropped(obj: PuzzleObjectNode, global_center: Vector2)
signal rotated(obj: PuzzleObjectNode, angle_deg: float)
signal connect_started(obj: PuzzleObjectNode, global_center: Vector2)
signal connect_updated(obj: PuzzleObjectNode, global_pos: Vector2)
signal connect_ended(obj: PuzzleObjectNode, global_pos: Vector2)

var data: PuzzleObjectData
var state: String = "default"
var current_rotation_deg: float = 0.0
var is_revealed: bool = true
var lens_revealed: bool = false
var memory_masked: bool = false
var memory_flash_active: bool = false
var home_position: Vector2 = Vector2.ZERO
var current_slot_id: String = ""

var _base_z: int = 0
var _dragging: bool = false
var _connecting: bool = false
var _holding: bool = false
var _hold_elapsed: float = 0.0
var _hold_fired: bool = false
var _hovered: bool = false
var _press_pos: Vector2 = Vector2.ZERO
var _drag_offset: Vector2 = Vector2.ZERO
var _moved: bool = false
var _custom_texture: Texture2D = null
var _pulse_time: float = 0.0
var _sequence_badge: int = 0


func setup(obj_data: PuzzleObjectData, pos: Vector2, sz: Vector2) -> void:
	data = obj_data
	state = obj_data.initial_state
	current_rotation_deg = obj_data.initial_rotation_deg
	is_revealed = not obj_data.is_hidden
	lens_revealed = false
	memory_masked = false
	memory_flash_active = false
	visible = is_revealed

	position = pos
	home_position = pos
	size = sz
	custom_minimum_size = sz
	pivot_offset = sz * 0.5
	rotation_degrees = current_rotation_deg
	z_index = obj_data.z_order
	_base_z = obj_data.z_order
	mouse_filter = Control.MOUSE_FILTER_STOP

	if not obj_data.texture_path.is_empty() and ResourceLoader.exists(obj_data.texture_path):
		_custom_texture = load(obj_data.texture_path) as Texture2D

	if not resized.is_connected(_on_resized):
		resized.connect(_on_resized)
	if not mouse_entered.is_connected(_on_mouse_entered):
		mouse_entered.connect(_on_mouse_entered)
	if not mouse_exited.is_connected(_on_mouse_exited):
		mouse_exited.connect(_on_mouse_exited)
	queue_redraw()


func _on_resized() -> void:
	pivot_offset = size * 0.5


func _on_mouse_entered() -> void:
	_hovered = true
	queue_redraw()


func _on_mouse_exited() -> void:
	_hovered = false
	queue_redraw()


func update_stage_layout(new_pos: Vector2, new_sz: Vector2, at_home: bool = true) -> void:
	var was_home := at_home or position.distance_to(home_position) < 2.0
	home_position = new_pos
	size = new_sz
	custom_minimum_size = new_sz
	pivot_offset = new_sz * 0.5
	if was_home and not _dragging:
		position = new_pos
	queue_redraw()


func cancel_interaction() -> void:
	if _dragging:
		_dragging = false
		DragFeedback.end_drag(self, _base_z)
		if current_slot_id.is_empty():
			snap_back_home()
	if _connecting:
		_connecting = false
		DragFeedback.end_drag(self, _base_z)
	if _holding:
		_holding = false
		_hold_elapsed = 0.0
		DragFeedback.release_up(self)
	_hovered = false
	queue_redraw()


func _process(delta: float) -> void:
	_pulse_time += delta
	if GameManager.is_modal_open():
		if _dragging or _connecting or _holding:
			cancel_interaction()
		return
	if _holding and data != null and data.hold_duration > 0.0 and not _hold_fired:
		_hold_elapsed += delta
		queue_redraw()
		if _hold_elapsed >= data.hold_duration:
			_hold_fired = true
			_holding = false
			play_pop()
			AudioManager.play_sfx("pop")
			held_completed.emit(self)
	elif state in ["lit", "on", "glowing", "awake", "warm", "bloomed", "green", "wired", "heated"] or _hovered or _dragging or memory_flash_active or lens_revealed:
		queue_redraw()


func set_state(new_state: String) -> void:
	if state == new_state:
		return
	state = new_state
	play_pop()
	state_changed.emit(self, new_state)
	queue_redraw()


func set_revealed(revealed: bool) -> void:
	if is_revealed == revealed:
		return
	is_revealed = revealed
	visible = revealed
	if revealed:
		scale = Vector2(0.4, 0.4)
		modulate.a = 0.0
		var tw := create_tween().set_parallel(true)
		tw.tween_property(self, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(self, "modulate:a", 1.0, 0.20)
		AudioManager.play_sfx("pop")
	queue_redraw()


func set_lens_revealed(val: bool) -> void:
	if lens_revealed != val:
		lens_revealed = val
		if val:
			AudioManager.play_sfx("tap")
		queue_redraw()


func set_memory_masked(masked: bool) -> void:
	memory_masked = masked
	queue_redraw()


func set_memory_flash(flashing: bool) -> void:
	memory_flash_active = flashing
	if flashing:
		play_pop()
		AudioManager.play_sfx("coin")
	queue_redraw()


func set_sequence_badge(order_num: int) -> void:
	_sequence_badge = order_num
	queue_redraw()


func get_global_center() -> Vector2:
	return global_position + size * 0.5


func snap_back_home() -> void:
	var tw := create_tween()
	tw.tween_property(self, "position", home_position, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func play_pop() -> void:
	pivot_offset = size * 0.5
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(1.12, 0.90), 0.08).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "scale", Vector2(0.95, 1.05), 0.09).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "scale", Vector2.ONE, 0.11).set_trans(Tween.TRANS_BACK)


func play_wrong_shake() -> void:
	var base_x := position.x
	var tw := create_tween()
	tw.tween_property(self, "position:x", base_x - 10.0, 0.05)
	tw.tween_property(self, "position:x", base_x + 10.0, 0.05)
	tw.tween_property(self, "position:x", base_x - 6.0, 0.05)
	tw.tween_property(self, "position:x", base_x, 0.05)


func _has_point(point: Vector2) -> bool:
	if not is_revealed:
		return false
	if not _is_object_interactive():
		return Rect2(Vector2.ZERO, size).has_point(point)
	return PuzzleInteractionController.has_expanded_touch_point(self, point)


func _is_object_interactive() -> bool:
	if data == null:
		return false
	return data.can_tap or data.can_drag or data.can_rotate or data.is_connectable or data.hold_duration > 0.0 or not data.cycle_states.is_empty()


func _gui_input(event: InputEvent) -> void:
	if not is_revealed or GameManager.is_modal_open():
		return

	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			_press_pos = mb.global_position
			_moved = false
			if data.hold_duration > 0.0:
				_holding = true
				_hold_elapsed = 0.0
				_hold_fired = false
				DragFeedback.press_down(self)
			elif data.is_connectable and not data.can_drag:
				_connecting = true
				connect_started.emit(self, get_global_center())
				DragFeedback.begin_drag(self)
			elif data.can_drag:
				_dragging = true
				_drag_offset = global_position - mb.global_position
				drag_started.emit(self)
				DragFeedback.begin_drag(self)
			elif data.can_tap or data.can_rotate or not data.cycle_states.is_empty():
				DragFeedback.press_down(self)
			accept_event()
		else:
			if _holding:
				_holding = false
				DragFeedback.release_up(self)
				if not _hold_fired and data.can_tap:
					_handle_tap()
				_hold_elapsed = 0.0
				queue_redraw()
			elif _connecting:
				_connecting = false
				DragFeedback.end_drag(self, _base_z)
				if _moved:
					connect_ended.emit(self, mb.global_position)
				else:
					connect_ended.emit(self, Vector2(-99999, -99999))
					_handle_tap()
			elif _dragging:
				_dragging = false
				DragFeedback.end_drag(self, _base_z)
				if _moved:
					dropped.emit(self, get_global_center())
				else:
					_handle_tap()
			else:
				DragFeedback.release_up(self)
				_handle_tap()
			accept_event()

	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _connecting:
			if mm.global_position.distance_to(_press_pos) > PuzzleInteractionController.DRAG_THRESHOLD:
				_moved = true
			connect_updated.emit(self, mm.global_position)
			accept_event()
		elif _dragging:
			if mm.global_position.distance_to(_press_pos) > PuzzleInteractionController.DRAG_THRESHOLD:
				_moved = true
			var desired := mm.global_position + _drag_offset
			if data != null and data.allow_offstage_drag:
				global_position = PuzzleInteractionController.clamp_to_viewport_bounds(self, desired)
			else:
				global_position = PuzzleInteractionController.clamp_to_parent_bounds(self, desired)
			dragged.emit(self, get_global_center())
			accept_event()


func _handle_tap() -> void:
	if not data.cycle_states.is_empty():
		var idx := data.cycle_states.find(state)
		var next_idx := (idx + 1) % data.cycle_states.size()
		AudioManager.play_tap()
		set_state(data.cycle_states[next_idx])

	if data.can_rotate:
		current_rotation_deg = fmod(current_rotation_deg + data.rotation_step_deg, 360.0)
		if current_rotation_deg < 0.0:
			current_rotation_deg += 360.0
		pivot_offset = size * 0.5
		var tw := create_tween()
		tw.tween_property(self, "rotation_degrees", current_rotation_deg, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		AudioManager.play_tap()
		rotated.emit(self, current_rotation_deg)

	if data.can_tap:
		tapped.emit(self)


func _animate_lift(lifted: bool) -> void:
	pivot_offset = size * 0.5
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(1.09, 1.09) if lifted else Vector2.ONE, 0.10).set_trans(Tween.TRANS_SINE)


func _animate_press(down: bool) -> void:
	pivot_offset = size * 0.5
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(0.93, 0.91) if down else Vector2.ONE, 0.08).set_trans(Tween.TRANS_SINE)


func _draw() -> void:
	if data == null:
		return

	var s := size
	var c := s * 0.5
	var outline := Color(0.24, 0.13, 0.08, 1.0)
	var active_lit := state in ["lit", "on", "glowing", "awake", "warm", "bloomed", "green", "wired", "heated", "purple", "filled"] or memory_flash_active

	InteractiveObjectVisual.draw_backdrop(self, s, _is_object_interactive(), _hovered, _dragging or _connecting, active_lit, _pulse_time)

	if memory_masked and not memory_flash_active:
		_draw_memory_card_back(s, c, outline)
	elif _custom_texture != null:
		_draw_texture_aspect_fit(_custom_texture, s, Color.WHITE)
		_draw_dynamic_overlays(s, c, outline, active_lit)
	else:
		var lib_tex := PuzzleAssetLibrary.get_texture(data, state, lens_revealed, active_lit)
		if lib_tex != null:
			var mod_col := PuzzleAssetLibrary.get_draw_modulation(data, active_lit)
			_draw_texture_aspect_fit(lib_tex, s, mod_col)
			_draw_dynamic_overlays(s, c, outline, active_lit)
		else:
			_draw_cartoon_visual(s, c, outline, active_lit)

	# Hold progress ring
	if _holding and data.hold_duration > 0.0:
		var ratio := clampf(_hold_elapsed / data.hold_duration, 0.0, 1.0)
		draw_arc(c, minf(s.x, s.y) * 0.48, -PI * 0.5, -PI * 0.5 + TAU * ratio, 28, Color(0.28, 0.88, 0.36), 8.0)

	# Lens / Flashlight hover reveal overlay
	if not data.reveal_on_hover_tool_id.is_empty():
		if lens_revealed:
			var pw := maxf(120.0, s.x * 0.56)
			var ph := maxf(88.0, s.y * 0.50)
			var fsz := int(clampf(s.y * 0.34, 34.0, 72.0))
			var pill_sb := StyleBoxFlat.new()
			pill_sb.bg_color = Color(0.99, 0.96, 0.72, 0.96)
			pill_sb.border_color = outline
			pill_sb.set_border_width_all(4)
			pill_sb.set_corner_radius_all(26)
			var pill := Rect2(c.x - pw * 0.5, c.y - ph * 0.5, pw, ph)
			draw_style_box(pill_sb, pill)
			if not data.hover_reveal_text.is_empty():
				draw_string(MindTrapTheme.get_bold_font(), Vector2(c.x - pw * 0.45, c.y + float(fsz) * 0.35), data.hover_reveal_text, HORIZONTAL_ALIGNMENT_CENTER, pw * 0.90, fsz, Color(0.28, 0.12, 0.48))
		elif data.visual_type == "bug_twig":
			pass # Looks like a normal twig until magnified!

	# Connectable port indicator
	if data.is_connectable:
		var port_col := Color(0.32, 0.88, 0.42) if active_lit else Color(1.0, 0.84, 0.22)
		draw_circle(Vector2(c.x, s.y - 10), 10.0, port_col)
		draw_arc(Vector2(c.x, s.y - 10), 10.0, 0, TAU, 16, outline, 3.0)

	# Sequence badge
	if _sequence_badge > 0:
		var bp := Vector2(s.x - 18, 18)
		draw_circle(bp, 16.0, Color(0.24, 0.78, 0.34))
		draw_arc(bp, 16.0, 0, TAU, 16, Color.WHITE, 3.0)
		draw_string(MindTrapTheme.get_bold_font(), bp + Vector2(-10, 7), str(_sequence_badge), HORIZONTAL_ALIGNMENT_CENTER, 20, 20, Color.WHITE)


func _draw_memory_card_back(s: Vector2, c: Vector2, outline: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.32, 0.24, 0.44)
	sb.border_color = outline
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(22)
	draw_style_box(sb, Rect2(10, 10, s.x - 20, s.y - 20))
	draw_string(MindTrapTheme.get_bold_font(), c + Vector2(-14, 14), "?", HORIZONTAL_ALIGNMENT_CENTER, 28, 42, Color(1.0, 0.86, 0.34))


func _draw_texture_aspect_fit(tex: Texture2D, target_size: Vector2, modulate_col: Color) -> void:
	var ts := tex.get_size()
	if ts.x <= 0.0 or ts.y <= 0.0:
		return
	var scale_f := minf(target_size.x / ts.x, target_size.y / ts.y)
	var draw_sz := ts * scale_f
	var offset := (target_size - draw_sz) * 0.5
	draw_texture_rect(tex, Rect2(offset, draw_sz), false, modulate_col)


func _draw_dynamic_overlays(s: Vector2, c: Vector2, outline: Color, _active_lit: bool) -> void:
	var font := MindTrapTheme.get_bold_font()
	var lbl := data.custom_label
	match data.visual_type:
		"shell":
			var pearl_cnt := int(lbl) if lbl.is_valid_int() else 4
			var rad := minf(s.x, s.y) * 0.30
			for i in range(pearl_cnt):
				var ang: float = -PI * 0.82 + float(i) / float(maxi(1, pearl_cnt - 1)) * (PI * 0.64)
				var pp := c + Vector2(cos(ang), sin(ang)) * rad + Vector2(0, 16)
				draw_circle(pp, 7.5, Color(1.0, 0.99, 0.96))
				draw_arc(pp, 7.5, 0, TAU, 14, outline, 2.5)
		"palette":
			if state in ["blue", "yellow", "green", "purple"]:
				var pcol := Color(0.24, 0.56, 0.96)
				if state == "yellow":
					pcol = Color(0.98, 0.86, 0.22)
				elif state == "green":
					pcol = Color(0.28, 0.82, 0.38)
				elif state == "purple":
					pcol = Color(0.68, 0.34, 0.88)
				draw_circle(c + Vector2(6, 10), minf(s.x, s.y) * 0.16, pcol)
		"gem_dial":
			var gcol := Color(0.28, 0.82, 0.38)
			if state == "Red":
				gcol = Color(0.92, 0.26, 0.30)
			elif state == "Blue":
				gcol = Color(0.28, 0.58, 0.96)
			elif state == "Gold":
				gcol = Color(1.0, 0.82, 0.22)
			var g_r := minf(s.x, s.y) * 0.22
			var g_pts := PackedVector2Array([c + Vector2(0, -g_r), c + Vector2(g_r * 0.85, 0), c + Vector2(0, g_r), c + Vector2(-g_r * 0.85, 0)])
			draw_colored_polygon(g_pts, gcol)
			draw_polyline(g_pts + PackedVector2Array([g_pts[0]]), outline, 3.5, true)
			draw_string(font, c + Vector2(-36, 10), state, HORIZONTAL_ALIGNMENT_CENTER, 72, 22, Color.WHITE)
		"dial":
			var d_sz := int(clampf(s.y * 0.44, 34.0, 56.0))
			draw_string(font, Vector2(s.x * 0.06, c.y + float(d_sz) * 0.35), state, HORIZONTAL_ALIGNMENT_CENTER, s.x * 0.88, d_sz, Color(0.18, 0.09, 0.05))
		"book", "diary":
			if not lbl.is_empty():
				draw_string(font, Vector2(s.x * 0.08, c.y - 6), lbl, HORIZONTAL_ALIGNMENT_CENTER, s.x * 0.84, 26, outline)
		"paint_tube":
			pass
		"salt_jar", "flask":
			if not lbl.is_empty():
				draw_string(font, Vector2(s.x * 0.08, c.y + 18), lbl, HORIZONTAL_ALIGNMENT_CENTER, s.x * 0.84, 24, outline)
		"domino":
			if not lbl.is_empty():
				draw_string(font, Vector2(s.x * 0.08, c.y - 12), lbl, HORIZONTAL_ALIGNMENT_CENTER, s.x * 0.84, 34, outline)
		"buoy", "lighthouse":
			if not lbl.is_empty():
				draw_string(font, Vector2(s.x * 0.06, c.y + 24), lbl, HORIZONTAL_ALIGNMENT_CENTER, s.x * 0.88, 25, outline)
		"snooze_btn", "open_btn":
			if not lbl.is_empty():
				draw_string(font, Vector2(s.x * 0.06, c.y + 8), lbl, HORIZONTAL_ALIGNMENT_CENTER, s.x * 0.88, 26, Color.WHITE)
		"lamp_tile":
			if not lbl.is_empty():
				draw_string(font, Vector2(s.x * 0.08, c.y + 10), lbl, HORIZONTAL_ALIGNMENT_CENTER, s.x * 0.84, 26, Color.WHITE if state != "on" else outline)
		"seal_plate":
			if not lbl.is_empty():
				draw_string(font, Vector2(s.x * 0.06, c.y + 10), lbl, HORIZONTAL_ALIGNMENT_CENTER, s.x * 0.88, 24, outline)
		"star_node":
			if not lbl.is_empty():
				draw_string(font, Vector2(s.x * 0.08, c.y + 10), lbl, HORIZONTAL_ALIGNMENT_CENTER, s.x * 0.84, 28, outline)
		"tile":
			if not lbl.is_empty():
				draw_string(font, Vector2(s.x * 0.06, c.y + 12), lbl, HORIZONTAL_ALIGNMENT_CENTER, s.x * 0.88, 32, outline)
		"map_clue", "receipt_note", "bookmark":
			if not lbl.is_empty():
				draw_string(font, Vector2(s.x * 0.06, c.y + 10), lbl, HORIZONTAL_ALIGNMENT_CENTER, s.x * 0.88, 28, outline)
		"coin":
			if not lbl.is_empty():
				draw_string(font, Vector2(s.x * 0.08, c.y + 12), lbl, HORIZONTAL_ALIGNMENT_CENTER, s.x * 0.84, 32, outline)


func _draw_cartoon_visual(s: Vector2, c: Vector2, outline: Color, active_lit: bool) -> void:
	var tint := data.color_tint
	var r := minf(s.x, s.y) * 0.38
	var font := MindTrapTheme.get_bold_font()
	var fill: Color
	var rect: Rect2
	var pts: PackedVector2Array

	match data.visual_type:
		"rune":
			fill = Color(0.98, 0.84, 0.28) if active_lit else tint
			draw_circle(c, r, fill)
			draw_arc(c, r, 0, TAU, 28, outline, 4.5)
			draw_circle(c, r * 0.68, fill.lightened(0.22))
			if not data.custom_label.is_empty():
				draw_string(font, c + Vector2(-18, 12), data.custom_label, HORIZONTAL_ALIGNMENT_CENTER, 36, 32, outline)
		"box", "cover_box":
			rect = Rect2(12, 12, s.x - 24, s.y - 24)
			draw_rect(rect, tint)
			draw_rect(rect, outline, false, 4.5)
			draw_line(Vector2(18, 28), Vector2(s.x - 18, 28), tint.darkened(0.22), 5.0)
			draw_line(Vector2(18, s.y - 28), Vector2(s.x - 18, s.y - 28), tint.darkened(0.22), 5.0)
		"crystal":
			pts = PackedVector2Array([Vector2(c.x, 10), Vector2(s.x - 16, c.y), Vector2(c.x, s.y - 10), Vector2(16, c.y)])
			draw_colored_polygon(pts, Color(0.42, 0.92, 1.0))
			draw_polyline(pts + PackedVector2Array([pts[0]]), outline, 4.0, true)
		"lantern":
			var body := Rect2(c.x - r * 0.72, c.y - r * 0.6, r * 1.44, r * 1.35)
			var glass_col := Color(1.0, 0.90, 0.32) if active_lit else Color(0.70, 0.76, 0.86)
			draw_rect(body, glass_col)
			draw_rect(body, outline, false, 4.5)
			draw_rect(Rect2(c.x - r * 0.85, c.y - r * 0.85, r * 1.7, 18), Color(0.45, 0.28, 0.16))
			draw_rect(Rect2(c.x - r * 0.85, c.y + r * 0.65, r * 1.7, 18), Color(0.45, 0.28, 0.16))
		"gear":
			for i in range(8):
				var ang_g := i * PI / 4.0
				draw_circle(c + Vector2(cos(ang_g), sin(ang_g)) * (r * 0.95), 14.0, tint)
			draw_circle(c, r * 0.82, tint)
			draw_arc(c, r * 0.82, 0, TAU, 28, outline, 4.0)
			draw_rect(Rect2(c.x - 8, c.y - r * 0.82, 16, r * 0.82), Color(1.0, 0.35, 0.28))
			draw_circle(c, r * 0.30, Color(0.28, 0.18, 0.14))
		"tile":
			rect = Rect2(10, 10, s.x - 20, s.y - 20)
			draw_rect(rect, tint)
			draw_rect(rect, outline, false, 4.5)
			if not data.custom_label.is_empty():
				draw_string(font, c + Vector2(-42, 12), data.custom_label, HORIZONTAL_ALIGNMENT_CENTER, 84, 30, outline)
		"battery":
			draw_rect(Rect2(16, c.y - 32, s.x - 36, 64), Color(0.98, 0.78, 0.18))
			draw_rect(Rect2(16, c.y - 32, s.x - 36, 64), outline, false, 4.5)
			draw_rect(Rect2(s.x - 20, c.y - 16, 12, 32), Color(0.78, 0.82, 0.88))
			draw_string(font, c + Vector2(-14, 12), "+", HORIZONTAL_ALIGNMENT_CENTER, 24, 34, outline)
		"switch", "power_switch":
			draw_rect(Rect2(16, 22, s.x - 32, s.y - 44), Color(0.54, 0.36, 0.22))
			draw_rect(Rect2(16, 22, s.x - 32, s.y - 44), outline, false, 4.5)
			var lever_end := Vector2(s.x - 24, 28) if active_lit else Vector2(24, 28)
			draw_line(c, lever_end, Color(0.28, 0.84, 0.36) if active_lit else Color(0.88, 0.24, 0.24), 12.0, true)
			draw_circle(lever_end, 12.0, Color(0.98, 0.86, 0.34))
		"bulb", "led":
			fill = tint if active_lit else Color(0.76, 0.80, 0.86)
			if active_lit and tint == Color(1.0, 0.82, 0.28):
				fill = Color(1.0, 0.94, 0.38)
			draw_circle(c + Vector2(0, -10), r * 0.82, fill)
			draw_arc(c + Vector2(0, -10), r * 0.82, 0, TAU, 24, outline, 4.5)
			draw_rect(Rect2(c.x - 18, c.y + r * 0.50, 36, 20), Color(0.55, 0.58, 0.65))
			draw_rect(Rect2(c.x - 18, c.y + r * 0.50, 36, 20), outline, false, 3.5)
		"mouse":
			draw_circle(c + Vector2(-22, -22), 18.0, Color(0.86, 0.66, 0.72))
			draw_circle(c + Vector2(22, -22), 18.0, Color(0.86, 0.66, 0.72))
			draw_circle(c, r * 0.75, Color(0.76, 0.78, 0.84))
			draw_arc(c, r * 0.75, 0, TAU, 24, outline, 4.0)
			draw_circle(c + Vector2(-12, -4), 5.0, outline)
			draw_circle(c + Vector2(12, -4), 5.0, outline)
			draw_circle(c + Vector2(0, 10), 6.0, Color(0.94, 0.45, 0.55))
		"cheese":
			pts = PackedVector2Array([Vector2(14, s.y - 20), Vector2(s.x - 14, s.y - 20), Vector2(s.x - 24, 24)])
			draw_colored_polygon(pts, Color(1.0, 0.82, 0.22))
			draw_polyline(pts + PackedVector2Array([pts[0]]), outline, 4.0, true)
			draw_circle(c + Vector2(8, 12), 8.0, Color(0.88, 0.62, 0.10))
		"cat":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-38, -14), c + Vector2(-28, -56), c + Vector2(-6, -28)]), tint)
			draw_colored_polygon(PackedVector2Array([c + Vector2(38, -14), c + Vector2(28, -56), c + Vector2(6, -28)]), tint)
			draw_circle(c, r * 0.82, tint)
			draw_arc(c, r * 0.82, 0, TAU, 24, outline, 4.0)
			draw_arc(c + Vector2(-14, -4), 8.0, 0.2, PI - 0.2, 8, outline, 3.5)
			draw_arc(c + Vector2(14, -4), 8.0, 0.2, PI - 0.2, 8, outline, 3.5)
		"milk_glass":
			var col := Color(1.0, 0.96, 0.82) if state == "warm" else Color(0.84, 0.94, 1.0)
			draw_rect(Rect2(24, 24, s.x - 48, s.y - 36), col)
			draw_rect(Rect2(24, 24, s.x - 48, s.y - 36), outline, false, 4.5)
			if state == "warm":
				draw_arc(Vector2(c.x - 12, 14), 10, PI * 0.8, PI * 1.8, 8, Color(1, 1, 1, 0.7), 3.0)
				draw_arc(Vector2(c.x + 12, 12), 10, PI * 0.8, PI * 1.8, 8, Color(1, 1, 1, 0.7), 3.0)
		"candle":
			draw_rect(Rect2(c.x - 24, c.y + 10, 48, 36), Color(0.96, 0.92, 0.84))
			draw_rect(Rect2(c.x - 24, c.y + 10, 48, 36), outline, false, 4.0)
			draw_circle(c + Vector2(0, -14), 22.0, Color(1.0, 0.56, 0.12))
			draw_circle(c + Vector2(0, -12), 12.0, Color(1.0, 0.90, 0.28))
		"ice_cube", "ice_block", "ice_pack":
			draw_rect(Rect2(14, 14, s.x - 28, s.y - 28), Color(0.68, 0.92, 1.0, 0.88))
			draw_rect(Rect2(14, 14, s.x - 28, s.y - 28), Color(0.32, 0.65, 0.88), false, 4.5)
			draw_line(Vector2(24, 26), Vector2(48, 48), Color.WHITE, 4.0)
			if data.visual_type == "ice_block" and state != "melted":
				draw_circle(c + Vector2(0, 6), 16.0, Color(0.92, 0.22, 0.28))
		"sprout":
			draw_rect(Rect2(c.x - 36, c.y + 10, 72, 46), Color(0.84, 0.44, 0.26))
			draw_rect(Rect2(c.x - 36, c.y + 10, 72, 46), outline, false, 4.0)
			draw_line(Vector2(c.x, c.y + 10), Vector2(c.x, c.y - 24), Color(0.24, 0.68, 0.28), 8.0)
			if state == "bloomed":
				for i in range(6):
					var ang_sp := i * TAU / 6.0
					draw_circle(Vector2(c.x, c.y - 34) + Vector2(cos(ang_sp), sin(ang_sp)) * 18.0, 12.0, Color(1.0, 0.45, 0.65))
				draw_circle(Vector2(c.x, c.y - 34), 12.0, Color(1.0, 0.86, 0.22))
			else:
				draw_circle(Vector2(c.x - 14, c.y - 16), 12.0, Color(0.45, 0.72, 0.34))
				draw_circle(Vector2(c.x + 14, c.y - 14), 10.0, Color(0.45, 0.72, 0.34))
		"watering_can", "kettle":
			draw_rect(Rect2(24, 34, s.x - 56, s.y - 54), tint)
			draw_rect(Rect2(24, 34, s.x - 56, s.y - 54), outline, false, 4.5)
			draw_line(Vector2(s.x - 32, 54), Vector2(s.x - 8, 30), tint, 12.0, true)
			draw_arc(Vector2(24, c.y), 18.0, PI * 0.5, PI * 1.5, 10, outline, 6.0)
			if state == "heated":
				draw_circle(c, 14.0, Color(1.0, 0.48, 0.16, 0.7))
		"firefly", "hornet":
			var body_col := Color(0.75, 1.0, 0.28) if data.visual_type == "firefly" else Color(0.95, 0.24, 0.22)
			draw_circle(c + Vector2(-14, -18), 16.0, Color(0.92, 0.98, 1.0, 0.75))
			draw_circle(c + Vector2(14, -18), 16.0, Color(0.92, 0.98, 1.0, 0.75))
			draw_circle(c, 24.0, body_col)
			draw_arc(c, 24.0, 0, TAU, 20, outline, 4.0)
			if data.visual_type == "hornet":
				draw_line(c + Vector2(-18, -4), c + Vector2(18, -4), outline, 6.0)
				draw_line(c + Vector2(-16, 8), c + Vector2(16, 8), outline, 6.0)
		"shell":
			draw_arc(c + Vector2(0, 14), r * 1.05, PI, TAU, 20, tint, r * 0.8)
			draw_circle(c + Vector2(0, 12), r * 0.95, tint)
			draw_arc(c + Vector2(0, 12), r * 0.95, 0, TAU, 24, outline, 4.0)
			var count := int(data.custom_label) if data.custom_label.is_valid_int() else 4
			for i in range(count):
				var ang := -PI * 0.85 + float(i) / float(maxi(1, count - 1)) * (PI * 0.70)
				var pp := c + Vector2(cos(ang), sin(ang)) * (r * 0.55) + Vector2(0, 10)
				draw_circle(pp, 7.0, Color(1.0, 0.98, 0.94))
				draw_arc(pp, 7.0, 0, TAU, 12, outline, 2.0)
		"palette":
			fill = Color(0.88, 0.82, 0.72)
			if state == "blue":
				fill = Color(0.24, 0.56, 0.96)
			elif state == "yellow":
				fill = Color(0.98, 0.86, 0.22)
			elif state == "green":
				fill = Color(0.28, 0.82, 0.38)
			elif state == "purple":
				fill = Color(0.68, 0.34, 0.88)
			draw_circle(c, r, Color(0.88, 0.74, 0.56))
			draw_arc(c, r, 0, TAU, 24, outline, 4.5)
			draw_circle(c, r * 0.62, fill)
		"paint_tube", "salt_jar", "flask":
			draw_rect(Rect2(c.x - 24, 24, 48, s.y - 38), tint)
			draw_rect(Rect2(c.x - 24, 24, 48, s.y - 38), outline, false, 4.0)
			draw_rect(Rect2(c.x - 14, 10, 28, 16), Color(0.45, 0.32, 0.24))
			if not data.custom_label.is_empty():
				draw_string(font, c + Vector2(-24, 10), data.custom_label, HORIZONTAL_ALIGNMENT_CENTER, 48, 22, Color.WHITE)
		"alarm_clock", "clock_face":
			draw_circle(c, r, tint)
			draw_arc(c, r, 0, TAU, 28, outline, 4.5)
			draw_circle(c, r * 0.82, Color(0.99, 0.96, 0.88))
			for h: int in [0, 3, 6, 9]:
				var ang_clk: float = float(h) * TAU / 12.0 - PI * 0.5
				draw_circle(c + Vector2(cos(ang_clk), sin(ang_clk)) * (r * 0.65), 4.0, outline)
		"clock_hand":
			draw_line(c, Vector2(c.x, 12), tint, 10.0, true)
			draw_circle(c, 10.0, outline)
		"snooze_btn", "open_btn":
			fill = Color(0.32, 0.82, 0.42) if active_lit else Color(0.94, 0.28, 0.30)
			draw_circle(c, r * 0.90, fill)
			draw_arc(c, r * 0.90, 0, TAU, 24, outline, 4.5)
			draw_string(font, c + Vector2(-36, 8), data.custom_label, HORIZONTAL_ALIGNMENT_CENTER, 72, 22, Color.WHITE)
		"pipe":
			draw_rect(Rect2(14, 10, s.x - 28, s.y - 20), tint)
			draw_rect(Rect2(14, 10, s.x - 28, s.y - 20), outline, false, 4.0)
		"magnifier", "uv_lamp":
			var lens_col := Color(0.65, 0.42, 0.98, 0.72) if data.visual_type == "uv_lamp" else Color(0.68, 0.92, 1.0, 0.75)
			draw_line(c, Vector2(s.x - 16, s.y - 14), Color(0.45, 0.25, 0.14), 14.0, true)
			draw_circle(c - Vector2(10, 10), r * 0.72, lens_col)
			draw_arc(c - Vector2(10, 10), r * 0.72, 0, TAU, 24, outline, 5.0)
		"dial", "gem_dial":
			draw_rect(Rect2(12, 12, s.x - 24, s.y - 24), Color(0.32, 0.20, 0.14))
			draw_rect(Rect2(12, 12, s.x - 24, s.y - 24), outline, false, 4.0)
			var inner_col := Color(0.98, 0.95, 0.88)
			if state == "Red":
				inner_col = Color(0.92, 0.26, 0.30)
			elif state == "Blue":
				inner_col = Color(0.28, 0.58, 0.96)
			elif state == "Gold":
				inner_col = Color(1.0, 0.82, 0.22)
			elif state == "Green":
				inner_col = Color(0.28, 0.82, 0.38)
			draw_rect(Rect2(22, 22, s.x - 44, s.y - 44), inner_col)
			draw_string(font, c + Vector2(-36, 12), state, HORIZONTAL_ALIGNMENT_CENTER, 72, 28, outline)
		"mirror":
			draw_rect(Rect2(14, c.y - 10, s.x - 28, 20), Color(0.65, 0.92, 1.0))
			draw_rect(Rect2(14, c.y - 10, s.x - 28, 20), outline, false, 4.0)
			draw_line(Vector2(18, c.y + 8), Vector2(s.x - 18, c.y + 8), Color(0.55, 0.35, 0.18), 7.0)
		"emitter", "prism", "star_node":
			draw_circle(c, r * 0.85, Color(1.0, 0.86, 0.26) if active_lit else tint)
			draw_arc(c, r * 0.85, 0, TAU, 24, outline, 4.0)
		"pattern_tile", "shape":
			var shape_kind := data.custom_label
			if shape_kind == "Triangle":
				pts = PackedVector2Array([Vector2(c.x, 16), Vector2(s.x - 16, s.y - 18), Vector2(16, s.y - 18)])
				draw_colored_polygon(pts, tint)
				draw_polyline(pts + PackedVector2Array([pts[0]]), outline, 4.0, true)
			elif shape_kind == "Crescent":
				draw_circle(c, r * 0.88, tint)
				draw_circle(c + Vector2(16, -8), r * 0.72, Color(0.18, 0.14, 0.24))
				draw_arc(c, r * 0.88, 0, TAU, 24, outline, 3.5)
			else:
				draw_rect(Rect2(16, 16, s.x - 32, s.y - 32), tint)
				draw_rect(Rect2(16, 16, s.x - 32, s.y - 32), outline, false, 4.0)
		"bug_twig":
			draw_line(Vector2(18, s.y - 24), Vector2(s.x - 18, 24), Color(0.45, 0.62, 0.28), 16.0, true)
			draw_circle(c, 22.0, Color(0.38, 0.68, 0.26))
			if lens_revealed:
				draw_circle(c + Vector2(-8, -6), 6.0, Color.WHITE)
				draw_circle(c + Vector2(8, -6), 6.0, Color.WHITE)
				draw_circle(c + Vector2(-8, -6), 3.0, outline)
				draw_circle(c + Vector2(8, -6), 3.0, outline)
		"beaker", "teacup":
			var liq := Color(0.84, 0.94, 1.0)
			if state == "salty":
				liq = Color(0.75, 0.88, 0.96)
			elif state == "stirred":
				liq = Color(0.68, 0.92, 0.98)
			elif state == "tea":
				liq = Color(0.68, 0.36, 0.14)
			elif state == "mint_tea":
				liq = Color(0.45, 0.72, 0.32)
			draw_rect(Rect2(20, 24, s.x - 40, s.y - 36), liq)
			draw_rect(Rect2(20, 24, s.x - 40, s.y - 36), outline, false, 4.5)
			if state == "stirred":
				draw_circle(c + Vector2(0, -18), 16.0, Color(0.98, 0.88, 0.68))
			elif data.visual_type == "beaker" and state == "default":
				draw_circle(c + Vector2(0, 26), 16.0, Color(0.98, 0.88, 0.68))
		"domino":
			draw_rect(Rect2(22, 12, s.x - 44, s.y - 24), Color(0.98, 0.96, 0.90))
			draw_rect(Rect2(22, 12, s.x - 44, s.y - 24), outline, false, 4.5)
			draw_line(Vector2(26, c.y), Vector2(s.x - 26, c.y), outline, 3.0)
			draw_string(font, c + Vector2(-16, -10), data.custom_label, HORIZONTAL_ALIGNMENT_CENTER, 32, 30, outline)
		"windmill":
			draw_rect(Rect2(c.x - 16, c.y, 32, s.y * 0.45), Color(0.65, 0.38, 0.20))
			for i in range(4):
				var ang_wm := i * PI * 0.5
				draw_line(c, c + Vector2(cos(ang_wm), sin(ang_wm)) * (r * 0.95), Color(0.98, 0.94, 0.84), 14.0, true)
			draw_circle(c, 12.0, Color(0.95, 0.42, 0.24))
		"ladybug":
			draw_circle(c, r * 0.82, Color(0.92, 0.22, 0.24))
			draw_arc(c, r * 0.82, 0, TAU, 24, outline, 4.0)
			draw_circle(c + Vector2(-12, -6), 6.0, outline)
			draw_circle(c + Vector2(12, 8), 6.0, outline)
			draw_circle(c + Vector2(10, -14), 6.0, outline)
		"daisy":
			for i in range(8):
				var ang_d := i * TAU / 8.0
				draw_circle(c + Vector2(cos(ang_d), sin(ang_d)) * (r * 0.58), 14.0, Color.WHITE)
			draw_circle(c, 18.0, Color(1.0, 0.82, 0.20))
		"puddle":
			draw_circle(c, r * 0.95, Color(0.45, 0.32, 0.22) if state != "bridged" else Color(0.42, 0.72, 0.28))
			draw_arc(c, r * 0.95, 0, TAU, 24, outline, 3.5)
		"oak_leaf":
			draw_circle(c, r * 0.85, Color(0.42, 0.74, 0.26))
			draw_arc(c, r * 0.85, 0, TAU, 20, outline, 4.0)
			draw_line(Vector2(18, c.y), Vector2(s.x - 18, c.y), Color(0.28, 0.48, 0.16), 4.0)
		"spoon":
			draw_line(Vector2(c.x, s.y - 14), Vector2(c.x, 38), Color(0.76, 0.78, 0.84), 10.0, true)
			draw_circle(Vector2(c.x, 28), 18.0, Color(0.84, 0.86, 0.92))
			draw_arc(Vector2(c.x, 28), 18.0, 0, TAU, 18, outline, 3.5)
		"shears", "scissors":
			draw_line(Vector2(20, s.y - 20), Vector2(s.x - 24, 24), Color(0.75, 0.78, 0.84), 10.0, true)
			draw_line(Vector2(s.x - 20, s.y - 20), Vector2(24, 24), Color(0.75, 0.78, 0.84), 10.0, true)
			draw_arc(Vector2(26, s.y - 24), 14.0, 0, TAU, 16, Color(0.90, 0.28, 0.28), 6.0)
			draw_arc(Vector2(s.x - 26, s.y - 24), 14.0, 0, TAU, 16, Color(0.90, 0.28, 0.28), 6.0)
		"arrow_sign":
			pts = PackedVector2Array([Vector2(c.x, 12), Vector2(s.x - 16, c.y), Vector2(c.x + 14, c.y), Vector2(c.x + 14, s.y - 14), Vector2(c.x - 14, s.y - 14), Vector2(c.x - 14, c.y), Vector2(16, c.y)])
			draw_colored_polygon(pts, Color(0.98, 0.78, 0.22))
			draw_polyline(pts + PackedVector2Array([pts[0]]), outline, 4.0, true)
		"frog_sketch":
			var fcol := Color(0.32, 0.82, 0.36) if state == "green" else Color(0.94, 0.90, 0.84)
			draw_rect(Rect2(14, 14, s.x - 28, s.y - 28), Color(0.98, 0.95, 0.88))
			draw_rect(Rect2(14, 14, s.x - 28, s.y - 28), outline, false, 4.0)
			draw_circle(c + Vector2(0, 10), 28.0, fcol)
			draw_circle(c + Vector2(-14, -14), 10.0, fcol)
			draw_circle(c + Vector2(14, -14), 10.0, fcol)
			draw_arc(c + Vector2(0, 12), 14.0, 0.2, PI - 0.2, 10, outline, 3.0)
		"mallet", "hammer":
			draw_line(Vector2(c.x, s.y - 14), Vector2(c.x, 38), Color(0.68, 0.42, 0.20), 12.0, true)
			draw_rect(Rect2(20, 18, s.x - 40, 32), Color(0.84, 0.32, 0.26) if data.visual_type == "mallet" else Color(0.55, 0.58, 0.64))
			draw_rect(Rect2(20, 18, s.x - 40, 32), outline, false, 4.0)
		"map_clue", "receipt_note", "bookmark":
			draw_rect(Rect2(14, 16, s.x - 28, s.y - 32), Color(0.97, 0.92, 0.80))
			draw_rect(Rect2(14, 16, s.x - 28, s.y - 32), outline, false, 4.0)
			if not data.custom_label.is_empty():
				draw_string(font, c + Vector2(-44, 10), data.custom_label, HORIZONTAL_ALIGNMENT_CENTER, 88, 28, outline)
		"bear":
			draw_circle(c + Vector2(-28, -28), 16.0, Color(0.68, 0.44, 0.24))
			draw_circle(c + Vector2(28, -28), 16.0, Color(0.68, 0.44, 0.24))
			draw_circle(c, r * 0.85, Color(0.74, 0.50, 0.28))
			draw_arc(c, r * 0.85, 0, TAU, 24, outline, 4.0)
			draw_circle(c + Vector2(0, 10), 16.0, Color(0.92, 0.78, 0.58))
			draw_circle(c + Vector2(-14, -8), 5.0, outline)
			draw_circle(c + Vector2(14, -8), 5.0, outline)
		"robot":
			draw_rect(Rect2(20, 20, s.x - 40, s.y - 40), Color(0.66, 0.74, 0.84))
			draw_rect(Rect2(20, 20, s.x - 40, s.y - 40), outline, false, 4.0)
			draw_circle(c + Vector2(-16, -6), 8.0, Color(0.32, 0.92, 1.0))
			draw_circle(c + Vector2(16, -6), 8.0, Color(0.32, 0.92, 1.0))
		"gnome":
			draw_colored_polygon(PackedVector2Array([Vector2(c.x, 12), Vector2(s.x - 20, c.y), Vector2(20, c.y)]), Color(0.88, 0.24, 0.24))
			draw_circle(c + Vector2(0, 18), 26.0, Color(0.98, 0.82, 0.68))
			draw_arc(c + Vector2(0, 18), 26.0, 0, TAU, 20, outline, 3.5)
		"napkin", "tarp":
			draw_rect(Rect2(12, 18, s.x - 24, s.y - 36), tint)
			draw_rect(Rect2(12, 18, s.x - 24, s.y - 36), outline, false, 4.0)
		"crumbs":
			for off: Vector2 in [Vector2(-16, -8), Vector2(12, 6), Vector2(-6, 16), Vector2(20, -12), Vector2(0, -2)]:
				draw_circle(c + off, 7.0, Color(0.38, 0.20, 0.10))
		"fuse", "resistor":
			draw_rect(Rect2(16, c.y - 18, s.x - 32, 36), tint)
			draw_rect(Rect2(16, c.y - 18, s.x - 32, 36), outline, false, 4.0)
			if data.visual_type == "fuse":
				draw_line(Vector2(26, c.y), Vector2(c.x - 10, c.y - 8), Color(0.95, 0.24, 0.22), 4.0)
				draw_line(Vector2(c.x + 10, c.y + 8), Vector2(s.x - 26, c.y), Color(0.95, 0.24, 0.22), 4.0)
			else:
				draw_line(Vector2(c.x - 18, c.y - 14), Vector2(c.x - 18, c.y + 14), Color(0.28, 0.74, 0.34), 6.0)
				draw_line(Vector2(c.x + 18, c.y - 14), Vector2(c.x + 18, c.y + 14), Color(0.98, 0.78, 0.20), 6.0)
		"book", "diary":
			draw_rect(Rect2(16, 14, s.x - 32, s.y - 28), tint)
			draw_rect(Rect2(16, 14, s.x - 32, s.y - 28), outline, false, 4.5)
			draw_rect(Rect2(16, 14, 18, s.y - 28), tint.darkened(0.24))
			if not data.custom_label.is_empty():
				draw_string(font, c + Vector2(-36, 10), data.custom_label, HORIZONTAL_ALIGNMENT_CENTER, 72, 24, Color.WHITE)
		"mug", "cup":
			draw_arc(Vector2(s.x - 18, c.y), 14.0, -PI * 0.5, PI * 0.5, 10, tint, 7.0)
			draw_rect(Rect2(20, 22, s.x - 42, s.y - 36), tint)
			draw_rect(Rect2(20, 22, s.x - 42, s.y - 36), outline, false, 4.0)
		"buoy", "lighthouse":
			draw_rect(Rect2(c.x - 26, 20, 52, s.y - 36), Color(0.98, 0.96, 0.92))
			draw_rect(Rect2(c.x - 26, 48, 52, 22), Color(0.90, 0.24, 0.24))
			draw_rect(Rect2(c.x - 26, 20, 52, s.y - 36), outline, false, 4.0)
			if not data.custom_label.is_empty():
				draw_string(font, c + Vector2(-32, 34), data.custom_label, HORIZONTAL_ALIGNMENT_CENTER, 64, 22, outline)
		"rock", "asteroid":
			pts = PackedVector2Array([Vector2(22, c.y), Vector2(c.x - 16, 20), Vector2(s.x - 24, 28), Vector2(s.x - 16, s.y - 26), Vector2(30, s.y - 20)])
			draw_colored_polygon(pts, Color(0.48, 0.46, 0.52))
			draw_polyline(pts + PackedVector2Array([pts[0]]), outline, 4.0, true)
		"burner_knob":
			draw_circle(c, r * 0.85, Color(0.88, 0.34, 0.24) if active_lit else Color(0.42, 0.44, 0.50))
			draw_arc(c, r * 0.85, 0, TAU, 24, outline, 4.0)
			draw_line(c, c + (Vector2(22, -22) if active_lit else Vector2(0, -28)), Color.WHITE, 6.0, true)
		"fan":
			draw_circle(c, r * 0.85, Color(0.72, 0.88, 0.98))
			draw_arc(c, r * 0.85, 0, TAU, 24, outline, 4.0)
			draw_line(c + Vector2(-24, 0), c + Vector2(24, 0), outline, 8.0, true)
			draw_line(c + Vector2(0, -24), c + Vector2(0, 24), outline, 8.0, true)
		"bell":
			draw_circle(c, r * 0.78, Color(0.98, 0.78, 0.22))
			draw_arc(c, r * 0.78, 0, TAU, 24, outline, 4.0)
			draw_circle(c + Vector2(0, -r * 0.78), 8.0, Color(0.98, 0.88, 0.45))
		"safe", "puzzle_box":
			draw_rect(Rect2(14, 14, s.x - 28, s.y - 28), tint)
			draw_rect(Rect2(14, 14, s.x - 28, s.y - 28), outline, false, 5.0)
			draw_circle(c, 26.0, Color(0.98, 0.80, 0.24))
			draw_arc(c, 26.0, 0, TAU, 20, outline, 3.5)
		"key":
			draw_circle(Vector2(30, c.y), 18.0, Color(1.0, 0.82, 0.18))
			draw_arc(Vector2(30, c.y), 18.0, 0, TAU, 18, outline, 4.0)
			draw_rect(Rect2(46, c.y - 6, s.x - 62, 12), Color(1.0, 0.82, 0.18))
			draw_rect(Rect2(s.x - 32, c.y + 4, 10, 14), Color(1.0, 0.82, 0.18))
		"valve", "crank", "vault_handle":
			draw_circle(c, r * 0.85, tint)
			draw_arc(c, r * 0.85, 0, TAU, 24, outline, 4.0)
			draw_line(c, c + Vector2(0, -r * 0.85), Color.WHITE, 10.0, true)
		"toolbox":
			draw_rect(Rect2(14, 30, s.x - 28, s.y - 44), Color(0.84, 0.26, 0.26))
			draw_rect(Rect2(14, 30, s.x - 28, s.y - 44), outline, false, 4.5)
			draw_arc(Vector2(c.x, 30), 22.0, PI, TAU, 12, outline, 6.0)
		"meteor", "black_hole":
			var mcol := Color(0.14, 0.08, 0.22) if data.visual_type == "black_hole" else Color(0.96, 0.36, 0.22)
			draw_circle(c, r * 0.85, mcol)
			draw_arc(c, r * 0.85, 0, TAU, 24, Color(0.84, 0.45, 1.0) if data.visual_type == "black_hole" else Color(1.0, 0.82, 0.22), 5.0)
		"tidepool":
			draw_circle(c, r * 1.05, Color(0.22, 0.68, 0.88))
			draw_arc(c, r * 1.05, 0, TAU, 28, outline, 4.5)
		"string":
			draw_circle(c, r * 0.72, Color(0.94, 0.88, 0.74))
			draw_arc(c, r * 0.72, 0, TAU, 20, outline, 4.0)
			draw_arc(c, r * 0.44, 0, TAU, 16, Color(0.72, 0.62, 0.48), 4.0)
		"magnet":
			draw_arc(c + Vector2(0, 6), 34.0, PI, TAU, 20, Color(0.88, 0.22, 0.26), 16.0, true)
			draw_rect(Rect2(c.x - 42, c.y + 4, 16, 26), Color(0.84, 0.86, 0.90))
			draw_rect(Rect2(c.x + 26, c.y + 4, 16, 26), Color(0.84, 0.86, 0.90))
		"compass":
			draw_circle(c, r * 0.82, Color(0.96, 0.78, 0.24))
			draw_arc(c, r * 0.82, 0, TAU, 24, outline, 4.0)
			draw_circle(c, r * 0.62, Color.WHITE)
			draw_line(c, c + Vector2(18, -18), Color(0.90, 0.22, 0.22), 6.0)
		"coin":
			draw_circle(c, r * 0.82, Color(1.0, 0.80, 0.20))
			draw_arc(c, r * 0.82, 0, TAU, 24, outline, 4.0)
			draw_string(font, c + Vector2(-14, 10), "$", HORIZONTAL_ALIGNMENT_CENTER, 28, 30, outline)
		"pedestal":
			draw_rect(Rect2(16, c.y, s.x - 32, s.y * 0.45), Color(0.96, 0.78, 0.24))
			draw_rect(Rect2(16, c.y, s.x - 32, s.y * 0.45), outline, false, 4.0)
		"lamp_tile":
			var lcol := Color(1.0, 0.92, 0.34) if state == "on" else Color(0.38, 0.36, 0.44)
			draw_rect(Rect2(14, 14, s.x - 28, s.y - 28), lcol)
			draw_rect(Rect2(14, 14, s.x - 28, s.y - 28), outline, false, 4.5)
			if not data.custom_label.is_empty():
				draw_string(font, c + Vector2(-16, 12), data.custom_label, HORIZONTAL_ALIGNMENT_CENTER, 32, 32, outline)
		"lens":
			draw_circle(c, r * 0.82, tint)
			draw_arc(c, r * 0.82, 0, TAU, 24, outline, 4.5)
		"canvas":
			var c_fill := Color(0.68, 0.34, 0.88) if state == "purple" else Color(0.96, 0.94, 0.90)
			draw_rect(Rect2(12, 12, s.x - 24, s.y - 24), c_fill)
			draw_rect(Rect2(12, 12, s.x - 24, s.y - 24), outline, false, 4.5)
		"seal_plate":
			draw_circle(c, r * 0.84, Color(0.84, 0.64, 0.24))
			draw_arc(c, r * 0.84, 0, TAU, 24, outline, 4.0)
			draw_string(font, c + Vector2(-40, 10), data.custom_label, HORIZONTAL_ALIGNMENT_CENTER, 80, 22, outline)
		"tea_bag":
			draw_rect(Rect2(24, 24, s.x - 48, s.y - 36), Color(0.92, 0.88, 0.78))
			draw_rect(Rect2(24, 24, s.x - 48, s.y - 36), outline, false, 3.5)
			draw_line(Vector2(c.x, 24), Vector2(c.x + 14, 6), outline, 3.0)
		"mint":
			draw_circle(c + Vector2(-12, 6), 18.0, Color(0.28, 0.78, 0.36))
			draw_circle(c + Vector2(12, -6), 18.0, Color(0.36, 0.84, 0.42))
		"xylophone_key":
			draw_rect(Rect2(12, 12, s.x - 24, s.y - 24), tint)
			draw_rect(Rect2(12, 12, s.x - 24, s.y - 24), outline, false, 4.5)
		"globe":
			draw_circle(c, r * 0.86, Color(0.32, 0.68, 0.94))
			draw_circle(c + Vector2(-12, -8), 18.0, Color(0.36, 0.78, 0.38))
			draw_circle(c + Vector2(16, 12), 14.0, Color(0.36, 0.78, 0.38))
			draw_arc(c, r * 0.86, 0, TAU, 24, outline, 4.5)
		"rubiks_cube":
			rect = Rect2(14, 14, s.x - 28, s.y - 28)
			draw_rect(rect, Color(0.98, 0.82, 0.22))
			draw_rect(Rect2(14, 14, (s.x - 28) * 0.5, (s.y - 28) * 0.5), Color(0.92, 0.26, 0.26))
			draw_rect(Rect2(c.x, c.y, (s.x - 28) * 0.5, (s.y - 28) * 0.5), Color(0.24, 0.58, 0.94))
			draw_rect(rect, outline, false, 4.5)
		"divider", "astrolabe_ring":
			draw_circle(c, r * 0.90, Color(0.88, 0.70, 0.24))
			draw_arc(c, r * 0.90, 0, TAU, 24, outline, 4.5)
			draw_line(c, Vector2(c.x, 12), Color(0.94, 0.26, 0.26), 10.0, true)
		_:
			draw_circle(c, r, tint)
			draw_arc(c, r, 0, TAU, 24, outline, 4.0)
			if not data.custom_label.is_empty():
				draw_string(font, c + Vector2(-40, 10), data.custom_label, HORIZONTAL_ALIGNMENT_CENTER, 80, 26, outline)
