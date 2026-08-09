extends Node

# Active session configuration
var current_clef: String = "G" # "G" or "F"
var current_difficulty: String = "Single" # "Single" or "Chords"

var current_question_index: int = 0
var score: int = 0
var history: Array = []

# Map staff position to note letter for G (Treble) clef
# Center line (Position 0) of G clef is B4
func get_g_clef_letter(pos: int) -> String:
	var letters = ["B", "C", "D", "E", "F", "G", "A"]
	var idx = pos % 7
	if idx < 0:
		idx += 7
	return letters[idx]

# Map staff position to note letter for F (Bass) clef
# Center line (Position 0) of F clef is D3
func get_f_clef_letter(pos: int) -> String:
	var letters = ["D", "E", "F", "G", "A", "B", "C"]
	var idx = pos % 7
	if idx < 0:
		idx += 7
	return letters[idx]

# General helper to get note letter from position
func get_note_letter(clef: String, pos: int) -> String:
	if clef == "G":
		return get_g_clef_letter(pos)
	else:
		return get_f_clef_letter(pos)

# Start a new game session
func start_new_game(clef: String, difficulty: String) -> void:
	current_clef = clef
	current_difficulty = difficulty
	current_question_index = 0
	score = 0
	history.clear()

	# Generate unique pool of questions
	var possible_questions = []
	var min_pos = -6
	var max_pos = 5 if clef == "G" else 6

	for pos in range(min_pos, max_pos + 1):
		for acc in ["none", "sharp", "flat"]:
			possible_questions.append({"position": pos, "accidental": acc})

	# Shuffle to randomize
	randomize() # Seed the random number generator
	possible_questions.shuffle()

	# We take 10 unique questions
	for i in range(10):
		var q = possible_questions[i]
		var base_letter = get_note_letter(clef, q.position)
		var correct_ans = base_letter
		if q.accidental == "sharp":
			correct_ans = "#" + base_letter
		elif q.accidental == "flat":
			correct_ans = "b" + base_letter

		history.append({
			"clef": clef,
			"position": q.position,
			"accidental": q.accidental,
			"correct_answer": correct_ans,
			"user_answer": "",
			"is_correct": false
		})

# Normalize answers to support both '#C' and 'C#', 'bC' and 'Cb', and case-insensitivity
func normalize_answer(ans: String) -> String:
	var clean = ans.strip_edges().to_upper()
	if clean.length() == 0:
		return ""

	var is_sharp = false
	var is_flat = false
	var letter = ""

	if clean.begins_with("#"):
		is_sharp = true
		letter = clean.substr(1)
	elif clean.ends_with("#"):
		is_sharp = true
		letter = clean.substr(0, clean.length() - 1)
	elif clean.begins_with("B") and clean.length() > 1:
		# Could be flat note like "bC", "bB"
		is_flat = true
		letter = clean.substr(1)
	elif clean.ends_with("B") and clean.length() > 1:
		# Could be flat note like "Cb", "Bb"
		is_flat = true
		letter = clean.substr(0, clean.length() - 1)
	else:
		letter = clean

	letter = letter.strip_edges()
	if not letter in ["A", "B", "C", "D", "E", "F", "G"]:
		# Fallback to uppercase trimmed string if we can't parse it
		return clean

	if is_sharp:
		return "#" + letter
	elif is_flat:
		return "b" + letter
	else:
		return letter

# Submit answer for current question
func submit_answer(ans: String) -> Dictionary:
	var q = history[current_question_index]
	var norm_user = normalize_answer(ans)
	var norm_correct = normalize_answer(q.correct_answer)

	var is_correct = (norm_user == norm_correct)
	q.user_answer = ans
	q.is_correct = is_correct

	if is_correct:
		score += 1

	return {
		"is_correct": is_correct,
		"correct_answer": q.correct_answer,
		"user_answer": ans
	}

# Advance to next question
func advance() -> bool:
	current_question_index += 1
	return current_question_index < 10

# Get current question
func get_current_question() -> Dictionary:
	if current_question_index >= 0 and current_question_index < history.size():
		return history[current_question_index]
	return {}
