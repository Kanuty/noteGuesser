extends Control

func _ready() -> void:
	$CenterContainer/VBoxContainer/PlayButton.pressed.connect(_on_play_pressed)
	$CenterContainer/VBoxContainer/ExitButton.pressed.connect(_on_exit_pressed)

	apply_classy_theme(self)

func _on_play_pressed() -> void:
	TransitionManager.fade_to_scene("res://src/scenes/ClefSelection.tscn")

func _on_exit_pressed() -> void:
	get_tree().quit()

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
