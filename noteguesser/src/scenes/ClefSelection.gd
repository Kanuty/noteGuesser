extends Control

func _ready() -> void:
	$CenterContainer/VBoxContainer/GClefButton.pressed.connect(_on_g_clef_pressed)
	$CenterContainer/VBoxContainer/FClefButton.pressed.connect(_on_f_clef_pressed)
	$CenterContainer/VBoxContainer/BackButton.pressed.connect(_on_back_pressed)

func _on_g_clef_pressed() -> void:
	GameManager.current_clef = "G"
	get_tree().change_scene_to_file("res://src/scenes/DifficultySelection.tscn")

func _on_f_clef_pressed() -> void:
	GameManager.current_clef = "F"
	get_tree().change_scene_to_file("res://src/scenes/DifficultySelection.tscn")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://src/scenes/MainMenu.tscn")
