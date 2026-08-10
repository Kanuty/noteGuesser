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

	if GameManager.current_difficulty == "Single":
		if result.is_correct:
			feedback_label.text = "CORRECT!"
			feedback_label.add_theme_color_override("font_color", Color(0.12, 0.53, 0.23, 1.0)) # Premium forest green
		else:
			feedback_label.text = "INCORRECT!\nThe correct answer was: %s" % result.correct_answer
			feedback_label.add_theme_color_override("font_color", Color(0.76, 0.18, 0.18, 1.0)) # Premium deep red
	else:
		# Chord feedback revealing the true name of that chord!
		if result.is_correct:
			feedback_label.text = "CORRECT!\nYou identified the notes %s,\nwhich form a %s chord!" % [result.correct_answer, result.chord_name]
			feedback_label.add_theme_color_override("font_color", Color(0.12, 0.53, 0.23, 1.0))
		else:
			feedback_label.text = "INCORRECT!\nThe correct notes were: %s\nThese notes form a %s chord." % [result.correct_answer, result.chord_name]
			feedback_label.add_theme_color_override("font_color", Color(0.76, 0.18, 0.18, 1.0))

	next_button.grab_focus.call_deferred()

func _on_next_pressed() -> void:
	if GameManager.advance():
		update_question_ui()
	else:
		TransitionManager.fade_to_scene("res://src/scenes/Results.tscn")

func apply_classy_theme(node: Node) -> void:
	var font_bold = load("res://src/assets/fonts/Cinzel-Bold.ttf")
	var font_regular = load("res://src/assets/fonts/Cinzel-Regular.ttf")

	var theme = Theme.new()
	theme.default_font = font_regular
	self.theme = theme

	_override_title_fonts(self, font_bold)

func _override_title_fonts(n: Node, font_bold: Font) -> void:
	if n is Label:
		n.add_theme_color_override("font_color", Color(0.12, 0.12, 0.14, 1)) # Global graphite coloring!
		if "Title" in n.name or "GameOver" in n.name or "Progress" in n.name or "Header" in n.name:
			n.add_theme_font_override("font", font_bold)
	for child in n.get_children():
		_override_title_fonts(child, font_bold)
