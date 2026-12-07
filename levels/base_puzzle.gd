class_name BasePuzzle
extends Control
## Base class for all interactive lateral-thinking puzzle scenes in Mind Trap.

signal puzzle_solved()
signal wrong_attempt(feedback: String)
signal character_reaction(expression: int, with_bubble: bool, with_bulb: bool)

var is_solved: bool = false


func mark_solved() -> void:
	if is_solved:
		return
	is_solved = true
	AudioManager.play_win()
	puzzle_solved.emit()


func notify_wrong(feedback: String = "") -> void:
	if is_solved:
		return
	AudioManager.play_error()
	wrong_attempt.emit(feedback)
