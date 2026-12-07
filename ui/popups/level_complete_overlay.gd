extends CanvasLayer
## Celebratory Level Completion overlay rendered on dedicated CanvasLayer above all gameplay objects and HUD.

signal next_level_requested()
signal replay_requested()

const TEX_STAR_ON := preload("res://assets/icons/icon_star_filled.png")
const TEX_STAR_OFF := preload("res://assets/icons/icon_star_empty.png")

@onready var _overlay: Control = $OverlayRoot
@onready var _card: PanelContainer = $OverlayRoot/Center/Card
@onready var _title: Label = $OverlayRoot/Center/Card/VBox/Title
@onready var _subtitle: Label = $OverlayRoot/Center/Card/VBox/Subtitle
@onready var _hero: HeroCharacter = $OverlayRoot/Center/Card/VBox/HeroWrap/HeroCharacter
var _stars: Array[TextureRect] = []
@onready var _reward_label: Label = $OverlayRoot/Center/Card/VBox/RewardRow/RewardLabel
@onready var _next_btn: JuicyButton = $OverlayRoot/Center/Card/VBox/NextBtn
@onready var _replay_btn: JuicyButton = $OverlayRoot/Center/Card/VBox/BottomRow/ReplayBtn
@onready var _levels_btn: JuicyButton = $OverlayRoot/Center/Card/VBox/BottomRow/LevelsBtn


func _ready() -> void:
	GameManager.register_modal(self)
	_stars.assign([
		$OverlayRoot/Center/Card/VBox/StarsRow/Star1 as TextureRect,
		$OverlayRoot/Center/Card/VBox/StarsRow/Star2 as TextureRect,
		$OverlayRoot/Center/Card/VBox/StarsRow/Star3 as TextureRect,
	])
	_card.add_theme_stylebox_override("panel", MindTrapTheme.make_card_panel_style())
	_title.add_theme_font_override("font", MindTrapTheme.get_bold_font())
	_subtitle.add_theme_font_override("font", MindTrapTheme.get_bold_font())
	_subtitle.add_theme_color_override("font_color", MindTrapTheme.COL_TEXT_DARK)
	_subtitle.add_theme_font_size_override("font_size", 40)
	_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_reward_label.add_theme_font_override("font", MindTrapTheme.get_bold_font())

	_next_btn.pressed.connect(_on_next)
	_replay_btn.pressed.connect(_on_replay)
	_levels_btn.pressed.connect(_on_levels)

	_hero.set_expression(HeroCharacter.Mood.HAPPY, false, true)
	_animate_in()


func setup(level_id: int, stars_earned: int, coins_earned: int, has_next: bool, custom_feedback: String = "") -> void:
	if _title != null:
		_title.text = "Level %d Complete!" % level_id
	if _subtitle != null:
		if not custom_feedback.is_empty():
			_subtitle.text = custom_feedback
		else:
			_subtitle.text = "Nice thinking! You solved it!" if stars_earned == 3 else "Puzzle solved!"
	if _reward_label != null:
		_reward_label.text = "+%d Coins" % coins_earned
	if _next_btn != null:
		_next_btn.text = "Next Level" if has_next else "Level Selection"

	for i in range(_stars.size()):
		var star: TextureRect = _stars[i]
		star.texture = TEX_STAR_ON if i < stars_earned else TEX_STAR_OFF
		star.pivot_offset = star.size * 0.5
		if i < stars_earned:
			star.scale = Vector2.ZERO
			var tw := create_tween()
			tw.tween_interval(0.18 + i * 0.16)
			tw.tween_property(star, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var spec := ChallengeManager.get_special_challenge_after_level(level_id)
	if not spec.is_empty():
		var spec_btn := JuicyButton.new()
		spec_btn.custom_minimum_size = Vector2(0, 82)
		spec_btn.corner_radius = 36
		spec_btn.style_preset = 5
		var done := SaveManager.is_special_completed(str(spec.get("id", "")))
		spec_btn.text = "%s%s" % [str(spec.get("label", "Special Challenge")), " (Solved)" if done else " (Optional Bonus!)"]
		spec_btn.add_theme_font_size_override("font_size", 28)
		spec_btn.pressed.connect(func():
			var next_lvl := level_id + 1
			var ret := GameManager.SCENE_LEVEL_SELECT
			if LevelManager.has_playable_scene(next_lvl):
				LevelManager.active_level_id = next_lvl
			ChallengeManager.start_special_challenge(level_id, ret)
			remove_from_group(GameManager.MODAL_GROUP)
			queue_free()
		)
		var vbox := $OverlayRoot/Center/Card/VBox as VBoxContainer
		vbox.add_child(spec_btn)
		vbox.move_child(spec_btn, _next_btn.get_index() + 1)


func _animate_in() -> void:
	_card.pivot_offset = _card.size * 0.5
	_card.scale = Vector2(0.82, 0.82)
	_overlay.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_overlay, "modulate:a", 1.0, 0.20)
	tw.tween_property(_card, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_next() -> void:
	remove_from_group(GameManager.MODAL_GROUP)
	next_level_requested.emit()
	queue_free()


func _on_replay() -> void:
	remove_from_group(GameManager.MODAL_GROUP)
	replay_requested.emit()
	queue_free()


func _on_levels() -> void:
	remove_from_group(GameManager.MODAL_GROUP)
	GameManager.go_to_level_select()
