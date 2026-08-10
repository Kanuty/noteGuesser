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

	var theme = Theme.new()
	theme.default_font = font_body
	self.theme = theme

	_override_title_fonts(self, font_title)

func _override_title_fonts(n: Node, font_title: Font) -> void:
	if n is Label:
		if "Title" in n.name or "GameOver" in n.name or "Progress" in n.name or "Header" in n.name:
			n.add_theme_font_override("font", font_title)
	for child in n.get_children():
		_override_title_fonts(child, font_title)
