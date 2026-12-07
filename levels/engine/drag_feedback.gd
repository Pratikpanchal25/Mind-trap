class_name DragFeedback
extends RefCounted
## Consistent lift, z-ordering, and tactile squash-and-stretch feedback for draggable and pressable props.


static func begin_drag(node: Control) -> void:
	node.z_index = 100
	node.pivot_offset = node.size * 0.5
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector2(1.11, 1.11), 0.10).set_trans(Tween.TRANS_SINE)
	node.queue_redraw()


static func end_drag(node: Control, base_z: int) -> void:
	node.z_index = base_z
	node.pivot_offset = node.size * 0.5
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector2(0.97, 0.97), 0.07).set_trans(Tween.TRANS_SINE)
	tw.tween_property(node, "scale", Vector2.ONE, 0.11).set_trans(Tween.TRANS_BACK)
	node.queue_redraw()


static func press_down(node: Control) -> void:
	node.pivot_offset = node.size * 0.5
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector2(0.93, 0.91), 0.07).set_trans(Tween.TRANS_SINE)
	node.queue_redraw()


static func release_up(node: Control) -> void:
	node.pivot_offset = node.size * 0.5
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector2(1.04, 1.04), 0.07).set_trans(Tween.TRANS_SINE)
	tw.tween_property(node, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_BACK)
	node.queue_redraw()
