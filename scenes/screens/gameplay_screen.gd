extends Control
## Unified Gameplay screen coordinating GameplayBackground, InstructionBanner, PlayAreaMat, HeroCharacter, and GameplayControls.

const PAUSE_MENU_SCENE := preload("res://ui/popups/pause_menu.tscn")
const HINT_POPUP_SCENE := preload("res://ui/popups/hint_popup.tscn")
const COMPLETE_OVERLAY_SCENE := preload("res://ui/popups/level_complete_overlay.tscn")
const SHOP_POPUP_SCENE := preload("res://ui/popups/shop_stub_popup.tscn")
const PUZZLE_RUNNER_SCENE := preload("res://levels/engine/puzzle_runner.tscn")

@onready var _gameplay_bg: GameplayBackground = $GameplayBackground
@onready var _safe_area: VBoxContainer = $SafeArea
@onready var _header: ScreenHeader = $SafeArea/ScreenHeader

@onready var _instruction_banner: InstructionBanner = $SafeArea/InstructionBanner
@onready var _stage_area: Control = $SafeArea/StageArea
@onready var _play_area_mat: PanelContainer = $SafeArea/StageArea/PlayAreaMat
@onready var _hero: HeroCharacter = $SafeArea/StageArea/HeroCharacter
@onready var _full_stage: Control = $SafeArea/StageArea/FullStage
@onready var _play_area_stage: Control = $SafeArea/StageArea/PlayAreaStage

@onready var _controls: GameplayControls = $SafeArea/GameplayControls
@onready var _feedback_label: Label = $ToastLayer/FeedbackToast

var _active_puzzle: BasePuzzle = null
var _elapsed_time: float = 0.0
var _is_paused: bool = false
var _hint_tier_unlocked: int = 0
var _active_hint_popup: Control = null


func _ready() -> void:
	resized.connect(func(): MindTrapTheme.apply_mobile_safe_area(_safe_area, self))
	MindTrapTheme.apply_mobile_safe_area(_safe_area, self)
	_style_hud()
	_header.back_pressed.connect(func(): GameManager.go_to_level_select())
	_header.shop_requested.connect(_on_shop_requested)
	_header.action_pressed.connect(_on_pause_pressed)
	_controls.restart_pressed.connect(_on_restart_pressed)
	_controls.hint_pressed.connect(_on_hint_pressed)
	_controls.skip_pressed.connect(_on_skip_pressed)
	_stage_area.resized.connect(_layout_stage)

	SaveManager.hints_changed.connect(_refresh_hint_badge)
	_refresh_hint_badge(SaveManager.hints)
	_load_active_level()
	call_deferred("_layout_stage")


func _process(delta: float) -> void:
	if not _is_paused and _active_puzzle != null and not _active_puzzle.is_solved:
		_elapsed_time += delta


func _style_hud() -> void:
	_play_area_mat.visible = false
	_hero.visible = false
	_feedback_label.add_theme_font_override("font", MindTrapTheme.get_bold_font())
	_feedback_label.add_theme_color_override("font_color", MindTrapTheme.COL_TEXT_DARK)
	_feedback_label.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.92, 1.0))
	_feedback_label.add_theme_constant_override("outline_size", 10)
	_feedback_label.visible = false
	for hud_ctrl: Control in [_header, _instruction_banner, _controls]:
		hud_ctrl.z_as_relative = false
		hud_ctrl.z_index = 200
	_hero.z_as_relative = false
	_hero.z_index = 120


func _load_active_level() -> void:
	for child in _full_stage.get_children():
		child.queue_free()
	for child in _play_area_stage.get_children():
		child.queue_free()

	_elapsed_time = 0.0
	_hint_tier_unlocked = 0
	_is_paused = false
	_active_puzzle = null

	var data := LevelManager.get_active_level()
	if data == null:
		push_error("GameplayScreen: No active LevelData found.")
		return

	_gameplay_bg.configure(data.background_path, data.env_particles, data.env_tint)

	_header.set_title("Level %d" % data.level_id)
	_instruction_banner.set_prompt(data.prompt_text)
	_hero.show_pencil_behind_ear = false
	var start_expr := data.initial_expression as HeroCharacter.Mood
	_hero.set_expression(start_expr, start_expr == HeroCharacter.Mood.THINKING, false)

	if data.puzzle_definition != null and data.puzzle_definition is PuzzleDefinition:
		var runner := PUZZLE_RUNNER_SCENE.instantiate() as PuzzleRunner
		runner.definition = data.puzzle_definition
		_play_area_stage.add_child(runner)
		_active_puzzle = runner
	elif not data.scene_path.is_empty() and ResourceLoader.exists(data.scene_path):
		var packed := load(data.scene_path) as PackedScene
		if packed != null:
			_active_puzzle = packed.instantiate() as BasePuzzle
			_play_area_stage.add_child(_active_puzzle)
	else:
		_show_feedback("Puzzle not yet built for Level %d." % data.level_id)
		return

	if _active_puzzle != null:
		_active_puzzle.puzzle_solved.connect(_on_puzzle_solved)
		_active_puzzle.wrong_attempt.connect(_on_wrong_attempt)
		if _active_puzzle.has_signal("character_reaction") and not _active_puzzle.character_reaction.is_connected(_on_character_reaction):
			_active_puzzle.character_reaction.connect(_on_character_reaction)
	call_deferred("_layout_stage")


