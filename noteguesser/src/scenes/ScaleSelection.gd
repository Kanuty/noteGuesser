extends Control

func _ready() -> void:
	# Connect back button
	$MainLayout/BackButton.pressed.connect(_on_back_pressed)

	# Dynamically connect all scale buttons
	var grid = $MainLayout/GridContainer
	for btn in grid.get_children():
		if btn is Button:
			btn.pressed.connect(_on_scale_pressed.bind(btn.text))

func _on_scale_pressed(scale_name: String) -> void:
	# Extract root name (e.g. "C Major" -> "C", "#F Major" -> "#F")
	var root = scale_name.split(" ")[0]
	GameManager.current_scale = root
	get_tree().change_scene_to_file("res://src/scenes/DifficultySelection.tscn")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://src/scenes/ClefSelection.tscn")
