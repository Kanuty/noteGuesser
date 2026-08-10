extends Control

func _ready() -> void:
	$CenterContainer/VBoxContainer/SingleButton.pressed.connect(_on_single_pressed)
	$CenterContainer/VBoxContainer/ChordsButton.pressed.connect(_on_chords_pressed)
	$CenterContainer/VBoxContainer/BackButton.pressed.connect(_on_back_pressed)

	apply_classy_theme(self)

func _on_single_pressed() -> void:
	GameManager.start_new_game(GameManager.current_clef, "Single")
	TransitionManager.fade_to_scene("res://src/scenes/Game.tscn")

func _on_chords_pressed() -> void:
	GameManager.start_new_game(GameManager.current_clef, "Chords")
	TransitionManager.fade_to_scene("res://src/scenes/Game.tscn")

func _on_back_pressed() -> void:
	TransitionManager.fade_to_scene("res://src/scenes/ScaleSelection.tscn")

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
