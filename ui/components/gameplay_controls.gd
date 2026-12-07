class_name GameplayControls
extends HBoxContainer
## Reusable bottom gameplay action bar with Restart, Hint (with live badge count), and Next/Skip buttons.

signal restart_pressed()
signal hint_pressed()
signal skip_pressed()

@onready var _restart_btn: JuicyButton = $RestartBtn
@onready var _hint_btn: JuicyButton = $HintWrap/HintBtn
@onready var _hint_badge: PanelContainer = $HintWrap/HintBadge
@onready var _hint_count_label: Label = $HintWrap/HintBadge/CountLabel
@onready var _skip_btn: JuicyButton = $SkipBtn


func _ready() -> void:
	var red_sb := MindTrapTheme.make_pill_style(Color(0.94, 0.22, 0.28), Color(1, 1, 1), 22, 3, 2, 0.2)
	red_sb.content_margin_left = 8
	red_sb.content_margin_right = 8
	red_sb.content_margin_top = 2
	red_sb.content_margin_bottom = 2
	_hint_badge.add_theme_stylebox_override("panel", red_sb)
	_hint_count_label.add_theme_font_override("font", MindTrapTheme.get_bold_font())

	_restart_btn.pressed.connect(func(): restart_pressed.emit())
	_hint_btn.pressed.connect(func(): hint_pressed.emit())
	_skip_btn.pressed.connect(func(): skip_pressed.emit())


func set_hint_count(amount: int) -> void:
	if _hint_count_label != null:
		_hint_count_label.text = str(amount) if amount > 0 else "+"
