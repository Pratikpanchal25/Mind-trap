class_name RiddleData
extends Resource
## Data model for an original Mind Trap riddle with alias validation, 3 progressive hints, and reasoning explanation.

enum RiddleTier {
	HARD = 0,
	EXPERT = 1,
	INSANE = 2,
	MASTER = 3,
}

const CATEGORIES: PackedStringArray = [
	"Lateral Thinking",
	"Logical Deduction",
	"Mystery Riddles",
	"Pattern & Sequence",
	"Trick Questions",
	"Impossible Situations",
	"Mathematical Reasoning",
	"Hidden Assumptions",
]

@export var riddle_id: String = ""
@export var title: String = ""
@export var category: String = "Lateral Thinking"
@export var difficulty: RiddleTier = RiddleTier.HARD
@export_multiline var question: String = ""
@export var correct_answer: String = ""
@export var accepted_answers: PackedStringArray = PackedStringArray()
@export var answer_aliases: PackedStringArray = PackedStringArray()
@export var hints: PackedStringArray = PackedStringArray()
@export_multiline var explanation: String = ""
@export_multiline var missed_clue: String = ""
@export var reward_coins: int = 35
@export var time_limit_seconds: float = 0.0
@export var is_special_bonus: bool = false


func get_difficulty_label() -> String:
	match difficulty:
		RiddleTier.HARD:
			return "Hard"
		RiddleTier.EXPERT:
			return "Expert"
		RiddleTier.INSANE:
			return "Insane"
		RiddleTier.MASTER:
			return "Master"
	return "Hard"


static func from_dict(d: Dictionary) -> RiddleData:
	var r := RiddleData.new()
	r.riddle_id = str(d.get("id", ""))
	r.title = str(d.get("title", "Riddle"))
	r.category = str(d.get("category", "Lateral Thinking"))
	r.difficulty = clampi(int(d.get("difficulty", 0)), 0, 3) as RiddleTier
	r.question = str(d.get("question", ""))
	r.correct_answer = str(d.get("correct_answer", ""))
	var acc := PackedStringArray()
	for a: Variant in d.get("accepted_answers", []):
		acc.append(str(a))
	r.accepted_answers = acc
	var ali := PackedStringArray()
	for a2: Variant in d.get("answer_aliases", []):
		ali.append(str(a2))
	r.answer_aliases = ali
	var h := PackedStringArray()
	for hv: Variant in d.get("hints", []):
		h.append(str(hv))
	r.hints = h
	r.explanation = str(d.get("explanation", ""))
	r.missed_clue = str(d.get("missed_clue", ""))
	r.reward_coins = int(d.get("reward_coins", 35))
	r.time_limit_seconds = float(d.get("time_limit_seconds", 0.0))
	r.is_special_bonus = bool(d.get("is_special_bonus", false))
	return r
