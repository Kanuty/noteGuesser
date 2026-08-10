extends Control

var current_question: Dictionary = {}
var showing_feedback: bool = false

@onready var progress_label = $MainLayout/HeaderLayout/ProgressLabel
@onready var exit_button = $MainLayout/HeaderLayout/ExitButton
@onready var note_staff = $MainLayout/StaffPanel/StaffContainer/NoteStaff
@onready var instruction_label = $MainLayout/InputContainer/InstructionLabel
@onready var line_edit = $MainLayout/InputContainer/AnswerLayout/LineEdit
@onready var submit_button = $MainLayout/InputContainer/AnswerLayout/SubmitButton

@onready var feedback_panel = $MainLayout/FeedbackPanel
@onready var feedback_label = $MainLayout/FeedbackPanel/FeedbackLayout/FeedbackLabel
@onready var next_button = $MainLayout/FeedbackPanel/FeedbackLayout/NextButton

func _ready() -> void:
	submit_button.pressed.connect(_on_submit_pressed)
	line_edit.text_submitted.connect(_on_text_submitted)
	next_button.pressed.connect(_on_next_pressed)
	exit_button.pressed.connect(_on_exit_pressed)

	feedback_panel.visible = false
	update_question_ui()

	apply_classy_theme(self)

func update_question_ui() -> void:
	current_question = GameManager.get_current_question()
	if current_question.is_empty():
		return

	progress_label.text = "Question %d / 10  (Scale: %s %s)" % [GameManager.current_question_index + 1, GameManager.current_scale, GameManager.current_scale_type]

	# Update key signature scale name
	note_staff.scale_name = GameManager.current_scale

	# Handle single note vs chord rendering
	if GameManager.current_difficulty == "Single":
		note_staff.chord_notes = []
		note_staff.clef = current_question.clef
		note_staff.position_val = current_question.position
		note_staff.accidental = current_question.accidental

		instruction_label.text = "Rules: Type A, B, C, D, E, F, G.\nFor sharp notes answer should start with # (e.g. #F). For flat notes start with b (e.g. bB)."
	else:
		# Chord mode
		note_staff.clef = current_question.clef
		note_staff.chord_notes = current_question.chord_notes

		instruction_label.text = "Rules: Identify all 3 notes of the chord.\nType notes separated by spaces or commas (e.g., C E G or C, E, G).\nFor sharps/flats, start with # or b (e.g., #F or bB)."

	# Reset input state
	line_edit.text = ""
	line_edit.editable = true
	submit_button.disabled = false
	feedback_panel.visible = false
	showing_feedback = false

	# Grab focus so player can type immediately!
	line_edit.grab_focus.call_deferred()

func _on_submit_pressed() -> void:
	if showing_feedback:
		return
	_submit_answer(line_edit.text)

func _on_text_submitted(text: String) -> void:
	if showing_feedback:
		_on_next_pressed()
	else:
		_submit_answer(text)

func _on_exit_pressed() -> void:
	TransitionManager.fade_to_scene("res://src/scenes/MainMenu.tscn")

func _submit_answer(ans: String) -> void:
	if ans.strip_edges() == "":
		return

	showing_feedback = true
	line_edit.editable = false
	submit_button.disabled = true

	var result = GameManager.submit_answer(ans)
	feedback_panel.visible = true

	# Play the correct musical notes procedurally!
	if GameManager.current_difficulty == "Single":
		AudioManager.play_note_sound(current_question.clef, current_question.position, current_question.accidental)
	else:
		AudioManager.play_chord_sound(current_question.clef, current_question.chord_notes)

	# Configure feedback text outlines for absolute legibility
	feedback_label.add_theme_constant_override("outline_size", 6)
	feedback_label.add_theme_color_override("outline_color", Color(0.12, 0.12, 0.14, 1.0)) # Dark graphite outline

	if GameManager.current_difficulty == "Single":
		if result.is_correct:
			feedback_label.text = "CORRECT!"
			feedback_label.add_theme_color_override("font_color", Color(0.1, 0.85, 0.3, 1.0)) # Highly saturated Neon Emerald
		else:
			feedback_label.text = "INCORRECT!\nThe correct answer was: %s" % result.correct_answer
			feedback_label.add_theme_color_override("font_color", Color(0.95, 0.2, 0.3, 1.0)) # Highly saturated Neon Crimson
	else:
		# Chord feedback revealing the true name of that chord!
		if result.is_correct:
			feedback_label.text = "CORRECT!\nYou identified the notes %s,\nwhich form a %s chord!" % [result.correct_answer, result.chord_name]
			feedback_label.add_theme_color_override("font_color", Color(0.1, 0.85, 0.3, 1.0))
		else:
			feedback_label.text = "INCORRECT!\nThe correct notes were: %s\nThese notes form a %s chord." % [result.correct_answer, result.chord_name]
			feedback_label.add_theme_color_override("font_color", Color(0.95, 0.2, 0.3, 1.0))

	next_button.grab_focus.call_deferred()

