extends Control

func _ready() -> void:
	$CenterContainer/VBoxContainer/SingleButton.pressed.connect(_on_single_pressed)
	$CenterContainer/VBoxContainer/BackButton.pressed.connect(_on_back_pressed)

	# Disable chords button per instructions ("For now only single notes will be playable")
	var chords_btn = $CenterContainer/VBoxContainer/ChordsButton
	chords_btn.disabled = true
	chords_btn.tooltip_text = "Chords mode is coming soon!"

func _on_single_pressed() -> void:
	GameManager.start_new_game(GameManager.current_clef, "Single")
	get_tree().change_scene_to_file("res://src/scenes/Game.tscn")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://src/scenes/ClefSelection.tscn")
