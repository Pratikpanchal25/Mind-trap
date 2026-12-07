extends BasePuzzle
## Level 02: Freeze Warning — Turn off the shower water at the red pipe valve!

@onready var _stage_art: Control = $StageArt
@onready var _head_area: DraggableProp = $ShowerHeadBtn
@onready var _valve_knob: DraggableProp = $ValveKnob
@onready var _soap: DraggableProp = $SoapProp
@onready var _duck: DraggableProp = $DuckProp
@onready var _bather: DraggableProp = $BatherProp

var _spray_time: float = 0.0
var _water_off: bool = false
var _valve_angle: float = 0.0
var _sc: float = 1.0
var _org: Vector2 = Vector2.ZERO


func _ready() -> void:
	_stage_art.draw.connect(_draw_shower_pipe)
	_head_area.draggable = false
	_head_area.show_visual_backdrop = false
	_head_area.tapped.connect(func(_p): notify_wrong("Water keeps spraying from up there! Find the shut-off knob."))

	_soap.set_texture_path("res://assets/puzzles/household/soap_bar.png")
	_soap.tapped.connect(func(_p): notify_wrong("Soap won't stop the water!"))
	_duck.set_texture_path("res://assets/puzzles/toys/rubber_duck.png")
	_duck.tapped.connect(func(_p): notify_wrong("Quack! Still freezing cold!"))

	_bather.draggable = false
	_bather.show_visual_backdrop = false
	_bather.set_texture_path("res://assets/puzzles/characters/bather_cold.png")
	_bather.tapped.connect(func(_p): notify_wrong("Brrr! Turn off the water source!"))

	_valve_knob.draggable = false
	_valve_knob.show_visual_backdrop = false
	_valve_knob.set_texture_path("res://assets/puzzles/tools/red_valve.png")
	_valve_knob.tapped.connect(_on_valve_turned)

	resized.connect(_relayout)
	_relayout()


func _relayout() -> void:
	if size.x < 40.0 or size.y < 40.0:
		return
	var r := PuzzleInteractionController.compute_uniform_stage_rect(size, Vector2(1000.0, 1400.0), 12.0)
	_sc = r.size.x / 1000.0
	_org = r.position

	_soap.size = Vector2(210.0, 160.0) * _sc
	_soap.position = _org + Vector2(36.0, 565.0) * _sc
	_duck.size = Vector2(210.0, 200.0) * _sc
	_duck.position = _org + Vector2(38.0, 260.0) * _sc

	_head_area.size = Vector2(210.0, 200.0) * _sc
	_head_area.position = _org + Vector2(355.0, 200.0) * _sc

	_valve_knob.size = Vector2(160.0, 160.0) * _sc
	_valve_knob.position = _org + Vector2(305.0, 625.0) * _sc
	_valve_knob.pivot_offset = _valve_knob.size * 0.5

	_bather.size = Vector2(440.0, 650.0) * _sc
	_bather.position = _org + Vector2(510.0, 535.0) * _sc
	_stage_art.queue_redraw()


func _process(delta: float) -> void:
	if not _water_off:
		_spray_time += delta
		_stage_art.queue_redraw()


func _on_valve_turned(_prop: DraggableProp) -> void:
	if is_solved or GameManager.is_modal_open():
		return
	_water_off = true
	_valve_angle += 90.0
	var tw := create_tween()
	tw.tween_property(_valve_knob, "rotation_degrees", _valve_angle, 0.22).set_trans(Tween.TRANS_BACK)
	AudioManager.play_sfx("pop")
	_bather.set_texture_path("res://assets/puzzles/characters/bather_warm.png")
	_stage_art.queue_redraw()
	InteractionFeedback.spawn_burst(self, _valve_knob.position + _valve_knob.size * 0.5)
	mark_solved()


func _draw_shower_pipe() -> void:
	var outline := Color(0.18, 0.09, 0.05)
	var wood := Color(0.84, 0.62, 0.38)
	var pipe := Color(0.68, 0.77, 0.86)

	# Bathroom shelves on left wall
	for sy in [445.0, 710.0]:
		var sr := Rect2(_org + Vector2(12.0, sy) * _sc, Vector2(260.0, 34.0) * _sc)
		_stage_art.draw_rect(sr, wood)
		_stage_art.draw_rect(sr, outline, false, 6.0 * _sc)

	# Standing vertical silver shower pipe + curved gooseneck + floor base line
	var px := _org.x + 350.0 * _sc
	var bot_y := _org.y + 1165.0 * _sc
	var top_y := _org.y + 235.0 * _sc
	var neck_x := _org.x + 445.0 * _sc
	_stage_art.draw_line(Vector2(_org.x + 210.0 * _sc, bot_y), Vector2(_org.x + 510.0 * _sc, bot_y), outline, 7.0 * _sc, true)

	var pts := PackedVector2Array([
		Vector2(px, bot_y),
		Vector2(px, top_y + 40.0 * _sc),
		Vector2(px + 18.0 * _sc, top_y),
		Vector2(neck_x - 16.0 * _sc, top_y),
		Vector2(neck_x, top_y + 28.0 * _sc),
	])
	_stage_art.draw_polyline(pts, outline, 38.0 * _sc, true)
	_stage_art.draw_polyline(pts, pipe, 24.0 * _sc, true)

	# Shower head cone
	var hd := Vector2(neck_x + 12.0 * _sc, top_y + 46.0 * _sc)
	var cone := PackedVector2Array([
		hd + Vector2(-18.0, -18.0) * _sc,
		hd + Vector2(46.0, 12.0) * _sc,
		hd + Vector2(18.0, 48.0) * _sc,
		hd + Vector2(-28.0, 12.0) * _sc,
	])
	_stage_art.draw_colored_polygon(cone, Color(0.58, 0.67, 0.76))
	_stage_art.draw_polyline(cone + PackedVector2Array([cone[0]]), outline, 6.0 * _sc, true)

	# Animated water spray streams when ON + puddle
	var puddle_c := _org + Vector2(730.0, 1185.0) * _sc
	if not _water_off:
		var drop_col := Color(0.32, 0.74, 0.96, 0.82)
		for i in range(6):
			var ang: float = deg_to_rad(28.0 + float(i) * 9.0)
			var dir := Vector2(cos(ang), sin(ang))
			var start := hd + Vector2(30.0, 28.0) * _sc + Vector2(-float(i) * 5.0, float(i) * 4.0) * _sc
			var ph := fmod(_spray_time * 320.0 + float(i) * 42.0, 90.0)
			for seg in range(5):
				var t1 := (float(seg) * 90.0 + ph) * _sc
				var t2 := t1 + 42.0 * _sc
				if t2 > 420.0 * _sc:
					break
				_stage_art.draw_line(start + dir * t1, start + dir * t2, drop_col, 6.0 * _sc, true)

		var p_pts := PackedVector2Array()
		for j in range(24):
			var a := float(j) * TAU / 24.0
			p_pts.append(puddle_c + Vector2(cos(a) * 195.0, sin(a) * 34.0) * _sc)
		_stage_art.draw_colored_polygon(p_pts, Color(0.52, 0.84, 0.99, 0.78))
		_stage_art.draw_polyline(p_pts + PackedVector2Array([p_pts[0]]), outline, 5.0 * _sc, true)
