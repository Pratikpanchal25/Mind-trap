extends BasePuzzle
## Level 16: Floating Rescue — Pour water into the narrow bottle so the corked gold key floats out!

@onready var _bottle_art: Control = $BottleArt
@onready var _cork_key: DraggableProp = $CorkKeyProp
@onready var _pitcher: DraggableProp = $PitcherProp
@onready var _hammer: DraggableProp = $HammerProp
@onready var _tweezers: DraggableProp = $TweezersProp

var _sc: float = 1.0
var _org: Vector2 = Vector2.ZERO
var _water_level: float = 0.08
var _target_water: float = 0.08
var _bottle_rect: Rect2 = Rect2()
var _key_freed: bool = false


func _ready() -> void:
	_bottle_art.draw.connect(_draw_bottle)

	_cork_key.draggable = false
	_cork_key.show_visual_backdrop = false
	_cork_key.set_texture_path("res://assets/puzzles/tools/cork_key.png")
	_cork_key.tapped.connect(_on_key_tapped)
	_cork_key.dropped.connect(func(_p, _g): _on_key_tapped(_p))

	_pitcher.set_texture_path("res://assets/puzzles/household/water_pitcher.png")
	_pitcher.dropped.connect(_on_pitcher_dropped)
	_pitcher.tapped.connect(func(_p): notify_wrong("Drag the water pitcher over the bottle neck to pour!"))

	_hammer.set_texture_path("res://assets/puzzles/tools/hammer.png")
	_hammer.dropped.connect(_on_tool_dropped.bind("Don't shatter the glass bottle!"))
	_tweezers.set_texture_path("res://assets/puzzles/tools/tweezers.png")
	_tweezers.dropped.connect(_on_tool_dropped.bind("Too short! The bottom is way out of reach."))

	resized.connect(_relayout)
	_relayout()


func _relayout() -> void:
	if size.x < 40.0 or size.y < 40.0:
		return
	var r := PuzzleInteractionController.compute_uniform_stage_rect(size, Vector2(1000.0, 1400.0), 12.0)
	_sc = r.size.x / 1000.0
	_org = r.position

	_bottle_rect = Rect2(_org + Vector2(325.0, 220.0) * _sc, Vector2(350.0, 620.0) * _sc)
	_cork_key.size = Vector2(148.0, 148.0) * _sc
	_sync_key_y()

	_pitcher.size = Vector2(265.0, 290.0) * _sc
	_pitcher.position = _org + Vector2(60.0, 960.0) * _sc
	_hammer.size = Vector2(240.0, 240.0) * _sc
	_hammer.position = _org + Vector2(380.0, 985.0) * _sc
	_tweezers.size = Vector2(240.0, 240.0) * _sc
	_tweezers.position = _org + Vector2(685.0, 985.0) * _sc
	_bottle_art.queue_redraw()


func _sync_key_y() -> void:
	var bot_y := _bottle_rect.end.y - 34.0 * _sc - _cork_key.size.y
	var top_y := _bottle_rect.position.y - _cork_key.size.y * 0.25
	var y_val := lerpf(bot_y, top_y, _water_level)
	_cork_key.position = Vector2(_bottle_rect.position.x + (_bottle_rect.size.x - _cork_key.size.x) * 0.5, y_val)


func _process(delta: float) -> void:
	if absf(_water_level - _target_water) > 0.002:
		_water_level = lerpf(_water_level, _target_water, delta * 3.8)
		_sync_key_y()
		_bottle_art.queue_redraw()
		if _water_level >= 0.85 and not _key_freed:
			_key_freed = true
			_cork_key.draggable = true
			AudioManager.play_sfx("pop")
			InteractionFeedback.spawn_burst(self, _cork_key.position + _cork_key.size * 0.5)
			mark_solved()


func _on_pitcher_dropped(_prop: DraggableProp, global_center: Vector2) -> void:
	if _key_freed or is_solved:
		return
	var mouth_area := Rect2(_bottle_rect.position - Vector2(60, 120) * _sc, Vector2(_bottle_rect.size.x + 120 * _sc, 420 * _sc))
	var local_c := global_center - global_position
	if mouth_area.has_point(local_c):
		_target_water = 0.92
		_pitcher.rotation_degrees = -42.0
		AudioManager.play_sfx("pop")
	else:
		_pitcher.position = _org + Vector2(60.0, 960.0) * _sc


func _on_tool_dropped(prop: DraggableProp, global_center: Vector2, msg: String) -> void:
	var local_c := global_center - global_position
	if _bottle_rect.grow(30.0 * _sc).has_point(local_c):
		notify_wrong(msg)
	var tw := create_tween()
	var rest := _org + (Vector2(380.0, 985.0) if prop == _hammer else Vector2(685.0, 985.0)) * _sc
	tw.tween_property(prop, "position", rest, 0.22).set_trans(Tween.TRANS_BACK)


func _on_key_tapped(_prop: DraggableProp) -> void:
	if is_solved or GameManager.is_modal_open():
		return
	if not _key_freed:
		notify_wrong("The bottle neck is too narrow for your fingers!")


func _draw_bottle() -> void:
	var outline := Color(0.18, 0.26, 0.36)
	var bx := _bottle_rect.position.x
	var by := _bottle_rect.position.y
	var bw := _bottle_rect.size.x
	var bh := _bottle_rect.size.y
	var cx := bx + bw * 0.5

	# Outer clear bottle silhouette
	var neck_hw := bw * 0.19
	var body_hw := bw * 0.44
	var neck_y := by + bh * 0.24
	var pts := PackedVector2Array([
		Vector2(cx - neck_hw, by),
		Vector2(cx + neck_hw, by),
		Vector2(cx + neck_hw, neck_y),
		Vector2(cx + body_hw, neck_y + 95.0 * _sc),
		Vector2(cx + body_hw, by + bh - 26.0 * _sc),
		Vector2(cx + body_hw - 28.0 * _sc, by + bh),
		Vector2(cx - body_hw + 28.0 * _sc, by + bh),
		Vector2(cx - body_hw, by + bh - 26.0 * _sc),
		Vector2(cx - body_hw, neck_y + 95.0 * _sc),
		Vector2(cx - neck_hw, neck_y),
	])
	_bottle_art.draw_colored_polygon(pts, Color(0.86, 0.94, 0.99, 0.65))

	# Rising water column clipped proportionally inside bottle height
	var water_top := lerpf(by + bh - 36.0 * _sc, by + 26.0 * _sc, _water_level)
	var half_w_at_top := neck_hw - 8.0 * _sc if water_top <= neck_y + 40.0 * _sc else body_hw - 12.0 * _sc
	var w_pts := PackedVector2Array([
		Vector2(cx - half_w_at_top, water_top),
		Vector2(cx + half_w_at_top, water_top),
		Vector2(cx + body_hw - 12.0 * _sc, by + bh - 24.0 * _sc),
		Vector2(cx + body_hw - 34.0 * _sc, by + bh - 10.0 * _sc),
		Vector2(cx - body_hw + 34.0 * _sc, by + bh - 10.0 * _sc),
		Vector2(cx - body_hw + 12.0 * _sc, by + bh - 24.0 * _sc),
	])
	_bottle_art.draw_colored_polygon(w_pts, Color(0.32, 0.74, 0.98, 0.72))

	_bottle_art.draw_polyline(pts + PackedVector2Array([pts[0]]), outline, 9.0 * _sc, true)
	# Mouth rim pill
	_bottle_art.draw_line(Vector2(cx - neck_hw - 12.0 * _sc, by), Vector2(cx + neck_hw + 12.0 * _sc, by), outline, 14.0 * _sc, true)
