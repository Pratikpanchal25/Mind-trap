class_name PuzzleRunner
extends BasePuzzle
## Data-driven puzzle interpreter supporting all Mind Trap interaction mechanics.

const OBJECT_SCENE := preload("res://levels/engine/puzzle_object_node.tscn")
const VIRTUAL_STAGE := Vector2(1000.0, 1650.0)

var definition: PuzzleDefinition
var objects_by_id: Dictionary = {} # String -> PuzzleObjectNode
var slots_by_id: Dictionary = {}   # String -> PuzzleSlotNode
var completed_goals: Dictionary = {}
var fired_rules: Dictionary = {}
var current_step: int = 0

var _sequence_progress: Array[String] = []
var _connections: Array[Array] = [] # [[id_a, id_b], ...]
var _active_connect_from: PuzzleObjectNode = null
var _active_connect_pos: Vector2 = Vector2.ZERO

var _drawing_path: bool = false
var _path_points: PackedVector2Array = PackedVector2Array()
var _success_sparks: Array[Dictionary] = []
var _memory_locked: bool = false
var _scale_tilt: float = 0.0

@onready var _slots_layer: Control = $SlotsLayer
@onready var _objects_layer: Control = $ObjectsLayer
@onready var _overlay_layer: Control = $OverlayLayer


func _ready() -> void:
	_overlay_layer.draw.connect(_draw_overlay)
	resized.connect(_relayout)
	if definition != null:
		build_puzzle(definition)


func _process(delta: float) -> void:
	if definition != null and definition.enable_live_scale_pans:
		var left_w := _get_slot_weight(definition.scale_left_slot_id)
		var right_w := _get_slot_weight(definition.scale_right_slot_id)
		var target := clampf((right_w - left_w) * 0.18, -0.25, 0.25)
		_scale_tilt = lerpf(_scale_tilt, target, delta * 8.0)
		_overlay_layer.queue_redraw()

	if not _success_sparks.is_empty():
		for i in range(_success_sparks.size() - 1, -1, -1):
			var sp: Dictionary = _success_sparks[i]
			sp["life"] = float(sp["life"]) - delta
			sp["pos"] = Vector2(sp["pos"]) + Vector2(sp["vel"]) * delta
			if float(sp["life"]) <= 0.0:
				_success_sparks.remove_at(i)
		_overlay_layer.queue_redraw()


func build_puzzle(def: PuzzleDefinition) -> void:
	definition = def
	is_solved = false
	current_step = 0
	_memory_locked = false
	_scale_tilt = 0.0
	completed_goals.clear()
	fired_rules.clear()
	_sequence_progress.clear()
	_connections.clear()
	_path_points.clear()
	objects_by_id.clear()
	slots_by_id.clear()

	for c in _slots_layer.get_children():
		c.queue_free()
	for c in _objects_layer.get_children():
		c.queue_free()

	var stage_rect := _get_stage_rect()
	var sc := stage_rect.size.x / VIRTUAL_STAGE.x

	for slot_data in def.slots:
		var slot := PuzzleSlotNode.new()
		_slots_layer.add_child(slot)
		slot.setup(slot_data, stage_rect.position + slot_data.stage_position * sc, slot_data.stage_size * sc)
		slots_by_id[slot_data.slot_id] = slot

	for obj_data in def.objects:
		var node := OBJECT_SCENE.instantiate() as PuzzleObjectNode
		_objects_layer.add_child(node)
		node.setup(obj_data, stage_rect.position + obj_data.stage_position * sc, obj_data.stage_size * sc)
		objects_by_id[obj_data.object_id] = node

		node.tapped.connect(_on_obj_tapped)
		node.held_completed.connect(_on_obj_held)
		node.state_changed.connect(_on_obj_state_changed)
		node.dragged.connect(_on_obj_dragged)
		node.dropped.connect(_on_obj_dropped)
		node.rotated.connect(_on_obj_rotated)
		node.connect_started.connect(_on_connect_started)
		node.connect_updated.connect(_on_connect_updated)
		node.connect_ended.connect(_on_connect_ended)

	_overlay_layer.queue_redraw()
	if def.memory_preview_seconds > 0.0:
		_start_memory_preview(def.memory_preview_seconds)


