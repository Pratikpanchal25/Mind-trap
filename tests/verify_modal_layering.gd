extends SceneTree
## Headless verification for modal CanvasLayer hierarchy, HUD z-order, dim overlay blocking, and pause/resume flow on Level 21.
## Run with: godot --headless --path . --script res://tests/verify_modal_layering.gd

const GAMEPLAY_SCENE := preload("res://scenes/screens/gameplay_screen.tscn")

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
	print("=== Mind Trap Modal Layering & Hierarchy Verification ===")
	var lvl_mgr := root.get_node_or_null("LevelManager")
	var game_mgr := root.get_node_or_null("GameManager")
	_assert(lvl_mgr != null and game_mgr != null, "Autoloads loaded cleanly")
	if lvl_mgr == null or game_mgr == null:
		quit(1)
		return

	lvl_mgr.active_level_id = 21
	var gp := GAMEPLAY_SCENE.instantiate()
	root.add_child(gp)
	await process_frame
	await process_frame

	_assert(gp._header.z_index == 200 and gp._instruction_banner.z_index == 200 and gp._controls.z_index == 200, "HUD and instructions render above gameplay objects (z_index=200)")
	_assert(gp.get_node("ToastLayer") is CanvasLayer and (gp.get_node("ToastLayer") as CanvasLayer).layer == 10, "ToastLayer sits on CanvasLayer layer 10")
	_assert(not game_mgr.is_modal_open() and not gp._is_paused, "No modal open initially on Level 21")

	# 1. Open Pause popup
	gp._on_pause_pressed()
	await process_frame
	var pause := gp.get_node_or_null("PauseMenu") as CanvasLayer
	_assert(pause != null and pause.layer >= 20, "PauseMenu is on dedicated CanvasLayer >= 20")
	_assert((pause.get_node("OverlayRoot/Backdrop") as Control).mouse_filter == Control.MOUSE_FILTER_STOP, "Pause Backdrop stops underlying pointer events")
	_assert(game_mgr.is_modal_open() and gp._is_paused, "Pause pauses gameplay and registers modal")
	pause._on_resume()
	await process_frame
	_assert(not game_mgr.is_modal_open() and not gp._is_paused, "Closing Pause resumes gameplay")

	# 2. Open Hint popup + stacked Shop popup
	var l21 := lvl_mgr.get_active_level()
	gp._hint_tier_unlocked = 1
	gp._open_hint_popup(l21)
	await process_frame
	var hint_p := gp.get_node_or_null("HintPopup") as CanvasLayer
	_assert(hint_p != null and hint_p.layer >= 25, "HintPopup is on dedicated CanvasLayer >= 25")
	gp._on_shop_requested()
	await process_frame
	var shop_p := gp.get_node_or_null("ShopStubPopup") as CanvasLayer
	_assert(shop_p != null and shop_p.layer > hint_p.layer, "ShopStubPopup layers above HintPopup")
	shop_p._close()
	await create_timer(0.25).timeout
	_assert(game_mgr.is_modal_open() and gp._is_paused, "Closing Shop keeps Hint open and gameplay paused")
	hint_p._close()
	await create_timer(0.25).timeout
	_assert(not game_mgr.is_modal_open() and not gp._is_paused, "Closing Hint restores gameplay cleanly")

	# 3. LevelCompleteOverlay layer check
	gp._on_puzzle_solved()
	await create_timer(0.75).timeout
	var complete_ov := gp.get_node_or_null("LevelCompleteOverlay") as CanvasLayer
	_assert(complete_ov != null and complete_ov.layer >= 20, "LevelCompleteOverlay is on dedicated CanvasLayer >= 20")
	_assert(game_mgr.is_modal_open(), "LevelCompleteOverlay registers active modal")

	gp.queue_free()
	print("=== Modal Verification Summary: %d passed, %d failed ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
