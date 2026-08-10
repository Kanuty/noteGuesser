extends Node

# Active session configuration
var current_clef: String = "G" # "G" or "F"
var current_difficulty: String = "Single" # "Single" or "Chords"
var current_scale_type: String = "Major" # "Major", "Natural Minor", etc.
var current_scale: String = "C" # selected root note (e.g. C, G, D, #F, bB)
var allow_modifiers: bool = true # Toggle to include/exclude extra sharps & flats on note heads

var current_question_index: int = 0
var score: int = 0
var history: Array = []

# 18 Scale Type Configurations (Interval patterns, Categories, and Descriptions)
var scale_types: Dictionary = {
	"Major": {
		"intervals": [0, 2, 4, 5, 7, 9, 11],
		"category": "Diatonic",
		"desc": "The cornerstone of Western music. Bright, stable, and joyful. Used in classical, pop, rock, and folk. Originates from ancient Greek theory and medieval church modes."
	},
	"Natural Minor": {
		"intervals": [0, 2, 3, 5, 7, 8, 10],
		"category": "Diatonic",
		"desc": "Dark, melancholic, and deeply emotional. Essential for expressing sadness, mystery, or drama. Used heavily in classical, metal, and film scores."
	},
	"Harmonic Minor": {
		"intervals": [0, 2, 3, 5, 7, 8, 11],
		"category": "Diatonic",
		"desc": "Features a raised 7th degree, creating an exotic, mysterious, classical neo-classical metal vibe. Extremely expressive and dramatic."
	},
	"Ionian": {
		"intervals": [0, 2, 4, 5, 7, 9, 11],
		"category": "Modes of Major",
		"desc": "Same as the major scale. Stable, uplifting, and clear. Represents clarity, triumph, and simple beauty."
	},
	"Dorian": {
		"intervals": [0, 2, 3, 5, 7, 9, 10],
		"category": "Modes of Major",
		"desc": "A minor mode with a raised 6th. Gives a classy, soulful, heroic, and ancient mystical vibe. Found in medieval chants, Irish folk, Jazz, and Pink Floyd."
	},
	"Phrygian": {
		"intervals": [0, 1, 3, 5, 7, 8, 10],
		"category": "Modes of Major",
		"desc": "A minor mode with a flat 2nd. Intense, mysterious, and dark, with a distinctive Spanish flamenco or metal sound."
	},
	"Lydian": {
		"intervals": [0, 2, 4, 6, 7, 9, 11],
		"category": "Modes of Major",
		"desc": "A major mode with a sharp 4th. Dreamy, mystical, and space-like. Widely used in film scoring (John Williams, sci-fi) and instrumental rock."
	},
	"Mixolydian": {
		"intervals": [0, 2, 4, 5, 7, 9, 10],
		"category": "Modes of Major",
		"desc": "A major mode with a flat 7th. Bluesy, dominant, and celebratory. The signature sound of classic rock (The Beatles, AC/DC) and Celtic folk."
	},
	"Aeolian": {
		"intervals": [0, 2, 3, 5, 7, 8, 10],
		"category": "Modes of Major",
		"desc": "Same as natural minor. Melancholic, natural, flowing, and reflective."
	},
	"Locrian": {
		"intervals": [0, 1, 3, 5, 6, 8, 10],
		"category": "Modes of Major",
		"desc": "A highly unstable mode with a flat 5th. Dark, tense, and unresolved. Used in extreme metal, heavy riffs, and modern classical music."
	},
	"Major Pentatonic": {
		"intervals": [0, 2, 4, 7, 9],
		"category": "Pentatonic",
		"desc": "A 5-note scale with no dissonances. Open, friendly, and universally pleasing. Found in ancient Chinese folk, East Asian music, and country/bluegrass."
	},
	"Minor Pentatonic": {
		"intervals": [0, 3, 5, 7, 10],
		"category": "Pentatonic",
		"desc": "The foundational scale of rock, blues, and pop solos. Highly expressive and easy to play. Deep roots in African-American spirituals."
	},
	"Major Blues": {
		"intervals": [0, 2, 3, 4, 7, 9],
		"category": "Blues & Symmetry",
		"desc": "A major pentatonic with an added flat 3rd (blue note). Sweet, nostalgic, and swingy. Perfect for early blues, country, and boogie-woogie."
	},
	"Minor Blues": {
		"intervals": [0, 3, 5, 6, 7, 10],
		"category": "Blues & Symmetry",
		"desc": "A minor pentatonic with an added flat 5th (blue note). Gritty, smoky, and raw. The absolute heart of blues, rock, and soul."
	},
	"Whole Tone": {
		"intervals": [0, 2, 4, 6, 8, 10],
		"category": "Blues & Symmetry",
		"desc": "Each step is a whole tone. Dreamy, symmetric, and completely unresolved. Debussy and the Impressionists used it to evoke floating or underwater moods."
	},
	"Diminished W-H": {
		"intervals": [0, 2, 3, 5, 6, 8, 9, 11],
		"category": "Blues & Symmetry",
		"desc": "Alternates whole and half steps. Tense, symmetric, and highly dramatic. Used in horror movie scores and modern Jazz fusion."
	},
	"Diminished H-W": {
		"intervals": [0, 1, 3, 4, 6, 7, 9, 10],
		"category": "Blues & Symmetry",
		"desc": "Alternates half and whole steps. Complex, dark, and highly expressive. Popular in Jazz improvisation over dominant chords."
	},
	"Chromatic": {
		"intervals": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11],
		"category": "Blues & Symmetry",
		"desc": "All 12 semitones. Smooth, slithering, and chaotic. Used for transitions, jazz fills, and avant-garde 12-tone serialism."
	}
}

