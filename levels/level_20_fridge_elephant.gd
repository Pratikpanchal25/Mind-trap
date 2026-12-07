extends BasePuzzle
## Level 20: Fridge Challenge — Open fridge, remove shelf clutter, put elephant inside, shut the door!

@onready var _fridge_art: Control = $FridgeArt
@onready var _door_btn: DraggableProp = $DoorBtn
@onready var _milk_carton: DraggableProp = $MilkCartonProp
@onready var _cake_box: DraggableProp = $CakeBoxProp
@onready var _elephant: DraggableProp = $ElephantProp

var _sc: float = 1.0
var _org: Vector2 = Vector2.ZERO
var _fridge_rect: Rect2 = Rect2()
var _door_open: bool = false
var _elephant_inside: bool = false


func _ready() -> void:
	_fridge_art.draw.connect(_draw_fridge)

	_door_btn.draggable = false
	_door_btn.show_visual_backdrop = false
	_door_btn.tapped.connect(_on_door_tapped)

	_milk_carton.set_texture_path("res://assets/puzzles/food_drinks/milk_carton.png")
	_milk_carton.dropped.connect(_on_clutter_dropped)
	_cake_box.set_texture_path("res://assets/puzzles/food_drinks/cake_box.png")
	_cake_box.dropped.connect(_on_clutter_dropped)

	_elephant.set_texture_path("res://assets/puzzles/animals/elephant.png")
	_elephant.dropped.connect(_on_elephant_dropped)
	_elephant.tapped.connect(func(_p):
		if not _door_open:
			notify_wrong("Open the fridge door first!")
		else:
			notify_wrong("Drag the elephant into the open fridge!")
	)

	_sync_visibility()
	resized.connect(_relayout)
	_relayout()


func _relayout() -> void:
	if size.x < 40.0 or size.y < 40.0:
		return
	var r := PuzzleInteractionController.compute_uniform_stage_rect(size, Vector2(1000.0, 1400.0), 12.0)
	_sc = r.size.x / 1000.0
	_org = r.position

	_fridge_rect = Rect2(_org + Vector2(65.0, 180.0) * _sc, Vector2(465.0, 760.0) * _sc)
	_door_btn.position = _fridge_rect.position + Vector2(_fridge_rect.size.x * 0.65, 0) if _door_open else _fridge_rect.position
	_door_btn.size = Vector2(_fridge_rect.size.x * 0.45, _fridge_rect.size.y) if _door_open else _fridge_rect.size

	_milk_carton.size = Vector2(180.0, 210.0) * _sc
	if _fridge_rect.has_point(_milk_carton.position + _milk_carton.size * 0.5) or _milk_carton.position == Vector2.ZERO:
		_milk_carton.position = _fridge_rect.position + Vector2(60.0, 320.0) * _sc

	_cake_box.size = Vector2(215.0, 180.0) * _sc
	if _fridge_rect.has_point(_cake_box.position + _cake_box.size * 0.5) or _cake_box.position == Vector2.ZERO:
		_cake_box.position = _fridge_rect.position + Vector2(195.0, 560.0) * _sc

	_elephant.size = Vector2(410.0, 360.0) * _sc
	if _elephant_inside:
		_elephant.position = _fridge_rect.position + Vector2(28.0, 350.0) * _sc
	else:
		_elephant.position = _org + Vector2(560.0, 620.0) * _sc
	_fridge_art.queue_redraw()


func _sync_visibility() -> void:
	_milk_carton.visible = _door_open
	_cake_box.visible = _door_open
	_elephant.visible = (not _elephant_inside) or _door_open


func _is_fridge_clear() -> bool:
	var zone := _fridge_rect.grow(-20.0 * _sc)
	var m_in := _milk_carton.visible and zone.has_point(_milk_carton.position + _milk_carton.size * 0.5)
	var c_in := _cake_box.visible and zone.has_point(_cake_box.position + _cake_box.size * 0.5)
	return not m_in and not c_in


