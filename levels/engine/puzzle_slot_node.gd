class_name PuzzleSlotNode
extends Control
## Visual rounded snap/arrange slot for data-driven drag-and-drop and arrangement puzzles.

const TEX_PEDESTAL := preload("res://assets/puzzles/furniture/pedestal.png")

var slot_data: PuzzleSlotData
var is_highlighted: bool = false
var occupant_id: String = ""


func setup(data: PuzzleSlotData, pos: Vector2, sz: Vector2) -> void:
	slot_data = data
	position = pos
	size = sz
	custom_minimum_size = sz
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()


func set_highlighted(val: bool) -> void:
	if is_highlighted != val:
		is_highlighted = val
		queue_redraw()


func get_global_center() -> Vector2:
	return global_position + size * 0.5


func _draw() -> void:
	if slot_data == null:
		return

	if slot_data.slot_id in ["ped_slot", "pedestal"]:
		if is_highlighted:
			draw_circle(size * 0.5, minf(size.x, size.y) * 0.54, Color(1.0, 0.88, 0.34, 0.42))
		var ts := TEX_PEDESTAL.get_size()
		var sc := minf(size.x / ts.x, size.y / ts.y)
		var draw_sz := ts * sc
		var off := (size - draw_sz) * 0.5
		draw_texture_rect(TEX_PEDESTAL, Rect2(off, draw_sz), false)
		if not slot_data.label.is_empty():
			var font_px := int(clampf(size.y * 0.14, 22.0, 30.0))
			draw_string(
				MindTrapTheme.get_bold_font(),
				Vector2(size.x * 0.08, off.y + draw_sz.y * 0.77),
				slot_data.label,
				HORIZONTAL_ALIGNMENT_CENTER,
				size.x * 0.84,
				font_px,
				Color(0.20, 0.10, 0.05)
			)
		return

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1.0, 0.91, 0.54, 0.72) if is_highlighted else Color(0.95, 0.90, 0.82, 0.72)
	sb.border_color = Color(0.92, 0.62, 0.14, 0.95) if is_highlighted else Color(0.68, 0.56, 0.44, 0.62)
	sb.set_border_width_all(4 if is_highlighted else 3)
	sb.set_corner_radius_all(30)
	draw_style_box(sb, Rect2(Vector2.ZERO, size))

	if not slot_data.label.is_empty():
		var font_px := int(clampf(size.y * 0.22, 24.0, 34.0))
		draw_string(
			MindTrapTheme.get_bold_font(),
			Vector2(0, size.y * 0.5 + float(font_px) * 0.36),
			slot_data.label,
			HORIZONTAL_ALIGNMENT_CENTER,
			size.x,
			font_px,
			Color(0.28, 0.16, 0.08, 0.88)
		)
