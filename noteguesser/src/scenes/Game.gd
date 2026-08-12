extends Control

var current_question: Dictionary = {}
var showing_feedback: bool = false

# Selected accidental prefix: "bb", "b", "", "#", "##" (Natural ♮ corresponds to empty "")
var active_modifier: String = ""
var input_notes: Array = []

@onready var progress_label = $MainLayout/HeaderLayout/ProgressLabel
@onready var exit_button = $MainLayout/HeaderLayout/ExitButton
@onready var note_staff = $MainLayout/StaffPanel/StaffContainer/NoteStaff
@onready var scale_notes_label = $MainLayout/ScaleNotesLabel
@onready var instruction_label = $MainLayout/InputContainer/InstructionLabel

@onready var line_edit = $MainLayout/InputContainer/DisplayLayout/LineEdit
@onready var delete_button = $MainLayout/InputContainer/DisplayLayout/DeleteButton
@onready var submit_button = $MainLayout/InputContainer/DisplayLayout/SubmitButton

# Modifier buttons
@onready var db_flat_btn = $MainLayout/InputContainer/ModifierRow/DoubleFlatBtn
@onready var flat_btn = $MainLayout/InputContainer/ModifierRow/FlatBtn
@onready var natural_btn = $MainLayout/InputContainer/ModifierRow/NaturalBtn
@onready var sharp_btn = $MainLayout/InputContainer/ModifierRow/SharpBtn
@onready var db_sharp_btn = $MainLayout/InputContainer/ModifierRow/DoubleSharpBtn

# Letter buttons
@onready var a_btn = $MainLayout/InputContainer/LetterRow/ABtn
@onready var b_btn = $MainLayout/InputContainer/LetterRow/BBtn
@onready var c_btn = $MainLayout/InputContainer/LetterRow/CBtn
@onready var d_btn = $MainLayout/InputContainer/LetterRow/DBtn
@onready var e_btn = $MainLayout/InputContainer/LetterRow/EBtn
@onready var f_btn = $MainLayout/InputContainer/LetterRow/FBtn
@onready var g_btn = $MainLayout/InputContainer/LetterRow/GBtn

@onready var feedback_panel = $MainLayout/FeedbackPanel
@onready var feedback_label = $MainLayout/FeedbackPanel/FeedbackLayout/FeedbackLabel
@onready var next_button = $MainLayout/FeedbackPanel/FeedbackLayout/NextButton

func _ready() -> void:
	# Wire modifier buttons
	db_flat_btn.pressed.connect(_on_modifier_pressed.bind("bb"))
	flat_btn.pressed.connect(_on_modifier_pressed.bind("b"))
	natural_btn.pressed.connect(_on_modifier_pressed.bind(""))
	sharp_btn.pressed.connect(_on_modifier_pressed.bind("#"))
	db_sharp_btn.pressed.connect(_on_modifier_pressed.bind("##"))

	# Wire letter buttons
	a_btn.pressed.connect(_on_letter_pressed.bind("A"))
	b_btn.pressed.connect(_on_letter_pressed.bind("B"))
	c_btn.pressed.connect(_on_letter_pressed.bind("C"))
	d_btn.pressed.connect(_on_letter_pressed.bind("D"))
	e_btn.pressed.connect(_on_letter_pressed.bind("E"))
	f_btn.pressed.connect(_on_letter_pressed.bind("F"))
	g_btn.pressed.connect(_on_letter_pressed.bind("G"))

	delete_button.pressed.connect(_on_delete_pressed)
	submit_button.pressed.connect(_on_submit_pressed)
	next_button.pressed.connect(_on_next_pressed)
	exit_button.pressed.connect(_on_exit_pressed)

	feedback_panel.visible = false
	update_question_ui()

	apply_classy_theme(self)
	_update_modifier_visual_selection()

func _on_modifier_pressed(mod: String) -> void:
	if showing_feedback:
		return
	active_modifier = mod
	_update_modifier_visual_selection()

func _on_letter_pressed(letter: String) -> void:
	if showing_feedback:
		return

	# Build the combined note, e.g. "#C" or "bB" or just "A"
	var combined = active_modifier + letter
	input_notes.append(combined)

	# Reset active modifier to Natural (None) after a letter is clicked
	active_modifier = ""
	_update_modifier_visual_selection()
	_update_display_input()

func _on_delete_pressed() -> void:
	if showing_feedback:
		return
	if input_notes.size() > 0:
		input_notes.remove_at(input_notes.size() - 1)
		_update_display_input()

func _update_display_input() -> void:
	if input_notes.size() == 0:
		line_edit.text = ""
	else:
		line_edit.text = ", ".join(input_notes)

func _update_modifier_visual_selection() -> void:
	# Define normal vs selected visual states dynamically
	var selected_border_color = Color(0.95, 0.8, 0.4, 0.9) # Gold
	var normal_border_color = Color(0.75, 0.75, 0.8, 0.9) # Silver

	var mod_map = {
		"bb": db_flat_btn,
		"b": flat_btn,
		"": natural_btn,
		"#": sharp_btn,
		"##": db_sharp_btn
	}

	for mod_key in mod_map.keys():
		var btn = mod_map[mod_key]
		if mod_key == active_modifier:
			btn.add_theme_color_override("font_color", Color(0.95, 0.8, 0.4, 1.0))
		else:
			btn.add_theme_color_override("font_color", Color(0.85, 0.85, 0.9, 1.0))