# Standard note root mappings to semitone index (C = 0) with flat roots correctly written as lowercase b
var root_midi_offsets: Dictionary = {
	"C": 0, "#C": 1, "bC": 11, "Db": 1, "bD": 1, "D": 2, "#D": 3, "Eb": 3, "bE": 3, "E": 4, "F": 5, "#F": 6, "Gb": 6, "bG": 6, "G": 7, "#G": 8, "Ab": 8, "bA": 8, "A": 9, "#A": 10, "Bb": 10, "bB": 10, "B": 11
}

# Alphabet letters starting from consecutive letters
var alphabet = ["C", "D", "E", "F", "G", "A", "B"]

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

# Dynamically construct the exact notes (spelling) of the active scale
func get_active_scale_notes() -> Array:
	var root_offset = root_midi_offsets.get(current_scale, 0)
	var type_data = scale_types.get(current_scale_type, scale_types["Major"])
	var intervals = type_data["intervals"]
	var notes = []

	# Determine base root letter
	var root_letter = current_scale.substr(1) if (current_scale.begins_with("#") or current_scale.begins_with("b")) else current_scale
	if root_letter.length() > 1:
		root_letter = root_letter[0]

	var root_letter_idx = alphabet.find(root_letter)
	if root_letter_idx == -1:
		root_letter_idx = 0

	# Build each scale degree
	for idx in range(intervals.size()):
		var target_semitone = (root_offset + intervals[idx]) % 12

		# Spelled letter based on scale index (diatonic consecutive sequence)
		var letter_idx = (root_letter_idx + idx) % 7
		var spelled_letter = alphabet[letter_idx]

		# Find spelled letter's natural semitone offset from C (C=0, D=2, E=4, F=5, G=7, A=9, B=11)
		var natural_offsets = [0, 2, 4, 5, 7, 9, 11]
		var natural_offset = natural_offsets[letter_idx]

		# Compute required accidental offset
		var diff = target_semitone - natural_offset
		# Handle octave wraps
		if diff < -6:
			diff += 12
		elif diff > 6:
			diff -= 12

		var acc_prefix = get_accidental_prefix(diff)
		notes.append(acc_prefix + spelled_letter)

	return notes

# Find the scale note accidental value: -1 for flat, 1 for sharp, 0 for none
func get_scale_accidental_value_for_letter(letter: String) -> int:
	var scale_notes = get_active_scale_notes()
	for sn in scale_notes:
		# Extract letter part of scale note correctly (checking double accidentals first!)
		var sn_letter = sn
		if sn.begins_with("##") or sn.begins_with("bb"):
			sn_letter = sn.substr(2)
		elif sn.begins_with("#") or sn.begins_with("b"):
			sn_letter = sn.substr(1)

		if sn_letter == letter:
			if sn.begins_with("##"):
				return 2
			elif sn.begins_with("#"):
				return 1
			elif sn.begins_with("bb"):
				return -2
			elif sn.begins_with("b"):
				return -1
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
	if current_scale_type == "Natural Minor" or current_scale_type == "Aeolian":
		qualities = ["Minor", "Diminished", "Major", "Minor", "Minor", "Major", "Major"]
	elif current_scale_type == "Harmonic Minor":
		qualities = ["Minor", "Diminished", "Augmented", "Minor", "Major", "Major", "Diminished"]

	var quality = qualities[scale_degree_idx % qualities.size()]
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
			var scale_notes = get_active_scale_notes()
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
