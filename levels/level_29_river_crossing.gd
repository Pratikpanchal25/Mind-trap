extends BasePuzzle
## Level 29: River Crossing — Ferry Fox, Duck, and Corn safely across without unsafe pairs left alone.

enum Bank { WEST = 0, EAST = 1 }

@onready var _water_art: Control = $WaterArea
@onready var _raft_btn: Button = $RaftBtn
@onready var _fox_btn: Button = $FoxBtn
@onready var _duck_btn: Button = $DuckBtn
@onready var _corn_btn: Button = $CornBtn

var raft_side: int = Bank.WEST
var passenger: String = ""
var locations: Dictionary = {
	"fox": Bank.WEST,
	"duck": Bank.WEST,
	"corn": Bank.WEST,
}

var _west_pos: Dictionary = {}
var _east_pos: Dictionary = {}


func _ready() -> void:
	_water_art.draw.connect(_draw_river)
	resized.connect(func(): _sync_positions(false))
	_raft_btn.pressed.connect(_on_sail_pressed)
	_fox_btn.pressed.connect(_on_item_tapped.bind("fox"))
	_duck_btn.pressed.connect(_on_item_tapped.bind("duck"))
	_corn_btn.pressed.connect(_on_item_tapped.bind("corn"))
	_style_buttons()
	_sync_positions(false)


func _style_buttons() -> void:
	for btn: Button in [_fox_btn, _duck_btn, _corn_btn]:
		MindTrapTheme.apply_cream_button(btn, 38)
		btn.expand_icon = true
		btn.add_theme_constant_override("icon_max_width", 104)
	MindTrapTheme.apply_gold_button(_raft_btn, 40)
	_raft_btn.expand_icon = true
	_raft_btn.add_theme_constant_override("icon_max_width", 100)
	_fox_btn.icon = load("res://assets/puzzles/animals/fox.png")
	_duck_btn.icon = load("res://assets/puzzles/animals/duck.png")
	_corn_btn.icon = load("res://assets/puzzles/food_drinks/corn.png")
	_raft_btn.icon = load("res://assets/puzzles/animals/raft.png")


func _on_item_tapped(item_id: String) -> void:
	if is_solved or GameManager.is_modal_open():
		return
	if passenger == item_id:
		passenger = ""
		AudioManager.play_tap()
		_sync_positions(true)
		return
	if int(locations[item_id]) != raft_side:
		notify_wrong("Sail the raft to that bank first!")
		return
	if not passenger.is_empty():
		notify_wrong("Only one passenger can ride the raft!")
		return
	passenger = item_id
	AudioManager.play_sfx("pop")
	_sync_positions(true)


func _on_sail_pressed() -> void:
	if is_solved or GameManager.is_modal_open():
		return
	var departing_side := raft_side
	var remaining: Array[String] = []
	for k: String in locations.keys():
		if int(locations[k]) == departing_side and k != passenger:
			remaining.append(k)

	if remaining.has("fox") and remaining.has("duck"):
		notify_wrong("Careful! Don't leave the Fox alone with the Duck!")
		return
	if remaining.has("duck") and remaining.has("corn"):
		notify_wrong("Careful! Don't leave the Duck alone with the Corn!")
		return

	raft_side = Bank.EAST if departing_side == Bank.WEST else Bank.WEST
	if not passenger.is_empty():
		locations[passenger] = raft_side
		passenger = ""

	AudioManager.play_sfx("pop")
	_sync_positions(true)

	if int(locations["fox"]) == Bank.EAST and int(locations["duck"]) == Bank.EAST and int(locations["corn"]) == Bank.EAST:
		InteractionFeedback.spawn_burst(self, _raft_btn.position + _raft_btn.size * 0.5)
		mark_solved()


func _get_pool_height() -> float:
	var h := size.y if size.y > 100.0 else 1500.0
	return clampf(h * 0.74, 720.0, 1080.0)


func _get_pool_top() -> float:
	var h := size.y if size.y > 100.0 else 1500.0
	var ph := _get_pool_height()
	return maxf(18.0, (h - ph) * 0.5)


func _sync_positions(animate: bool) -> void:
	var w := size.x if size.x > 100.0 else 1000.0
	var pool_top := _get_pool_top()
	var ph := _get_pool_height()
	var west_x := 28.0
	var east_x := w - 294.0
	_west_pos["fox"] = Vector2(west_x, pool_top + ph * 0.16)
	_west_pos["duck"] = Vector2(west_x, pool_top + ph * 0.45)
	_west_pos["corn"] = Vector2(west_x, pool_top + ph * 0.74)
	_east_pos["fox"] = Vector2(east_x, pool_top + ph * 0.16)
	_east_pos["duck"] = Vector2(east_x, pool_top + ph * 0.45)
	_east_pos["corn"] = Vector2(east_x, pool_top + ph * 0.74)

	var raft_x := 312.0 if raft_side == Bank.WEST else w - 596.0
	var raft_target := Vector2(raft_x, pool_top + ph * 0.48)
	_move_node(_raft_btn, raft_target, animate)

	var map_btns := {"fox": _fox_btn, "duck": _duck_btn, "corn": _corn_btn}
	for k in map_btns.keys():
		var btn: Button = map_btns[k]
		var target: Vector2
		if passenger == k:
			target = raft_target + Vector2(6.0, -172.0)
		else:
			target = _west_pos[k] if int(locations[k]) == Bank.WEST else _east_pos[k]
		_move_node(btn, target, animate)


func _move_node(ctrl: Control, target: Vector2, animate: bool) -> void:
	if animate:
		var tw := create_tween()
		tw.tween_property(ctrl, "position", target, 0.22).set_trans(Tween.TRANS_SINE)
	else:
		ctrl.position = target


func _draw_river() -> void:
	var s := _water_art.size
	var pool_top := _get_pool_top()
	var ph := _get_pool_height()
	var water_sb := StyleBoxFlat.new()
	water_sb.bg_color = Color(0.24, 0.72, 0.92, 0.92)
	water_sb.set_corner_radius_all(36)
	water_sb.border_color = Color(0.14, 0.48, 0.68, 0.90)
	water_sb.set_border_width_all(5)
	_water_art.draw_style_box(water_sb, Rect2(10, pool_top + 10.0, s.x - 20, ph - 20.0))

	var bank_sb := StyleBoxFlat.new()
	bank_sb.bg_color = Color(0.84, 0.92, 0.64)
	bank_sb.set_corner_radius_all(32)
	bank_sb.border_color = Color(0.42, 0.56, 0.26)
	bank_sb.set_border_width_all(4)
	_water_art.draw_style_box(bank_sb, Rect2(12, pool_top, 296, ph))
	_water_art.draw_style_box(bank_sb, Rect2(s.x - 308, pool_top, 296, ph))

	_water_art.draw_string(MindTrapTheme.get_bold_font(), Vector2(34, pool_top + 76.0), "WEST BANK", HORIZONTAL_ALIGNMENT_LEFT, 250, 36, Color(0.22, 0.30, 0.12))
	_water_art.draw_string(MindTrapTheme.get_bold_font(), Vector2(s.x - 294, pool_top + 76.0), "EAST BANK", HORIZONTAL_ALIGNMENT_RIGHT, 250, 36, Color(0.22, 0.30, 0.12))
