extends Control
## Level Selection screen displaying unlocked, locked, and completed levels in a responsive grid.

const LEVEL_CARD_SCENE := preload("res://ui/components/level_card.tscn")
const SHOP_POPUP_SCENE := preload("res://ui/popups/shop_stub_popup.tscn")

@onready var _safe_area: VBoxContainer = $SafeArea
@onready var _header: ScreenHeader = $SafeArea/ScreenHeader
@onready var _stats_pill: PanelContainer = $SafeArea/StatsPill
@onready var _stats_label: Label = $SafeArea/StatsPill/StatsLabel
@onready var _grid: GridContainer = $SafeArea/Scroll/GridWrap/LevelGrid
@onready var _toast_label: Label = $ToastLayer/ToastLabel


func _ready() -> void:
	resized.connect(func(): MindTrapTheme.apply_mobile_safe_area(_safe_area, self))
	MindTrapTheme.apply_mobile_safe_area(_safe_area, self)
	_stats_pill.add_theme_stylebox_override("panel", MindTrapTheme.make_pill_style(MindTrapTheme.COL_PLUM_HUD, MindTrapTheme.COL_PLUM_BORDER, 32, 3, 3))
	_stats_label.add_theme_font_override("font", MindTrapTheme.get_bold_font())
	_toast_label.add_theme_font_override("font", MindTrapTheme.get_bold_font())
	_toast_label.visible = false

	_header.back_pressed.connect(func(): GameManager.go_to_main_menu())
	_header.shop_requested.connect(func(): add_child(SHOP_POPUP_SCENE.instantiate()))

	_populate_levels()


func _populate_levels() -> void:
	for child in _grid.get_children():
		child.queue_free()

	var levels := LevelManager.get_all_levels()
	var completed_count := 0
	for data in levels:
		var unlocked := SaveManager.is_level_unlocked(data.level_id)
		var completed := SaveManager.is_level_completed(data.level_id)
		var stars := SaveManager.get_level_stars(data.level_id)
		if completed:
			completed_count += 1

		var card := LEVEL_CARD_SCENE.instantiate()
		_grid.add_child(card)
		card.configure(data, unlocked, completed, stars)
		card.level_selected.connect(_on_level_selected)

	_stats_label.text = "Solved: %d / %d   •   Stars: %d / %d" % [
		completed_count,
		levels.size(),
		SaveManager.get_total_stars(),
		levels.size() * 3,
	]


func _on_level_selected(level_id: int) -> void:
	if LevelManager.has_playable_scene(level_id):
		LevelManager.start_level(level_id)
	else:
		_show_toast("Level %d is coming in the next puzzle pack!" % level_id)


func _show_toast(msg: String) -> void:
	_toast_label.text = msg
	_toast_label.visible = true
	_toast_label.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_toast_label, "modulate:a", 1.0, 0.15)
	tw.tween_interval(1.6)
	tw.tween_property(_toast_label, "modulate:a", 0.0, 0.25)
	await tw.finished
	_toast_label.visible = false
