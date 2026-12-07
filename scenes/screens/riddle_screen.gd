extends Control
## Interactive Riddle Challenge gameplay screen with smart alias validation, 3 progressive hints, and reasoning explanation.

const SHOP_POPUP_SCENE := preload("res://ui/popups/shop_stub_popup.tscn")
const REVEAL_COST := 75

@onready var _bg: GameplayBackground = $GameplayBackground
@onready var _safe_area: VBoxContainer = $SafeArea
@onready var _header: ScreenHeader = $SafeArea/ScreenHeader
@onready var _hero: HeroCharacter = $SafeArea/MainScroll/ScrollVBox/MetaRow/HeroCharacter
@onready var _meta_card: PanelContainer = $SafeArea/MainScroll/ScrollVBox/MetaRow/MetaCard
@onready var _cat_label: Label = $SafeArea/MainScroll/ScrollVBox/MetaRow/MetaCard/MetaVBox/CatLabel
@onready var _riddle_title: Label = $SafeArea/MainScroll/ScrollVBox/MetaRow/MetaCard/MetaVBox/RiddleTitleLabel
@onready var _reward_info: Label = $SafeArea/MainScroll/ScrollVBox/MetaRow/MetaCard/MetaVBox/RewardInfoLabel

@onready var _parchment_card: PanelContainer = $SafeArea/MainScroll/ScrollVBox/ParchmentCard
@onready var _question_label: Label = $SafeArea/MainScroll/ScrollVBox/ParchmentCard/ParchmentVBox/QuestionLabel
@onready var _hints_box: VBoxContainer = $SafeArea/MainScroll/ScrollVBox/ParchmentCard/ParchmentVBox/HintsBox
@onready var _explanation_card: PanelContainer = $SafeArea/MainScroll/ScrollVBox/ParchmentCard/ParchmentVBox/ExplanationCard
@onready var _result_banner: Label = $SafeArea/MainScroll/ScrollVBox/ParchmentCard/ParchmentVBox/ExplanationCard/ExpVBox/ResultBanner
@onready var _answer_title: Label = $SafeArea/MainScroll/ScrollVBox/ParchmentCard/ParchmentVBox/ExplanationCard/ExpVBox/AnswerTitle
@onready var _exp_body: Label = $SafeArea/MainScroll/ScrollVBox/ParchmentCard/ParchmentVBox/ExplanationCard/ExpVBox/ExpBody
@onready var _trap_clue: Label = $SafeArea/MainScroll/ScrollVBox/ParchmentCard/ParchmentVBox/ExplanationCard/ExpVBox/TrapClueLabel

@onready var _input_row: HBoxContainer = $SafeArea/MainScroll/ScrollVBox/InputSection
@onready var _answer_input: LineEdit = $SafeArea/MainScroll/ScrollVBox/InputSection/AnswerInput
@onready var _submit_btn: JuicyButton = $SafeArea/MainScroll/ScrollVBox/InputSection/SubmitBtn
@onready var _feedback_label: Label = $SafeArea/MainScroll/ScrollVBox/FeedbackLabel
@onready var _hint_btn: JuicyButton = $SafeArea/BottomControls/HintBtn
@onready var _reveal_btn: JuicyButton = $SafeArea/BottomControls/RevealBtn
@onready var _next_btn: JuicyButton = $SafeArea/BottomControls/NextBtn

var _riddle: RiddleData = null
var _hints_shown: int = 0
var _finished: bool = false
var _elapsed: float = 0.0
var _reveal_armed: bool = false


func _ready() -> void:
	resized.connect(func(): MindTrapTheme.apply_mobile_safe_area(_safe_area, self))
	MindTrapTheme.apply_mobile_safe_area(_safe_area, self)
	_bg.configure("res://assets/art/bg_riddle_cream.png", "none", Color(1.0, 1.0, 1.0, 1.0))
	_style_ui()

	_header.back_pressed.connect(_on_back)
	_header.shop_requested.connect(func(): add_child(SHOP_POPUP_SCENE.instantiate()))
	_submit_btn.pressed.connect(_on_submit)
	_answer_input.text_submitted.connect(func(_t): _on_submit())
	_hint_btn.pressed.connect(_on_hint_pressed)
	_reveal_btn.pressed.connect(_on_reveal_pressed)
	_next_btn.pressed.connect(_on_next_pressed)

	_load_current_riddle()