func _on_door_tapped(_prop: DraggableProp) -> void:
	if is_solved or GameManager.is_modal_open():
		return
	if not _door_open:
		_door_open = true
		AudioManager.play_sfx("pop")
		_sync_visibility()
		_relayout()
	else:
		if not _elephant_inside:
			notify_wrong("Put the elephant inside before shutting the door!")
			return
		_door_open = false
		AudioManager.play_sfx("pop")
		_sync_visibility()
		_relayout()
		InteractionFeedback.spawn_burst(self, _fridge_rect.position + _fridge_rect.size * 0.5)
		mark_solved()


func _on_clutter_dropped(_prop: DraggableProp, _gc: Vector2) -> void:
	AudioManager.play_tap()


func _on_elephant_dropped(_prop: DraggableProp, global_center: Vector2) -> void:
	if is_solved:
		return
	var local_c := global_center - global_position
	if _fridge_rect.grow(30.0 * _sc).has_point(local_c):
		if not _door_open:
			notify_wrong("Ouch! Open the fridge door first!")
		elif not _is_fridge_clear():
			notify_wrong("No room! Take the food boxes out of the fridge first.")
		else:
			_elephant_inside = true
			_elephant.draggable = false
			AudioManager.play_sfx("pop")
			InteractionFeedback.spawn_burst(self, _fridge_rect.position + _fridge_rect.size * 0.5)
			_relayout()
			return
	var tw := create_tween()
	tw.tween_property(_elephant, "position", _org + Vector2(560.0, 620.0) * _sc, 0.22).set_trans(Tween.TRANS_BACK)


func _draw_fridge() -> void:
	var outline := Color(0.18, 0.14, 0.20)
	var fr := _fridge_rect
	# Main fridge body
	var body_sb := StyleBoxFlat.new()
	body_sb.bg_color = Color(0.84, 0.91, 0.96) if _door_open else Color(0.92, 0.96, 0.99)
	body_sb.border_color = outline
	body_sb.set_border_width_all(8)
	body_sb.set_corner_radius_all(34)
	_fridge_art.draw_style_box(body_sb, fr)

	if _door_open:
		# Cold interior + shelves
		var inn := fr.grow(-24.0 * _sc)
		var inn_sb := StyleBoxFlat.new()
		inn_sb.bg_color = Color(0.70, 0.86, 0.96)
		inn_sb.border_color = outline
		inn_sb.set_border_width_all(5)
		inn_sb.set_corner_radius_all(20)
		_fridge_art.draw_style_box(inn_sb, inn)
		# Shelf line
		_fridge_art.draw_line(Vector2(inn.position.x + 8, inn.position.y + inn.size.y * 0.42), Vector2(inn.end.x - 8, inn.position.y + inn.size.y * 0.42), outline, 6.0 * _sc)
		# Swung-open door flap on right edge of fridge
		var flap := Rect2(Vector2(fr.end.x - 10 * _sc, fr.position.y + 18 * _sc), Vector2(96 * _sc, fr.size.y - 36 * _sc))
		var flap_sb := StyleBoxFlat.new()
		flap_sb.bg_color = Color(0.95, 0.97, 1.0)
		flap_sb.border_color = outline
		flap_sb.set_border_width_all(7)
		flap_sb.set_corner_radius_all(18)
		_fridge_art.draw_style_box(flap_sb, flap)
	else:
		# Closed freezer seam + crisp metallic handles
		var seam_y := fr.position.y + fr.size.y * 0.30
		_fridge_art.draw_line(Vector2(fr.position.x + 8, seam_y), Vector2(fr.end.x - 8, seam_y), outline, 6.0 * _sc)
		for hy in [fr.position.y + 70 * _sc, seam_y + 45 * _sc]:
			var h_len := 105.0 * _sc if hy < seam_y else 185.0 * _sc
			var hr := Rect2(Vector2(fr.end.x - 52 * _sc, hy), Vector2(20 * _sc, h_len))
			_fridge_art.draw_rect(hr, Color(0.68, 0.74, 0.82))
			_fridge_art.draw_rect(hr, outline, false, 5.0 * _sc)