func _on_next_pressed() -> void:
	if GameManager.advance():
		update_question_ui()
	else:
		TransitionManager.fade_to_scene("res://src/scenes/Results.tscn")

func apply_classy_theme(node: Node) -> void:
	var font_bold = load("res://src/assets/fonts/Cinzel-Bold.ttf")

	# Create luxury unified Theme
	var theme = Theme.new()
	theme.default_font = font_bold # Force strictly BOLD font everywhere

	# Fluid musical buttons with 65% transparency (at least 30% transparent!)
	var style_normal = StyleBoxFlat.new()
	style_normal.bg_color = Color(0.12, 0.12, 0.15, 0.35) # 35% opacity (65% transparent)
	style_normal.border_width_left = 2
	style_normal.border_width_right = 2
	style_normal.border_width_top = 2
	style_normal.border_width_bottom = 2
	style_normal.border_color = Color(0.75, 0.75, 0.8, 0.9) # Glowing Silver border
	style_normal.corner_radius_top_left = 22
	style_normal.corner_radius_top_right = 10
	style_normal.corner_radius_bottom_right = 18
	style_normal.corner_radius_bottom_left = 26
	style_normal.shadow_color = Color(0.1, 0.1, 0.12, 0.15)
	style_normal.shadow_size = 4

	var style_hover = style_normal.duplicate()
	style_hover.bg_color = Color(0.12, 0.12, 0.15, 0.50) # Highlight: slightly more opaque
	style_hover.border_color = Color(0.9, 0.75, 0.4, 0.9) # Glowing Gold border on hover!

	var style_pressed = style_normal.duplicate()
	style_pressed.bg_color = Color(0.12, 0.12, 0.15, 0.65)

	theme.set_stylebox("normal", "Button", style_normal)
	theme.set_stylebox("hover", "Button", style_hover)
	theme.set_stylebox("pressed", "Button", style_pressed)
	theme.set_stylebox("focus", "Button", style_normal)

	self.theme = theme

	# Recursively configure and verify all label and control colors
	_style_hierarchy_colors(self)

func _style_hierarchy_colors(n: Node) -> void:
	var dark_graphite = Color(0.12, 0.12, 0.14, 1.0)
	var paper_cream = Color(0.965, 0.945, 0.905, 1.0)
	var metallic_gold = Color(0.95, 0.8, 0.4, 1.0)
	var metallic_silver = Color(0.85, 0.85, 0.9, 1.0)

	if n is Label:
		var is_on_dark = false
		var p = n.get_parent()
		while p != null and p != self:
			if p is PanelContainer or p is Panel:
				is_on_dark = true
				break
			p = p.get_parent()

		var outline_sz = 6 if ("Title" in n.name or "GameOver" in n.name or "Progress" in n.name or "Header" in n.name) else 4
		n.add_theme_constant_override("outline_size", outline_sz)

		if is_on_dark:
			n.add_theme_color_override("outline_color", dark_graphite) # Thick dark border around light text
			if "Title" in n.name or "GameOver" in n.name or "Progress" in n.name or "Header" in n.name:
				n.add_theme_color_override("font_color", metallic_gold) # Warm Metallic Gold
			else:
				n.add_theme_color_override("font_color", metallic_silver) # Metallic Silver
		else:
			n.add_theme_color_override("outline_color", paper_cream) # Thick light border around dark text
			n.add_theme_color_override("font_color", dark_graphite) # Dark Graphite

	elif n is Button or n is CheckButton:
		n.add_theme_color_override("font_color", metallic_silver)
		n.add_theme_color_override("font_hover_color", metallic_gold)
		n.add_theme_color_override("font_pressed_color", metallic_gold)
		n.add_theme_color_override("font_focus_color", metallic_silver)

		n.add_theme_constant_override("outline_size", 4)
		n.add_theme_color_override("outline_color", dark_graphite)

	for child in n.get_children():
		_style_hierarchy_colors(child)
