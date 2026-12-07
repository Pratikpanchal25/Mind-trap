extends Control
## Main Menu screen with Mind Trap's cozy study room identity and brain-training modes.

const SHOP_POPUP_SCENE := preload("res://ui/popups/shop_stub_popup.tscn")
const TEX_SOUND_ON := preload("res://assets/icons/icon_sound_on.png")
const TEX_SOUND_OFF := preload("res://assets/icons/icon_sound_off.png")
const TEX_MUSIC_ON := preload("res://assets/icons/icon_music_on.png")
const TEX_MUSIC_OFF := preload("res://assets/icons/icon_music_off.png")

@onready var _safe_area: VBoxContainer = $SafeArea
@onready var _profile_badge: PlayerProfileBadge = $SafeArea/TopBar/PlayerProfileBadge
@onready var _coin_badge: PanelContainer = $SafeArea/TopBar/CoinBadge
@onready var _sound_btn: JuicyButton = $SafeArea/TopBar/AudioRow/SoundBtn
@onready var _music_btn: JuicyButton = $SafeArea/TopBar/AudioRow/MusicBtn
@onready var _logo: TextureRect = $SafeArea/LogoWrap/LogoRect
@onready var _hero: HeroCharacter = $SafeArea/HeroWrap/HeroCharacter
@onready var _mode_heading: Label = $SafeArea/ModeHeading
@onready var _visual_btn: JuicyButton = $SafeArea/ButtonsStack/VisualBtn
@onready var _visual_title: Label = $SafeArea/ButtonsStack/VisualBtn/HBox/TextCol/TitleLabel
@onready var _visual_sub: Label = $SafeArea/ButtonsStack/VisualBtn/HBox/TextCol/SubLabel
@onready var _riddle_btn: JuicyButton = $SafeArea/ButtonsStack/RiddleBtn
@onready var _riddle_title: Label = $SafeArea/ButtonsStack/RiddleBtn/HBox/TextCol/TitleLabel
@onready var _riddle_sub: Label = $SafeArea/ButtonsStack/RiddleBtn/HBox/TextCol/SubLabel
@onready var _levels_btn: JuicyButton = $SafeArea/UtilityRow/LevelsBtn
@onready var _settings_btn: JuicyButton = $SafeArea/UtilityRow/SettingsBtn

var _logo_time: float = 0.0
var _logo_base_y: float = 0.0


func _ready() -> void:
	_coin_badge.plus_pressed.connect(_on_shop_requested)
	_sound_btn.pressed.connect(_on_toggle_sound)
	_music_btn.pressed.connect(_on_toggle_music)
	_visual_btn.pressed.connect(_on_visual_pressed)
	_riddle_btn.pressed.connect(_on_riddle_pressed)
	_levels_btn.pressed.connect(_on_levels_pressed)
	_settings_btn.pressed.connect(_on_settings_pressed)

	resized.connect(func(): MindTrapTheme.apply_mobile_safe_area(_safe_area, self))
	MindTrapTheme.apply_mobile_safe_area(_safe_area, self)
	_mode_heading.add_theme_font_override("font", MindTrapTheme.get_bold_font())
	_visual_title.add_theme_font_override("font", MindTrapTheme.get_bold_font())
	_visual_sub.add_theme_font_override("font", MindTrapTheme.get_regular_font())
	_riddle_title.add_theme_font_override("font", MindTrapTheme.get_bold_font())
	_riddle_sub.add_theme_font_override("font", MindTrapTheme.get_regular_font())
	_hero.show_pencil_behind_ear = false
	_hero.set_expression(HeroCharacter.Mood.CURIOUS, false, true)
	_refresh_audio_icons()
	_refresh_mode_labels()
	_logo_base_y = _logo.position.y


func _process(delta: float) -> void:
	_logo_time += delta
	_logo.position.y = _logo_base_y + sin(_logo_time * 1.8) * 6.0


func _refresh_mode_labels() -> void:
	_visual_sub.text = "(Level %d)" % SaveManager.current_level
	var r_done := SaveManager.get_solved_riddle_count()
	_riddle_sub.text = "(%d / 48)" % r_done
	_profile_badge.refresh()


func _refresh_audio_icons() -> void:
	var sfx_on := bool(SaveManager.get_setting("sfx_enabled", true))
	var mus_on := bool(SaveManager.get_setting("music_enabled", true))
	_sound_btn.icon = TEX_SOUND_ON if sfx_on else TEX_SOUND_OFF
	_music_btn.icon = TEX_MUSIC_ON if mus_on else TEX_MUSIC_OFF


func _on_toggle_sound() -> void:
	var next := not bool(SaveManager.get_setting("sfx_enabled", true))
	SaveManager.set_setting("sfx_enabled", next)
	_refresh_audio_icons()


func _on_toggle_music() -> void:
	var next := not bool(SaveManager.get_setting("music_enabled", true))
	SaveManager.set_setting("music_enabled", next)
	_refresh_audio_icons()


func _on_shop_requested() -> void:
	add_child(SHOP_POPUP_SCENE.instantiate())


func _on_visual_pressed() -> void:
	LevelManager.start_next_playable_or_current()


func _on_riddle_pressed() -> void:
	GameManager.go_to_riddle_hub()


func _on_levels_pressed() -> void:
	GameManager.go_to_level_select()


func _on_settings_pressed() -> void:
	GameManager.go_to_settings()
