class_name DraggableProp
extends Control
## Reusable touch/mouse draggable cartoon prop with lift scale, z-ordering, and interactive silhouette visuals.

signal dragged(prop: DraggableProp, global_center: Vector2)
signal dropped(prop: DraggableProp, global_center: Vector2)
signal tapped(prop: DraggableProp)

@export var draggable: bool = true
@export var is_interactive: bool = true
@export var show_visual_backdrop: bool = true
@export var clamp_to_parent: bool = true
@export var lock_y: bool = false
@export var min_x: float = -INF
@export var max_x: float = INF
@export_file("*.png", "*.webp") var texture_path: String = ""
@export var tint_color: Color = Color.WHITE
@export var flip_h: bool = false

var _dragging: bool = false
var _hovered: bool = false
var _drag_offset: Vector2 = Vector2.ZERO
var _press_pos: Vector2 = Vector2.ZERO
var _moved: bool = false
var _base_z: int = 0
var _cached_tex: Texture2D = null
var _cached_tex_path: String = ""


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	pivot_offset = size * 0.5
	_base_z = z_index
	if not resized.is_connected(_on_resized):
		resized.connect(_on_resized)
	mouse_entered.connect(func():
		_hovered = true
		queue_redraw()
	)
	mouse_exited.connect(func():
		_hovered = false
		queue_redraw()
	)


func _on_resized() -> void:
	pivot_offset = size * 0.5


func set_texture_path(path: String, tint: Color = Color.WHITE, mirror_x: bool = false) -> void:
	texture_path = path
	tint_color = tint
	flip_h = mirror_x
	_cached_tex = null
	_cached_tex_path = ""
	queue_redraw()


func _get_loaded_texture() -> Texture2D:
	if texture_path.is_empty():
		return null
	if _cached_tex_path != texture_path:
		_cached_tex_path = texture_path
		_cached_tex = load(texture_path) as Texture2D if ResourceLoader.exists(texture_path) else null
	return _cached_tex


func _has_point(point: Vector2) -> bool:
	if not visible:
		return false
	return PuzzleInteractionController.has_expanded_touch_point(self, point)


func _draw() -> void:
	if show_visual_backdrop:
		InteractiveObjectVisual.draw_backdrop(self, size, is_interactive, _hovered, _dragging, false, 0.0)
	var tex := _get_loaded_texture()
	if tex != null:
		var ts := tex.get_size()
		if ts.x > 0.0 and ts.y > 0.0:
			var sc := minf(size.x / ts.x, size.y / ts.y)
			var draw_sz := ts * sc
			var off := (size - draw_sz) * 0.5
			var draw_rect_target := Rect2(Vector2(off.x + draw_sz.x, off.y), Vector2(-draw_sz.x, draw_sz.y)) if flip_h else Rect2(off, draw_sz)
			draw_texture_rect(tex, draw_rect_target, false, tint_color)


func _gui_input(event: InputEvent) -> void:
	if GameManager.is_modal_open():
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			_press_pos = mb.global_position
			_moved = false
			if draggable:
				_dragging = true
				_drag_offset = global_position - mb.global_position
				DragFeedback.begin_drag(self)
			else:
				DragFeedback.press_down(self)
			accept_event()
		else:
			if _dragging:
				_dragging = false
				DragFeedback.end_drag(self, _base_z)
				if _moved:
					dropped.emit(self, global_position + size * 0.5)
				else:
					tapped.emit(self)
			else:
				DragFeedback.release_up(self)
				if not _moved:
					tapped.emit(self)
			accept_event()

	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		if mm.global_position.distance_to(_press_pos) > PuzzleInteractionController.DRAG_THRESHOLD:
			_moved = true
		var target: Vector2 = mm.global_position + _drag_offset
		if lock_y:
			target.y = global_position.y
		if min_x > -INF and max_x < INF:
			var parent_ctrl := get_parent() as Control
			var parent_x: float = parent_ctrl.global_position.x if parent_ctrl != null else 0.0
			target.x = clampf(target.x, parent_x + min_x, parent_x + max_x)
		elif clamp_to_parent:
			target = PuzzleInteractionController.clamp_to_parent_bounds(self, target)
		global_position = target
		dragged.emit(self, global_position + size * 0.5)
		accept_event()
