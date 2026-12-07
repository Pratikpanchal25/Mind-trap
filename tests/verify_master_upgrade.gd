extends SceneTree
## Comprehensive Godot 4.7.2 headless verification for Riddle Challenge, Special Milestones, AnswerValidator, and Save v2.
## Run with: godot --headless --path . --script res://tests/verify_master_upgrade.gd

var _passed: int = 0
var _failed: int = 0


func _init() -> void:
	call_deferred("_run")


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("[FAIL] ", msg)


func _run() -> void:
	print("=== Mind Trap Master Upgrade Verification ===")
	var ch_mgr := root.get_node_or_null("ChallengeManager")
	var save_mgr := root.get_node_or_null("SaveManager")
	var game_mgr := root.get_node_or_null("GameManager")
	_assert(ch_mgr != null and save_mgr != null and game_mgr != null, "Autoloads loaded cleanly")
	if ch_mgr == null or save_mgr == null:
		quit(1)
		return

	save_mgr.reset_progress()

	# 1. Riddle catalog checks
	var main_riddles: Array[RiddleData] = ch_mgr.get_riddles_filtered("", -1, false)
	_assert(main_riddles.size() == 48, "48 curated main riddles loaded")
	for cat: String in RiddleData.CATEGORIES:
		var st: Dictionary = ch_mgr.get_riddle_category_stats(cat, -1)
		_assert(int(st["total"]) == 6, "Category %s has 6 riddles" % cat)

	# 2. AnswerValidator natural-language tests
	var r0: RiddleData = main_riddles[0]
	_assert(bool(AnswerValidator.validate_riddle_answer("It's bald!", r0)["matched"]), "Flexible validation strips 'Its'")
	_assert(bool(AnswerValidator.validate_riddle_answer("No hair", r0)["matched"]), "Accepted answer matches")
	_assert(not bool(AnswerValidator.validate_riddle_answer("umbrella", r0)["matched"]), "Wrong riddle answer rejected")

	# 3. Anti-farming coin checks on Riddles
	var coins_before: int = save_mgr.coins
	var o1: Dictionary = ch_mgr.complete_riddle(r0, false, 12.0)
	_assert(int(o1["coins"]) == r0.reward_coins and save_mgr.coins == coins_before + r0.reward_coins, "First riddle solve awards coins")
	var o2: Dictionary = ch_mgr.complete_riddle(r0, false, 9.0)
	_assert(int(o2["coins"]) == 0, "Replay of solved riddle gives 0 duplicate coins")

	# 4. Scene loading checks for all remaining screens
	for sc_path: String in [
		GameManager.SCENE_MAIN_MENU,
		GameManager.SCENE_RIDDLE_HUB,
		GameManager.SCENE_RIDDLE_SCREEN,
	]:
		var ps := load(sc_path) as PackedScene
		_assert(ps != null, "Scene loads cleanly: %s" % sc_path)

	# 5. Special challenge milestone checks
	var specs := [10, 30]
	for lid: int in specs:
		var sp: Dictionary = ch_mgr.get_special_challenge_after_level(lid)
		_assert(not sp.is_empty(), "Special milestone registered at Level %d" % lid)

	# 8. Mobile responsive stage scaling & touch target assertions
	_assert(PuzzleInteractionController.MIN_TOUCH_SIZE.x >= 150.0 and PuzzleInteractionController.MIN_TOUCH_SIZE.y >= 150.0, "Expanded mobile touch targets >= 150px")
	var sr := PuzzleInteractionController.compute_uniform_stage_rect(Vector2(972, 1080), Vector2(1000, 900), 10.0)
	_assert(absf(sr.size.x / 1000.0 - sr.size.y / 900.0) < 0.001, "Uniform stage scaling preserves 1:1 aspect ratio")
	_assert(absf((sr.position.x + sr.size.x * 0.5) - 486.0) < 1.0 and absf((sr.position.y + sr.size.y * 0.5) - 540.0) < 1.0, "Uniform stage rect is centered in PlayAreaStage")

	save_mgr.reset_progress()
	print("=== Master Summary: %d passed, %d failed ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
