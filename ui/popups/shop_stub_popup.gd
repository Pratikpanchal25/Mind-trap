extends CanvasLayer
## Coin & Hint shop modal rendered on dedicated CanvasLayer above all gameplay objects, HUD, and other overlays.

@onready var _overlay: Control = $OverlayRoot
@onready var _card: PanelContainer = $OverlayRoot/Center/Card
@onready var _title: Label = $OverlayRoot/Center/Card/VBox/Title
@onready var _sub: Label = $OverlayRoot/Center/Card/VBox/Sub
@onready var _free_coins_btn: JuicyButton = $OverlayRoot/Center/Card/VBox/FreeCoinsBtn
@onready var _buy_hint_btn: JuicyButton = $OverlayRoot/Center/Card/VBox/BuyHintBtn
@onready var _close_btn: JuicyButton = $OverlayRoot/Center/Card/VBox/CloseBtn

var _closing: bool = false


func _ready() -> void:
	GameManager.register_modal(self)
	_card.add_theme_stylebox_override("panel", MindTrapTheme.make_card_panel_style())
	_title.add_theme_font_override("font", MindTrapTheme.get_bold_font())
	_sub.add_theme_font_override("font", MindTrapTheme.get_regular_font())

	_free_coins_btn.pressed.connect(_on_free_coins)
	_buy_hint_btn.pressed.connect(_on_buy_hint)
	_close_btn.pressed.connect(_close)

	_refresh_buttons()
	_animate_in()


func _animate_in() -> void:
	_card.pivot_offset = _card.size * 0.5
	_card.scale = Vector2(0.86, 0.86)
	_overlay.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_overlay, "modulate:a", 1.0, 0.18)
	tw.tween_property(_card, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _refresh_buttons() -> void:
	_buy_hint_btn.text = "Buy 1 Hint (%d Coins)" % LevelManager.HINT_COIN_COST
	_buy_hint_btn.disabled = SaveManager.coins < LevelManager.HINT_COIN_COST


func _on_free_coins() -> void:
	SaveManager.add_coins(50)
	AudioManager.play_coin()
	_refresh_buttons()


func _on_buy_hint() -> void:
	if SaveManager.spend_coins(LevelManager.HINT_COIN_COST):
		SaveManager.add_hints(1)
		AudioManager.play_hint()
		_refresh_buttons()


func _close() -> void:
	if _closing:
		return
	_closing = true
	var tw := create_tween()
	tw.tween_property(_overlay, "modulate:a", 0.0, 0.15)
	await tw.finished
	remove_from_group(GameManager.MODAL_GROUP)
	queue_free()
