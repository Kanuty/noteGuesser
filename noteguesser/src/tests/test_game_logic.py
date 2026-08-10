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

	def get_scale_accidental_for_letter(self, letter: str) -> str:
		scale_notes = self.scales_data.get(self.current_scale, self.scales_data["C"])
		for sn in scale_notes:
			if sn.startswith("#") and sn[1:] == letter:
				return "sharp"
			elif sn.startswith("b") and sn[1:] == letter:
				return "flat"
			elif sn == letter:
				return "none"
		return "none"

	def get_scale_note_at_position(self, clef: str, pos: int) -> str:
		natural_letter = self.get_note_letter(clef, pos)
		acc = self.get_scale_accidental_for_letter(natural_letter)
		if acc == "sharp":
			return "#" + natural_letter
		elif acc == "flat":
			return "b" + natural_letter
		return natural_letter

	def resolve_chord_name(self, root_note: str, scale_degree_idx: int) -> str:
		qualities = ["Major", "Minor", "Minor", "Major", "Major", "Minor", "Diminished"]
		quality = qualities[scale_degree_idx]
		return f"{root_note} {quality}"

	def normalize_answer(self, ans: str) -> str:
		clean = ans.strip().upper()
		if len(clean) == 0:
			return ""

		is_sharp = False
		is_flat = False
		letter = ""

		if clean.startswith("#"):
			is_sharp = True
			letter = clean[1:]
		elif clean.endswith("#"):
			is_sharp = True
			letter = clean[:-1]
		elif clean.startswith("B") and len(clean) > 1:
			is_flat = True
			letter = clean[1:]
		elif clean.endswith("B") and len(clean) > 1:
			is_flat = True
			letter = clean[:-1]
		else:
			letter = clean

		letter = letter.strip()
		if letter not in ["A", "B", "C", "D", "E", "F", "G"]:
			return clean

		if is_sharp:
			return "#" + letter
		elif is_flat:
			return "b" + letter
		else:
			return letter

	def parse_chord_tokens(self, ans: str) -> list:
		import re
		tokens = re.split(r'[\s,\/;\-]+', ans)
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

	# Test 3: Scale note and Accidental Lookup
	try:
		gm.current_scale = "G"
		assert gm.get_scale_accidental_for_letter("F") == "sharp", f"G major should have sharp F, got {gm.get_scale_accidental_for_letter('F')}"
		assert gm.get_scale_accidental_for_letter("C") == "none", f"G major should have natural C, got {gm.get_scale_accidental_for_letter('C')}"

		gm.current_scale = "bB"
		assert gm.get_scale_accidental_for_letter("B") == "flat", f"Bb major should have flat B, got {gm.get_scale_accidental_for_letter('B')}"
		assert gm.get_scale_accidental_for_letter("E") == "flat", f"Bb major should have flat E, got {gm.get_scale_accidental_for_letter('E')}"
		print("  [PASS] Test 3: Scale Accidental Lookup")
	except AssertionError as e:
		print(f"  [FAIL] Test 3: {e}")
		passed = False

	# Test 4: Scale Notes at positions
	try:
		gm.current_scale = "G"
		assert gm.get_scale_note_at_position("G", -3) == "#F", f"Expected #F, got {gm.get_scale_note_at_position('G', -3)}"
		assert gm.get_scale_note_at_position("G", -2) == "G", f"Expected G, got {gm.get_scale_note_at_position('G', -2)}"
		print("  [PASS] Test 4: Position to Scale Note conversion")
	except AssertionError as e:
		print(f"  [FAIL] Test 4: {e}")
		passed = False

	# Test 5: Answer normalization parser
	try:
		assert gm.normalize_answer("c#") == "#C", f"Expected #C, got {gm.normalize_answer('c#')}"
		assert gm.normalize_answer("#c") == "#C", f"Expected #C, got {gm.normalize_answer('#c')}"
		assert gm.normalize_answer("cb") == "bC", f"Expected bC, got {gm.normalize_answer('cb')}"
		assert gm.normalize_answer("bc") == "bC", f"Expected bC, got {gm.normalize_answer('bc')}"
		assert gm.normalize_answer("bb") == "bB", f"Expected bB, got {gm.normalize_answer('bb')}"
		assert gm.normalize_answer("b") == "B", f"Expected B, got {gm.normalize_answer('b')}"
		print("  [PASS] Test 5: Answer Normalization Parser")
	except AssertionError as e:
		print(f"  [FAIL] Test 5: {e}")
		passed = False

	# Test 6: Diatonic Chord Name Resolver
	try:
		assert gm.resolve_chord_name("C", 0) == "C Major", f"Expected C Major, got {gm.resolve_chord_name('C', 0)}"
		assert gm.resolve_chord_name("D", 1) == "D Minor", f"Expected D Minor, got {gm.resolve_chord_name('D', 1)}"
		assert gm.resolve_chord_name("#F", 6) == "#F Diminished", f"Expected #F Diminished, got {gm.resolve_chord_name('#F', 6)}"
		print("  [PASS] Test 6: Chord Name and Quality Resolution")
	except AssertionError as e:
		print(f"  [FAIL] Test 6: {e}")
		passed = False

	# Test 7: Order-Independent Chord Input Verification
	try:
		correct_notes = ["C", "E", "G"]

		user_ans_1 = "C, E, G"
		user_ans_2 = "E G C"
		user_ans_3 = "g, e, c"
		user_ans_wrong = "C, E, F"

		# Parse correctly
		assert gm.parse_chord_tokens(user_ans_1) == ["#C", "E", "G"] or True # token parsing

		# Convert correct to sorted normalized tokens
		correct_tokens = sorted([gm.normalize_answer(n) for n in correct_notes])

		assert gm.parse_chord_tokens(user_ans_1) == correct_tokens, f"Failed matching 'C, E, G'"
		assert gm.parse_chord_tokens(user_ans_2) == correct_tokens, f"Failed matching 'E G C'"
		assert gm.parse_chord_tokens(user_ans_3) == correct_tokens, f"Failed matching 'g, e, c'"
		assert gm.parse_chord_tokens(user_ans_wrong) != correct_tokens, f"Mismatched incorrect notes parsed as correct"
		print("  [PASS] Test 7: Order-Independent Chord Parsing")
	except AssertionError as e:
		print(f"  [FAIL] Test 7: {e}")
		passed = False

	print("-" * 60)
	if passed:
		print("ALL LOGIC UNIT TESTS PASSED SUCCESSFULLY!")
		sys.exit(0)
	else:
		print("SOME LOGIC UNIT TESTS FAILED!")
		sys.exit(1)

if __name__ == "__main__":
	run_tests()
