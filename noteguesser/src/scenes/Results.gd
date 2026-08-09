extends Control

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
			inner_hbox.add_theme_constant_override("separation", 30)
			panel.add_child(inner_hbox)

			# Create NoteStaff instance
			var staff = NoteStaff.new()
			staff.custom_minimum_size = Vector2(200, 100)
			staff.clef = item.clef
			staff.position_val = item.position
			staff.accidental = item.accidental
			staff.line_color = Color(0.12, 0.12, 0.12, 1)
			staff.line_spacing = 10.0 # Compact spacing for results

			# Details Label
			var label = Label.new()
			label.text = "Correct Answer:  %s\nYour Guess:      %s" % [
				item.correct_answer,
				item.user_answer if item.user_answer.strip_edges() != "" else "(Empty)"
			]
			label.add_theme_color_override("font_color", Color(0.15, 0.15, 0.15, 1))
			label.add_theme_font_size_override("font_size", 18)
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
	get_tree().change_scene_to_file("res://src/scenes/Game.tscn")

func _on_main_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://src/scenes/MainMenu.tscn")
