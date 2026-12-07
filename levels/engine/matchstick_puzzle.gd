extends BasePuzzle
## Reusable interactive matchstick puzzle supporting upright chair geometry (L05) and equation fix (L17).

const VIRTUAL_BOARD := Vector2(1000.0, 1400.0)

@export_enum("chair", "equation") var mode: String = "chair"

var _slots: Array[Dictionary] = [] # {"center": Vector2, "angle": float, "len": float}
var _solution_slot_sets: Array[Array] = []
var _sticks: Array[MatchstickNode] = []
var _dragging_stick: MatchstickNode = null
var _hover_slot: int = -1


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_relayout)
	_build_board()


func cancel_interactions() -> void:
	_dragging_stick = null
	_hover_slot = -1
	_relayout()
	queue_redraw()


func _build_board() -> void:
	for c in get_children():
		c.queue_free()
	_sticks.clear()
	_slots.clear()
	_solution_slot_sets.clear()

	if mode == "chair":
		_setup_chair_data()
	else:
		_setup_equation_data()

	_relayout()


func _add_slot(cx: float, cy: float, angle_deg: float, length_px: float) -> void:
	_slots.append({
		"center": Vector2(cx, cy),
		"angle": angle_deg,
		"len": length_px,
	})


func _spawn_stick(sid: String, slot_idx: int, locked: bool = false) -> void:
	var s_def: Dictionary = _slots[slot_idx]
	var node := MatchstickNode.new()
	add_child(node)
	node.configure(sid, float(s_def["len"]), float(s_def["angle"]), slot_idx, locked)
	node.drag_started.connect(_on_stick_drag_started)
	node.dragged.connect(_on_stick_dragged)
	node.dropped.connect(_on_stick_dropped)
	node.tapped.connect(_on_stick_tapped)
	_sticks.append(node)


func _setup_chair_data() -> void:
	# 9 target slots (0..8) for crisp isometric 3D upright chair + 2 starting misplaced slots (9, 10)
	_add_slot(550.0, 260.0, 0.0, 265.0)     # 0: backrest top (initially empty)
	_add_slot(410.0, 400.0, 90.0, 265.0)    # 1: backrest left
	_add_slot(690.0, 400.0, 90.0, 265.0)    # 2: backrest right
	_add_slot(550.0, 540.0, 0.0, 265.0)     # 3: seat back
	_add_slot(325.0, 637.5, -48.9, 255.0)   # 4: seat left slant
	_add_slot(605.0, 637.5, -48.9, 255.0)   # 5: seat right slant
	_add_slot(380.0, 735.0, 0.0, 265.0)     # 6: seat front
	_add_slot(240.0, 875.0, 90.0, 265.0)    # 7: front-left leg
	_add_slot(520.0, 875.0, 90.0, 265.0)    # 8: front-right leg (initially empty)
	_add_slot(380.0, 1015.0, 0.0, 265.0)    # 9: misplaced bottom stretcher (move -> 0)
	_add_slot(240.0, 595.0, -90.0, 265.0)   # 10: misplaced upward arm-post (move -> 8)

	var initial_slots := [1, 2, 3, 4, 5, 6, 7, 9, 10]
	for i in range(initial_slots.size()):
		_spawn_stick("chair_%d" % i, initial_slots[i], false)
	_solution_slot_sets.append([0, 1, 2, 3, 4, 5, 6, 7, 8])


func _setup_equation_data() -> void:
	# Giant matchstick equation "6 - 4 = 9" -> Move 1 stick (6's lower-left -> '+' vertical) to make "5 + 4 = 9"
	var sl := 112.0
	# Digit '6' (slots 0..6, slot 2 = upper-right initially empty)
	_add_slot(168.0, 530.0, 0.0, sl)    # 0: 6 top
	_add_slot(105.0, 594.0, 90.0, sl)   # 1: 6 top-left
	_add_slot(231.0, 594.0, 90.0, sl)   # 2: 6 top-right (empty)
	_add_slot(168.0, 658.0, 0.0, sl)    # 3: 6 middle
	_add_slot(105.0, 722.0, 90.0, sl)   # 4: 6 bottom-left (move -> 8!)
	_add_slot(231.0, 722.0, 90.0, sl)   # 5: 6 bottom-right
	_add_slot(168.0, 786.0, 0.0, sl)    # 6: 6 bottom
	# Operator '-' / '+' (slots 7..8)
	_add_slot(378.0, 658.0, 0.0, sl)    # 7: minus horiz
	_add_slot(378.0, 658.0, 90.0, sl)   # 8: plus vert (empty!)
	# Digit '4' (slots 9..12)
	_add_slot(506.0, 594.0, 90.0, sl)   # 9: 4 top-left
	_add_slot(569.0, 658.0, 0.0, sl)    # 10: 4 mid
	_add_slot(632.0, 594.0, 90.0, sl)   # 11: 4 top-right
	_add_slot(632.0, 722.0, 90.0, sl)   # 12: 4 bottom-right
	# Equals '=' (slots 13..14, locked!)
	_add_slot(745.0, 634.0, 0.0, 86.0)  # 13: = top (locked)
	_add_slot(745.0, 682.0, 0.0, 86.0)  # 14: = bot (locked)
	# Digit '9' (slots 15..21, slot 19 = bottom-left initially empty)
	_add_slot(886.0, 530.0, 0.0, sl)    # 15: 9 top
	_add_slot(823.0, 594.0, 90.0, sl)   # 16: 9 top-left
	_add_slot(949.0, 594.0, 90.0, sl)   # 17: 9 top-right
	_add_slot(886.0, 658.0, 0.0, sl)    # 18: 9 mid
	_add_slot(823.0, 722.0, 90.0, sl)   # 19: 9 bottom-left (empty)
	_add_slot(949.0, 722.0, 90.0, sl)   # 20: 9 bottom-right
	_add_slot(886.0, 786.0, 0.0, sl)    # 21: 9 bottom

	var movable_initial := [0, 1, 3, 4, 5, 6, 7, 9, 10, 11, 12, 15, 16, 17, 18, 20, 21]
	for idx in movable_initial:
		_spawn_stick("eq_%d" % idx, idx, false)
	_spawn_stick("eq_13", 13, true)
	_spawn_stick("eq_14", 14, true)

	# Valid 5 + 4 = 9 uses: [0, 1, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 20, 21]
	_solution_slot_sets.append([0, 1, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 20, 21])


