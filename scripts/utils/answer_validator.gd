class_name AnswerValidator
extends RefCounted
## Normalizes free-text riddle answers (articles, punctuation, conversational prefixes, aliases).

const FILLER_PREFIXES: PackedStringArray = [
	"the answer is ",
	"answer is ",
	"answer ",
	"it is ",
	"its ",
	"that is ",
	"thats ",
	"i think ",
	"maybe ",
	"probably ",
	"because ",
	"there is ",
	"there are ",
	"you have ",
]

const ARTICLES: PackedStringArray = ["a ", "an ", "the ", "one ", "some "]

const NUMBER_WORDS := {
	"zero": "0", "one": "1", "two": "2", "three": "3", "four": "4",
	"five": "5", "six": "6", "seven": "7", "eight": "8", "nine": "9",
	"ten": "10", "eleven": "11", "twelve": "12", "thirteen": "13",
	"fourteen": "14", "fifteen": "15", "sixteen": "16", "seventeen": "17",
	"eighteen": "18", "nineteen": "19", "twenty": "20", "thirty": "30",
	"forty": "40", "fifty": "50", "hundred": "100",
}


static func normalize_riddle_text(raw: String) -> String:
	var s := raw.to_lower().strip_edges()
	if s.is_empty():
		return ""

	# Strip apostrophes first so "it's" becomes "its", "don't" -> "dont"
	s = s.replace("'", "").replace("’", "").replace("\"", "")

	# Replace common punctuation with spaces
	for ch in [".", ",", "?", "!", ":", ";", "-", "_", "(", ")", "[", "]"]:
		s = s.replace(ch, " ")

	# Collapse spaces
	while s.contains("  "):
		s = s.replace("  ", " ")
	s = s.strip_edges()

	# Strip leading conversational prefixes iteratively
	var changed := true
	while changed:
		changed = false
		for pref in FILLER_PREFIXES:
			if s.begins_with(pref):
				s = s.substr(pref.length()).strip_edges()
				changed = true
				break
		for art in ARTICLES:
			if s.begins_with(art):
				s = s.substr(art.length()).strip_edges()
				changed = true
				break

	# Normalize small number words token-by-token
	var words := s.split(" ", false)
	var normalized_tokens := PackedStringArray()
	for w in words:
		if NUMBER_WORDS.has(w):
			normalized_tokens.append(str(NUMBER_WORDS[w]))
		else:
			normalized_tokens.append(w)
	return " ".join(normalized_tokens).strip_edges()


static func _basic_singular(token: String) -> String:
	if token.length() > 4 and token.ends_with("ies"):
		return token.substr(0, token.length() - 3) + "y"
	if token.length() > 3 and token.ends_with("es") and not token.ends_with("ses"):
		return token.substr(0, token.length() - 2)
	if token.length() > 3 and token.ends_with("s") and not token.ends_with("ss"):
		return token.substr(0, token.length() - 1)
	return token


static func validate_riddle_answer(user_raw: String, riddle: RiddleData) -> Dictionary:
	var norm := normalize_riddle_text(user_raw)
	if norm.is_empty() or riddle == null:
		return {"matched": false, "normalized": norm}

	var candidates: PackedStringArray = PackedStringArray()
	candidates.append(riddle.correct_answer)
	for a in riddle.accepted_answers:
		candidates.append(a)
	for al in riddle.answer_aliases:
		candidates.append(al)

	var norm_sing := _basic_singular(norm)
	for cand in candidates:
		var c_norm := normalize_riddle_text(cand)
		if c_norm.is_empty():
			continue
		if norm == c_norm or norm_sing == _basic_singular(c_norm):
			return {"matched": true, "normalized": norm}

	return {"matched": false, "normalized": norm}
