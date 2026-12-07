class_name PlayerProfileBadge
extends PanelContainer
## Compact player profile pill displaying rank and progress stats for the Main Menu.

@onready var _rank_label: Label = $HBox/InfoCol/RankLabel
@onready var _stats_label: Label = $HBox/InfoCol/StatsLabel


func _ready() -> void:
	var sb := MindTrapTheme.make_pill_style(MindTrapTheme.COL_PLUM_HUD, MindTrapTheme.COL_PLUM_BORDER, 38, 3, 4, 0.20)
	sb.content_margin_left = 20
	sb.content_margin_right = 20
	sb.content_margin_top = 8
	sb.content_margin_bottom = 10
	add_theme_stylebox_override("panel", sb)

	_rank_label.add_theme_font_override("font", MindTrapTheme.get_bold_font())
	_stats_label.add_theme_font_override("font", MindTrapTheme.get_bold_font())

	SaveManager.progress_updated.connect(refresh)
	refresh()


func refresh() -> void:
	var total_stars := SaveManager.get_total_stars()
	var total_solved := SaveManager.completed_levels.size() + SaveManager.get_solved_riddle_count()
	var rank_name := "Explorer"
	if total_solved >= 60:
		rank_name = "Grandmaster"
	elif total_solved >= 35:
		rank_name = "Mastermind"
	elif total_solved >= 15:
		rank_name = "Sleuth"
	elif total_solved >= 4:
		rank_name = "Thinker"

	_rank_label.text = "%s • Lv.%d" % [rank_name, SaveManager.current_level]
	_stats_label.text = "%d Solved • %d Stars" % [total_solved, total_stars]
