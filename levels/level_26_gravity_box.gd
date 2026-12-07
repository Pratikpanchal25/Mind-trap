extends BasePuzzle
## Level 26: Gravity Box — Rotate the welded steel box upside down (180 deg) so the gold crown falls out!

@onready var _box_prop: DraggableProp = $SteelBoxProp
@onready var _crown_prop: DraggableProp = $CrownProp
@onready var _crowbar: DraggableProp = $CrowbarProp
@onready var _key: DraggableProp = $KeyProp

var _sc: float = 1.0
var _org: Vector2 = Vector2.ZERO
var _rot_steps: int = 0
var _crown_falling: bool = false
var _crown_vel: float = 0.0
var _floor_y: float = 1100.0


func _ready() -> void:
	_box_prop.draggable = false
	_box_prop.show_visual_backdrop = false
	_box_prop.set_texture_path("res://assets/puzzles/furniture/steel_box_slit.png")
	_box_prop.tapped.connect(_on_box_tapped)

	_crown_prop.draggable = false
	_crown_prop.visible = false
	_crown_prop.set_texture_path("res://assets/puzzles/toys/gold_crown.png")
	_crown_prop.tapped.connect(_on_crown_tapped)

	_crowbar.set_texture_path("res://assets/puzzles/tools/crowbar.png")
	_crowbar.dropped.connect(_on_decoy_dropped.bind("The steel bolts are welded shut! Try turning the box."))
	_key.set_texture_path("res://assets/puzzles/tools/key.png")
	_key.dropped.connect(_on_decoy_dropped.bind("The keyhole is welded solid! Look closely at the bottom of the box."))

	resized.connect(_relayout)
	_relayout()


func _relayout() -> void:
	if size.x < 40.0 or size.y < 40.0:
		return
	var r := PuzzleInteractionController.compute_uniform_stage_rect(size, Vector2(1000.0, 1400.0), 12.0)
	_sc = r.size.x / 1000.0
	_org = r.position

	_box_prop.size = Vector2(460.0, 440.0) * _sc
	_box_prop.position = _org + Vector2(270.0, 210.0) * _sc
	_box_prop.pivot_offset = _box_prop.size * 0.5

	_crown_prop.size = Vector2(220.0, 185.0) * _sc
	if not _crown_falling:
		_crown_prop.position = _box_prop.position + Vector2(120.0, 290.0) * _sc

	_floor_y = _org.y + 840.0 * _sc
	_crowbar.size = Vector2(260.0, 240.0) * _sc
	_crowbar.position = _org + Vector2(120.0, 1020.0) * _sc
	_key.size = Vector2(240.0, 220.0) * _sc
	_key.position = _org + Vector2(620.0, 1030.0) * _sc


func _on_box_tapped(_prop: DraggableProp) -> void:
	if is_solved or _crown_falling or GameManager.is_modal_open():
		return
	_rot_steps = (_rot_steps + 1) % 4
	AudioManager.play_tap()
	var tw := create_tween()
	tw.tween_property(_box_prop, "rotation_degrees", float(_rot_steps) * 90.0, 0.22).set_trans(Tween.TRANS_BACK)
	if _rot_steps == 2: # Upside down (180 deg)!
		tw.tween_callback(_drop_crown)


func _drop_crown() -> void:
	if _crown_falling:
		return
	_crown_falling = true
	_crown_prop.visible = true
	_crown_prop.position = Vector2(_box_prop.position.x + (_box_prop.size.x - _crown_prop.size.x) * 0.5, _box_prop.position.y + _box_prop.size.y * 0.72)
	_crown_vel = 80.0
	AudioManager.play_sfx("pop")


func _process(delta: float) -> void:
	if not _crown_falling or is_solved:
		return
	_crown_vel += 2600.0 * delta * _sc
	_crown_prop.position.y += _crown_vel * delta
	if _crown_prop.position.y >= _floor_y:
		_crown_prop.position.y = _floor_y
		InteractionFeedback.spawn_burst(self, _crown_prop.position + _crown_prop.size * 0.5)
		mark_solved()


func _on_crown_tapped(_prop: DraggableProp) -> void:
	if _crown_falling and not is_solved:
		mark_solved()


func _on_decoy_dropped(prop: DraggableProp, global_center: Vector2, msg: String) -> void:
	var local_c := global_center - global_position
	if _box_prop.get_rect().grow(24.0 * _sc).has_point(local_c):
		notify_wrong(msg)
	var rest := _org + (Vector2(120.0, 1020.0) if prop == _crowbar else Vector2(620.0, 1030.0)) * _sc
	var tw := create_tween()
	tw.tween_property(prop, "position", rest, 0.22).set_trans(Tween.TRANS_BACK)