func _get_board_rect() -> Rect2:
	var sz := size if size.x > 20.0 and size.y > 20.0 else VIRTUAL_BOARD
	return PuzzleInteractionController.compute_uniform_stage_rect(sz, VIRTUAL_BOARD, 16.0)


func _relayout() -> void:
	if _slots.is_empty():
		return
	var br := _get_board_rect()
	var sc := br.size.x / VIRTUAL_BOARD.x
	for st: MatchstickNode in _sticks:
		if st == _dragging_stick:
			continue
		var s_def: Dictionary = _slots[st.current_slot_idx]
		st.configure(st.stick_id, float(s_def["len"]) * sc, float(s_def["angle"]), st.current_slot_idx, st.locked)
		var world_c := br.position + Vector2(s_def["center"]) * sc
		st.position = world_c - st.size * 0.5
	queue_redraw()


func _is_slot_occupied(slot_idx: int, ignore_stick: MatchstickNode = null) -> bool:
	for st: MatchstickNode in _sticks:
		if st != ignore_stick and st.current_slot_idx == slot_idx:
			return true
	return false


func _find_nearest_open_slot(global_c: Vector2, stick: MatchstickNode) -> int:
	var br := _get_board_rect()
	var sc := br.size.x / VIRTUAL_BOARD.x
	var local_c := global_c - global_position
	var best_idx := -1
	var best_d := 125.0 * sc
	for i in range(_slots.size()):
		if i != stick.current_slot_idx and _is_slot_occupied(i, stick):
			continue
		var slot_c := br.position + Vector2(_slots[i]["center"]) * sc
		var d := local_c.distance_to(slot_c)
		if d < best_d:
			best_d = d
			best_idx = i
	return best_idx


func _on_stick_drag_started(stick: MatchstickNode) -> void:
	_dragging_stick = stick
	_hover_slot = stick.current_slot_idx
	queue_redraw()


func _on_stick_dragged(stick: MatchstickNode, global_c: Vector2) -> void:
	_hover_slot = _find_nearest_open_slot(global_c, stick)
	queue_redraw()


func _on_stick_tapped(_stick: MatchstickNode) -> void:
	if is_solved:
		return
	notify_wrong("Drag a matchstick to move it into a new spot!")


func _on_stick_dropped(stick: MatchstickNode, global_c: Vector2) -> void:
	var target_idx := _find_nearest_open_slot(global_c, stick)
	_dragging_stick = null
	_hover_slot = -1
	if target_idx >= 0 and not _is_slot_occupied(target_idx, stick):
		if target_idx != stick.current_slot_idx:
			AudioManager.play_sfx("pop")
		stick.current_slot_idx = target_idx
	_relayout()
	_check_solved()


func _check_solved() -> void:
	if is_solved:
		return
	var occ: Array[int] = []
	for st: MatchstickNode in _sticks:
		occ.append(st.current_slot_idx)
	occ.sort()
	for target_arr: Array in _solution_slot_sets:
		if occ == target_arr:
			InteractionFeedback.spawn_burst(self, size * 0.5)
			mark_solved()
			return


func _draw() -> void:
	if _dragging_stick == null:
		return
	var br := _get_board_rect()
	var sc := br.size.x / VIRTUAL_BOARD.x
	for i in range(_slots.size()):
		if i != _dragging_stick.current_slot_idx and _is_slot_occupied(i, _dragging_stick):
			continue
		var s_def: Dictionary = _slots[i]
		var slot_c := br.position + Vector2(s_def["center"]) * sc
		var rad := deg_to_rad(float(s_def["angle"]))
		var half_d := Vector2(cos(rad), sin(rad)) * (float(s_def["len"]) * sc * 0.44)
		var is_hover := (i == _hover_slot)
		var col := Color(0.98, 0.72, 0.16, 0.55) if is_hover else Color(0.68, 0.62, 0.55, 0.25)
		draw_line(slot_c - half_d, slot_c + half_d, col, 18.0 if is_hover else 12.0, true)
		draw_circle(slot_c, 22.0 if is_hover else 15.0, col)
