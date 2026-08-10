extends Control

const NoteStaffScript = preload("res://src/components/NoteStaff.gd")

@onready var score_label = $MainLayout/ScoreLabel
@onready var mistakes_scroll = $MainLayout/ScrollContainer
@onready var mistakes_container = $MainLayout/ScrollContainer/MistakesContainer
@onready var no_mistakes_label = $MainLayout/NoMistakesLabel

@onready var play_again_button = $MainLayout/ButtonLayout/PlayAgainButton
@onready var main_menu_button = $MainLayout/ButtonLayout/MainMenuButton

func _ready() -> void:
	play_again_button.pressed.connect(_on_play_again_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)

	display_results()

	apply_classy_theme(self)

func display_results() -> void:
	var total = GameManager.history.size()
	var score = GameManager.score
	var percent = int((float(score) / float(total)) * 100.0) if total > 0 else 0

	score_label.text = "Score: %d / %d (%d%%)" % [score, total, percent]

	# Clear previous mistakes UI
	for child in mistakes_container.get_children():
		child.queue_free()

	var mistakes_count = 0
	for item in GameManager.history:
		if not item.is_correct:
			mistakes_count += 1

			# Add a panel background for each mistake card to make it look nice
			var panel = PanelContainer.new()
			panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL

			# Horizontal layout inside the card
			var inner_hbox = HBoxContainer.new()
			inner_hbox.add_theme_constant_override("separation", 20)
			panel.add_child(inner_hbox)

			# Create NoteStaff instance using preloaded script to guarantee reliability
			var staff = Control.new()
			staff.set_script(NoteStaffScript)
			# Wider staff viewport (300px width) to perfectly avoid squashing key signatures like B Major
			staff.custom_minimum_size = Vector2(300, 110)
			staff.clef = item.clef
			staff.scale_name = GameManager.current_scale
			staff.chord_notes = item.chord_notes # Draws full chord if chord_notes is populated!
			staff.position_val = item.position
			staff.accidental = item.accidental

			# Paper-Cream / Graphite visual design for staff inside results list
			staff.line_color = Color(0.12, 0.12, 0.14, 1) # Dark graphite lines
			staff.line_spacing = 10.0 # Compact spacing for results

			# Details Label
			var label = Label.new()
			if item.has("chord_name") and item.chord_name != "":
				label.text = "Chord: %s\nCorrect Notes: %s\nYour Guess:   %s" % [
					item.chord_name,
					item.correct_answer,
					item.user_answer if item.user_answer.strip_edges() != "" else "(Empty)"
				]
			else:
				label.text = "Correct Note:  %s\nYour Guess:    %s" % [
					item.correct_answer,
					item.user_answer if item.user_answer.strip_edges() != "" else "(Empty)"
				]

			label.add_theme_color_override("font_color", Color(0.12, 0.12, 0.14, 1)) # Dark graphite text
			label.add_theme_font_size_override("font_size", 16)
			label.size_flags_vertical = Control.SIZE_SHRINK_CENTER

			inner_hbox.add_child(staff)
			inner_hbox.add_child(label)

			mistakes_container.add_child(panel)

	if mistakes_count == 0:
		mistakes_scroll.visible = false
		no_mistakes_label.visible = true
	else:
		mistakes_scroll.visible = true
		no_mistakes_label.visible = false

func _on_play_again_pressed() -> void:
	# Restart with same clef and difficulty
	GameManager.start_new_game(GameManager.current_clef, GameManager.current_difficulty)
	TransitionManager.fade_to_scene("res://src/scenes/Game.tscn")

func _on_main_menu_pressed() -> void:
	TransitionManager.fade_to_scene("res://src/scenes/MainMenu.tscn")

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
		if "Title" in n.name or "GameOver" in n.name or "Progress" in n.name or "Header" in n.name or "Score" in n.name:
			n.add_theme_font_override("font", font_bold)
	for child in n.get_children():
		_override_title_fonts(child, font_bold)
