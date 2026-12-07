extends CanvasLayer
## Progressive 3-tier Hint modal rendered on dedicated CanvasLayer above all gameplay objects and HUD.

signal next_tier_requested(next_tier: int)

@onready var _overlay: Control = $OverlayRoot
@onready var _card: PanelContainer = $OverlayRoot/Center/Card
@onready var _title: Label = $OverlayRoot/Center/Card/VBox/Title
@onready var _tier_badge: Label = $OverlayRoot/Center/Card/VBox/TierBadge
@onready var _hints_box: VBoxContainer = $OverlayRoot/Center/Card/VBox/HintsList
@onready var _hero: HeroCharacter = $OverlayRoot/Center/Card/VBox/HeroWrap/HeroCharacter
@onready var _next_hint_btn: JuicyButton = $OverlayRoot/Center/Card/VBox/ButtonsRow/NextHintBtn
@onready var _ok_btn: JuicyButton = $OverlayRoot/Center/Card/VBox/ButtonsRow/OkBtn

var _unlocked_tier: int = 1
var _all_hints: PackedStringArray = PackedStringArray()
var _closing: bool = false


func _ready() -> void:
	GameManager.register_modal(self)
	_card.add_theme_stylebox_override("panel", MindTrapTheme.make_card_panel_style())
	_title.add_theme_font_override("font", MindTrapTheme.get_bold_font())
	_tier_badge.add_theme_font_override("font", MindTrapTheme.get_bold_font())
	_ok_btn.pressed.connect(_close)
	_next_hint_btn.pressed.connect(_on_next_tier_pressed)
	_hero.set_expression(HeroCharacter.Mood.EUREKA, false, true)
	_animate_in()


func configure(hints: PackedStringArray, unlocked_tier: int) -> void:
	_all_hints = hints
	_unlocked_tier = clampi(unlocked_tier, 1, 3)
	_render_hints()


func set_hint_text(text: String) -> void:
	configure(PackedStringArray([text]), 1)


func _render_hints() -> void:
	for c in _hints_box.get_children():
		c.queue_free()

	var tier_names := ["Hint 1", "Hint 2", "Hint 3"]
	_tier_badge.text = "Hints unlocked: %d of %d" % [_unlocked_tier, maxi(1, _all_hints.size())]

	var max_show := mini(_unlocked_tier, _all_hints.size())
	for i in range(max_show):
		var panel := PanelContainer.new()
		var bg := Color(1.0, 0.96, 0.84) if i == max_show - 1 else Color(0.95, 0.91, 0.85)
		var border := Color(0.88, 0.65, 0.20) if i == max_show - 1 else Color(0.76, 0.67, 0.58)
		var sb := MindTrapTheme.make_pill_style(bg, border, 20, 3, 3, 0.12)
		sb.content_margin_left = 20
		sb.content_margin_right = 20
		sb.content_margin_top = 12
		sb.content_margin_bottom = 14
		panel.add_theme_stylebox_override("panel", sb)

		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 4)
		panel.add_child(vbox)

		var header := Label.new()
		header.text = tier_names[i] if i < tier_names.size() else "Clue %d" % (i + 1)
		header.add_theme_font_override("font", MindTrapTheme.get_bold_font())
		header.add_theme_font_size_override("font_size", 26)
		header.add_theme_color_override("font_color", Color(0.68, 0.38, 0.08))
		vbox.add_child(header)

		var body := Label.new()
		body.text = _all_hints[i]
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_theme_font_override("font", MindTrapTheme.get_regular_font())
		body.add_theme_font_size_override("font_size", 30)
		body.add_theme_color_override("font_color", Color(0.24, 0.15, 0.10))
		vbox.add_child(body)

		_hints_box.add_child(panel)

	var can_unlock_more := _unlocked_tier < _all_hints.size()
	_next_hint_btn.visible = can_unlock_more
	if can_unlock_more:
		if SaveManager.hints > 0:
			_next_hint_btn.text = "Next Hint (1)"
		else:
			_next_hint_btn.text = "Next Hint (%d Coins)" % LevelManager.HINT_COIN_COST


func _on_next_tier_pressed() -> void:
	next_tier_requested.emit(_unlocked_tier + 1)


func _animate_in() -> void:
	_card.pivot_offset = _card.size * 0.5
	_card.scale = Vector2(0.86, 0.86)
	_overlay.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_overlay, "modulate:a", 1.0, 0.18)
	tw.tween_property(_card, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _close() -> void:
	if _closing:
		return
	_closing = true
	var tw := create_tween()
	tw.tween_property(_overlay, "modulate:a", 0.0, 0.14)
	await tw.finished
	remove_from_group(GameManager.MODAL_GROUP)
	queue_free()
