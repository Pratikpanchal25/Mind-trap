extends Node
## Global game state, smooth screen transitions, and currency helpers.

const MODAL_GROUP := "mindtrap_modals"

const SCENE_MAIN_MENU := "res://scenes/screens/main_menu.tscn"
const SCENE_LEVEL_SELECT := "res://scenes/screens/level_select.tscn"
const SCENE_GAMEPLAY := "res://scenes/screens/gameplay_screen.tscn"
const SCENE_SETTINGS := "res://scenes/screens/settings_screen.tscn"
const SCENE_RIDDLE_HUB := "res://scenes/screens/riddle_hub.tscn"
const SCENE_RIDDLE_SCREEN := "res://scenes/screens/riddle_screen.tscn"

var _transition_layer: CanvasLayer
var _fade_rect: ColorRect
var _is_transitioning: bool = false
var _previous_scene: String = SCENE_MAIN_MENU
var _current_scene_path: String = SCENE_MAIN_MENU


func _ready() -> void:
	_setup_transition_overlay()


func _setup_transition_overlay() -> void:
	_transition_layer = CanvasLayer.new()
	_transition_layer.layer = 100
	add_child(_transition_layer)

	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.14, 0.10, 0.18, 0.0)
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_transition_layer.add_child(_fade_rect)


func change_scene(scene_path: String) -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	_previous_scene = _current_scene_path
	_current_scene_path = scene_path
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP

	var tween := create_tween()
	tween.tween_property(_fade_rect, "color:a", 1.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await tween.finished

	var err := get_tree().change_scene_to_file(scene_path)
	if err != OK:
		push_error("GameManager: Failed to change scene to %s (err=%d)" % [scene_path, err])

	await get_tree().process_frame
	var tween_in := create_tween()
	tween_in.tween_property(_fade_rect, "color:a", 0.0, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tween_in.finished

	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_is_transitioning = false


func go_to_main_menu() -> void:
	change_scene(SCENE_MAIN_MENU)


func go_to_level_select() -> void:
	change_scene(SCENE_LEVEL_SELECT)


func go_to_gameplay() -> void:
	change_scene(SCENE_GAMEPLAY)


func go_to_settings() -> void:
	change_scene(SCENE_SETTINGS)


func go_to_riddle_hub() -> void:
	change_scene(SCENE_RIDDLE_HUB)


func go_to_riddle_screen() -> void:
	change_scene(SCENE_RIDDLE_SCREEN)


func is_modal_open() -> bool:
	var tree := get_tree()
	return tree != null and tree.get_node_count_in_group(MODAL_GROUP) > 0


func register_modal(modal_node: Node) -> void:
	if modal_node != null and not modal_node.is_in_group(MODAL_GROUP):
		modal_node.add_to_group(MODAL_GROUP)
	var vp := get_viewport()
	if vp != null:
		vp.gui_release_focus()


func go_back() -> void:
	if _previous_scene.is_empty() or _previous_scene == _current_scene_path:
		go_to_main_menu()
	else:
		change_scene(_previous_scene)