func _layout_stage() -> void:
	var st_sz := _stage_area.size
	if st_sz.x < 20.0 or st_sz.y < 20.0:
		return
	var stage_rect := Rect2(Vector2.ZERO, st_sz)
	_play_area_mat.position = stage_rect.position
	_play_area_mat.size = stage_rect.size
	_play_area_stage.position = Vector2.ZERO
	_play_area_stage.size = st_sz

	if _active_puzzle != null and _active_puzzle.has_method("apply_stage_rects"):
		_active_puzzle.call("apply_stage_rects", stage_rect, 0.0)


func _refresh_hint_badge(amount: int) -> void:
	_controls.set_hint_count(amount)


func _on_puzzle_solved() -> void:
	_hero.set_expression(HeroCharacter.Mood.HAPPY, false, true)
	var result := LevelManager.complete_active_level(_elapsed_time)

	await get_tree().create_timer(0.65).timeout
	var overlay := COMPLETE_OVERLAY_SCENE.instantiate()
	add_child(overlay)
	overlay.setup(
		LevelManager.active_level_id,
		int(result.get("stars", 3)),
		int(result.get("coins", 25)),
		bool(result.get("has_next", false)),
		str(result.get("feedback", "Brilliant lateral thinking!"))
	)
	overlay.next_level_requested.connect(_on_next_level)
	overlay.replay_requested.connect(_load_active_level)


func _on_wrong_attempt(feedback: String) -> void:
	_hero.set_expression(HeroCharacter.Mood.SURPRISED, false, false)
	if not feedback.is_empty():
		_show_feedback(feedback)
	await get_tree().create_timer(1.1).timeout
	if _active_puzzle != null and not _active_puzzle.is_solved:
		_hero.set_expression(HeroCharacter.Mood.THINKING, true, false)


func _on_character_reaction(expr: int, with_bubble: bool, with_bulb: bool) -> void:
	_hero.set_expression(expr as HeroCharacter.Mood, with_bubble, with_bulb)


func _on_next_level() -> void:
	var next_id := LevelManager.active_level_id + 1
	if LevelManager.has_playable_scene(next_id):
		LevelManager.start_level(next_id)
	else:
		GameManager.go_to_level_select()


func _on_restart_pressed() -> void:
	if GameManager.is_modal_open():
		return
	_load_active_level()


func _on_hint_pressed() -> void:
	if GameManager.is_modal_open():
		return
	var data := LevelManager.get_active_level()
	if data == null:
		return

	if _hint_tier_unlocked == 0:
		if not _try_spend_for_hint():
			return
		_hint_tier_unlocked = 1

	_open_hint_popup(data)


func _try_spend_for_hint() -> bool:
	if SaveManager.consume_hint():
		AudioManager.play_hint()
		return true
	if SaveManager.spend_coins(LevelManager.HINT_COIN_COST):
		AudioManager.play_hint()
		return true
	_on_shop_requested()
	return false


func _cancel_active_puzzle_interactions() -> void:
	if _active_puzzle != null and _active_puzzle.has_method("cancel_interactions"):
		_active_puzzle.call("cancel_interactions")


func _sync_pause_from_modals() -> void:
	_is_paused = GameManager.is_modal_open()


func _open_hint_popup(data: LevelData) -> void:
	_is_paused = true
	_cancel_active_puzzle_interactions()
	var popup := HINT_POPUP_SCENE.instantiate()
	add_child(popup)
	_active_hint_popup = popup
	popup.configure(data.hints, _hint_tier_unlocked)
	popup.next_tier_requested.connect(func(next_tier: int):
		if _try_spend_for_hint():
			_hint_tier_unlocked = clampi(next_tier, 1, maxi(1, data.hints.size()))
			if is_instance_valid(_active_hint_popup):
				_active_hint_popup.configure(data.hints, _hint_tier_unlocked)
	)
	popup.tree_exited.connect(func():
		_active_hint_popup = null
		_sync_pause_from_modals()
	)


func _on_skip_pressed() -> void:
	if GameManager.is_modal_open():
		return
	var next_id := LevelManager.active_level_id + 1
	if not LevelManager.has_playable_scene(next_id):
		_show_feedback("You reached the final level!")
		return

	if SaveManager.is_level_completed(LevelManager.active_level_id) or SaveManager.spend_coins(LevelManager.SKIP_COIN_COST):
		LevelManager.start_level(next_id)
	else:
		_show_feedback("You need %d coins to skip!" % LevelManager.SKIP_COIN_COST)


func _on_pause_pressed() -> void:
	if GameManager.is_modal_open():
		return
	_is_paused = true
	_cancel_active_puzzle_interactions()
	var pause := PAUSE_MENU_SCENE.instantiate()
	add_child(pause)
	pause.resumed.connect(_sync_pause_from_modals)
	pause.restarted.connect(_load_active_level)
	pause.settings_requested.connect(func(): GameManager.go_to_settings())
	pause.tree_exited.connect(_sync_pause_from_modals)


func _on_shop_requested() -> void:
	_is_paused = true
	_cancel_active_puzzle_interactions()
	var shop := SHOP_POPUP_SCENE.instantiate()
	add_child(shop)
	shop.tree_exited.connect(_sync_pause_from_modals)


func _show_feedback(msg: String) -> void:
	_feedback_label.text = msg
	_feedback_label.visible = true
	_feedback_label.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_feedback_label, "modulate:a", 1.0, 0.14)
	tw.tween_interval(1.5)
	tw.tween_property(_feedback_label, "modulate:a", 0.0, 0.24)
	await tw.finished
	_feedback_label.visible = false
