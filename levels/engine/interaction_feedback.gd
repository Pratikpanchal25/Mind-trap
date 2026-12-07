class_name InteractionFeedback
extends Control
## Lightweight self-cleaning ripple and sparkle burst spawned on successful puzzle interactions.

var _mode: String = "burst"
var _color: Color = Color(1.0, 0.86, 0.28)
var _elapsed: float = 0.0
var _duration: float = 0.45
var _sparks: Array[Dictionary] = []


static func spawn_burst(parent: Control, local_pos: Vector2, color: Color = Color(1.0, 0.86, 0.28)) -> void:
	if parent == null:
		return
	var fx := InteractionFeedback.new()
	fx._mode = "burst"
	fx._color = color
	fx._duration = 0.48
	fx.position = local_pos - Vector2(90, 90)
	fx.size = Vector2(180, 180)
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.z_index = 120
	parent.add_child(fx)


static func spawn_tap_ripple(parent: Control, local_pos: Vector2, color: Color = Color(1.0, 0.96, 0.78)) -> void:
	if parent == null:
		return
	var fx := InteractionFeedback.new()
	fx._mode = "ripple"
	fx._color = color
	fx._duration = 0.28
	fx.position = local_pos - Vector2(70, 70)
	fx.size = Vector2(140, 140)
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.z_index = 110
	parent.add_child(fx)


func _ready() -> void:
	if _mode == "burst":
		for i in range(8):
			var ang: float = float(i) * TAU / 8.0
			_sparks.append({
				"dir": Vector2(cos(ang), sin(ang)),
				"speed": randf_range(95.0, 145.0),
				"r": randf_range(5.0, 8.5),
			})


func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= _duration:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var t := clampf(_elapsed / _duration, 0.0, 1.0)
	var c := size * 0.5
	var alpha := 1.0 - t

	var ring_r := lerpf(16.0, size.x * 0.44, t)
	var ring_col := Color(_color.r, _color.g, _color.b, alpha * 0.85)
	draw_arc(c, ring_r, 0.0, TAU, 28, ring_col, lerpf(6.0, 2.0, t), true)

	if _mode == "burst":
		for sp in _sparks:
			var dir: Vector2 = sp["dir"]
			var pos := c + dir * float(sp["speed"]) * _elapsed
			var col := Color(_color.r, _color.g, _color.b, alpha)
			draw_circle(pos, float(sp["r"]) * (1.0 - t * 0.4), col)
