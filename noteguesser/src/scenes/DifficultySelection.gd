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

	# CheckButton: To guarantee it never gets transparent on hover, we use a highly opaque background!
	var style_check_hover = style_hover.duplicate()
	style_check_hover.bg_color = Color(0.12, 0.12, 0.15, 0.95) # 95% opaque! Definitely not transparent!

	theme.set_stylebox("normal", "CheckButton", style_normal)
	theme.set_stylebox("hover", "CheckButton", style_check_hover)
	theme.set_stylebox("pressed", "CheckButton", style_pressed)
	theme.set_stylebox("focus", "CheckButton", style_normal)

	self.theme = theme

	# Recursively configure and verify all label and control colors
	_style_hierarchy_colors(self)

func _style_hierarchy_colors(n: Node) -> void:
	var dark_graphite = Color(0.12, 0.12, 0.14, 1.0)
	var metallic_gold = Color(0.95, 0.8, 0.4, 1.0)
	var metallic_silver = Color(0.85, 0.85, 0.9, 1.0)

	if n is Label:
		var is_on_dark = false
		var p = n.get_parent()
		while p != null and p != self:
			if p is PanelContainer or p is Panel:
				is_on_dark = true
				break
			p = p.get_parent()

		n.add_theme_constant_override("outline_size", 2) # Very subtle outline thickness

		# Resolve text color and make the outline exactly 19% darker than the original color
		var f_color = dark_graphite
		if is_on_dark:
			if "Title" in n.name or "GameOver" in n.name or "Progress" in n.name or "Header" in n.name:
				f_color = metallic_gold
			else:
				f_color = metallic_silver

		var border_color = Color(f_color.r * 0.81, f_color.g * 0.81, f_color.b * 0.81, f_color.a)
		n.add_theme_color_override("font_color", f_color)
		n.add_theme_color_override("outline_color", border_color)

	elif n is Button or n is CheckButton:
		n.add_theme_color_override("font_color", metallic_silver)
		n.add_theme_color_override("font_hover_color", metallic_gold)
		n.add_theme_color_override("font_pressed_color", metallic_gold)
		n.add_theme_color_override("font_focus_color", metallic_silver)

		# Button text outlines are set to be exactly 19% darker than their normal silver color
		n.add_theme_constant_override("outline_size", 2)
		var btn_border = Color(metallic_silver.r * 0.81, metallic_silver.g * 0.81, metallic_silver.b * 0.81, metallic_silver.a)
		n.add_theme_color_override("outline_color", btn_border)

	for child in n.get_children():
		_style_hierarchy_colors(child)
