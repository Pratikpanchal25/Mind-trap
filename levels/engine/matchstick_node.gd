extends Control
class_name MatchstickNode
## Draggable, crisp cartoon matchstick supporting arbitrary orientation and snapping.

signal drag_started(stick: MatchstickNode)
signal dragged(stick: MatchstickNode, global_center: Vector2)
signal dropped(stick: MatchstickNode, global_center: Vector2)
signal tapped(stick: MatchstickNode)

var stick_id: String = ""
var current_slot_idx: int = -1
var stick_length: float = 210.0
var stick_angle_deg: float = 0.0
var locked: bool = false

var _dragging: bool = false
var _press_pos: Vector2 = Vector2.ZERO
var _drag_offset: Vector2 = Vector2.ZERO
var _moved: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()


func configure(id_name: String, length_px: float, angle_deg: float, slot_idx: int, is_locked: bool = false) -> void:
	stick_id = id_name
	stick_length = length_px
	stick_angle_deg = angle_deg
	current_slot_idx = slot_idx
	locked = is_locked
	size = Vector2(maxf(length_px + 44.0, 160.0), maxf(length_px + 44.0, 160.0))
	pivot_offset = size * 0.5
	rotation_degrees = 0.0
	z_index = 2 if not locked else 1
	queue_redraw()


func _has_point(point: Vector2) -> bool:
	if not visible:
		return false
	var c := size * 0.5
	var rad := deg_to_rad(stick_angle_deg)
	var half_dir := Vector2(cos(rad), sin(rad)) * (stick_length * 0.5)
	var a := c - half_dir
	var b := c + half_dir
	var closest := Geometry2D.get_closest_point_to_segment(point, a, b)
	return point.distance_to(closest) <= 58.0


func _gui_input(event: InputEvent) -> void:
	if GameManager.is_modal_open() or locked:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			_press_pos = mb.global_position
			_drag_offset = global_position - mb.global_position
			_moved = false
			_dragging = true
			z_index = 50
			drag_started.emit(self)
			accept_event()
		else:
			if _dragging:
				_dragging = false
				z_index = 2
				if _moved:
					dropped.emit(self, global_position + size * 0.5)
				else:
					tapped.emit(self)
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		if mm.global_position.distance_to(_press_pos) > 12.0:
			_moved = true
		global_position = PuzzleInteractionController.clamp_to_viewport_bounds(self, mm.global_position + _drag_offset)
		dragged.emit(self, global_position + size * 0.5)
		accept_event()


func _draw() -> void:
	var c := size * 0.5
	var rad := deg_to_rad(stick_angle_deg)
	var dir := Vector2(cos(rad), sin(rad))
	var perp := Vector2(-dir.y, dir.x)
	var tail := c - dir * (stick_length * 0.48)
	var neck := c + dir * (stick_length * 0.34)
	var head := c + dir * (stick_length * 0.48)

	var outline := Color(0.18, 0.09, 0.05)
	var wood := Color(0.86, 0.64, 0.38) if not _dragging else Color(0.94, 0.72, 0.44)
	var red_head := Color(0.95, 0.25, 0.25)

	# Drop shadow
	var sh_off := Vector2(4, 10) if _dragging else Vector2(2, 5)
	draw_line(tail + sh_off, head + sh_off, Color(0.22, 0.14, 0.08, 0.18), 26.0, true)

	# Tapered wooden match shaft outline + fill
	var shaft_pts := PackedVector2Array([
		tail + perp * 7.5,
		neck + perp * 10.0,
		neck - perp * 10.0,
		tail - perp * 7.5,
	])
	draw_colored_polygon(shaft_pts, wood)
	draw_polyline(shaft_pts + PackedVector2Array([shaft_pts[0]]), outline, 5.5, true)

	# Iconic red match head oval
	var rx := 22.0
	var ry := 17.0
	var h_pts := PackedVector2Array()
	for i in range(20):
		var a: float = float(i) * TAU / 20.0
		var lp := Vector2(cos(a) * rx, sin(a) * ry)
		h_pts.append(head - dir * 8.0 + dir * lp.x + perp * lp.y)
	draw_colored_polygon(h_pts, red_head)
	draw_polyline(h_pts + PackedVector2Array([h_pts[0]]), outline, 5.5, true)
	# Specular highlight
	draw_circle(head - dir * 12.0 - perp * 4.0, 5.0, Color(1.0, 0.78, 0.78, 0.85))
