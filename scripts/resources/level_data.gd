class_name LevelData
extends Resource
## Resource definition for a single Mind Trap puzzle level (supports custom scenes or data-driven PuzzleDefinition).

enum Difficulty {
	EASY = 1,
	MEDIUM = 2,
	TRICKY = 3,
	GENIUS = 4,
}

@export var level_id: int = 1
@export var title: String = "Untitled Puzzle"
@export_multiline var prompt_text: String = "Solve the puzzle!"
@export var difficulty: Difficulty = Difficulty.EASY
@export_file("*.png", "*.jpg") var background_path: String = "res://assets/art/bg_gameplay_room.png"
@export var env_tint: Color = Color(1, 1, 1, 1)
@export var env_particles: String = "dust" # dust, stars, fireflies, sparkles, leaves, bubbles, notes, none
@export var env_accent: String = "" # optional subtitle/badge mood tag
@export var initial_expression: int = 1 # HeroCharacter.Mood.THINKING
@export var hints: PackedStringArray = PackedStringArray([
	"Look closely at all the items on the table.",
	"Try moving or tapping items in a new way.",
	"Match or use the right items together.",
])
@export_multiline var success_feedback: String = "Nice work! You solved it!"
@export_file("*.tscn") var scene_path: String = ""
@export var puzzle_definition: Resource = null # PuzzleDefinition
@export var reward_coins: int = 25
@export var par_time_seconds: float = 30.0
@export var chapter_name: String = "Chapter 1: Cozy Morning"
@export var is_test_level: bool = false


func get_hint_for_tier(tier: int) -> String:
	if hints.is_empty():
		return "Look closely at everything on screen."
	var idx := clampi(tier - 1, 0, hints.size() - 1)
	return hints[idx]


func get_difficulty_label() -> String:
	match difficulty:
		Difficulty.EASY:
			return "Easy"
		Difficulty.MEDIUM:
			return "Medium"
		Difficulty.TRICKY:
			return "Hard"
		Difficulty.GENIUS:
			return "Expert"
	return "Easy"
