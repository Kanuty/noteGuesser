extends Control

func _ready() -> void:
	$CenterContainer/VBoxContainer/GClefButton.pressed.connect(_on_g_clef_pressed)
	$CenterContainer/VBoxContainer/FClefButton.pressed.connect(_on_f_clef_pressed)
	$CenterContainer/VBoxContainer/BackButton.pressed.connect(_on_back_pressed)

	apply_classy_theme(self)

func _on_g_clef_pressed() -> void:
	GameManager.current_clef = "G"
	TransitionManager.fade_to_scene("res://src/scenes/ScaleTypeSelection.tscn")

func _on_f_clef_pressed() -> void:
	GameManager.current_clef = "F"
	TransitionManager.fade_to_scene("res://src/scenes/ScaleTypeSelection.tscn")

func _on_back_pressed() -> void:
	TransitionManager.fade_to_scene("res://src/scenes/MainMenu.tscn")

func apply_classy_theme(node: Node) -> void:
	var font_bold = load("res://src/assets/fonts/Cinzel-Bold.ttf")
	var font_regular = load("res://src/assets/fonts/Cinzel-Regular.ttf")

	var theme = Theme.new()
	theme.default_font = font_regular
	self.theme = theme

	_override_title_fonts(self, font_bold)

func _override_title_fonts(n: Node, font_bold: Font) -> void:
	if n is Label:
		n.add_theme_color_override("font_color", Color(0.12, 0.12, 0.14, 1)) # Global graphite coloring!
		if "Title" in n.name or "GameOver" in n.name or "Progress" in n.name or "Header" in n.name:
			n.add_theme_font_override("font", font_bold)
	for child in n.get_children():
		_override_title_fonts(child, font_bold)
