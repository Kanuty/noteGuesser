extends Control

func _ready() -> void:
	# Connect back button
	$MainLayout/BackButton.pressed.connect(_on_back_pressed)

	# Dynamically connect all scale buttons
	var grid = $MainLayout/GridContainer
	for btn in grid.get_children():
		if btn is Button:
			btn.pressed.connect(_on_scale_pressed.bind(btn.text))

	apply_classy_theme(self)

func _on_scale_pressed(scale_name: String) -> void:
	# Extract root name (e.g. "C Major" -> "C", "#F Major" -> "#F")
	var root = scale_name.split(" ")[0]
	GameManager.current_scale = root
	TransitionManager.fade_to_scene("res://src/scenes/DifficultySelection.tscn")

func _on_back_pressed() -> void:
	TransitionManager.fade_to_scene("res://src/scenes/ClefSelection.tscn")

func apply_classy_theme(node: Node) -> void:
	var font_title = load("res://src/assets/fonts/Cinzel-Medium.ttf")
	var font_body = load("res://src/assets/fonts/Montserrat-Medium.ttf")

	if node is Label:
		if "Title" in node.name or "GameOver" in node.name:
			node.add_theme_font_override("font", font_title)
		else:
			node.add_theme_font_override("font", font_body)
	elif node is Button or node is LineEdit:
		node.add_theme_font_override("font", font_body)

	for child in node.get_children():
		apply_classy_theme(child)