func _start_memory_preview(duration: float) -> void:
	_memory_locked = true
	var flash_list: Array[PuzzleObjectNode] = []
	if not definition.memory_flash_sequence.is_empty():
		for id_name in definition.memory_flash_sequence:
			if objects_by_id.has(id_name):
				flash_list.append(objects_by_id[id_name] as PuzzleObjectNode)
	else:
		for id_key in objects_by_id.keys():
			var obj: PuzzleObjectNode = objects_by_id[id_key] as PuzzleObjectNode
			if obj.data.memory_flash_order > 0:
				flash_list.append(obj)
		flash_list.sort_custom(func(a: PuzzleObjectNode, b: PuzzleObjectNode):
			return a.data.memory_flash_order < b.data.memory_flash_order
		)

	if not flash_list.is_empty():
		var step_dur := duration / float(maxi(1, flash_list.size()))
		for f_obj in flash_list:
			if not is_instance_valid(self) or is_solved:
				return
			f_obj.set_memory_flash(true)
			await get_tree().create_timer(step_dur * 0.72).timeout
			if is_instance_valid(f_obj):
				f_obj.set_memory_flash(false)
			await get_tree().create_timer(step_dur * 0.28).timeout
	else:
		await get_tree().create_timer(duration).timeout

	if not is_instance_valid(self):
		return
	for id_key in objects_by_id.keys():
		var m_obj: PuzzleObjectNode = objects_by_id[id_key] as PuzzleObjectNode
		if m_obj.data.is_memory_hidden:
			m_obj.set_memory_masked(true)
	_memory_locked = false


func _get_stage_rect() -> Rect2:
	var sz := size if size.x > 10.0 and size.y > 10.0 else VIRTUAL_STAGE
	return PuzzleInteractionController.compute_uniform_stage_rect(sz, VIRTUAL_STAGE, 10.0)


func _get_stage_scale() -> Vector2:
	var sr := _get_stage_rect()
	var sc := sr.size.x / VIRTUAL_STAGE.x
	return Vector2(sc, sc)


func _relayout() -> void:
	if definition == null:
		return
	var stage_rect := _get_stage_rect()
	var sc := stage_rect.size.x / VIRTUAL_STAGE.x
	for slot_data in definition.slots:
		if slots_by_id.has(slot_data.slot_id):
			var slot: PuzzleSlotNode = slots_by_id[slot_data.slot_id]
			slot.setup(slot_data, stage_rect.position + slot_data.stage_position * sc, slot_data.stage_size * sc)
	for obj_data in definition.objects:
		if objects_by_id.has(obj_data.object_id):
			var obj: PuzzleObjectNode = objects_by_id[obj_data.object_id]
			obj.update_stage_layout(stage_rect.position + obj_data.stage_position * sc, obj_data.stage_size * sc, obj.current_slot_id.is_empty())
	_overlay_layer.queue_redraw()


func cancel_interactions() -> void:
	_drawing_path = false
	_path_points.clear()
	_active_connect_from = null
	for obj_id in objects_by_id.keys():
		var obj: PuzzleObjectNode = objects_by_id[obj_id] as PuzzleObjectNode
		if obj != null:
			obj.cancel_interaction()
	_overlay_layer.queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if is_solved or _memory_locked or definition == null or not definition.enable_path_drawing or GameManager.is_modal_open():
		return

	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			_drawing_path = true
			_path_points = PackedVector2Array([mb.position])
			_overlay_layer.queue_redraw()
			accept_event()
		else:
			if _drawing_path:
				_drawing_path = false
				_evaluate_drawn_path()
				accept_event()

	elif event is InputEventMouseMotion and _drawing_path:
		var mm := event as InputEventMouseMotion
		if _path_points.is_empty() or _path_points[_path_points.size() - 1].distance_to(mm.position) > 8.0:
			_path_points.append(mm.position)
			_overlay_layer.queue_redraw()
		accept_event()


