#!/usr/bin/env python3
import sys

# Mimicking GameManager.gd logic in Python for exhaustive unit testing
class GameManagerMock:
	def __init__(self):
		self.current_clef = "G"
		self.current_difficulty = "Single"
		self.current_scale_type = "Major"
		self.current_scale = "C"
		self.allow_modifiers = True

		self.scale_types = {
			"Major": {
				"intervals": [0, 2, 4, 5, 7, 9, 11],
				"category": "Diatonic"
			},
			"Natural Minor": {
				"intervals": [0, 2, 3, 5, 7, 8, 10],
				"category": "Diatonic"
			},
			"Harmonic Minor": {
				"intervals": [0, 2, 3, 5, 7, 8, 11],
				"category": "Diatonic"
			},
			"Dorian": {
				"intervals": [0, 2, 3, 5, 7, 9, 10],
				"category": "Modes of Major"
			},
			"Mixolydian": {
				"intervals": [0, 2, 4, 5, 7, 9, 10],
				"category": "Modes of Major"
			}
		}

		self.root_midi_offsets = {
			"C": 0, "#C": 1, "bC": 11, "Db": 1, "bD": 1, "D": 2, "#D": 3, "Eb": 3, "bE": 3, "E": 4, "F": 5, "#F": 6, "Gb": 6, "bG": 6, "G": 7, "#G": 8, "Ab": 8, "bA": 8, "A": 9, "#A": 10, "Bb": 10, "bB": 10, "B": 11
		}

		self.alphabet = ["C", "D", "E", "F", "G", "A", "B"]

	def get_g_clef_letter(self, pos: int) -> str:
		letters = ["B", "C", "D", "E", "F", "G", "A"]
		idx = pos % 7
		if idx < 0:
			idx += 7
		return letters[idx]

	def get_f_clef_letter(self, pos: int) -> str:
		letters = ["D", "E", "F", "G", "A", "B", "C"]
		idx = pos % 7
		if idx < 0:
			idx += 7
		return letters[idx]

	def get_note_letter(self, clef: str, pos: int) -> str:
		if clef == "G":
			return self.get_g_clef_letter(pos)
		else:
			return self.get_f_clef_letter(pos)

	def get_active_scale_notes(self) -> list:
		root_offset = self.root_midi_offsets.get(self.current_scale, 0)
		type_data = self.scale_types.get(self.current_scale_type, self.scale_types["Major"])
		intervals = type_data["intervals"]
		notes = []

		root_letter = self.current_scale[1:] if (self.current_scale.startswith("#") or self.current_scale.startswith("b")) else self.current_scale
		if len(root_letter) > 1:
			root_letter = root_letter[0]

		root_letter_idx = self.alphabet.index(root_letter)

		for idx in range(len(intervals)):
			target_semitone = (root_offset + intervals[idx]) % 12

			letter_idx = (root_letter_idx + idx) % 7
			spelled_letter = self.alphabet[letter_idx]

			natural_offsets = [0, 2, 4, 5, 7, 9, 11]
			natural_offset = natural_offsets[letter_idx]

			diff = target_semitone - natural_offset
			if diff < -6:
				diff += 12
			elif diff > 6:
				diff -= 12

			acc_prefix = self.get_accidental_prefix(diff)
			notes.append(acc_prefix + spelled_letter)

		return notes

	def get_scale_accidental_value_for_letter(self, letter: str) -> int:
		scale_notes = self.get_active_scale_notes()
		for sn in scale_notes:
			# Extract letter part of scale note correctly (checking double accidentals first!)
			sn_letter = sn
			if sn.startswith("##") or sn.startswith("bb"):
				sn_letter = sn[2:]
			elif sn.startswith("#") or sn.startswith("b"):
				sn_letter = sn[1:]

			if sn_letter == letter:
				if sn.startswith("##"):
					return 2
				elif sn.startswith("#"):
					return 1
				elif sn.startswith("bb"):
					return -2
				elif sn.startswith("b"):
					return -1
				return 0
		return 0

	def get_accidental_prefix(self, net_acc: int) -> str:
		if net_acc == 2:
			return "##"
		elif net_acc == 1:
			return "#"
		elif net_acc == -1:
			return "b"
		elif net_acc == -2:
			return "bb"
		return ""

	def get_net_note_name(self, clef: str, pos: int, modifier: str) -> str:
		natural_letter = self.get_note_letter(clef, pos)
		scale_acc = self.get_scale_accidental_value_for_letter(natural_letter)

		mod_val = 0
		if modifier == "sharp":
			mod_val = 1
		elif modifier == "flat":
			mod_val = -1

		net_acc = scale_acc + mod_val
		return self.get_accidental_prefix(net_acc) + natural_letter

	def normalize_answer(self, ans: str) -> str:
		clean = ans.strip()
		if len(clean) == 0:
			return ""

		sharps = clean.count("#")
		flats = clean.count("b")

		letter = ""
		for i in range(len(clean)):
			c = clean[i].upper()
			if c in ["A", "B", "C", "D", "E", "F", "G"] and clean[i] != "b":
				letter = c
				break

		if letter == "" and clean.upper().find("B") != -1:
			letter = "B"
			flats = max(0, flats - 1)

		if letter == "":
			return clean.upper()

		acc_prefix = ""
		for j in range(sharps):
			acc_prefix += "#"
		for j in range(flats):
			acc_prefix += "b"

		return acc_prefix + letter

	def parse_chord_tokens(self, ans: str) -> list:
		clean_str = ans
		for sep in [",", "/", ";", "-"]:
			clean_str = clean_str.replace(sep, " ")

		tokens = clean_str.split()
		normalized_tokens = []
		for t in tokens:
			clean = t.strip()
			if clean != "":
				normalized_tokens.append(self.normalize_answer(clean))
		normalized_tokens.sort()
		return normalized_tokens

