extends Node

# Active session configuration
var current_clef: String = "G" # "G" or "F"
var current_difficulty: String = "Single" # "Single" or "Chords"
var current_scale: String = "C" # selected major scale (e.g. C, G, D, #F, bB)

var current_question_index: int = 0
var score: int = 0
var history: Array = []

# Major scale configurations (Root and degrees 1-7)
var scales_data: Dictionary = {
	"C":  ["C", "D", "E", "F", "G", "A", "B"],
	"G":  ["G", "A", "B", "C", "D", "E", "#F"],
	"D":  ["D", "E", "#F", "G", "A", "B", "#C"],
	"A":  ["A", "B", "#C", "D", "E", "#F", "#G"],
	"E":  ["E", "#F", "#G", "A", "B", "#C", "#D"],
	"B":  ["B", "#C", "#D", "E", "#F", "#G", "#A"],
	"#F": ["#F", "#G", "#A", "B", "#C", "#D", "#E"],
	"#C": ["#C", "#D", "#E", "#F", "#G", "#A", "#B"],
	"F":  ["F", "G", "A", "bB", "C", "D", "E"],
	"bB": ["bB", "C", "D", "bE", "F", "G", "A"],
	"bE": ["bE", "F", "G", "bA", "bB", "C", "D"],
	"bA": ["bA", "bB", "C", "bD", "bE", "F", "G"],
	"bD": ["bD", "bE", "F", "bG", "bA", "bB", "C"],
	"bG": ["bG", "bA", "bB", "bC", "bD", "bE", "F"],
	"bC": ["bC", "bD", "bE", "bF", "bG", "bA", "bB"]
}

# Map staff position to note letter for G (Treble) clef
# Center line (Position 0) is B4
func get_g_clef_letter(pos: int) -> String:
	var letters = ["B", "C", "D", "E", "F", "G", "A"]
	var idx = pos % 7
	if idx < 0:
		idx += 7
	return letters[idx]

# Map staff position to note letter for F (Bass) clef
# Center line (Position 0) is D3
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

# Find the scale degree note for a natural letter in the current scale
func get_scale_accidental_for_letter(letter: String) -> String:
	var scale_notes = scales_data.get(current_scale, scales_data["C"])
	for sn in scale_notes:
		# Check if the scale note starts with accidental # or b
		if sn.begins_with("#") and sn.substr(1) == letter:
			return "sharp"
		elif sn.begins_with("b") and sn.substr(1) == letter:
			return "flat"
		elif sn == letter:
			return "none"
	return "none"

# Resolve full note name (with accidental) for a given staff position in the active scale
func get_scale_note_at_position(clef: String, pos: int) -> String:
	var natural_letter = get_note_letter(clef, pos)
	var acc = get_scale_accidental_for_letter(natural_letter)
	if acc == "sharp":
		return "#" + natural_letter
	elif acc == "flat":
		return "b" + natural_letter
	return natural_letter

# Resolve chord quality and name for diatonic triad starting on a scale note index
func resolve_chord_name(root_note: String, scale_degree_idx: int) -> String:
	# scale_degree_idx is 0 to 6
	# Diatonic triad qualities in major scale:
	# 1: Major, 2: Minor, 3: Minor, 4: Major, 5: Major, 6: Minor, 7: Diminished
	var qualities = ["Major", "Minor", "Minor", "Major", "Major", "Minor", "Diminished"]
	var quality = qualities[scale_degree_idx]
	return "%s %s" % [root_note, quality]

# Normalize answers (e.g. '#C' and 'C#', 'bC' and 'Cb', case-insensitive)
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
		is_flat = true
		letter = clean.substr(1)
	elif clean.ends_with("B") and clean.length() > 1:
		is_flat = true
		letter = clean.substr(0, clean.length() - 1)
	else:
		letter = clean

	letter = letter.strip_edges()
	if not letter in ["A", "B", "C", "D", "E", "F", "G"]:
		return clean

	if is_sharp:
		return "#" + letter
	elif is_flat:
		return "b" + letter
	else:
		return letter

# Parse user input chord string to a list of sorted, normalized tokens
func parse_chord_tokens(ans: String) -> Array:
	var regex = RegEx.new()
	regex.compile("[\\s,\\/\\;\\-]+")
	var tokens = []
	for token in regex.split(ans):
		var clean = token.strip_edges()
		if clean != "":
			tokens.append(normalize_answer(clean))
	tokens.sort()
	return tokens

