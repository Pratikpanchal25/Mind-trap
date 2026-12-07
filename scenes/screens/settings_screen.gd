extends Control
## Settings screen for audio, haptics, and progress management.

@onready var _safe_area: VBoxContainer = $SafeArea
@onready var _header: ScreenHeader = $SafeArea/ScreenHeader
@onready var _card: PanelContainer = $SafeArea/CardWrap/Card

@onready var _sfx_toggle: JuicyButton = $SafeArea/CardWrap/Card/VBox/SfxRow/SfxToggle
@onready var _sfx_slider: HSlider = $SafeArea/CardWrap/Card/VBox/SfxSlider
@onready var _music_toggle: JuicyButton = $SafeArea/CardWrap/Card/VBox/MusicRow/MusicToggle
@onready var _music_slider: HSlider = $SafeArea/CardWrap/Card/VBox/MusicSlider
@onready var _haptics_toggle: JuicyButton = $SafeArea/CardWrap/Card/VBox/HapticsRow/HapticsToggle
@onready var _reset_btn: JuicyButton = $SafeArea/CardWrap/Card/VBox/ResetBtn
@onready var _status_label: Label = $SafeArea/CardWrap/Card/VBox/StatusLabel

var _confirm_reset: bool = false


func _ready() -> void:
	resized.connect(func(): MindTrapTheme.apply_mobile_safe_area(_safe_area, self))
	MindTrapTheme.apply_mobile_safe_area(_safe_area, self)
	_card.add_theme_stylebox_override("panel", MindTrapTheme.make_card_panel_style())

	_header.back_pressed.connect(func(): GameManager.go_back())
	_sfx_toggle.pressed.connect(_on_sfx_toggle)
	_music_toggle.pressed.connect(_on_music_toggle)
	_haptics_toggle.pressed.connect(_on_haptics_toggle)
	_sfx_slider.value_changed.connect(_on_sfx_slider)
	_music_slider.value_changed.connect(_on_music_slider)
	_reset_btn.pressed.connect(_on_reset_pressed)

	_sync_ui()


func _sync_ui() -> void:
	var sfx_on := bool(SaveManager.get_setting("sfx_enabled", true))
	var mus_on := bool(SaveManager.get_setting("music_enabled", true))
	var hap_on := bool(SaveManager.get_setting("haptics_enabled", true))

	_sfx_toggle.text = "ON" if sfx_on else "OFF"
	_music_toggle.text = "ON" if mus_on else "OFF"
	_haptics_toggle.text = "ON" if hap_on else "OFF"

	_sfx_slider.value = float(SaveManager.get_setting("sfx_volume", 0.85))
	_music_slider.value = float(SaveManager.get_setting("music_volume", 0.65))


func _on_sfx_toggle() -> void:
	var next := not bool(SaveManager.get_setting("sfx_enabled", true))
	SaveManager.set_setting("sfx_enabled", next)
	_sync_ui()


func _on_music_toggle() -> void:
	var next := not bool(SaveManager.get_setting("music_enabled", true))
	SaveManager.set_setting("music_enabled", next)
	_sync_ui()


func _on_haptics_toggle() -> void:
	var next := not bool(SaveManager.get_setting("haptics_enabled", true))
	SaveManager.set_setting("haptics_enabled", next)
	_sync_ui()


func _on_sfx_slider(val: float) -> void:
	SaveManager.set_setting("sfx_volume", val)


func _on_music_slider(val: float) -> void:
	SaveManager.set_setting("music_volume", val)


func _on_reset_pressed() -> void:
	if not _confirm_reset:
		_confirm_reset = true
		_reset_btn.text = "Tap Again to Confirm Reset"
		_status_label.text = "This clears unlocked levels, stars, and resets coins."
		return

	SaveManager.reset_progress()
	_confirm_reset = false
	_reset_btn.text = "Reset Progress"
	_status_label.text = "Progress reset to defaults!"
