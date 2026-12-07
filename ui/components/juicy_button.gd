class_name JuicyButton
extends Button
## Reusable animated cartoon button with squash-and-stretch touch feedback and tap SFX.

@export_enum("Gold", "Cream", "Wood", "Plum", "Cocoa", "Purple", "Blue") var style_preset: int = 0
@export var corner_radius: int = 44
@export var play_tap_sfx: bool = true

var _base_scale: Vector2 = Vector2.ONE


func _ready() -> void:
	_apply_style()
	pivot_offset = size * 0.5
	resized.connect(_on_resized)
	button_down.connect(_on_button_down)
	button_up.connect(_on_button_up)
	pressed.connect(_on_pressed)


func _on_resized() -> void:
	pivot_offset = size * 0.5


func _apply_style() -> void:
	match style_preset:
		0:
			MindTrapTheme.apply_gold_button(self, corner_radius)
		1:
			MindTrapTheme.apply_cream_button(self, corner_radius)
		2:
			MindTrapTheme.apply_wood_circle_button(self, corner_radius)
		3:
			MindTrapTheme.apply_plum_circle_button(self, corner_radius)
		4:
			MindTrapTheme.apply_cocoa_circle_button(self, corner_radius)
		5:
			MindTrapTheme.apply_purple_button(self, corner_radius)
		6:
			MindTrapTheme.apply_blue_button(self, corner_radius)


func _on_button_down() -> void:
	pivot_offset = size * 0.5
	var tw := create_tween()
	tw.tween_property(self, "scale", _base_scale * Vector2(0.94, 0.90), 0.07).set_trans(Tween.TRANS_SINE)


func _on_button_up() -> void:
	pivot_offset = size * 0.5
	var tw := create_tween()
	tw.tween_property(self, "scale", _base_scale * 1.03, 0.08).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "scale", _base_scale, 0.10).set_trans(Tween.TRANS_BACK)


func _on_pressed() -> void:
	if play_tap_sfx:
		AudioManager.play_tap()
