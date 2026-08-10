@tool
extends Control
class_name NoteStaff

@export var clef: String = "G": # "G" or "F"
	set(val):
		clef = val
		queue_redraw()

@export var position_val: int = 0: # staff step position for single notes
	set(val):
		position_val = val
		queue_redraw()

@export var accidental: String = "none": # "none", "sharp", "flat" for single notes
	set(val):
		accidental = val
		queue_redraw()

# For Chord Mode: Array of Dictionaries, e.g. [{"position": 0, "accidental": "none"}, ...]
@export var chord_notes: Array = []:
	set(val):
		chord_notes = val
		queue_redraw()

@export var scale_name: String = "C": # Selected major scale
	set(val):
		scale_name = val
		queue_redraw()

@export var line_color: Color = Color(0.15, 0.15, 0.15):
	set(val):
		line_color = val
		queue_redraw()

@export var line_spacing: float = 20.0:
	set(val):
		line_spacing = val
		queue_redraw()

# Get key signature accidentals based on active scale and clef
func get_key_signature_accidentals() -> Array:
	var list = []

	# Treble (G) Clef positions for sharps and flats
	var g_sharps_pos = [4, 1, 5, 2, -1, 3, 0] # F5, C5, G5, D5, A4, E5, B4
	var g_flats_pos = [0, 3, -1, 2, -2, 1, -3]  # B4, E5, A4, D5, G4, C5, F4

	# Bass (F) Clef positions for sharps and flats
	var f_sharps_pos = [2, -1, 3, 0, -3, 1, -2] # F3, C3, G3, D3, A2, E3, B2
	var f_flats_pos = [-2, 1, -3, 0, -4, -1, -5] # B2, E3, A2, D3, G2, C3, F2

	var count = 0
	var is_sharp = false
	var is_flat = false

	if scale_name == "G": count = 1; is_sharp = true
	elif scale_name == "D": count = 2; is_sharp = true
	elif scale_name == "A": count = 3; is_sharp = true
	elif scale_name == "E": count = 4; is_sharp = true
	elif scale_name == "B": count = 5; is_sharp = true
	elif scale_name == "#F": count = 6; is_sharp = true
	elif scale_name == "#C": count = 7; is_sharp = true
	elif scale_name == "F": count = 1; is_flat = true
	elif scale_name == "bB": count = 2; is_flat = true
	elif scale_name == "bE": count = 3; is_flat = true
	elif scale_name == "bA": count = 4; is_flat = true
	elif scale_name == "bD": count = 5; is_flat = true
	elif scale_name == "bG": count = 6; is_flat = true
	elif scale_name == "bC": count = 7; is_flat = true

	if is_sharp:
		for i in range(count):
			var pos = g_sharps_pos[i] if clef == "G" else f_sharps_pos[i]
			list.append({"position": pos, "accidental": "sharp"})
	elif is_flat:
		for i in range(count):
			var pos = g_flats_pos[i] if clef == "G" else f_flats_pos[i]
			list.append({"position": pos, "accidental": "flat"})

	return list