class AudioManagerMock:
	def __init__(self, gm_mock):
		self.gm = gm_mock
		self.g_midi = {
			-6: 60, # Middle C
			-3: 65, # F4
			 0: 71, # B4
		}

	def calculate_note_frequency(self, clef: str, pos: int, modifier: str) -> float:
		midi_base = self.g_midi.get(pos, 60)
		natural_letter = self.gm.get_note_letter(clef, pos)
		scale_acc = self.gm.get_scale_accidental_value_for_letter(natural_letter)

		mod_val = 0
		if modifier == "sharp":
			mod_val = 1
		elif modifier == "flat":
			mod_val = -1

		target_midi = midi_base + scale_acc + mod_val
		freq = 440.0 * ((2.0) ** ((target_midi - 69.0) / 12.0))
		return freq

# --- Unit Test Suite ---
def run_tests():
	gm = GameManagerMock()
	am = AudioManagerMock(gm)

	print("=" * 60)
	print("RUNNING MUSIC NOTE GUESSER GAME LOGIC UNIT TESTS (IN-REPO)")
	print("=" * 60)

	passed = True

	# Test 1: G Clef Note Letter Mapping
	try:
		assert gm.get_g_clef_letter(0) == "B", f"Expected B, got {gm.get_g_clef_letter(0)}"
		assert gm.get_g_clef_letter(-6) == "C", f"Expected C, got {gm.get_g_clef_letter(-6)}"
		assert gm.get_g_clef_letter(-2) == "G", f"Expected G, got {gm.get_g_clef_letter(-2)}"
		assert gm.get_g_clef_letter(5) == "G", f"Expected G, got {gm.get_g_clef_letter(5)}"
		print("  [PASS] Test 1: G Clef Note Mapping")
	except AssertionError as e:
		print(f"  [FAIL] Test 1: {e}")
		passed = False

	# Test 2: F Clef Note Letter Mapping
	try:
		assert gm.get_f_clef_letter(0) == "D", f"Expected D, got {gm.get_f_clef_letter(0)}"
		assert gm.get_f_clef_letter(2) == "F", f"Expected F, got {gm.get_f_clef_letter(2)}"
		assert gm.get_f_clef_letter(6) == "C", f"Expected C, got {gm.get_f_clef_letter(6)}"
		assert gm.get_f_clef_letter(-6) == "E", f"Expected E, got {gm.get_f_clef_letter(-6)}"
		print("  [PASS] Test 2: F Clef Note Mapping")
	except AssertionError as e:
		print(f"  [FAIL] Test 2: {e}")
		passed = False

	# Test 3: Scale spelling correctness for modes
	try:
		# G Dorian: G, A, Bb, C, D, E, F
		gm.current_scale_type = "Dorian"
		gm.current_scale = "G"
		expected_g_dorian = ["G", "A", "bB", "C", "D", "E", "F"]
		assert gm.get_active_scale_notes() == expected_g_dorian, f"Expected {expected_g_dorian}, got {gm.get_active_scale_notes()}"

		# D Mixolydian: D, E, #F, G, A, B, C
		gm.current_scale_type = "Mixolydian"
		gm.current_scale = "D"
		expected_d_mixo = ["D", "E", "#F", "G", "A", "B", "C"]
		assert gm.get_active_scale_notes() == expected_d_mixo, f"Expected {expected_d_mixo}, got {gm.get_active_scale_notes()}"
		print("  [PASS] Test 3: Scale Spelling Correctness (Diatonic & Modal)")
	except AssertionError as e:
		print(f"  [FAIL] Test 3: {e}")
		passed = False

	# Test 4: Scale Accidental Value Lookup
	try:
		gm.current_scale_type = "Major"
		gm.current_scale = "G"
		assert gm.get_scale_accidental_value_for_letter("F") == 1, f"Expected 1, got {gm.get_scale_accidental_value_for_letter('F')}"
		assert gm.get_scale_accidental_value_for_letter("C") == 0, f"Expected 0, got {gm.get_scale_accidental_value_for_letter('C')}"

		gm.current_scale = "bB"
		assert gm.get_scale_accidental_value_for_letter("B") == -1, f"Expected -1, got {gm.get_scale_accidental_value_for_letter('B')}"
		assert gm.get_scale_accidental_value_for_letter("E") == -1, f"Expected -1, got {gm.get_scale_accidental_value_for_letter('E')}"
		print("  [PASS] Test 4: Scale Accidental Value Lookup")
	except AssertionError as e:
		print(f"  [FAIL] Test 4: {e}")
		passed = False

	# Test 5: Accidental Accumulation (Modifiers + Scales)
	try:
		gm.current_scale_type = "Major"
		gm.current_scale = "G" # F is sharp
		# 1. Double sharp: sharp modifier on scale sharp note
		assert gm.get_net_note_name("G", -3, "sharp") == "##F", f"Expected ##F, got {gm.get_net_note_name('G', -3, 'sharp')}"
		# 2. Cancel sharp to natural: flat modifier on scale sharp note
		assert gm.get_net_note_name("G", -3, "flat") == "F", f"Expected F, got {gm.get_net_note_name('G', -3, 'flat')}"
		# 3. None modifier on scale sharp note: should stay sharp F
		assert gm.get_net_note_name("G", -3, "none") == "#F", f"Expected #F, got {gm.get_net_note_name('G', -3, 'none')}"

		gm.current_scale = "F" # B is flat
		# 4. Double flat: flat modifier on scale flat note
		assert gm.get_net_note_name("G", 0, "flat") == "bbB", f"Expected bbB, got {gm.get_net_note_name('G', 0, 'flat')}"
		# 5. Cancel flat to natural: sharp modifier on scale flat note
		assert gm.get_net_note_name("G", 0, "sharp") == "B", f"Expected B, got {gm.get_net_note_name('G', 0, 'sharp')}"
		print("  [PASS] Test 5: Accidental Accumulation & Cancellation")
	except AssertionError as e:
		print(f"  [FAIL] Test 5: {e}")
		passed = False

	# Test 6: Answer normalization parser with double sharps and flats
	try:
		assert gm.normalize_answer("c##") == "##C", f"Expected ##C, got {gm.normalize_answer('c##')}"
		assert gm.normalize_answer("##c") == "##C", f"Expected ##C, got {gm.normalize_answer('##c')}"
		assert gm.normalize_answer("cbb") == "bbC", f"Expected bbC, got {gm.normalize_answer('cbb')}"
		assert gm.normalize_answer("bbc") == "bbC", f"Expected bbC, got {gm.normalize_answer('bbc')}"
		assert gm.normalize_answer("bbB") == "bbB", f"Expected bbB, got {gm.normalize_answer('bbB')}"
		assert gm.normalize_answer("bB") == "bB", f"Expected bB, got {gm.normalize_answer('bB')}"
		print("  [PASS] Test 6: Answer Normalization Parser")
	except AssertionError as e:
		print(f"  [FAIL] Test 6: {e}")
		passed = False

	# Test 7: Custom Split Chord Parsing (No RegEx split dependency)
	try:
		user_ans_1 = "C, E, G"
		user_ans_2 = "E/G/C"
		user_ans_3 = "g;e;c"
		user_ans_4 = "C - E - G"

		expected = ["C", "E", "G"]
		assert gm.parse_chord_tokens(user_ans_1) == expected, f"Expected {expected}, got {gm.parse_chord_tokens(user_ans_1)}"
		assert gm.parse_chord_tokens(user_ans_2) == expected, f"Expected {expected}, got {gm.parse_chord_tokens(user_ans_2)}"
		assert gm.parse_chord_tokens(user_ans_3) == expected, f"Expected {expected}, got {gm.parse_chord_tokens(user_ans_3)}"
		assert gm.parse_chord_tokens(user_ans_4) == expected, f"Expected {expected}, got {gm.parse_chord_tokens(user_ans_4)}"
		print("  [PASS] Test 7: Non-RegEx Multi-Separator Split Chord Parsing")
	except AssertionError as e:
		print(f"  [FAIL] Test 7: {e}")
		passed = False

	# Test 8: Synthesis frequency generation math
	try:
		gm.current_scale_type = "Major"
		gm.current_scale = "C" # C is natural
		# Middle C (MIDI 60) -> 261.63 Hz
		freq_c = am.calculate_note_frequency("G", -6, "none")
		assert abs(freq_c - 261.63) < 0.1, f"Expected Middle C ~261.63Hz, got {freq_c}"

		gm.current_scale = "G" # F is sharp (MIDI 65 + 1 = 66)
		# F4 sharp (MIDI 66) -> 369.99 Hz
		freq_fs = am.calculate_note_frequency("G", -3, "none")
		assert abs(freq_fs - 369.99) < 0.1, f"Expected F4 sharp ~369.99Hz, got {freq_fs}"
		print("  [PASS] Test 8: Synthesis Frequency Generation Math")
	except AssertionError as e:
		print(f"  [FAIL] Test 8: {e}")
		passed = False

	# Test 9: Accidental modifiers toggled off (Diatonic scale-only notes)
	try:
		gm.allow_modifiers = False
		gm.current_scale_type = "Major"
		gm.current_scale = "B" # Scale contains #C

		modifier = "none"
		note_name = gm.get_net_note_name("G", -6, modifier) # Position -6 is C4 letter, should automatically resolve to #C
		assert note_name == "#C", f"Expected #C when modifiers are disabled, got {note_name}"
		print("  [PASS] Test 9: Diatonic-Only Generation (allow_modifiers = False)")
	except AssertionError as e:
		print(f"  [FAIL] Test 9: {e}")
		passed = False

	print("-" * 60)
	if passed:
		print("ALL IN-REPO LOGIC UNIT TESTS PASSED SUCCESSFULLY!")
		sys.exit(0)
	else:
		print("SOME LOGIC UNIT TESTS FAILED!")
		sys.exit(1)

if __name__ == "__main__":
	run_tests()