func _on_obj_tapped(obj: PuzzleObjectNode) -> void:
	if is_solved or _memory_locked:
		return

	if not definition.required_sequence.is_empty():
		_handle_sequence_tap(obj)

	var matched := _evaluate_rules(PuzzleRuleData.TriggerType.TAP, obj.data.object_id, "")
	if not matched and definition.required_sequence.is_empty() and not obj.data.can_rotate and obj.data.cycle_states.is_empty():
		obj.play_wrong_shake()
		notify_wrong("")


func _on_obj_held(obj: PuzzleObjectNode) -> void:
	if is_solved or _memory_locked:
		return
	_evaluate_rules(PuzzleRuleData.TriggerType.HOLD, obj.data.object_id, "")


func _on_obj_state_changed(_obj: PuzzleObjectNode, _new_state: String) -> void:
	if is_solved:
		return
	_check_expected_states()


func _check_expected_states() -> void:
	if definition == null or definition.expected_states.is_empty():
		return
	for obj_id in definition.expected_states.keys():
		var obj: PuzzleObjectNode = objects_by_id.get(obj_id, null)
		if obj == null or obj.state != str(definition.expected_states[obj_id]):
			return
	if not _evaluate_rules(PuzzleRuleData.TriggerType.STATE_MATCH, "", ""):
		if definition.required_goals.is_empty():
			_trigger_win()


func _handle_sequence_tap(obj: PuzzleObjectNode) -> void:
	var expected_idx := _sequence_progress.size()
	if expected_idx >= definition.required_sequence.size():
		return
	var expected_id := definition.required_sequence[expected_idx]
	if obj.data.object_id == expected_id:
		_sequence_progress.append(obj.data.object_id)
		obj.set_sequence_badge(_sequence_progress.size())
		if obj.data.is_memory_hidden:
			obj.set_memory_masked(false)
		obj.set_state("lit")
		AudioManager.play_sfx("pop")
		if _sequence_progress.size() == definition.required_sequence.size():
			var matched := _evaluate_rules(PuzzleRuleData.TriggerType.SEQUENCE_MATCH, obj.data.object_id, "")
			if not matched and not _has_rule_for_trigger(PuzzleRuleData.TriggerType.SEQUENCE_MATCH):
				_trigger_win()
	else:
		if definition.reset_sequence_on_wrong:
			_reset_sequence()
		obj.play_wrong_shake()
		notify_wrong("Wrong order! Try another order.")


func _reset_sequence() -> void:
	_sequence_progress.clear()
	for id_key in objects_by_id.keys():
		var node: PuzzleObjectNode = objects_by_id[id_key]
		node.set_sequence_badge(0)
		node.set_state(node.data.initial_state)
		if node.data.is_memory_hidden:
			node.set_memory_masked(true)


func _on_obj_dragged(obj: PuzzleObjectNode, global_center: Vector2) -> void:
	if is_solved or _memory_locked:
		return

	var sc := _get_stage_rect().size.x / VIRTUAL_STAGE.x
	var dist_moved := obj.position.distance_to(obj.home_position)
	for other_id in objects_by_id.keys():
		var other: PuzzleObjectNode = objects_by_id[other_id]
		# Cover reveal check
		if other.data.hidden_under_id == obj.data.object_id and not other.is_revealed:
			if dist_moved >= other.data.reveal_distance * sc:
				other.set_revealed(true)
				_evaluate_rules(PuzzleRuleData.TriggerType.REVEAL, other.data.object_id, obj.data.object_id)

		# Live lens/UV hover reveal check
		if other.data.reveal_on_hover_tool_id == obj.data.object_id:
			var tool_ready := true
			if obj.data.cycle_states.has("on") and obj.state != "on":
				tool_ready = false
			var d := global_center.distance_to(other.get_global_center())
			other.set_lens_revealed(tool_ready and d <= other.data.reveal_distance * sc)

	if dist_moved >= obj.data.reveal_distance * sc:
		_evaluate_rules(PuzzleRuleData.TriggerType.MOVE_AWAY, obj.data.object_id, "")

	for slot_id in slots_by_id.keys():
		var slot: PuzzleSlotNode = slots_by_id[slot_id]
		slot.set_highlighted(slot.get_global_rect().has_point(global_center))


