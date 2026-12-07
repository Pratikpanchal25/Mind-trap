extends PanelContainer
## Reusable coin counter pill with coin icon, animated value, and green '+' button.

signal plus_pressed()

@export_enum("Plum", "Wood", "Cocoa") var badge_theme: int = 0

@onready var _amount_label: Label = $HBox/AmountLabel
@onready var _plus_btn: Button = $HBox/PlusButton

var _displayed_coins: int = 0


func _ready() -> void:
	_apply_theme()
	_displayed_coins = SaveManager.coins
	_amount_label.text = str(_displayed_coins)
	SaveManager.coins_changed.connect(_on_coins_changed)
	_plus_btn.pressed.connect(_on_plus_pressed)


func _apply_theme() -> void:
	var bg := MindTrapTheme.COL_PLUM_HUD
	var border := MindTrapTheme.COL_PLUM_BORDER
	if badge_theme == 1:
		bg = MindTrapTheme.COL_WOOD
		border = MindTrapTheme.COL_WOOD_DARK
	elif badge_theme == 2:
		bg = MindTrapTheme.COL_COCOA_HUD
		border = MindTrapTheme.COL_COCOA_BORDER
	var sb := MindTrapTheme.make_pill_style(bg, border, 36, 3, 4, 0.25)
	sb.content_margin_left = 12
	sb.content_margin_right = 10
	sb.content_margin_top = 6
	sb.content_margin_bottom = 8
	add_theme_stylebox_override("panel", sb)

	_amount_label.add_theme_font_override("font", MindTrapTheme.get_bold_font())

	var green_n := MindTrapTheme.make_pill_style(MindTrapTheme.COL_GREEN, MindTrapTheme.COL_GREEN_BORDER, 28, 3, 3, 0.2)
	var green_p := MindTrapTheme.make_pill_style(Color(0.18, 0.65, 0.22), MindTrapTheme.COL_GREEN_BORDER, 28, 3, 1, 0.15)
	for s in [green_n, green_p]:
		s.content_margin_left = 6
		s.content_margin_right = 6
		s.content_margin_top = 6
		s.content_margin_bottom = 6
	_plus_btn.add_theme_stylebox_override("normal", green_n)
	_plus_btn.add_theme_stylebox_override("hover", green_n)
	_plus_btn.add_theme_stylebox_override("pressed", green_p)
	_plus_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())


func _on_coins_changed(new_amount: int) -> void:
	var tw := create_tween()
	tw.tween_method(_set_display_value, _displayed_coins, new_amount, 0.35).set_trans(Tween.TRANS_QUAD)


func _set_display_value(val: int) -> void:
	_displayed_coins = val
	_amount_label.text = str(val)


func _on_plus_pressed() -> void:
	AudioManager.play_tap()
	plus_pressed.emit()
