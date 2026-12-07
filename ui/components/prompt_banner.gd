class_name InstructionBanner
extends Control
## Clean rounded instruction card without decorative clutter, keeping puzzle prompts readable across all levels.

@onready var _card: PanelContainer = $BannerCard
@onready var _label: Label = $BannerCard/Margin/PromptLabel


func _ready() -> void:
	var sb := StyleBoxEmpty.new()
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	_card.add_theme_stylebox_override("panel", sb)
	_label.add_theme_font_override("font", MindTrapTheme.get_bold_font())


func set_prompt(text: String) -> void:
	_label.text = text
	var fsize := 56 if text.length() <= 46 else (50 if text.length() <= 68 else 46)
	_label.add_theme_font_size_override("font_size", fsize)
	pivot_offset = size * 0.5
	scale = Vector2(0.95, 0.95)
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