func _on_obj_dropped(obj: PuzzleObjectNode, global_center: Vector2) -> void:
	if is_solved or _memory_locked:
		return

	for slot_id in slots_by_id.keys():
		(slots_by_id[slot_id] as PuzzleSlotNode).set_highlighted(false)

	# 1. Check drop on another object (Combine / Drop-On)
	for other_id in objects_by_id.keys():
		if other_id == obj.data.object_id:
			continue
		var other: PuzzleObjectNode = objects_by_id[other_id]
		if not other.is_revealed:
			continue
		if other.get_global_rect().grow(26.0).has_point(global_center):
			var combined := _evaluate_rules(PuzzleRuleData.TriggerType.COMBINE, obj.data.object_id, other_id)
			var dropped_on := _evaluate_rules(PuzzleRuleData.TriggerType.DROP_ON, obj.data.object_id, other_id)
			if combined or dropped_on:
				return

	# 2. Check drop on a PuzzleSlotNode (Arrange / Drop / Weight)
	for slot_id in slots_by_id.keys():
		var slot: PuzzleSlotNode = slots_by_id[slot_id]
		if slot.get_global_rect().grow(32.0).has_point(global_center):
			if not obj.current_slot_id.is_empty() and slots_by_id.has(obj.current_slot_id):
				(slots_by_id[obj.current_slot_id] as PuzzleSlotNode).occupant_id = ""
			obj.current_slot_id = slot_id
			slot.occupant_id = obj.data.object_id
			if slot.slot_data.snap_on_drop:
				var tw := create_tween()
				tw.tween_property(obj, "global_position", slot.get_global_center() - obj.size * 0.5, 0.14).set_trans(Tween.TRANS_BACK)
			AudioManager.play_tap()
			_evaluate_rules(PuzzleRuleData.TriggerType.DROP_ON, obj.data.object_id, slot_id)
			_check_arrangement()
			_check_weight_balance()
			return

	# Dropped outside any slot: clear slot occupancy
	if not obj.current_slot_id.is_empty() and slots_by_id.has(obj.current_slot_id):
		(slots_by_id[obj.current_slot_id] as PuzzleSlotNode).occupant_id = ""
		obj.current_slot_id = ""
		completed_goals.erase("arranged")
		fired_rules.erase("rule_arrange")

	if obj.data.return_on_miss:
		obj.snap_back_home()
		obj.play_wrong_shake()


func _on_obj_rotated(obj: PuzzleObjectNode, angle_deg: float) -> void:
	if is_solved or _memory_locked:
		return
	var aligned := _is_angle_aligned(angle_deg, obj.data.target_rotation_deg)
	if aligned:
		obj.set_state("aligned")
		InteractionFeedback.spawn_burst(_overlay_layer, obj.position + obj.size * 0.5)
		_evaluate_rules(PuzzleRuleData.TriggerType.ROTATE_TO, obj.data.object_id, "")
		_check_arrangement()
		if definition.require_all_rotations_aligned and not definition.check_slots_arrangement and _are_all_rotatables_aligned():
			if not _evaluate_rules(PuzzleRuleData.TriggerType.EXPERIMENT_STEP, "all_rotated", ""):
				if definition.required_goals.is_empty():
					_trigger_win()
	else:
		obj.set_state(obj.data.initial_state)
	_overlay_layer.queue_redraw()


func _is_angle_aligned(angle_deg: float, target_deg: float) -> bool:
	var diff := absf(fmod(angle_deg - target_deg + 540.0, 360.0) - 180.0)
	return diff <= 5.0


func _are_all_rotatables_aligned() -> bool:
	for id_key in objects_by_id.keys():
		var obj: PuzzleObjectNode = objects_by_id[id_key]
		if obj.data.can_rotate and not _is_angle_aligned(obj.current_rotation_deg, obj.data.target_rotation_deg):
			return false
	return true


func _on_connect_started(obj: PuzzleObjectNode, global_center: Vector2) -> void:
	if is_solved or _memory_locked:
		return
	_active_connect_from = obj
	_active_connect_pos = global_center - _overlay_layer.global_position
	_overlay_layer.queue_redraw()