func _draw() -> void:
	var w = size.x
	var h = size.y
	var center_Y = h / 2.0

	# Horizontal staff boundaries
	var margin_X = 20.0
	var left_X = margin_X
	var right_X = w - margin_X

	# 1. Draw 5 staff lines
	for i in range(-2, 3):
		var line_Y = center_Y + i * line_spacing
		draw_line(Vector2(left_X, line_Y), Vector2(right_X, line_Y), line_color, 2.0)

	# 2. Draw Clef (Refined to be authentic-looking normal clefs)
	var clef_X = left_X + 25.0
	if clef == "G":
		# Treble Clef
		# Vertical stem
		draw_line(Vector2(clef_X, center_Y - 2.8 * line_spacing), Vector2(clef_X, center_Y + 2.5 * line_spacing), line_color, 2.5)
		# Bottom spiral hook
		draw_arc(Vector2(clef_X - 6.0, center_Y + 2.5 * line_spacing), 6.0, 0, PI, 16, line_color, 2.5)
		draw_circle(Vector2(clef_X - 12.0, center_Y + 2.5 * line_spacing), 3.0, line_color)
		# Top loop
		draw_arc(Vector2(clef_X + 6.0, center_Y - 1.2 * line_spacing), 6.0, -PI/2, PI/2, 16, line_color, 2.5)
		draw_line(Vector2(clef_X + 6.0, center_Y - 1.8 * line_spacing), Vector2(clef_X, center_Y - 2.8 * line_spacing), line_color, 2.5)
		# Big right belly curve
		draw_arc(Vector2(clef_X + 10.0, center_Y - 0.2 * line_spacing), 12.0, -PI/2, PI/2, 16, line_color, 2.5)
		# Inner G spiral winding around Line 2 (Position -2, which is Y = center_Y + line_spacing)
		var spiral_center = Vector2(clef_X + 2.0, center_Y + 1.0 * line_spacing)
		draw_arc(spiral_center, line_spacing * 0.65, -PI, PI * 0.6, 24, line_color, 2.5)
		draw_arc(spiral_center - Vector2(2, 0), line_spacing * 0.35, -PI * 0.5, PI, 16, line_color, 2.0)
	else:
		# Bass Clef
		# Main start dot on Line 4 (Position 2 -> center_Y - line_spacing)
		var bass_center = Vector2(clef_X - 8.0, center_Y - 1.0 * line_spacing)
		draw_circle(bass_center, 5.0, line_color)
		# Elegant curving arch looping up to Line 5 and down to Line 2
		var arch_center = Vector2(clef_X - 2.0, center_Y - 1.0 * line_spacing)
		draw_arc(arch_center, line_spacing * 0.8, -PI * 0.7, PI * 0.45, 32, line_color, 3.0)
		# Lower curve tail fading out
		draw_arc(Vector2(clef_X - 10.0, center_Y + 0.5 * line_spacing), line_spacing * 0.5, -PI * 0.5, PI * 0.1, 16, line_color, 2.0)
		# Two iconic dots flanking Line 4 (Position 2)
		var dot_X = clef_X + 20.0
		draw_circle(Vector2(dot_X, center_Y - 1.5 * line_spacing), 3.5, line_color)
		draw_circle(Vector2(dot_X, center_Y - 0.5 * line_spacing), 3.5, line_color)

	# 3. Draw Key Signature right after the clef
	var key_sig_list = get_key_signature_accidentals()
	var key_sig_start_X = left_X + 75.0
	var spacing_acc = 14.0
	for i in range(key_sig_list.size()):
		var k_acc = key_sig_list[i]
		var acc_X = key_sig_start_X + i * spacing_acc
		var acc_Y = center_Y - k_acc.position * (line_spacing / 2.0)
		if k_acc.accidental == "sharp":
			draw_sharp_at(acc_X, acc_Y, line_color)
		elif k_acc.accidental == "flat":
			draw_flat_at(acc_X, acc_Y, line_color)

	# Compute total key signature width to adjust Note horizontal layout dynamically
	var key_sig_width = key_sig_list.size() * spacing_acc
	var note_X = left_X + 100.0 + key_sig_width + (w - left_X - 100.0 - key_sig_width) * 0.45

	# 4. Determine notes to draw
	var notes_to_draw = []
	if chord_notes.size() > 0:
		notes_to_draw = chord_notes
	else:
		notes_to_draw = [{"position": position_val, "accidental": accidental}]

	# Draw each note in the chord/single
	for idx in range(notes_to_draw.size()):
		var n = notes_to_draw[idx]
		var n_pos = n.position if n.has("position") else 0
		var n_acc = n.accidental if n.has("accidental") else "none"

		var note_Y = center_Y - n_pos * (line_spacing / 2.0)

		# Ledger Lines for this specific note
		if n_pos <= -6:
			for i in range(-6, n_pos - 1, -2):
				var ledger_Y = center_Y - i * (line_spacing / 2.0)
				draw_line(Vector2(note_X - 22, ledger_Y), Vector2(note_X + 22, ledger_Y), line_color, 2.0)
		elif n_pos >= 6:
			for i in range(6, n_pos + 1, 2):
				var ledger_Y = center_Y - i * (line_spacing / 2.0)
				draw_line(Vector2(note_X - 22, ledger_Y), Vector2(note_X + 22, ledger_Y), line_color, 2.0)

		# Draw Note Head (filled, rotated ellipse)
		draw_filled_ellipse(Vector2(note_X, note_Y), line_spacing * 0.75, line_spacing * 0.52, -0.35, line_color)

		# Draw Accidental (staggered slightly leftwards on multiple notes to avoid overlaps!)
		var acc_X = note_X - 30.0
		if notes_to_draw.size() > 1:
			acc_X -= (idx % 2) * 14.0

		if n_acc == "sharp":
			draw_sharp_at(acc_X, note_Y, line_color)
		elif n_acc == "flat":
			draw_flat_at(acc_X, note_Y, line_color)

# Helper to draw a beautiful sharp symbol
func draw_sharp_at(pos_X: float, pos_Y: float, color: Color) -> void:
	# Two vertical lines
	draw_line(Vector2(pos_X - 4, pos_Y - 14), Vector2(pos_X - 4, pos_Y + 14), color, 2.0)
	draw_line(Vector2(pos_X + 4, pos_Y - 14), Vector2(pos_X + 4, pos_Y + 14), color, 2.0)
	# Two horizontal tilted lines
	draw_line(Vector2(pos_X - 9, pos_Y - 4), Vector2(pos_X + 9, pos_Y - 7), color, 2.5)
	draw_line(Vector2(pos_X - 9, pos_Y + 6), Vector2(pos_X + 9, pos_Y + 3), color, 2.5)

# Helper to draw a beautiful flat symbol
func draw_flat_at(pos_X: float, pos_Y: float, color: Color) -> void:
	# Vertical stem
	draw_line(Vector2(pos_X - 5, pos_Y - 16), Vector2(pos_X - 5, pos_Y + 8), color, 2.0)
	# Loop
	var loop_points = PackedVector2Array()
	for i in range(16):
		var theta = -PI/2 + (i * PI / 15)
		var dx = 8.0 * cos(theta)
		var dy = 6.0 * sin(theta)
		loop_points.append(Vector2(pos_X - 5.0 + dx, pos_Y + 1.0 + dy))
	loop_points.append(Vector2(pos_X - 5.0, pos_Y + 7.0))
	loop_points.append(Vector2(pos_X - 5.0, pos_Y - 5.0))
	draw_polygon(loop_points, [color])

# Helper to draw a filled rotated ellipse
func draw_filled_ellipse(center: Vector2, rx: float, ry: float, angle: float, color: Color) -> void:
	var points = PackedVector2Array()
	var steps = 32
	for i in range(steps):
		var theta = i * 2.0 * PI / steps
		var dx = rx * cos(theta)
		var dy = ry * sin(theta)
		# Rotate points
		var rx_rot = dx * cos(angle) - dy * sin(angle)
		var ry_rot = dx * sin(angle) + dy * cos(angle)
		points.append(center + Vector2(rx_rot, ry_rot))
	draw_polygon(points, [color])
