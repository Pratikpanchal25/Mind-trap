extends Node
## Persistent save/load manager for player progress, currency, and settings.

const SAVE_PATH := "user://mind_trap_save.json"
const DEFAULT_COINS := 350
const DEFAULT_HINTS := 3

signal coins_changed(new_amount: int)
signal hints_changed(new_amount: int)
signal progress_updated()
signal settings_changed()

var coins: int = DEFAULT_COINS
var hints: int = DEFAULT_HINTS
var current_level: int = 1
var unlocked_level: int = 1
var completed_levels: Dictionary = {} # String(level_id) -> {"stars": int, "best_time": float}
var completed_riddles: Dictionary = {} # String(riddle_id) -> {"solved": bool, "revealed": bool, "best_time": float}
var completed_specials: Array = [] # Array[String] of completed chapter special challenge IDs

var settings: Dictionary = {
	"sfx_enabled": true,
	"music_enabled": true,
	"haptics_enabled": true,
	"sfx_volume": 0.85,
	"music_volume": 0.65,
}


func _ready() -> void:
	load_game()


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		save_game()
		return

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("SaveManager: Could not open save file, using defaults.")
		return

	var raw_text := file.get_as_text()
	file.close()

	var parsed: Variant = JSON.parse_string(raw_text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("SaveManager: Corrupted save JSON, resetting to defaults.")
		save_game()
		return

	var data: Dictionary = parsed
	coins = int(data.get("coins", DEFAULT_COINS))
	hints = int(data.get("hints", DEFAULT_HINTS))
	current_level = maxi(1, int(data.get("current_level", 1)))
	unlocked_level = maxi(1, int(data.get("unlocked_level", 1)))

	var saved_completed: Variant = data.get("completed_levels", {})
	if typeof(saved_completed) == TYPE_DICTIONARY:
		completed_levels = saved_completed

	var saved_riddles: Variant = data.get("completed_riddles", {})
	if typeof(saved_riddles) == TYPE_DICTIONARY:
		completed_riddles = saved_riddles

	var saved_spec: Variant = data.get("completed_specials", [])
	if typeof(saved_spec) == TYPE_ARRAY:
		completed_specials = saved_spec

	var saved_settings: Variant = data.get("settings", {})
	if typeof(saved_settings) == TYPE_DICTIONARY:
		for key in settings.keys():
			if saved_settings.has(key):
				settings[key] = saved_settings[key]


func save_game() -> void:
	var payload := {
		"version": 2,
		"coins": coins,
		"hints": hints,
		"current_level": current_level,
		"unlocked_level": unlocked_level,
		"completed_levels": completed_levels,
		"completed_riddles": completed_riddles,
		"completed_specials": completed_specials,
		"settings": settings,
	}

	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: Failed to write save file.")
		return

	file.store_string(JSON.stringify(payload, "\t"))
	file.close()


func set_coins(amount: int) -> void:
	coins = maxi(0, amount)
	coins_changed.emit(coins)
	save_game()


func add_coins(delta: int) -> void:
	set_coins(coins + delta)


func spend_coins(amount: int) -> bool:
	if coins < amount:
		return false
	set_coins(coins - amount)
	return true


func set_hints(amount: int) -> void:
	hints = maxi(0, amount)
	hints_changed.emit(hints)
	save_game()


func add_hints(delta: int) -> void:
	set_hints(hints + delta)


func consume_hint() -> bool:
	if hints <= 0:
		return false
	set_hints(hints - 1)
	return true


func is_level_unlocked(level_id: int) -> bool:
	return level_id <= unlocked_level


func is_level_completed(level_id: int) -> bool:
	return completed_levels.has(str(level_id))


func get_level_stars(level_id: int) -> int:
	var key := str(level_id)
	if not completed_levels.has(key):
		return 0
	return int(completed_levels[key].get("stars", 0))


func mark_level_completed(level_id: int, stars: int, elapsed_time: float) -> void:
	var key := str(level_id)
	var prev_stars := get_level_stars(level_id)
	var prev_best := 999999.0
	if completed_levels.has(key):
		prev_best = float(completed_levels[key].get("best_time", 999999.0))

	completed_levels[key] = {
		"stars": maxi(prev_stars, clampi(stars, 1, 3)),
		"best_time": minf(prev_best, elapsed_time),
	}

	if level_id >= unlocked_level:
		unlocked_level = level_id + 1

	current_level = unlocked_level
	progress_updated.emit()
	save_game()


func get_total_stars() -> int:
	var total := 0
	for key in completed_levels.keys():
		total += int(completed_levels[key].get("stars", 0))
	return total


func set_setting(key: String, value: Variant) -> void:
	settings[key] = value
	settings_changed.emit()
	save_game()


func get_setting(key: String, default_val: Variant = null) -> Variant:
	return settings.get(key, default_val)


func is_riddle_solved(riddle_id: String) -> bool:
	if not completed_riddles.has(riddle_id):
		return false
	return bool((completed_riddles[riddle_id] as Dictionary).get("solved", false))


func is_riddle_claimed(riddle_id: String) -> bool:
	return completed_riddles.has(riddle_id)


func mark_riddle_completed(riddle_id: String, was_revealed: bool, elapsed_time: float = 0.0) -> void:
	var prev_solved := is_riddle_solved(riddle_id)
	completed_riddles[riddle_id] = {
		"solved": prev_solved or (not was_revealed),
		"revealed": was_revealed and not prev_solved,
		"best_time": elapsed_time,
	}
	progress_updated.emit()
	save_game()


func get_solved_riddle_count() -> int:
	var cnt := 0
	for k in completed_riddles.keys():
		if bool((completed_riddles[k] as Dictionary).get("solved", false)):
			cnt += 1
	return cnt


func is_special_completed(special_id: String) -> bool:
	return completed_specials.has(special_id)


func mark_special_completed(special_id: String) -> void:
	if not completed_specials.has(special_id):
		completed_specials.append(special_id)
		progress_updated.emit()
		save_game()


func reset_progress() -> void:
	coins = DEFAULT_COINS
	hints = DEFAULT_HINTS
	current_level = 1
	unlocked_level = 1
	completed_levels.clear()
	completed_riddles.clear()
	completed_specials.clear()
	coins_changed.emit(coins)
	hints_changed.emit(hints)
	progress_updated.emit()
	save_game()