func _on_connect_updated(_obj: PuzzleObjectNode, global_pos: Vector2) -> void:
	if _active_connect_from == null:
		return
	_active_connect_pos = global_pos - _overlay_layer.global_position
	_overlay_layer.queue_redraw()


func _on_connect_ended(obj: PuzzleObjectNode, global_pos: Vector2) -> void:
	if _active_connect_from == null:
		return
	var target_obj: PuzzleObjectNode = null
	for other_id in objects_by_id.keys():
		if other_id == obj.data.object_id:
			continue
		var other: PuzzleObjectNode = objects_by_id[other_id]
		if other.is_revealed and other.data.is_connectable and other.get_global_rect().grow(24.0).has_point(global_pos):
			target_obj = other
			break

	if target_obj != null:
		var a := obj.data.object_id
		var b := target_obj.data.object_id
		if not _has_connection(a, b):
			_connections.append([a, b])
			AudioManager.play_sfx("pop")
			_evaluate_rules(PuzzleRuleData.TriggerType.CONNECT, a, b)
			_evaluate_rules(PuzzleRuleData.TriggerType.CONNECT, b, a)
			_check_connections()

	_active_connect_from = null
	_overlay_layer.queue_redraw()


func _has_connection(a: String, b: String) -> bool:
	for pair in _connections:
		if (pair[0] == a and pair[1] == b) or (pair[0] == b and pair[1] == a):
			return true
	return false


func is_connected_pair(a: String, b: String) -> bool:
	return _has_connection(a, b)


func _check_connections() -> void:
	if definition.expected_connections.is_empty():
		return
	for req in definition.expected_connections:
		var parts := req.split("->")
		if parts.size() == 2:
			if not _has_connection(parts[0].strip_edges(), parts[1].strip_edges()):
				return
	if not _evaluate_rules(PuzzleRuleData.TriggerType.EXPERIMENT_STEP, "circuit", ""):
		if not _has_rule_for_trigger(PuzzleRuleData.TriggerType.EXPERIMENT_STEP) and definition.required_goals.is_empty():
			_trigger_win()


func _check_arrangement() -> void:
	if not definition.check_slots_arrangement or definition.slots.is_empty():
		return

	if not definition.expected_slot_set.is_empty():
		var placed := PackedStringArray()
		for s_id in slots_by_id.keys():
			var occ := (slots_by_id[s_id] as PuzzleSlotNode).occupant_id
			if occ.is_empty():
				return
			placed.append(occ)
		for needed in definition.expected_slot_set:
			if not placed.has(needed):
				return
	else:
		for slot_data in definition.slots:
			var slot: PuzzleSlotNode = slots_by_id[slot_data.slot_id]
			if not slot_data.accepted_object_ids.is_empty():
				if not slot_data.accepted_object_ids.has(slot.occupant_id):
					return
			elif not slot_data.accepted_object_id.is_empty():
				if slot.occupant_id != slot_data.accepted_object_id:
					return

	if definition.require_all_rotations_aligned and not _are_all_rotatables_aligned():
		return

	if not _evaluate_rules(PuzzleRuleData.TriggerType.ARRANGE_MATCH, "", ""):
		if definition.required_goals.is_empty():
			_trigger_win()


func _get_slot_weight(slot_id: String) -> float:
	if slot_id.is_empty() or not slots_by_id.has(slot_id):
		return 0.0
	var occ := (slots_by_id[slot_id] as PuzzleSlotNode).occupant_id
	if occ.is_empty() or not objects_by_id.has(occ):
		return 0.0
	return (objects_by_id[occ] as PuzzleObjectNode).data.weight


func _check_weight_balance() -> void:
	if definition.target_weight_sum <= 0.0 or definition.weight_slot_ids.is_empty():
		return
	var total := 0.0
	for s_id in definition.weight_slot_ids:
		total += _get_slot_weight(s_id)
	if absf(total - definition.target_weight_sum) <= 0.01:
		if not _evaluate_rules(PuzzleRuleData.TriggerType.WEIGHT_BALANCE, "", ""):
			_trigger_win()


