extends Control
## Riddle Challenge hub: filter by difficulty tier (Hard, Expert, Insane, Master) and pick any of the 8 categories.

const SHOP_POPUP_SCENE := preload("res://ui/popups/shop_stub_popup.tscn")

const CAT_META := {
	"Lateral Thinking": {"sub": "Think outside the box", "icon": "res://assets/puzzles/science/bulb_lit.png"},
	"Logical Deduction": {"sub": "Follow the clues step by step", "icon": "res://assets/puzzles/science/magnifier.png"},
	"Mystery Riddles": {"sub": "Find the hidden clue in the story", "icon": "res://assets/puzzles/tools/key.png"},
	"Pattern & Sequence": {"sub": "Spot what comes next", "icon": "res://assets/puzzles/toys/rubiks_cube.png"},
	"Trick Questions": {"sub": "Read every single word closely", "icon": "res://assets/puzzles/stationery/frog_sketch_green.png"},
	"Impossible Situations": {"sub": "Figure out how it happened", "icon": "res://assets/puzzles/science/astrolabe_ring.png"},
	"Mathematical Reasoning": {"sub": "Use smart thinking before math", "icon": "res://assets/puzzles/tools/compass.png"},
	"Hidden Assumptions": {"sub": "Question what you assumed first", "icon": "res://assets/puzzles/accessories/seal_plate.png"},
}

@onready var _bg: GameplayBackground = $GameplayBackground
@onready var _safe_area: VBoxContainer = $SafeArea
@onready var _header: ScreenHeader = $SafeArea/ScreenHeader
@onready var _diff_row: HBoxContainer = $SafeArea/DiffRow
@onready var _quick_play_btn: JuicyButton = $SafeArea/QuickPlayBtn
@onready var _cat_list: VBoxContainer = $SafeArea/Scroll/CatList

var _selected_diff: int = -1
var _diff_buttons: Dictionary = {}


func _ready() -> void:
	resized.connect(func(): MindTrapTheme.apply_mobile_safe_area(_safe_area, self))
	MindTrapTheme.apply_mobile_safe_area(_safe_area, self)
	_bg.configure("res://assets/art/bg_riddle_cream.png", "none", Color(1.0, 1.0, 1.0, 1.0))

	_header.back_pressed.connect(func(): GameManager.go_to_main_menu())
	_header.shop_requested.connect(func(): add_child(SHOP_POPUP_SCENE.instantiate()))
	_quick_play_btn.pressed.connect(_on_quick_play)

	_build_diff_bar()
	_populate_categories()


func _build_diff_bar() -> void:
	for ch in _diff_row.get_children():
		ch.queue_free()
	_diff_buttons.clear()

	var tiers := [
		[-1, "All"],
		[0, "Hard"],
		[1, "Expert"],
		[2, "Insane"],
		[3, "Master"],
	]
	for item: Array in tiers:
		var tier_id: int = int(item[0])
		var lbl: String = str(item[1])
		var btn := JuicyButton.new()
		btn.custom_minimum_size = Vector2(150, 88)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.corner_radius = 34
		btn.text = lbl
		btn.add_theme_font_size_override("font_size", 34)
		btn.style_preset = 5 if tier_id == _selected_diff else 1
		btn.pressed.connect(_on_diff_selected.bind(tier_id))
		_diff_row.add_child(btn)
		_diff_buttons[tier_id] = btn


func _on_diff_selected(tier_id: int) -> void:
	_selected_diff = tier_id
	for k: int in _diff_buttons.keys():
		var b: JuicyButton = _diff_buttons[k]
		if k == _selected_diff:
			MindTrapTheme.apply_purple_button(b, 28)
		else:
			MindTrapTheme.apply_cream_button(b, 28)
	_populate_categories()


func _populate_categories() -> void:
	for ch in _cat_list.get_children():
		ch.queue_free()

	for cat_name: String in RiddleData.CATEGORIES:
		var meta: Dictionary = CAT_META.get(cat_name, {"sub": "", "icon": ""})
		var stats := ChallengeManager.get_riddle_category_stats(cat_name, _selected_diff)
		var solved := int(stats["solved"])
		var total := int(stats["total"])

		var card_btn := Button.new()
		card_btn.custom_minimum_size = Vector2(0, 172)
		card_btn.size_flags_horizontal = Control.SIZE_FILL
		card_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var sb_n := MindTrapTheme.make_pill_style(Color(0.996, 0.988, 0.968), Color(0.82, 0.75, 0.66), 34, 3, 4, 0.12)
		var sb_p := MindTrapTheme.make_pill_style(Color(0.96, 0.93, 0.88), Color(0.70, 0.56, 0.84), 34, 3, 2, 0.10)
		card_btn.add_theme_stylebox_override("normal", sb_n)
		card_btn.add_theme_stylebox_override("hover", sb_n)
		card_btn.add_theme_stylebox_override("pressed", sb_p)
		card_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

		var hbox := HBoxContainer.new()
		hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hbox.offset_left = 22
		hbox.offset_right = -24
		hbox.offset_top = 14
		hbox.offset_bottom = -16
		hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_theme_constant_override("separation", 20)
		card_btn.add_child(hbox)

		var icon_path := str(meta.get("icon", ""))
		if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
			var tr := TextureRect.new()
			tr.custom_minimum_size = Vector2(96, 96)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tr.texture = load(icon_path) as Texture2D
			hbox.add_child(tr)

		var text_col := VBoxContainer.new()
		text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_col.alignment = BoxContainer.ALIGNMENT_CENTER
		text_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(text_col)

		var title_lbl := Label.new()
		title_lbl.text = cat_name
		title_lbl.add_theme_font_override("font", MindTrapTheme.get_bold_font())
		title_lbl.add_theme_font_size_override("font_size", 42)
		title_lbl.add_theme_color_override("font_color", MindTrapTheme.COL_TEXT_DARK)
		text_col.add_child(title_lbl)

		var sub_lbl := Label.new()
		sub_lbl.text = str(meta.get("sub", ""))
		sub_lbl.add_theme_font_override("font", MindTrapTheme.get_regular_font())
		sub_lbl.add_theme_font_size_override("font_size", 32)
		sub_lbl.add_theme_color_override("font_color", Color(0.32, 0.22, 0.16))
		text_col.add_child(sub_lbl)

		var prog_lbl := Label.new()
		prog_lbl.text = "%d / %d  ›" % [solved, total]
		prog_lbl.add_theme_font_override("font", MindTrapTheme.get_bold_font())
		prog_lbl.add_theme_font_size_override("font_size", 36)
		prog_lbl.add_theme_color_override("font_color", Color(0.28, 0.15, 0.08))
		prog_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hbox.add_child(prog_lbl)

		card_btn.pressed.connect(func():
			AudioManager.play_tap()
			ChallengeManager.start_riddle_session(cat_name, _selected_diff, 0)
		)
		_cat_list.add_child(card_btn)


func _on_quick_play() -> void:
	var list := ChallengeManager.get_riddles_filtered("", _selected_diff)
	var start_i := 0
	for i in range(list.size()):
		if not SaveManager.is_riddle_solved(list[i].riddle_id):
			start_i = i
			break
	ChallengeManager.start_riddle_session("", _selected_diff, start_i)
