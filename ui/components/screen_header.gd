class_name ScreenHeader
extends HBoxContainer
## Reusable mobile navigation header shared across Gameplay, Riddle Hub, Riddle Screen, Level Select, and Settings.

signal back_pressed()
signal action_pressed()
signal shop_requested()

@export_enum("Cocoa", "Purple", "Wood", "LightTitle") var header_theme: int = 0
@export var title_text: String = "Mind Trap"
@export var show_coins: bool = true
@export var show_action_btn: bool = false
@export var keep_center_symmetry: bool = false
@export var action_icon: Texture2D = null

@onready var _back_btn: JuicyButton = $BackBtn
@onready var _title_pill: PanelContainer = $TitlePill
@onready var _title_label: Label = $TitlePill/TitleLabel
@onready var _coin_badge: PanelContainer = $CoinBadge
@onready var _action_btn: JuicyButton = $ActionBtn
@onready var _sym_spacer: Control = $SymSpacer


func _ready() -> void:
	_back_btn.pressed.connect(func(): back_pressed.emit())
	_action_btn.pressed.connect(func(): action_pressed.emit())
	_coin_badge.plus_pressed.connect(func(): shop_requested.emit())
	_apply_configuration()


func set_title(txt: String) -> void:
	title_text = txt
	if _title_label != null:
		_title_label.text = txt


func set_header_theme(theme_idx: int) -> void:
	header_theme = theme_idx
	if is_inside_tree():
		_apply_configuration()


func _apply_configuration() -> void:
	_title_label.text = title_text
	_title_label.add_theme_font_override("font", MindTrapTheme.get_bold_font())

	_coin_badge.visible = show_coins
	_action_btn.visible = show_action_btn
	_sym_spacer.visible = keep_center_symmetry and not show_coins and not show_action_btn

	if action_icon != null:
		_action_btn.icon = action_icon

	var bg := MindTrapTheme.COL_COCOA_HUD
	var border := MindTrapTheme.COL_COCOA_BORDER
	var btn_preset := 4 # Cocoa
	var coin_theme := 2 # Cocoa
	var title_col := Color(1.0, 0.94, 0.72)

	if header_theme == 1:
		bg = MindTrapTheme.COL_PURPLE_TOP
		border = MindTrapTheme.COL_PURPLE_BORDER
		btn_preset = 3 # Plum
		coin_theme = 1 # Wood/warm
		title_col = Color(1.0, 0.96, 0.84)
	elif header_theme == 2:
		bg = MindTrapTheme.COL_WOOD
		border = MindTrapTheme.COL_WOOD_DARK
		btn_preset = 2 # Wood
		coin_theme = 1
		title_col = Color.WHITE
	elif header_theme == 3:
		# Clean transparent title directly on light cream background (Reference Image 1 center)
		_title_pill.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		_title_label.add_theme_color_override("font_color", MindTrapTheme.COL_TEXT_DARK)
		_title_label.add_theme_constant_override("outline_size", 0)
		_back_btn.style_preset = 3 # Plum
		_back_btn._apply_style()
		_action_btn.style_preset = 3
		_action_btn._apply_style()
		_coin_badge.badge_theme = 2
		if _coin_badge.has_method("_apply_theme"):
			_coin_badge.call("_apply_theme")
		return

	_title_pill.add_theme_stylebox_override("panel", MindTrapTheme.make_pill_style(bg, border, 38, 3, 4, 0.16))
	_title_label.add_theme_color_override("font_color", title_col)

	_back_btn.style_preset = btn_preset
	_back_btn._apply_style()
	_action_btn.style_preset = btn_preset
	_action_btn._apply_style()

	_coin_badge.badge_theme = coin_theme
	if _coin_badge.has_method("_apply_theme"):
		_coin_badge.call("_apply_theme")
