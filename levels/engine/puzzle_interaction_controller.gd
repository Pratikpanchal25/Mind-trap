class_name PuzzleInteractionController
extends RefCounted
## Shared touch target sizing, drag thresholds, and stage-bounds clamping for mobile puzzle objects.

const DRAG_THRESHOLD := 14.0
const MIN_TOUCH_SIZE := Vector2(180.0, 180.0)
const TOUCH_PADDING := Vector2(26.0, 26.0)


static func compute_uniform_stage_rect(container_size: Vector2, virtual_size: Vector2, padding: float = 0.0) -> Rect2:
	var avail_w := maxf(10.0, container_size.x - padding * 2.0)
	var avail_h := maxf(10.0, container_size.y - padding * 2.0)
	var scale_factor := minf(avail_w / maxf(1.0, virtual_size.x), avail_h / maxf(1.0, virtual_size.y))
	var scaled_size := virtual_size * scale_factor
	var origin := (container_size - scaled_size) * 0.5
	return Rect2(origin, scaled_size)


static func has_expanded_touch_point(node: Control, local_point: Vector2) -> bool:
	var pad := Vector2(
		maxf(TOUCH_PADDING.x, (MIN_TOUCH_SIZE.x - node.size.x) * 0.5),
		maxf(TOUCH_PADDING.y, (MIN_TOUCH_SIZE.y - node.size.y) * 0.5)
	)
	var rect := Rect2(-pad, node.size + pad * 2.0)
	return rect.has_point(local_point)


static func clamp_to_parent_bounds(node: Control, desired_global_pos: Vector2) -> Vector2:
	var parent_ctrl := node.get_parent() as Control
	if parent_ctrl == null:
		return desired_global_pos
	var p_rect := parent_ctrl.get_global_rect()
	var margin := 16.0
	var max_x := maxf(p_rect.position.x + margin, p_rect.end.x - node.size.x - margin)
	var max_y := maxf(p_rect.position.y + margin, p_rect.end.y - node.size.y - margin)
	return Vector2(
		clampf(desired_global_pos.x, p_rect.position.x + margin, max_x),
		clampf(desired_global_pos.y, p_rect.position.y + margin, max_y)
	)


static func clamp_to_viewport_bounds(node: Control, desired_global_pos: Vector2) -> Vector2:
	var vp_rect := node.get_viewport_rect()
	var margin := 8.0
	var max_x := maxf(vp_rect.position.x + margin, vp_rect.end.x - node.size.x - margin)
	var max_y := maxf(vp_rect.position.y + margin, vp_rect.end.y - node.size.y - margin)
	return Vector2(
		clampf(desired_global_pos.x, vp_rect.position.x + margin, max_x),
		clampf(desired_global_pos.y, vp_rect.position.y + margin, max_y)
	)
