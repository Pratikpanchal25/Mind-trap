extends BasePuzzle
## Level 11: Sticky Fly Trap — Coat the rock with sticky honey so the fast fly gets caught!

@onready var _pond_art: Control = $PondArt
@onready var _frog: DraggableProp = $FrogProp
@onready var _fly: DraggableProp = $FlyProp
@onready var _honey: DraggableProp = $HoneyProp
@onready var _net: DraggableProp = $NetProp

var _sc: float = 1.0
var _org: Vector2 = Vector2.ZERO
var _fly_time: float = 0.0
var _honey_placed: bool = false
var _fly_stuck: bool = false
var _rock_center: Vector2 = Vector2.ZERO


func _ready() -> void:
	_pond_art.draw.connect(_draw_pond)

	_frog.draggable = false
	_frog.set_texture_path("res://assets/puzzles/animals/frog_happy.png")
	_frog.tapped.connect(_on_frog_tapped)

	_fly.draggable = false
	_fly.show_visual_backdrop = false
	_fly.set_texture_path("res://assets/puzzles/animals/buzz_fly.png")
	_fly.tapped.connect(_on_fly_tapped)

	_honey.set_texture_path("res://assets/puzzles/food_drinks/honey_jar.png")
	_honey.dropped.connect(_on_honey_dropped)
	_honey.tapped.connect(func(_p): notify_wrong("Drag the sticky honey onto the flat rock!"))

	_net.set_texture_path("res://assets/puzzles/tools/bug_net.png")
	_net.dropped.connect(func(_p, _g): notify_wrong("The fly is way faster than your net!"))
	_net.tapped.connect(func(_p): notify_wrong("Too quick for the net! Trap it first."))

	resized.connect(_relayout)
	_relayout()


func _relayout() -> void:
	if size.x < 40.0 or size.y < 40.0:
		return
	var r := PuzzleInteractionController.compute_uniform_stage_rect(size, Vector2(1000.0, 1400.0), 12.0)
	_sc = r.size.x / 1000.0
	_org = r.position

	_rock_center = _org + Vector2(685.0, 745.0) * _sc
	_frog.size = Vector2(310.0, 290.0) * _sc
	_frog.position = _org + Vector2(110.0, 620.0) * _sc

	_fly.size = Vector2(165.0, 150.0) * _sc
	_honey.size = Vector2(220.0, 250.0) * _sc
	_honey.position = _org + Vector2(160.0, 1020.0) * _sc
	_net.size = Vector2(250.0, 250.0) * _sc
	_net.position = _org + Vector2(610.0, 1020.0) * _sc

	if _fly_stuck:
		_fly.position = _rock_center - _fly.size * 0.5
	_pond_art.queue_redraw()


func _process(delta: float) -> void:
	if is_solved or _fly_stuck:
		return
	_fly_time += delta
	var fly_c: Vector2
	if _honey_placed:
		# Fly spirals down directly onto the honey puddle and sticks!
		var t := clampf(_fly_time * 1.4, 0.0, 1.0)
		var orbit := _org + Vector2(520.0 + cos(_fly_time * 4.5) * 180.0, 320.0 + sin(_fly_time * 3.5) * 110.0) * _sc
		fly_c = orbit.lerp(_rock_center, t)
		if t >= 0.99:
			_fly_stuck = true
			AudioManager.play_sfx("pop")
	else:
		fly_c = _org + Vector2(540.0 + cos(_fly_time * 2.8) * 280.0, 310.0 + sin(_fly_time * 4.1) * 115.0) * _sc
	_fly.position = fly_c - _fly.size * 0.5


func _on_honey_dropped(_prop: DraggableProp, global_center: Vector2) -> void:
	if _honey_placed or is_solved:
		return
	var local_c := global_center - global_position
	if local_c.distance_to(_rock_center) < 210.0 * _sc:
		_honey_placed = true
		_fly_time = 0.0
		_honey.visible = false
		AudioManager.play_sfx("pop")
		InteractionFeedback.spawn_burst(self, _rock_center)
		_pond_art.queue_redraw()


func _on_fly_tapped(_prop: DraggableProp) -> void:
	if is_solved or GameManager.is_modal_open():
		return
	if _fly_stuck:
		_catch_fly()
	else:
		_fly_time += 1.6 # Jumps out of the way!
		notify_wrong("Zzzip! Too fast! Make the rock sticky first.")


func _on_frog_tapped(_prop: DraggableProp) -> void:
	if is_solved or GameManager.is_modal_open():
		return
	if _fly_stuck:
		_catch_fly()
	else:
		notify_wrong("The fly won't sit still! Slow it down first.")


func _catch_fly() -> void:
	_fly.visible = false
	AudioManager.play_sfx("pop")
	InteractionFeedback.spawn_burst(self, _rock_center)
	_pond_art.queue_redraw()
	mark_solved()


func _draw_pond() -> void:
	var outline := Color(0.18, 0.09, 0.05)

	# Lilypad beneath frog
	var lp_c := _org + Vector2(265.0, 865.0) * _sc
	var lp := PackedVector2Array()
	for i in range(24):
		var a := float(i) * TAU / 24.0
		lp.append(lp_c + Vector2(cos(a) * 185.0, sin(a) * 60.0) * _sc)
	_pond_art.draw_colored_polygon(lp, Color(0.36, 0.78, 0.36))
	_pond_art.draw_polyline(lp + PackedVector2Array([lp[0]]), outline, 6.0 * _sc, true)

	# Flat Stone target on right
	var rk := PackedVector2Array()
	for i in range(24):
		var a := float(i) * TAU / 24.0
		rk.append(_rock_center + Vector2(cos(a) * 165.0, sin(a) * 72.0) * _sc)
	_pond_art.draw_colored_polygon(rk, Color(0.74, 0.74, 0.76))
	_pond_art.draw_polyline(rk + PackedVector2Array([rk[0]]), outline, 6.0 * _sc, true)

	# Sticky Golden Honey Puddle on rock once smeared!
	if _honey_placed:
		var hp := PackedVector2Array()
		for i in range(22):
			var a := float(i) * TAU / 22.0
			hp.append(_rock_center + Vector2(cos(a) * 118.0, sin(a) * 46.0) * _sc)
		_pond_art.draw_colored_polygon(hp, Color(0.98, 0.74, 0.14))
		_pond_art.draw_polyline(hp + PackedVector2Array([hp[0]]), outline, 5.0 * _sc, true)

	# Cartoon pink frog tongue strike on victory!
	if is_solved:
		var mouth := _frog.position + Vector2(_frog.size.x * 0.78, _frog.size.y * 0.42)
		_pond_art.draw_line(mouth, _rock_center, outline, 22.0 * _sc, true)
		_pond_art.draw_line(mouth, _rock_center, Color(0.96, 0.48, 0.56), 12.0 * _sc, true)
