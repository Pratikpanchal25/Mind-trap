extends CanvasLayer
## Pause menu overlay rendered on dedicated CanvasLayer above all gameplay objects and HUD.

signal resumed()
signal restarted()
signal settings_requested()

@onready var _overlay: Control = $OverlayRoot
@onready var _card: PanelContainer = $OverlayRoot/Center/Card
@onready var _title: Label = $OverlayRoot/Center/Card/VBox/Title
@onready var _resume_btn: JuicyButton = $OverlayRoot/Center/Card/VBox/ResumeBtn
@onready var _restart_btn: JuicyButton = $OverlayRoot/Center/Card/VBox/RestartBtn
@onready var _settings_btn: JuicyButton = $OverlayRoot/Center/Card/VBox/SettingsBtn
@onready var _levels_btn: JuicyButton = $OverlayRoot/Center/Card/VBox/LevelsBtn
@onready var _menu_btn: JuicyButton = $OverlayRoot/Center/Card/VBox/MenuBtn


func _ready() -> void:
	GameManager.register_modal(self)
	_card.add_theme_stylebox_override("panel", MindTrapTheme.make_card_panel_style())
	_title.add_theme_font_override("font", MindTrapTheme.get_bold_font())

	_resume_btn.pressed.connect(_on_resume)
	_restart_btn.pressed.connect(_on_restart)
	_settings_btn.pressed.connect(_on_settings)
	_levels_btn.pressed.connect(_on_levels)
	_menu_btn.pressed.connect(_on_menu)

	_animate_in()


func _animate_in() -> void:
	_card.pivot_offset = _card.size * 0.5
	_card.scale = Vector2(0.86, 0.86)
	_overlay.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_overlay, "modulate:a", 1.0, 0.18)
	tw.tween_property(_card, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_resume() -> void:
	remove_from_group(GameManager.MODAL_GROUP)
	resumed.emit()
	queue_free()


func _on_restart() -> void:
	remove_from_group(GameManager.MODAL_GROUP)
	restarted.emit()
	queue_free()


func _on_settings() -> void:
	remove_from_group(GameManager.MODAL_GROUP)
	settings_requested.emit()


func _on_levels() -> void:
	remove_from_group(GameManager.MODAL_GROUP)
	GameManager.go_to_level_select()


func _on_menu() -> void:
	remove_from_group(GameManager.MODAL_GROUP)
	GameManager.go_to_main_menu()