# Start a new game session
func start_new_game(clef: String, difficulty: String) -> void:
	current_clef = clef
	current_difficulty = difficulty
	current_question_index = 0
	score = 0
	history.clear()

	randomize()

	if current_difficulty == "Single":
		# Generate 10 single note questions
		# We can select random positions from -6 to 5 (G) or -6 to 6 (F)
		var min_pos = -6
		var max_pos = 5 if clef == "G" else 6

		var positions_pool = []
		for p in range(min_pos, max_pos + 1):
			positions_pool.append(p)

		positions_pool.shuffle()

		# Generate 10 questions
		for i in range(10):
			var pos = positions_pool[i % positions_pool.size()]
			var full_note = get_scale_note_at_position(clef, pos)
			var acc = "none"
			if full_note.begins_with("#"):
				acc = "sharp"
			elif full_note.begins_with("b"):
				acc = "flat"

			history.append({
				"clef": clef,
				"position": pos,
				"accidental": acc,
				"correct_answer": full_note,
				"user_answer": "",
				"is_correct": false,
				"chord_notes": [], # empty for single notes
				"chord_name": ""
			})
	else:
		# Chord mode
		# Generate 10 diatonic triads
		# A triad is pos, pos+2, pos+4. To fit on staff (max 6), pos must range from -6 to 2.
		var positions_pool = []
		for p in range(-6, 3):
			positions_pool.append(p)

		positions_pool.shuffle()

		for i in range(10):
			var root_pos = positions_pool[i % positions_pool.size()]

			# Generate 3 chord notes
			var note1 = get_scale_note_at_position(clef, root_pos)
			var note2 = get_scale_note_at_position(clef, root_pos + 2)
			var note3 = get_scale_note_at_position(clef, root_pos + 4)

			var c_notes = [
				{"position": root_pos, "accidental": "sharp" if note1.begins_with("#") else ("flat" if note1.begins_with("b") else "none")},
				{"position": root_pos + 2, "accidental": "sharp" if note2.begins_with("#") else ("flat" if note2.begins_with("b") else "none")},
				{"position": root_pos + 4, "accidental": "sharp" if note3.begins_with("#") else ("flat" if note3.begins_with("b") else "none")}
			]

			# Resolve chord true name:
			# Find scale degree index of root note letter
			var root_letter = get_note_letter(clef, root_pos)
			var full_root = get_scale_note_at_position(clef, root_pos)
			var scale_notes = scales_data.get(current_scale, scales_data["C"])
			var degree_idx = 0
			for s_idx in range(scale_notes.size()):
				if scale_notes[s_idx] == full_root:
					degree_idx = s_idx
					break

			var chord_name = resolve_chord_name(full_root, degree_idx)

			# Correct answer is the 3 notes, e.g. "C, E, G"
			var correct_ans = "%s, %s, %s" % [note1, note2, note3]

			history.append({
				"clef": clef,
				"position": root_pos,
				"accidental": "none", # unused for chords
				"correct_answer": correct_ans,
				"user_answer": "",
				"is_correct": false,
				"chord_notes": c_notes,
				"chord_name": chord_name,
				"notes_list": [note1, note2, note3]
			})

# Submit answer for current question
func submit_answer(ans: String) -> Dictionary:
	var q = history[current_question_index]
	var is_correct = false

	if current_difficulty == "Single":
		var norm_user = normalize_answer(ans)
		var norm_correct = normalize_answer(q.correct_answer)
		is_correct = (norm_user == norm_correct)
	else:
		# Chord answer matching (order-independent)
		var user_tokens = parse_chord_tokens(ans)
		var correct_tokens = []
		for note in q.notes_list:
			correct_tokens.append(normalize_answer(note))
		correct_tokens.sort()
		is_correct = (user_tokens == correct_tokens)

	q.user_answer = ans
	q.is_correct = is_correct

	if is_correct:
		score += 1

	return {
		"is_correct": is_correct,
		"correct_answer": q.correct_answer,
		"user_answer": ans,
		"chord_name": q.chord_name if current_difficulty == "Chords" else ""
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