func _evaluate_drawn_path() -> void:
	if _path_points.size() < 3:
		_path_points.clear()
		_overlay_layer.queue_redraw()
		return

	var start_obj: PuzzleObjectNode = objects_by_id.get(definition.path_start_id, null)
	var end_obj: PuzzleObjectNode = objects_by_id.get(definition.path_end_id, null)
	if start_obj == null or end_obj == null:
		return

	var start_pt := start_obj.global_position - _overlay_layer.global_position + start_obj.size * 0.5
	var end_pt := end_obj.global_position - _overlay_layer.global_position + end_obj.size * 0.5

	var hit_start := _path_points[0].distance_to(start_pt) <= 110.0 or _path_points[_path_points.size() - 1].distance_to(start_pt) <= 110.0
	var hit_end := _path_points[_path_points.size() - 1].distance_to(end_pt) <= 110.0 or _path_points[0].distance_to(end_pt) <= 110.0

	if not (hit_start and hit_end):
		notify_wrong("Draw a line from the start to the finish!")
		_path_points.clear()
		_overlay_layer.queue_redraw()
		return

	for avoid_id in definition.path_avoid_ids:
		var blocker: PuzzleObjectNode = objects_by_id.get(avoid_id, null)
		if blocker != null and blocker.is_revealed and blocker.state != "bridged":
			var b_rect := blocker.get_global_rect()
			for pt in _path_points:
				if b_rect.has_point(pt + _overlay_layer.global_position):
					blocker.play_wrong_shake()
					notify_wrong("Something is blocking the path!")
					_path_points.clear()
					_overlay_layer.queue_redraw()
					return

	for wp_id in definition.path_waypoint_ids:
		var wp: PuzzleObjectNode = objects_by_id.get(wp_id, null)
		if wp != null:
			var wp_rect := wp.get_global_rect().grow(24.0)
			var touched := false
			for pt in _path_points:
				if wp_rect.has_point(pt + _overlay_layer.global_position):
					touched = true
					break
			if not touched:
				notify_wrong("Pass through every spot on your way!")
				_path_points.clear()
				_overlay_layer.queue_redraw()
				return

	if not _evaluate_rules(PuzzleRuleData.TriggerType.PATH_DRAWN, definition.path_start_id, definition.path_end_id):
		if _has_rule_for_trigger(PuzzleRuleData.TriggerType.PATH_DRAWN):
			notify_wrong("Finish the first step before drawing!")
			_path_points.clear()
			_overlay_layer.queue_redraw()
		else:
			_trigger_win()


func _has_rule_for_trigger(trigger: PuzzleRuleData.TriggerType) -> bool:
	for rule in definition.rules:
		if rule.trigger == trigger:
			return true
	return false


func _evaluate_rules(trigger: PuzzleRuleData.TriggerType, source_id: String, target_id: String) -> bool:
	var any_matched := false
	for rule in definition.rules:
		if rule.trigger != trigger:
			continue
		if rule.one_shot and fired_rules.has(rule.rule_id):
			continue
		if rule.required_step >= 0 and current_step != rule.required_step:
			continue
		if not rule.source_id.is_empty() and rule.source_id != source_id:
			continue
		if not rule.target_id.is_empty() and rule.target_id != target_id:
			continue
		if not rule.required_source_state.is_empty():
			var s_obj: PuzzleObjectNode = objects_by_id.get(source_id, null)
			if s_obj == null or s_obj.state != rule.required_source_state:
				continue
		if not rule.required_target_state.is_empty():
			var t_obj: PuzzleObjectNode = objects_by_id.get(target_id, null)
			if t_obj == null or t_obj.state != rule.required_target_state:
				continue

		any_matched = true
		if rule.one_shot:
			fired_rules[rule.rule_id] = true
		_execute_rule_action(rule, source_id, target_id)

	return any_matched


