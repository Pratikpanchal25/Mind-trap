extends Button
## Individual rounded level card for Level Selection showing Locked, Unlocked, or Completed states.

signal level_selected(level_id: int)

const TEX_STAR_ON := preload("res://assets/icons/icon_star_filled.png")
const TEX_STAR_OFF := preload("res://assets/icons/icon_star_empty.png")
const TEX_LOCK := preload("res://assets/icons/icon_lock.png")
const TEX_CHECK := preload("res://assets/icons/icon_check.png")

var level_id: int = 1
var _unlocked: bool = false
var _completed: bool = false
var _stars: int = 0

@onready var _num_label: Label = $VBox/NumLabel
@onready var _title_label: Label = $VBox/TitleLabel
@onready var _stars_row: HBoxContainer = $VBox/StarsRow
@onready var _lock_icon: TextureRect = $VBox/LockIcon
@onready var _check_badge: PanelContainer = $CheckBadge
var _star_nodes: Array[TextureRect] = []


func _ready() -> void:
	_star_nodes.assign([
		$VBox/StarsRow/S1 as TextureRect,
		$VBox/StarsRow/S2 as TextureRect,
		$VBox/StarsRow/S3 as TextureRect,
	])
	pivot_offset = size * 0.5
	resized.connect(func(): pivot_offset = size * 0.5)
	button_down.connect(_on_down)
	button_up.connect(_on_up)
	pressed.connect(_on_pressed)


func configure(data: LevelData, unlocked: bool, completed: bool, stars: int) -> void:
	level_id = data.level_id
	_unlocked = unlocked
	_completed = completed
	_stars = stars

	_num_label.text = str(level_id)
	_num_label.add_theme_font_override("font", MindTrapTheme.get_bold_font())
	_title_label.text = "%s\n(%s)" % [data.title, data.get_difficulty_label()]
	_title_label.add_theme_font_override("font", MindTrapTheme.get_regular_font())

	_apply_card_style()

	if not unlocked:
		_stars_row.visible = false
		_lock_icon.visible = true
		_check_badge.visible = false
		_num_label.modulate = Color(1, 1, 1, 0.55)
		_title_label.text = "Locked"
		_title_label.modulate = Color(1, 1, 1, 0.55)
	elif completed:
		_stars_row.visible = true
		_lock_icon.visible = false
		_check_badge.visible = true
		_num_label.modulate = Color.WHITE
		_title_label.modulate = Color.WHITE
		for i in range(_star_nodes.size()):
			_star_nodes[i].texture = TEX_STAR_ON if i < stars else TEX_STAR_OFF
	else:
		_stars_row.visible = false
		_lock_icon.visible = false
		_check_badge.visible = false
		_num_label.modulate = Color.WHITE
		_title_label.modulate = Color.WHITE


func _apply_card_style() -> void:
	var bg := Color(0.28, 0.22, 0.36, 0.88)
	var border := Color(0.18, 0.13, 0.24)
	var text_col := Color(0.86, 0.82, 0.92)

	if _completed:
		bg = MindTrapTheme.COL_CREAM
		border = Color(0.68, 0.52, 0.38)
		text_col = MindTrapTheme.COL_TEXT_DARK
	elif _unlocked:
		bg = MindTrapTheme.COL_GOLD_TOP
		border = MindTrapTheme.COL_GOLD_BORDER
		text_col = MindTrapTheme.COL_TEXT_DARK

	var normal := MindTrapTheme.make_pill_style(bg, border, 32, 4, 8, 0.26)
	var pressed := MindTrapTheme.make_pill_style(bg.darkened(0.08), border, 32, 4, 3, 0.18)
	add_theme_stylebox_override("normal", normal)
	add_theme_stylebox_override("hover", normal)
	add_theme_stylebox_override("pressed", pressed)
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	_num_label.add_theme_color_override("font_color", text_col)
	_title_label.add_theme_color_override("font_color", text_col)

	var chk_sb := MindTrapTheme.make_pill_style(MindTrapTheme.COL_GREEN, MindTrapTheme.COL_GREEN_BORDER, 20, 2, 2, 0.2)
	chk_sb.content_margin_left = 6
	chk_sb.content_margin_right = 6
	chk_sb.content_margin_top = 6
	chk_sb.content_margin_bottom = 6
	_check_badge.add_theme_stylebox_override("panel", chk_sb)


func _on_down() -> void:
	if not _unlocked:
		return
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(0.94, 0.92), 0.07)


func _on_up() -> void:
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_BACK)


func _on_pressed() -> void:
	if not _unlocked:
		AudioManager.play_error()
		var tw := create_tween()
		var base_x := position.x
		tw.tween_property(self, "position:x", base_x - 8, 0.05)
		tw.tween_property(self, "position:x", base_x + 8, 0.05)
		tw.tween_property(self, "position:x", base_x, 0.05)
		return
	AudioManager.play_tap()
	level_selected.emit(level_id)