func update_question_ui() -> void:
	current_question = GameManager.get_current_question()
	if current_question.is_empty():
		return

	progress_label.text = "Question %d / 10  (Scale: %s %s)" % [GameManager.current_question_index + 1, GameManager.current_scale, GameManager.current_scale_type]

	# Format and display the active scale notes dynamically as an educational guide!
	var scale_notes = GameManager.get_active_scale_notes()
	var scale_str = " - ".join(scale_notes)
	scale_notes_label.text = "Scale Notes: " + scale_str

	# Update key signature scale name
	note_staff.scale_name = GameManager.current_scale

	# Handle single note vs chord rendering
	if GameManager.current_difficulty == "Single":
		note_staff.chord_notes = []
		note_staff.clef = current_question.clef
		note_staff.position_val = current_question.position
		note_staff.accidental = current_question.accidental

		instruction_label.text = "Select a modifier (sharp/flat/natural), then click the Letter Button to enter your note guess."
	else:
		# Chord mode
		note_staff.clef = current_question.clef
		note_staff.chord_notes = current_question.chord_notes

		instruction_label.text = "Identify all 3 notes of the chord. Build them sequentially, then press Submit."

	# Reset input state
	input_notes.clear()
	active_modifier = ""
	_update_display_input()
	_update_modifier_visual_selection()

	submit_button.disabled = false
	feedback_panel.visible = false
	showing_feedback = false

	_set_input_buttons_disabled(false)

func _set_input_buttons_disabled(disabled_state: bool) -> void:
	# Disable letters and modifiers during feedback so they can't double-submit
	db_flat_btn.disabled = disabled_state
	flat_btn.disabled = disabled_state
	natural_btn.disabled = disabled_state
	sharp_btn.disabled = disabled_state
	db_sharp_btn.disabled = disabled_state

	a_btn.disabled = disabled_state
	b_btn.disabled = disabled_state
	c_btn.disabled = disabled_state
	d_btn.disabled = disabled_state
	e_btn.disabled = disabled_state
	f_btn.disabled = disabled_state
	g_btn.disabled = disabled_state
	delete_button.disabled = disabled_state

func _on_submit_pressed() -> void:
	if showing_feedback:
		return
	if input_notes.size() == 0:
		return

	# Combine input notes into a single comma-separated string for GameManager evaluation
	var ans = ", ".join(input_notes)
	_submit_answer(ans)

func _on_exit_pressed() -> void:
	TransitionManager.fade_to_scene("res://src/scenes/MainMenu.tscn")

func _submit_answer(ans: String) -> void:
	showing_feedback = true
	submit_button.disabled = true
	_set_input_buttons_disabled(true)

	var result = GameManager.submit_answer(ans)
	feedback_panel.visible = true

	# Play the correct musical notes procedurally!
	if GameManager.current_difficulty == "Single":
		AudioManager.play_note_sound(current_question.clef, current_question.position, current_question.accidental)
	else:
		AudioManager.play_chord_sound(current_question.clef, current_question.chord_notes)

	# Success (Green) and Error (Red) feedback labels are highly saturated and clean
	var g_color = Color(0.1, 0.85, 0.3, 1.0) # Saturated Neon Emerald
	var r_color = Color(0.95, 0.2, 0.3, 1.0) # Saturated Neon Crimson

	if GameManager.current_difficulty == "Single":
		if result.is_correct:
			feedback_label.text = "CORRECT!"
			feedback_label.add_theme_color_override("font_color", g_color)
		else:
			feedback_label.text = "INCORRECT!\nThe correct answer was: %s" % result.correct_answer
			feedback_label.add_theme_color_override("font_color", r_color)
	else:
		# Chord feedback revealing the true name of that chord!
		if result.is_correct:
			feedback_label.text = "CORRECT!\nYou identified the notes %s,\nwhich form a %s chord!" % [result.correct_answer, result.chord_name]
			feedback_label.add_theme_color_override("font_color", g_color)
		else:
			feedback_label.text = "INCORRECT!\nThe correct notes were: %s\nThese notes form a %s chord." % [result.correct_answer, result.chord_name]
			feedback_label.add_theme_color_override("font_color", r_color)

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

		# Resolve text color
		var f_color = dark_graphite
		if is_on_dark:
			if "Title" in n.name or "GameOver" in n.name or "Progress" in n.name or "Header" in n.name:
				f_color = metallic_gold
			else:
				f_color = metallic_silver

		n.add_theme_color_override("font_color", f_color)

	elif n is Button or n is CheckButton:
		n.add_theme_color_override("font_color", metallic_silver)
		n.add_theme_color_override("font_hover_color", metallic_gold)
		n.add_theme_color_override("font_pressed_color", metallic_gold)
		n.add_theme_color_override("font_focus_color", metallic_silver)

	for child in n.get_children():
		_style_hierarchy_colors(child)