func _execute_rule_action(rule: PuzzleRuleData, source_id: String, _target_id: String) -> void:
	if not rule.sfx_name.is_empty() and rule.result_action != PuzzleRuleData.ActionType.WRONG_ATTEMPT:
		AudioManager.play_sfx(rule.sfx_name)

	if rule.hero_expression >= 0:
		character_reaction.emit(rule.hero_expression, false, rule.hero_expression == HeroCharacter.Mood.EUREKA)

	var r_target: PuzzleObjectNode = objects_by_id.get(rule.result_target_id, null)

	match rule.result_action:
		PuzzleRuleData.ActionType.SOLVE:
			if r_target != null and not rule.result_value.is_empty():
				r_target.set_state(rule.result_value)
			if r_target != null:
				InteractionFeedback.spawn_burst(_overlay_layer, r_target.position + r_target.size * 0.5)
			_trigger_win()
		PuzzleRuleData.ActionType.COMPLETE_GOAL:
			var goal_key := rule.result_value if not rule.result_value.is_empty() else rule.rule_id
			completed_goals[goal_key] = true
			if r_target != null:
				InteractionFeedback.spawn_burst(_overlay_layer, r_target.position + r_target.size * 0.5)
				if not rule.feedback_text.is_empty():
					r_target.set_state(rule.feedback_text)
				else:
					r_target.play_pop()
			_check_goals_victory()
		PuzzleRuleData.ActionType.SET_STATE:
			if r_target != null:
				r_target.set_state(rule.result_value)
				InteractionFeedback.spawn_tap_ripple(_overlay_layer, r_target.position + r_target.size * 0.5)
			elif objects_by_id.has(source_id):
				(objects_by_id[source_id] as PuzzleObjectNode).set_state(rule.result_value)
		PuzzleRuleData.ActionType.REVEAL_OBJECT:
			if r_target != null:
				r_target.set_revealed(true)
				InteractionFeedback.spawn_burst(_overlay_layer, r_target.position + r_target.size * 0.5)
		PuzzleRuleData.ActionType.HIDE_OBJECT:
			if r_target != null:
				r_target.set_revealed(false)
		PuzzleRuleData.ActionType.TRANSFORM_OBJECT:
			if objects_by_id.has(source_id):
				(objects_by_id[source_id] as PuzzleObjectNode).set_revealed(false)
			if r_target != null:
				r_target.set_state(rule.result_value)
				InteractionFeedback.spawn_burst(_overlay_layer, r_target.position + r_target.size * 0.5)
		PuzzleRuleData.ActionType.ADVANCE_STEP:
			current_step += 1
			if r_target != null:
				InteractionFeedback.spawn_burst(_overlay_layer, r_target.position + r_target.size * 0.5)
				if not rule.result_value.is_empty():
					r_target.set_state(rule.result_value)
		PuzzleRuleData.ActionType.WRONG_ATTEMPT:
			if r_target != null:
				r_target.play_wrong_shake()
			notify_wrong(rule.feedback_text)
		PuzzleRuleData.ActionType.TOGGLE_OBJECTS:
			for tid in rule.result_target_id.split(","):
				var clean_id := tid.strip_edges()
				if objects_by_id.has(clean_id):
					var node: PuzzleObjectNode = objects_by_id[clean_id]
					node.set_state("on" if node.state != "on" else "off")
			_check_expected_states()


func _check_goals_victory() -> void:
	if definition.required_goals.is_empty():
		return
	if definition.solution_mode == PuzzleDefinition.SolutionMode.ANY_GOAL:
		for g in definition.required_goals:
			if completed_goals.has(g):
				_trigger_win()
				return
	elif definition.solution_mode == PuzzleDefinition.SolutionMode.ALL_GOALS:
		for g in definition.required_goals:
			if not completed_goals.has(g):
				return
		_trigger_win()


func _trigger_win() -> void:
	_spawn_success_sparks()
	mark_solved()


func _spawn_success_sparks() -> void:
	var c := size * 0.5
	var colors := [Color(1.0, 0.86, 0.22), Color(0.36, 0.90, 0.45), Color(0.45, 0.82, 1.0), Color(1.0, 0.52, 0.65)]
	for i in range(28):
		var ang := randf() * TAU
		var spd := randf_range(120.0, 360.0)
		_success_sparks.append({
			"pos": c,
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"color": colors[i % colors.size()],
			"radius": randf_range(6.0, 12.0),
			"life": randf_range(0.55, 0.95),
		})


