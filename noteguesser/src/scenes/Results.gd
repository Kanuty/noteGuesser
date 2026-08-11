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

		n.add_theme_constant_override("outline_size", 2) # Very subtle outline thickness

		if is_on_dark:
			n.add_theme_color_override("outline_color", Color(0.1, 0.1, 0.12, 0.5)) # Translucent dark outline
			if "Title" in n.name or "GameOver" in n.name or "Progress" in n.name or "Header" in n.name or "Score" in n.name:
				n.add_theme_color_override("font_color", metallic_gold) # Warm Metallic Gold
			else:
				n.add_theme_color_override("font_color", metallic_silver) # Metallic Silver
		else:
			n.add_theme_color_override("outline_color", Color(1.0, 0.98, 0.95, 0.7)) # Translucent light outline
			n.add_theme_color_override("font_color", dark_graphite) # Dark Graphite

	elif n is Button or n is CheckButton:
		n.add_theme_color_override("font_color", metallic_silver)
		n.add_theme_color_override("font_hover_color", metallic_gold)
		n.add_theme_color_override("font_pressed_color", metallic_gold)
		n.add_theme_color_override("font_focus_color", metallic_silver)

		n.add_theme_constant_override("outline_size", 2) # Subtle outline
		n.add_theme_color_override("outline_color", Color(0.08, 0.08, 0.1, 0.5)) # Soft drop outline

	for child in n.get_children():
		_style_hierarchy_colors(child)