func _process(delta: float) -> void:
	if not _finished:
		_elapsed += delta


func _style_ui() -> void:
	_meta_card.add_theme_stylebox_override("panel", MindTrapTheme.make_pill_style(Color(0.24, 0.17, 0.34, 0.98), Color(0.15, 0.10, 0.22), 34, 3, 4, 0.16))
	_parchment_card.add_theme_stylebox_override("panel", MindTrapTheme.make_parchment_style())

	var exp_sb := MindTrapTheme.make_pill_style(Color(0.95, 0.99, 0.92), Color(0.28, 0.72, 0.34), 26, 3, 4, 0.16)
	_explanation_card.add_theme_stylebox_override("panel", exp_sb)

	var in_sb := MindTrapTheme.make_pill_style(MindTrapTheme.COL_CREAM, MindTrapTheme.COL_CREAM_BORDER, 36, 3, 4, 0.22)
	_answer_input.add_theme_stylebox_override("normal", in_sb)
	_answer_input.add_theme_stylebox_override("focus", MindTrapTheme.make_pill_style(Color.WHITE, MindTrapTheme.COL_GOLD_TOP, 36, 4, 4, 0.24))
	_answer_input.add_theme_color_override("font_color", MindTrapTheme.COL_TEXT_DARK)
	_answer_input.add_theme_color_override("font_placeholder_color", Color(0.55, 0.45, 0.40))
	_answer_input.add_theme_font_override("font", MindTrapTheme.get_bold_font())

	for lbl: Label in [_cat_label, _riddle_title, _reward_info, _question_label, _result_banner, _answer_title, _exp_body, _trap_clue, _feedback_label]:
		lbl.add_theme_font_override("font", MindTrapTheme.get_bold_font() if lbl != _exp_body else MindTrapTheme.get_regular_font())


func _load_current_riddle() -> void:
	_riddle = ChallengeManager.get_current_riddle()
	if _riddle == null:
		_on_back()
		return

	_hints_shown = 0
	_finished = false
	_elapsed = 0.0
	_reveal_armed = false
	_explanation_card.visible = false
	_hints_box.visible = false
	_input_row.visible = true
	_feedback_label.visible = false
	_answer_input.text = ""
	_hero.set_expression(HeroCharacter.Mood.THINKING, true, false)

	for ch in _hints_box.get_children():
		ch.queue_free()

	_header.set_title("Riddle • %s" % _riddle.get_difficulty_label())
	var total := ChallengeManager.active_riddle_queue.size()
	var idx := ChallengeManager.active_riddle_index + 1
	_cat_label.text = "%s  •  %d / %d" % [_riddle.category, idx, total]
	_riddle_title.text = _riddle.title
	_question_label.text = _riddle.question
	var qlen := _riddle.question.length()
	var q_font_sz := 58 if qlen <= 115 else (54 if qlen <= 170 else 48)
	_question_label.add_theme_font_size_override("font_size", q_font_sz)

	var already_claimed := SaveManager.is_riddle_claimed(_riddle.riddle_id)
	if already_claimed:
		_reward_info.text = "Already solved (+0 coins)"
	else:
		_reward_info.text = "Reward: +%d coins" % _riddle.reward_coins

	_refresh_bottom_buttons()


func _refresh_bottom_buttons() -> void:
	if _riddle == null:
		return
	var max_h := _riddle.hints.size()
	_hint_btn.disabled = _finished or _hints_shown >= max_h
	_hint_btn.text = "  Hint (%d/%d)" % [_hints_shown, max_h]
	_reveal_btn.disabled = _finished
	if _reveal_armed:
		_reveal_btn.text = "Tap Again (-%d)" % REVEAL_COST
	else:
		_reveal_btn.text = "Reveal (-%d)" % REVEAL_COST
	var has_next := ChallengeManager.active_riddle_index + 1 < ChallengeManager.active_riddle_queue.size()
	_next_btn.text = "  Next" if has_next else "  Done"


