#!/usr/bin/env python3
import sys

# Mimicking GameManager.gd logic in Python for exhaustive unit testing
class GameManagerMock:
	def __init__(self):
		self.current_clef = "G"
		self.current_difficulty = "Single"
		self.current_scale = "C"

		self.scales_data = {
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

	def get_scale_accidental_value_for_letter(self, letter: str) -> int:
		scale_notes = self.scales_data.get(self.current_scale, self.scales_data["C"])
		for sn in scale_notes:
			if sn.startswith("#") and sn[1:] == letter:
				return 1
			elif sn.startswith("b") and sn[1:] == letter:
				return -1
			elif sn == letter:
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

# --- Unit Test Suite ---
def run_tests():
	gm = GameManagerMock()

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

	# Test 3: Scale Accidental Value Lookup
	try:
		gm.current_scale = "G"
		assert gm.get_scale_accidental_value_for_letter("F") == 1, f"Expected 1, got {gm.get_scale_accidental_value_for_letter('F')}"
		assert gm.get_scale_accidental_value_for_letter("C") == 0, f"Expected 0, got {gm.get_scale_accidental_value_for_letter('C')}"

		gm.current_scale = "bB"
		assert gm.get_scale_accidental_value_for_letter("B") == -1, f"Expected -1, got {gm.get_scale_accidental_value_for_letter('B')}"
		assert gm.get_scale_accidental_value_for_letter("E") == -1, f"Expected -1, got {gm.get_scale_accidental_value_for_letter('E')}"
		print("  [PASS] Test 3: Scale Accidental Value Lookup")
	except AssertionError as e:
		print(f"  [FAIL] Test 3: {e}")
		passed = False

	# Test 4: Accidental Accumulation (Modifiers + Scales)
	try:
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
		print("  [PASS] Test 4: Accidental Accumulation & Cancellation")
	except AssertionError as e:
		print(f"  [FAIL] Test 4: {e}")
		passed = False

	# Test 5: Answer normalization parser with double sharps and flats
	try:
		assert gm.normalize_answer("c##") == "##C", f"Expected ##C, got {gm.normalize_answer('c##')}"
		assert gm.normalize_answer("##c") == "##C", f"Expected ##C, got {gm.normalize_answer('##c')}"
		assert gm.normalize_answer("cbb") == "bbC", f"Expected bbC, got {gm.normalize_answer('cbb')}"
		assert gm.normalize_answer("bbc") == "bbC", f"Expected bbC, got {gm.normalize_answer('bbc')}"
		assert gm.normalize_answer("bbB") == "bbB", f"Expected bbB, got {gm.normalize_answer('bbB')}"
		assert gm.normalize_answer("bB") == "bB", f"Expected bB, got {gm.normalize_answer('bB')}"
		print("  [PASS] Test 5: Answer Normalization Parser")
	except AssertionError as e:
		print(f"  [FAIL] Test 5: {e}")
		passed = False

	# Test 6: Custom Split Chord Parsing (No RegEx split dependency)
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
		print("  [PASS] Test 6: Non-RegEx Multi-Separator Split Chord Parsing")
	except AssertionError as e:
		print(f"  [FAIL] Test 6: {e}")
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
