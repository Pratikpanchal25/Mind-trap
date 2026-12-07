extends SceneTree
## Headless integration test suite testing all 30 redesigned Mind Trap Visual Puzzles in Godot 4.7.2.
## Run with: godot --headless --path . --script res://tests/verify_50_puzzles.gd

const RUNNER_SCENE := preload("res://levels/engine/puzzle_runner.tscn")

var _passed: int = 0
var _failed: int = 0


func _init() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	print("=== Mind Trap 30-Puzzle Reboot Verification Suite ===")
	var lvl_mgr := root.get_node_or_null("LevelManager")
	var save_mgr := root.get_node_or_null("SaveManager")
	if lvl_mgr == null or save_mgr == null:
		printerr("[FAIL] Missing LevelManager or SaveManager autoloads")
		quit(1)
		return

	save_mgr.reset_progress()
	var levels: Array[LevelData] = lvl_mgr.get_all_levels()
	_assert(levels.size() == 30, "Catalog has exactly 30 curated levels")

	for ld in levels:
		_assert(ld.hints.size() == 3, "L%d has 3 progressive hints" % ld.level_id)
		_assert(ResourceLoader.exists(ld.background_path), "L%d background exists" % ld.level_id)
		_assert(lvl_mgr.has_playable_scene(ld.level_id), "L%d is playable" % ld.level_id)

	for ld in levels:
		if ld.puzzle_definition != null:
			await _test_data_level(ld)
		else:
			await _test_custom_scene(ld)

	lvl_mgr.active_level_id = 1
	lvl_mgr.complete_active_level(10.0)
	_assert(save_mgr.is_level_unlocked(2), "Progression unlocks Level 2")
	save_mgr.load_game()
	_assert(save_mgr.is_level_completed(1), "Save/load persists Level 1 completion")
	save_mgr.reset_progress()

	print("=== Summary: %d passed, %d failed ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("[FAIL] ", msg)


func _test_custom_scene(ld: LevelData) -> void:
	var packed := load(ld.scene_path) as PackedScene
	_assert(packed != null, "L%d custom scene loads" % ld.level_id)
	if packed == null:
		return
	var node := packed.instantiate() as BasePuzzle
	node.size = Vector2(1024, 1800)
	root.add_child(node)
	await process_frame
	_assert(not node.is_solved, "L%d starts unsolved" % ld.level_id)

	match ld.level_id:
		2:
			node._on_valve_turned(null)
		5:
			node._sticks[7].current_slot_idx = 0
			node._sticks[8].current_slot_idx = 8
			node._check_solved()
		7:
			var apple: Control = node.get_node("AppleProp")
			var head: Control = node.get_node("GiraffeHead")
			head.global_position = apple.global_position
			node._on_head_dragged(head, apple.global_position + apple.size * 0.5)
		11:
			var rc := node._rock_center
			node._on_honey_dropped(null, node.global_position + rc)
			node._fly_stuck = true
			node._on_frog_tapped(null)
		16:
			node._target_water = 0.92
			node._water_level = 0.86
			node._process(0.05)
		17:
			# Stick 3 in movable_initial=[0,1,3,4,5,6...] corresponds to slot 4 (6 bottom-left) -> move to 8 ('+' vertical)
			for st in node._sticks:
				if st.current_slot_idx == 4:
					st.current_slot_idx = 8
					break
			node._check_solved()
		20:
			node._on_door_tapped(null)
			node._milk_carton.position = Vector2(800, 1200)
			node._cake_box.position = Vector2(800, 1400)
			node._on_elephant_dropped(null, node._fridge_rect.get_center() + node.global_position)
			node._on_door_tapped(null)
		26:
			node._rot_steps = 2
			node._drop_crown()
			node._crown_prop.position.y = node._floor_y + 10.0
			node._process(0.05)
		29:
			node._on_item_tapped("duck"); node._on_sail_pressed()
			node._on_sail_pressed()
			node._on_item_tapped("fox"); node._on_sail_pressed()
			node._on_item_tapped("duck"); node._on_sail_pressed()
			node._on_item_tapped("corn"); node._on_sail_pressed()
			node._on_sail_pressed()
			node._on_item_tapped("duck"); node._on_sail_pressed()

	_assert(node.is_solved, "L%d custom scene solves via expected solution" % ld.level_id)
	node.queue_free()


func _test_data_level(ld: LevelData) -> void:
	var r := RUNNER_SCENE.instantiate() as PuzzleRunner
	r.size = Vector2(1024, 1800)
	r.definition = ld.puzzle_definition
	root.add_child(r)
	await process_frame
	_assert(not r.is_solved, "L%d starts unsolved" % ld.level_id)
	_solve_data_level(r, ld.level_id)
	_assert(r.is_solved, "L%d solves via expected interaction" % ld.level_id)
	r.build_puzzle(ld.puzzle_definition)
	_assert(not r.is_solved and r.current_step == 0, "L%d restarts cleanly" % ld.level_id)
	r.queue_free()


func _drop(r: PuzzleRunner, src_id: String, tgt_id: String) -> void:
	var src: PuzzleObjectNode = r.objects_by_id[src_id]
	var tgt: Control = r.objects_by_id.get(tgt_id, r.slots_by_id.get(tgt_id, null))
	r._on_obj_dropped(src, tgt.global_position + tgt.size * 0.5)


func _move_away(r: PuzzleRunner, src_id: String) -> void:
	var src: PuzzleObjectNode = r.objects_by_id[src_id]
	src.position = src.home_position + Vector2(360, 0)
	r._on_obj_dragged(src, src.get_global_center())


func _tap(r: PuzzleRunner, id_str: String) -> void:
	var obj: PuzzleObjectNode = r.objects_by_id[id_str]
	obj._handle_tap()


func _connect(r: PuzzleRunner, a_id: String, b_id: String) -> void:
	var a: PuzzleObjectNode = r.objects_by_id[a_id]
	var b: PuzzleObjectNode = r.objects_by_id[b_id]
	r._on_connect_started(a, a.get_global_center())
	r._on_connect_ended(a, b.get_global_center())


func _solve_data_level(r: PuzzleRunner, lid: int) -> void:
	match lid:
		1:
			_drop(r, "leo", "globe")
		3:
			_move_away(r, "cloud")
		4:
			_move_away(r, "pot")
		6:
			_move_away(r, "dumbbell")
		8:
			_drop(r, "grip", "jar"); _tap(r, "jar")
		9:
			_drop(r, "dome", "cake")
		10:
			_drop(r, "brush", "a1"); _drop(r, "a1", "leo")
		12:
			_drop(r, "mouse", "elephant")
		13:
			_move_away(r, "cloud"); _drop(r, "lens", "campfire")
		14:
			_move_away(r, "napkin"); _tap(r, "bear")
		15:
			_connect(r, "battery", "resistor"); _connect(r, "resistor", "led"); _tap(r, "power_switch")
		18:
			_tap(r, "fan"); _drop(r, "fan", "balloon")
		19:
			_tap(r, "flashlight")
			for _i in range(7): _tap(r, "d1")
			for _i in range(2): _tap(r, "d2")
			for _i in range(9): _tap(r, "d3")
		21:
			_move_away(r, "cabinet"); _drop(r, "wrench", "valve")
		22:
			_drop(r, "plank", "gap"); _drop(r, "rope", "gap"); _tap(r, "leo")
		23:
			_move_away(r, "pillow"); _drop(r, "pacifier", "baby")
		24:
			_drop(r, "mattress", "land"); _tap(r, "kitty")
		25:
			_tap(r, "sw1"); _tap(r, "sw2"); _tap(r, "b3")
		27:
			_move_away(r, "painting"); _tap(r, "bolt_btn"); _tap(r, "door")
		28:
			_drop(r, "g3", "cushion")
		30:
			_tap(r, "lamp"); _drop(r, "lamp", "ice"); _drop(r, "bone", "dog"); _drop(r, "vkey", "vault")