func _on_submit() -> void:
	if _finished or _riddle == null or GameManager.is_modal_open():
		return
	var txt := _answer_input.text.strip_edges()
	if txt.is_empty():
		_show_feedback("Enter an answer first!")
		return

	var res := AnswerValidator.validate_riddle_answer(txt, _riddle)
	if bool(res["matched"]):
		_finish_riddle(false)
	else:
		AudioManager.play_wrong()
		_hero.set_expression(HeroCharacter.Mood.SURPRISED, false, false)
		_show_feedback("Not quite! Read the riddle closely and try again.")


func _on_hint_pressed() -> void:
	if _finished or _riddle == null or _hints_shown >= _riddle.hints.size() or GameManager.is_modal_open():
		return
	# Hint 1 is free or costs 1 saved hint if > 0; Tier 2/3 spend 1 hint or 25 coins if available, or unlock cleanly when free
	if _hints_shown > 0:
		if not SaveManager.consume_hint():
			if not SaveManager.spend_coins(25):
				add_child(SHOP_POPUP_SCENE.instantiate())
				return
	var hint_text := _riddle.hints[_hints_shown]
	_hints_shown += 1
	_hero.set_expression(HeroCharacter.Mood.CURIOUS, false, true)

	var h_panel := PanelContainer.new()
	var h_sb := MindTrapTheme.make_pill_style(Color(1.0, 0.96, 0.80), Color(0.88, 0.66, 0.24), 26, 2, 3, 0.12)
	h_sb.content_margin_left = 24
	h_sb.content_margin_right = 24
	h_sb.content_margin_top = 14
	h_sb.content_margin_bottom = 16
	h_panel.add_theme_stylebox_override("panel", h_sb)
	var hl := Label.new()
	hl.text = "Hint %d: %s" % [_hints_shown, hint_text]
	hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hl.add_theme_font_override("font", MindTrapTheme.get_regular_font())
	hl.add_theme_font_size_override("font_size", 38)
	hl.add_theme_color_override("font_color", MindTrapTheme.COL_TEXT_DARK)
	h_panel.add_child(hl)
	_hints_box.visible = true
	_hints_box.add_child(h_panel)
	_refresh_bottom_buttons()


func _on_reveal_pressed() -> void:
	if _finished or _riddle == null or GameManager.is_modal_open():
		return
	if not _reveal_armed:
		_reveal_armed = true
		_refresh_bottom_buttons()
		_show_feedback("Tap Reveal again to spend %d coins and see the answer." % REVEAL_COST)
		return
	if not SaveManager.spend_coins(REVEAL_COST):
		add_child(SHOP_POPUP_SCENE.instantiate())
		return
	_finish_riddle(true)


func _finish_riddle(was_revealed: bool) -> void:
	_finished = true
	_reveal_armed = false
	_input_row.visible = false
	_feedback_label.visible = false

	var outcome := ChallengeManager.complete_riddle(_riddle, was_revealed, _elapsed)
	var coins_won := int(outcome["coins"])

	if was_revealed:
		_result_banner.text = "Answer Revealed"
		_result_banner.add_theme_color_override("font_color", Color(0.54, 0.34, 0.14))
		_hero.set_expression(HeroCharacter.Mood.CURIOUS, false, true)
	else:
		AudioManager.play_win()
		_result_banner.text = "Correct! (+%d coins)" % coins_won if coins_won > 0 else "Correct!"
		_result_banner.add_theme_color_override("font_color", Color(0.14, 0.56, 0.22))
		_hero.set_expression(HeroCharacter.Mood.HAPPY, false, true)

	_answer_title.text = "Answer: %s" % _riddle.correct_answer
	_exp_body.text = _riddle.explanation
	_trap_clue.text = "Key Insight: %s" % _riddle.missed_clue
	_explanation_card.visible = true
	_refresh_bottom_buttons()


func _on_next_pressed() -> void:
	if GameManager.is_modal_open():
		return
	if ChallengeManager.active_riddle_index + 1 < ChallengeManager.active_riddle_queue.size():
		ChallengeManager.active_riddle_index += 1
		_load_current_riddle()
	else:
		_on_back()


func _on_back() -> void:
	var ret := ChallengeManager.active_riddle_return_scene
	if ret.is_empty():
		GameManager.go_to_riddle_hub()
	else:
		GameManager.change_scene(ret)


func _show_feedback(msg: String) -> void:
	_feedback_label.text = msg
	_feedback_label.visible = true
