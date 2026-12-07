extends Node
## Manages Mind Trap's 50-level catalog, active level selection, completion, and progression.

const HINT_COIN_COST := 50
const SKIP_COIN_COST := 100
const TOTAL_LEVELS := 30

var active_level_id: int = 1
var _levels: Array[LevelData] = []


func _ready() -> void:
	_register_levels()


func _register_levels() -> void:
	_levels.clear()
	for i in range(1, TOTAL_LEVELS + 1):
		var path := "res://resources/levels/level_%02d.tres" % i
		if ResourceLoader.exists(path):
			var data := load(path) as LevelData
			if data != null:
				_levels.append(data)
			else:
				push_error("LevelManager: Failed to cast %s as LevelData." % path)
		else:
			push_error("LevelManager: Missing level resource %s" % path)


func get_all_levels() -> Array[LevelData]:
	return _levels


func get_level_data(level_id: int) -> LevelData:
	for lvl in _levels:
		if lvl.level_id == level_id:
			return lvl
	return null


func get_active_level() -> LevelData:
	return get_level_data(active_level_id)


func has_playable_scene(level_id: int) -> bool:
	var data := get_level_data(level_id)
	if data == null:
		return false
	if data.puzzle_definition != null:
		return true
	return not data.scene_path.is_empty() and ResourceLoader.exists(data.scene_path)


func start_level(level_id: int) -> void:
	active_level_id = clampi(level_id, 1, maxi(1, _levels.size()))
	SaveManager.current_level = active_level_id
	SaveManager.save_game()
	GameManager.go_to_gameplay()


func start_next_playable_or_current() -> void:
	var target := clampi(SaveManager.current_level, 1, maxi(1, _levels.size()))
	if not has_playable_scene(target):
		target = 1
	start_level(target)


func complete_active_level(elapsed_seconds: float) -> Dictionary:
	var data := get_active_level()
	var stars := 3
	var reward := 25
	var feedback := "Nice work! You solved it!"
	if data != null:
		reward = data.reward_coins
		feedback = data.success_feedback
		if elapsed_seconds > data.par_time_seconds * 2.0:
			stars = 1
		elif elapsed_seconds > data.par_time_seconds:
			stars = 2

	var first_clear := not SaveManager.is_level_completed(active_level_id)
	var earned_coins := reward if first_clear else maxi(5, int(reward * 0.25))
	SaveManager.mark_level_completed(active_level_id, stars, elapsed_seconds)
	SaveManager.add_coins(earned_coins)

	return {
		"stars": stars,
		"coins": earned_coins,
		"feedback": feedback,
		"has_next": has_playable_scene(active_level_id + 1),
		"next_level_id": active_level_id + 1,
	}


func get_total_level_count() -> int:
	return _levels.size()