func _draw_overlay() -> void:
	# Light beam chain visualization
	if definition != null and definition.enable_light_beam_visual and definition.beam_chain_ids.size() >= 2:
		for i in range(definition.beam_chain_ids.size() - 1):
			var cur_obj: PuzzleObjectNode = objects_by_id.get(definition.beam_chain_ids[i], null)
			var nxt_obj: PuzzleObjectNode = objects_by_id.get(definition.beam_chain_ids[i + 1], null)
			if cur_obj == null or nxt_obj == null:
				break
			var p1 := cur_obj.global_position - _overlay_layer.global_position + cur_obj.size * 0.5
			var p2 := nxt_obj.global_position - _overlay_layer.global_position + nxt_obj.size * 0.5
			_overlay_layer.draw_line(p1, p2, Color(definition.beam_color.r, definition.beam_color.g, definition.beam_color.b, 0.35), 18.0, true)
			_overlay_layer.draw_line(p1, p2, definition.beam_color, 6.0, true)
			if nxt_obj.data.can_rotate and not _is_angle_aligned(nxt_obj.current_rotation_deg, nxt_obj.data.target_rotation_deg):
				break

	# Live balance scale beam
	if definition != null and definition.enable_live_scale_pans:
		var ls: PuzzleSlotNode = slots_by_id.get(definition.scale_left_slot_id, null)
		var rs: PuzzleSlotNode = slots_by_id.get(definition.scale_right_slot_id, null)
		if ls != null and rs != null:
			var lp := ls.global_position - _overlay_layer.global_position + Vector2(ls.size.x * 0.5, ls.size.y + 12)
			var rp := rs.global_position - _overlay_layer.global_position + Vector2(rs.size.x * 0.5, rs.size.y + 12)
			var mid := (lp + rp) * 0.5
			var half_span := (rp.x - lp.x) * 0.5
			var p_l := mid + Vector2(-cos(_scale_tilt) * half_span, -sin(_scale_tilt) * half_span)
			var p_r := mid + Vector2(cos(_scale_tilt) * half_span, sin(_scale_tilt) * half_span)
			_overlay_layer.draw_line(mid, mid + Vector2(0, 68), Color(0.75, 0.55, 0.20), 12.0, true)
			_overlay_layer.draw_line(p_l, p_r, Color(0.90, 0.70, 0.22), 10.0, true)
			_overlay_layer.draw_circle(mid, 12.0, Color(0.45, 0.25, 0.14))

	# Draw active wire connections
	for pair in _connections:
		var a_obj: PuzzleObjectNode = objects_by_id.get(pair[0], null)
		var b_obj: PuzzleObjectNode = objects_by_id.get(pair[1], null)
		if a_obj != null and b_obj != null:
			var pa := a_obj.global_position - _overlay_layer.global_position + Vector2(a_obj.size.x * 0.5, a_obj.size.y - 10)
			var pb := b_obj.global_position - _overlay_layer.global_position + Vector2(b_obj.size.x * 0.5, b_obj.size.y - 10)
			_overlay_layer.draw_line(pa, pb, Color(0.24, 0.13, 0.08), 14.0, true)
			_overlay_layer.draw_line(pa, pb, Color(0.98, 0.78, 0.22), 8.0, true)

	if _active_connect_from != null:
		var start := _active_connect_from.global_position - _overlay_layer.global_position + Vector2(_active_connect_from.size.x * 0.5, _active_connect_from.size.y - 10)
		_overlay_layer.draw_line(start, _active_connect_pos, Color(1.0, 0.88, 0.35), 8.0, true)

	# Draw freehand path
	if _path_points.size() >= 2:
		_overlay_layer.draw_polyline(_path_points, Color(0.24, 0.13, 0.08, 0.55), 16.0, true)
		_overlay_layer.draw_polyline(_path_points, Color(1.0, 0.82, 0.22, 0.95), 9.0, true)

	# Draw success sparkles
	for sp in _success_sparks:
		var alpha := clampf(float(sp["life"]) * 1.4, 0.0, 1.0)
		var col: Color = sp["color"]
		col.a = alpha
		_overlay_layer.draw_circle(sp["pos"], float(sp["radius"]), col)
