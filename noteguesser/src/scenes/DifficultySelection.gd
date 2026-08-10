extends Control

func _ready() -> void:
	$CenterContainer/VBoxContainer/SingleButton.pressed.connect(_on_single_pressed)
	$CenterContainer/VBoxContainer/ChordsButton.pressed.connect(_on_chords_pressed)
	$CenterContainer/VBoxContainer/BackButton.pressed.connect(_on_back_pressed)

	var toggle = $CenterContainer/VBoxContainer/ModifiersToggle
	toggle.button_pressed = GameManager.allow_modifiers
	toggle.toggled.connect(_on_toggle_toggled)

	apply_classy_theme(self)

func _on_single_pressed() -> void:
	GameManager.start_new_game(GameManager.current_clef, "Single")
	TransitionManager.fade_to_scene("res://src/scenes/Game.tscn")

func _on_chords_pressed() -> void:
	GameManager.start_new_game(GameManager.current_clef, "Chords")
	TransitionManager.fade_to_scene("res://src/scenes/Game.tscn")

func _on_back_pressed() -> void:
	TransitionManager.fade_to_scene("res://src/scenes/ScaleTypeSelection.tscn")

func _on_toggle_toggled(pressed: bool) -> void:
	GameManager.allow_modifiers = pressed

func apply_classy_theme(node: Node) -> void:
	var font_bold = load("res://src/assets/fonts/Cinzel-Bold.ttf")

	# Create luxury unified Theme
	var theme = Theme.new()
	theme.default_font = font_bold # Force strictly BOLD font everywhere

	# Fluid musical buttons with 65% transparency (at least 30% transparent!)
	var style_normal = StyleBoxFlat.new()
	style_normal.bg_color = Color(0.12, 0.12, 0.15, 0.35) # 35% opacity (65% transparent)
	style_normal.border_width_left = 2
	style_normal.border_width_right = 2
	style_normal.border_width_top = 2
	style_normal.border_width_bottom = 2
	style_normal.border_color = Color(0.75, 0.75, 0.8, 0.9) # Glowing Silver border
	style_normal.corner_radius_top_left = 22
	style_normal.corner_radius_top_right = 10
	style_normal.corner_radius_bottom_right = 18
	style_normal.corner_radius_bottom_left = 26
	style_normal.shadow_color = Color(0.1, 0.1, 0.12, 0.15)
	style_normal.shadow_size = 4

	var style_hover = style_normal.duplicate()
	style_hover.bg_color = Color(0.12, 0.12, 0.15, 0.50) # Highlight: slightly more opaque
	style_hover.border_color = Color(0.9, 0.75, 0.4, 0.9) # Glowing Gold border on hover!

	var style_pressed = style_normal.duplicate()
	style_pressed.bg_color = Color(0.12, 0.12, 0.15, 0.65)

	theme.set_stylebox("normal", "Button", style_normal)
	theme.set_stylebox("hover", "Button", style_hover)
	theme.set_stylebox("pressed", "Button", style_pressed)
	theme.set_stylebox("focus", "Button", style_normal)

	self.theme = theme

	# Recursively configure and verify all label and control colors
	_style_hierarchy_colors(self)

func _style_hierarchy_colors(n: Node) -> void:
	if n is Label:
		var is_on_dark = false
		var p = n.get_parent()
		while p != null and p != self:
			if p is PanelContainer or p is Panel:
				is_on_dark = true
				break
			p = p.get_parent()

		if is_on_dark:
			if "Title" in n.name or "GameOver" in n.name or "Progress" in n.name or "Header" in n.name:
				n.add_theme_color_override("font_color", Color(0.95, 0.8, 0.4, 1.0)) # Warm Metallic Gold
			else:
				n.add_theme_color_override("font_color", Color(0.85, 0.85, 0.9, 1.0)) # Metallic Silver
		else:
			n.add_theme_color_override("font_color", Color(0.12, 0.12, 0.14, 1.0)) # Dark Graphite

	elif n is Button:
		n.add_theme_color_override("font_color", Color(0.85, 0.85, 0.9, 1.0))
		n.add_theme_color_override("font_hover_color", Color(0.95, 0.8, 0.4, 1.0))
		n.add_theme_color_override("font_focus_color", Color(0.95, 0.8, 0.4, 1.0))

	for child in n.get_children():
		_style_hierarchy_colors(child)
