extends Control

func _ready() -> void:
	$CenterContainer/VBoxContainer/GClefButton.pressed.connect(_on_g_clef_pressed)
	$CenterContainer/VBoxContainer/FClefButton.pressed.connect(_on_f_clef_pressed)
	$CenterContainer/VBoxContainer/BackButton.pressed.connect(_on_back_pressed)

	apply_classy_theme(self)

func _on_g_clef_pressed() -> void:
	GameManager.current_clef = "G"
	TransitionManager.fade_to_scene("res://src/scenes/ScaleSelection.tscn")

func _on_f_clef_pressed() -> void:
	GameManager.current_clef = "F"
	TransitionManager.fade_to_scene("res://src/scenes/ScaleSelection.tscn")

func _on_back_pressed() -> void:
	TransitionManager.fade_to_scene("res://src/scenes/MainMenu.tscn")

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
