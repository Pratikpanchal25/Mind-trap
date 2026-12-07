extends Node
## Central catalog and session controller for Riddle Challenge and Optional Chapter Special Challenges.

const RIDDLE_CATALOG_PATH := "res://resources/riddles/riddle_catalog.json"

var riddles: Array[RiddleData] = []

# Active Riddle Challenge filter/session
var active_riddle_category: String = "" # empty = All
var active_riddle_difficulty: int = -1 # -1 = All
var active_riddle_queue: Array[RiddleData] = []
var active_riddle_index: int = 0
var active_riddle_return_scene: String = ""

# Optional Special Chapter Challenges integrated at milestones (levels 10 and 30)
const CHAPTER_SPECIALS := {
	10: {"kind": "riddle", "id": "r_spec_01", "label": "Chapter 1 Bonus Riddle"},
	30: {"kind": "riddle", "id": "r_spec_02", "label": "Chapter 3 Bonus Riddle"},
}


func _ready() -> void:
	load_catalogs()


func load_catalogs() -> void:
	riddles.clear()

	if FileAccess.file_exists(RIDDLE_CATALOG_PATH):
		var raw_r := FileAccess.get_file_as_string(RIDDLE_CATALOG_PATH)
		var parsed_r: Variant = JSON.parse_string(raw_r)
		if typeof(parsed_r) == TYPE_ARRAY:
			for item: Variant in parsed_r:
				if typeof(item) == TYPE_DICTIONARY:
					riddles.append(RiddleData.from_dict(item as Dictionary))


func get_riddles_filtered(category: String = "", difficulty: int = -1, include_specials: bool = false) -> Array[RiddleData]:
	var out: Array[RiddleData] = []
	for r in riddles:
		if not include_specials and r.is_special_bonus:
			continue
		if not category.is_empty() and r.category != category:
			continue
		if difficulty >= 0 and int(r.difficulty) != difficulty:
			continue
		out.append(r)
	return out


func get_riddle_category_stats(category: String, difficulty: int = -1) -> Dictionary:
	var list := get_riddles_filtered(category, difficulty)
	var solved := 0
	for r in list:
		if SaveManager.is_riddle_solved(r.riddle_id):
			solved += 1
	return {"total": list.size(), "solved": solved}


func start_riddle_session(category: String = "", difficulty: int = -1, start_idx: int = 0) -> void:
	active_riddle_category = category
	active_riddle_difficulty = difficulty
	active_riddle_queue = get_riddles_filtered(category, difficulty)
	if active_riddle_queue.is_empty():
		active_riddle_queue = get_riddles_filtered(category, -1)
	active_riddle_index = clampi(start_idx, 0, maxi(0, active_riddle_queue.size() - 1))
	active_riddle_return_scene = GameManager.SCENE_RIDDLE_HUB
	GameManager.go_to_riddle_screen()


func get_current_riddle() -> RiddleData:
	if active_riddle_queue.is_empty():
		return null
	return active_riddle_queue[clampi(active_riddle_index, 0, active_riddle_queue.size() - 1)]


func get_special_challenge_after_level(level_id: int) -> Dictionary:
	if CHAPTER_SPECIALS.has(level_id):
		return CHAPTER_SPECIALS[level_id] as Dictionary
	return {}


func start_special_challenge(level_id: int, return_scene: String = "") -> void:
	var spec := get_special_challenge_after_level(level_id)
	if spec.is_empty():
		return
	var ret := return_scene if not return_scene.is_empty() else GameManager.SCENE_LEVEL_SELECT
	var kind := str(spec["kind"])
	var cid := str(spec["id"])
	if kind == "riddle":
		for r in riddles:
			if r.riddle_id == cid:
				active_riddle_category = r.category
				active_riddle_difficulty = int(r.difficulty)
				active_riddle_queue.assign([r])
				active_riddle_index = 0
				active_riddle_return_scene = ret
				GameManager.go_to_riddle_screen()
				return


func complete_riddle(riddle: RiddleData, was_revealed: bool, elapsed: float) -> Dictionary:
	if riddle == null:
		return {"coins": 0, "first_claim": false}
	var already_claimed := SaveManager.is_riddle_claimed(riddle.riddle_id)
	var earned := 0
	if not was_revealed and not already_claimed:
		earned = riddle.reward_coins
		SaveManager.add_coins(earned)
	if riddle.is_special_bonus and not was_revealed:
		SaveManager.mark_special_completed(riddle.riddle_id)
	SaveManager.mark_riddle_completed(riddle.riddle_id, was_revealed, elapsed)
	return {"coins": earned, "first_claim": (not was_revealed and not already_claimed)}
