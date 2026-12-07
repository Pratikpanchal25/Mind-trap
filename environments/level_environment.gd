class_name LevelEnvironment
extends Control
## Atmospheric ambient particle and lighting overlay tailored per puzzle level.

var particle_mode: String = "dust"
var mood_tint: Color = Color(1, 1, 1, 1)
var _motes: Array[Dictionary] = []
var _time: float = 0.0


func configure(mode: String, tint: Color) -> void:
	particle_mode = mode
	mood_tint = tint
	_init_motes()
	queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_init_motes()


func _init_motes() -> void:
	_motes.clear()
	if particle_mode == "none":
		return
	var count := 18
	for i in range(count):
		_motes.append({
			"x": randf(),
			"y": randf() * 0.65,
			"r": randf_range(3.0, 7.5),
			"spd": randf_range(0.015, 0.045),
			"phase": randf() * TAU,
		})


func _process(delta: float) -> void:
	if particle_mode == "none":
		return
	_time += delta
	for m in _motes:
		if particle_mode in ["leaves", "notes"]:
			m["y"] = fmod(float(m["y"]) + float(m["spd"]) * delta, 0.72)
		elif particle_mode in ["bubbles", "fireflies", "dust"]:
			m["y"] = float(m["y"]) - float(m["spd"]) * 0.5 * delta
			if float(m["y"]) < 0.02:
				m["y"] = 0.68
	queue_redraw()


func _draw() -> void:
	if mood_tint != Color(1, 1, 1, 1):
		draw_rect(Rect2(Vector2.ZERO, size), Color(mood_tint.r, mood_tint.g, mood_tint.b, 0.08))

	if particle_mode == "none" or size.x <= 0:
		return

	for m in _motes:
		var px := float(m["x"]) * size.x + sin(_time * 1.4 + float(m["phase"])) * 16.0
		var py := float(m["y"]) * size.y
		var r := float(m["r"])
		var pulse := 0.30 + 0.30 * sin(_time * 2.5 + float(m["phase"]))

		match particle_mode:
			"stars", "sparkles":
				var col := Color(1.0, 0.94, 0.65, pulse * 0.8)
				draw_circle(Vector2(px, py), r * 0.7, col)
				draw_line(Vector2(px - r * 1.6, py), Vector2(px + r * 1.6, py), col, 2.0)
				draw_line(Vector2(px, py - r * 1.6), Vector2(px, py + r * 1.6), col, 2.0)
			"fireflies":
				draw_circle(Vector2(px, py), r * 1.8, Color(0.75, 1.0, 0.35, pulse * 0.25))
				draw_circle(Vector2(px, py), r * 0.75, Color(0.92, 1.0, 0.55, pulse * 0.9))
			"leaves":
				draw_circle(Vector2(px, py), r, Color(0.45, 0.82, 0.36, 0.55))
			"bubbles":
				draw_arc(Vector2(px, py), r * 1.2, 0, TAU, 14, Color(0.85, 0.96, 1.0, 0.45), 2.0)
			"notes":
				draw_circle(Vector2(px, py), r * 0.9, Color(0.98, 0.85, 0.52, pulse * 0.55))
			"breeze":
				draw_line(Vector2(px, py), Vector2(px + r * 6.0, py - 4.0), Color(0.92, 0.98, 1.0, pulse * 0.32), 2.5)
			_:
				draw_circle(Vector2(px, py), r * 0.7, Color(1.0, 0.95, 0.75, pulse * 0.38))
