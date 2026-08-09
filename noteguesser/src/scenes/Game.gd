extends Control

var current_question: Dictionary = {}
var showing_feedback: bool = false

@onready var progress_label = $MainLayout/ProgressLabel
@onready var note_staff = $MainLayout/StaffContainer/NoteStaff
@onready var line_edit = $MainLayout/InputContainer/AnswerLayout/LineEdit
@onready var submit_button = $MainLayout/InputContainer/AnswerLayout/SubmitButton

@onready var feedback_panel = $MainLayout/FeedbackPanel
@onready var feedback_label = $MainLayout/FeedbackPanel/FeedbackLayout/FeedbackLabel
@onready var next_button = $MainLayout/FeedbackPanel/FeedbackLayout/NextButton

func _ready() -> void:
	submit_button.pressed.connect(_on_submit_pressed)
	line_edit.text_submitted.connect(_on_text_submitted)
	next_button.pressed.connect(_on_next_pressed)

	feedback_panel.visible = false
	update_question_ui()

func update_question_ui() -> void:
	current_question = GameManager.get_current_question()
	if current_question.is_empty():
		return

	progress_label.text = "Question %d / 10" % (GameManager.current_question_index + 1)

	# Update procedural staff properties
	note_staff.clef = current_question.clef
	note_staff.position_val = current_question.position
	note_staff.accidental = current_question.accidental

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

func _submit_answer(ans: String) -> void:
	if ans.strip_edges() == "":
		return

	showing_feedback = true
	line_edit.editable = false
	submit_button.disabled = true

	var result = GameManager.submit_answer(ans)
	feedback_panel.visible = true

	if result.is_correct:
		feedback_label.text = "CORRECT!"
		feedback_label.add_theme_color_override("font_color", Color(0.12, 0.53, 0.23, 1))
	else:
		feedback_label.text = "INCORRECT!\nThe correct answer was: %s" % result.correct_answer
		feedback_label.add_theme_color_override("font_color", Color(0.76, 0.18, 0.18, 1))

	next_button.grab_focus.call_deferred()

func _on_next_pressed() -> void:
	if GameManager.advance():
		update_question_ui()
	else:
		get_tree().change_scene_to_file("res://src/scenes/Results.tscn")
