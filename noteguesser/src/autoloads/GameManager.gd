extends Node

# Active session configuration
var current_clef: String = "G" # "G" or "F"
var current_difficulty: String = "Single" # "Single" or "Chords"
var current_scale: String = "C" # selected major scale (e.g. C, G, D, #F, bB)
var allow_modifiers: bool = true # Toggle to include/exclude extra sharps & flats on note heads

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
func get_g_clef_letter(pos: int) -> String:
	var letters = ["B", "C", "D", "E", "F", "G", "A"]
	var idx = pos % 7
	if idx < 0:
		idx += 7
	return letters[idx]

# Map staff position to note letter for F (Bass) clef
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

# Find the scale degree note accidental value: -1 for flat, 1 for sharp, 0 for none
func get_scale_accidental_value_for_letter(letter: String) -> int:
	var scale_notes = scales_data.get(current_scale, scales_data["C"])
	for sn in scale_notes:
		if sn.begins_with("#") and sn.substr(1) == letter:
			return 1
		elif sn.begins_with("b") and sn.substr(1) == letter:
			return -1
		elif sn == letter:
			return 0
	return 0

# Convert net accidental value to accidental prefix
func get_accidental_prefix(net_acc: int) -> String:
	if net_acc == 2:
		return "##"
	elif net_acc == 1:
		return "#"
	elif net_acc == -1:
		return "b"
	elif net_acc == -2:
		return "bb"
	return ""

# Resolve correct note answer for a position given a modifier accidental
func get_net_note_name(clef: String, pos: int, modifier: String) -> String:
	var natural_letter = get_note_letter(clef, pos)
	var scale_acc = get_scale_accidental_value_for_letter(natural_letter)

	var mod_val = 0
	if modifier == "sharp":
		mod_val = 1
	elif modifier == "flat":
		mod_val = -1

	var net_acc = scale_acc + mod_val
	return get_accidental_prefix(net_acc) + natural_letter

# Resolve chord quality and name for diatonic triad starting on a scale note index
func resolve_chord_name(root_note: String, scale_degree_idx: int) -> String:
	var qualities = ["Major", "Minor", "Minor", "Major", "Major", "Minor", "Diminished"]
	var quality = qualities[scale_degree_idx]
	return "%s %s" % [root_note, quality]

# Normalize answers (handles double sharps/flats and uppercase/lowercase b correctly)
func normalize_answer(ans: String) -> String:
	var clean = ans.strip_edges()
	if clean.length() == 0:
		return ""

	var sharps = clean.count("#")
	var flats = clean.count("b")

	var letter = ""
	for i in range(clean.length()):
		var c = clean[i].to_upper()
		if c in ["A", "B", "C", "D", "E", "F", "G"] and clean[i] != "b":
			letter = c
			break

	if letter == "" and clean.to_upper().contains("B"):
		letter = "B"
		flats = max(0, flats - 1)

	if letter == "":
		return clean.to_upper()

	var acc_prefix = ""
	for j in range(sharps):
		acc_prefix += "#"
	for j in range(flats):
		acc_prefix += "b"

	return acc_prefix + letter

# Parse user input chord string to a list of sorted, normalized tokens without using RegEx split
func parse_chord_tokens(ans: String) -> Array:
	var clean_str = ans
	for sep in [",", "/", ";", "-"]:
		clean_str = clean_str.replace(sep, " ")

	var tokens = []
	for token in clean_str.split(" ", false):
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
		var min_pos = -6
		var max_pos = 5 if clef == "G" else 6

		var positions_pool = []
		for p in range(min_pos, max_pos + 1):
			positions_pool.append(p)

		positions_pool.shuffle()

		for i in range(10):
			var pos = positions_pool[i % positions_pool.size()]

			# Pick modifier: if allow_modifiers is disabled, force strictly "none"!
			var modifier = "none"
			if allow_modifiers:
				var modifiers = ["none", "sharp", "flat"]
				modifier = modifiers[randi() % modifiers.size()]

			var full_note = get_net_note_name(clef, pos, modifier)

			history.append({
				"clef": clef,
				"position": pos,
				"accidental": modifier, # This determines what is drawn on the note head
				"correct_answer": full_note,
				"user_answer": "",
				"is_correct": false,
				"chord_notes": [],
				"chord_name": ""
			})
	else:
		# Chord mode
		var positions_pool = []
		for p in range(-6, 3):
			positions_pool.append(p)

		positions_pool.shuffle()

		for i in range(10):
			var root_pos = positions_pool[i % positions_pool.size()]

			# Generate 3 chord note modifiers: force strictly "none" if disabled!
			var mod1 = "none"
			var mod2 = "none"
			var mod3 = "none"
			if allow_modifiers:
				var modifiers = ["none", "sharp", "flat"]
				mod1 = modifiers[randi() % modifiers.size()]
				mod2 = modifiers[randi() % modifiers.size()]
				mod3 = modifiers[randi() % modifiers.size()]

			var note1 = get_net_note_name(clef, root_pos, mod1)
			var note2 = get_net_note_name(clef, root_pos + 2, mod2)
			var note3 = get_net_note_name(clef, root_pos + 4, mod3)

			var c_notes = [
				{"position": root_pos, "accidental": mod1},
				{"position": root_pos + 2, "accidental": mod2},
				{"position": root_pos + 4, "accidental": mod3}
			]

			# Resolve scale degree index of the root note letter in the active scale
			var scale_notes = scales_data.get(current_scale, scales_data["C"])
			var root_natural = get_note_letter(clef, root_pos)
			var root_scale_acc_val = get_scale_accidental_value_for_letter(root_natural)
			var root_scale_note = get_accidental_prefix(root_scale_acc_val) + root_natural

			var degree_idx = 0
			for s_idx in range(scale_notes.size()):
				if scale_notes[s_idx] == root_scale_note:
					degree_idx = s_idx
					break

			var chord_name = resolve_chord_name(note1, degree_idx)
			var correct_ans = "%s, %s, %s" % [note1, note2, note3]

			history.append({
				"clef": clef,
				"position": root_pos,
				"accidental": "none",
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
