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

@export var line_color: Color = Color(0.15, 0.15, 0.15):
	set(val):
		line_color = val
		queue_redraw()

@export var line_spacing: float = 20.0:
	set(val):
		line_spacing = val
		queue_redraw()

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

	# 2. Draw Clef
	var clef_X = left_X + 40.0
	if clef == "G":
		# Treble Clef
		# Stem
		draw_line(Vector2(clef_X, center_Y - 2.8 * line_spacing), Vector2(clef_X, center_Y + 3.2 * line_spacing), line_color, 2.0)
		# Bottom loop dot
		draw_circle(Vector2(clef_X - 2.0, center_Y + 3.2 * line_spacing), 3.5, line_color)
		# Middle G spiral
		var spiral_center = Vector2(clef_X, center_Y + 1.0 * line_spacing)
		draw_arc(spiral_center, line_spacing * 0.7, -PI, PI, 32, line_color, 2.0)
		draw_arc(spiral_center + Vector2(-2, 0), line_spacing * 0.4, 0, PI * 1.5, 32, line_color, 2.0)
		# Top loop
		var top_center = Vector2(clef_X + 4.0, center_Y - 1.2 * line_spacing)
		draw_arc(top_center, line_spacing * 0.5, -PI/2, PI/2, 16, line_color, 2.0)
		draw_line(Vector2(clef_X + 4.0, center_Y - 1.7 * line_spacing), Vector2(clef_X, center_Y - 2.8 * line_spacing), line_color, 2.0)
	else:
		# Bass Clef
		# Main dot on Line 4 (Position 2 -> center_Y - line_spacing)
		var bass_center = Vector2(clef_X - 10.0, center_Y - 1.0 * line_spacing)
		draw_circle(bass_center, 4.5, line_color)
		# Curving arch
		var bass_arc_center = Vector2(clef_X - 5.0, center_Y - 1.0 * line_spacing)
		draw_arc(bass_arc_center, line_spacing * 0.8, -PI * 0.8, PI * 0.5, 32, line_color, 2.5)
		# Two dots around Line 4
		var dot_X = clef_X + 18.0
		# Space 4 (above line 4): Y = center_Y - 1.5 * line_spacing
		draw_circle(Vector2(dot_X, center_Y - 1.5 * line_spacing), 3.0, line_color)
		# Space 3 (below line 4): Y = center_Y - 0.5 * line_spacing
		draw_circle(Vector2(dot_X, center_Y - 0.5 * line_spacing), 3.0, line_color)

	# 3. Determine notes to draw
	var notes_to_draw = []
	if chord_notes.size() > 0:
		notes_to_draw = chord_notes
	else:
		notes_to_draw = [{"position": position_val, "accidental": accidental}]

	var note_X = left_X + (w - left_X) * 0.6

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
			# Sharp #
			# Two vertical lines
			draw_line(Vector2(acc_X - 4, note_Y - 14), Vector2(acc_X - 4, note_Y + 14), line_color, 2.0)
			draw_line(Vector2(acc_X + 4, note_Y - 14), Vector2(acc_X + 4, note_Y + 14), line_color, 2.0)
			# Two horizontal tilted lines
			draw_line(Vector2(acc_X - 9, note_Y - 4), Vector2(acc_X + 9, note_Y - 7), line_color, 2.5)
			draw_line(Vector2(acc_X - 9, note_Y + 6), Vector2(acc_X + 9, note_Y + 3), line_color, 2.5)
		elif n_acc == "flat":
			# Flat b
			# Vertical stem
			draw_line(Vector2(acc_X - 5, note_Y - 16), Vector2(acc_X - 5, note_Y + 8), line_color, 2.0)
			# Loop
			var loop_points = PackedVector2Array()
			for i in range(16):
				var theta = -PI/2 + (i * PI / 15)
				var dx = 8.0 * cos(theta)
				var dy = 6.0 * sin(theta)
				loop_points.append(Vector2(acc_X - 5.0 + dx, note_Y + 1.0 + dy))
			loop_points.append(Vector2(acc_X - 5.0, note_Y + 7.0))
			loop_points.append(Vector2(acc_X - 5.0, note_Y - 5.0))
			draw_polygon(loop_points, [line_color])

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
