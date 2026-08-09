extends Control

func _ready() -> void:
	$CenterContainer/VBoxContainer/SingleButton.pressed.connect(_on_single_pressed)
	$CenterContainer/VBoxContainer/ChordsButton.pressed.connect(_on_chords_pressed)
	$CenterContainer/VBoxContainer/BackButton.pressed.connect(_on_back_pressed)

func _on_single_pressed() -> void:
	GameManager.start_new_game(GameManager.current_clef, "Single")
	get_tree().change_scene_to_file("res://src/scenes/Game.tscn")

func _on_chords_pressed() -> void:
	GameManager.start_new_game(GameManager.current_clef, "Chords")
	get_tree().change_scene_to_file("res://src/scenes/Game.tscn")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://src/scenes/ScaleSelection.tscn")
