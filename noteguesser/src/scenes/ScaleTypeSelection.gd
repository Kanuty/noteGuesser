extends Control

var selected_type: String = "Major"

@onready var desc_title_label = $MainLayout/HBoxContainer/DescPanel/VBoxContainer/ScaleTitle
@onready var desc_category_label = $MainLayout/HBoxContainer/DescPanel/VBoxContainer/ScaleCategory
@onready var desc_body_label = $MainLayout/HBoxContainer/DescPanel/VBoxContainer/ScaleDesc
@onready var confirm_button = $MainLayout/HBoxContainer/DescPanel/VBoxContainer/ConfirmButton

func _ready() -> void:
	$MainLayout/HeaderLayout/BackButton.pressed.connect(_on_back_pressed)
	confirm_button.pressed.connect(_on_confirm_pressed)

	# Connect all scale list buttons
	var grid = $MainLayout/HBoxContainer/ScrollContainer/ScaleGrid
	for btn in grid.get_children():
		if btn is Button:
			btn.pressed.connect(_on_scale_type_pressed.bind(btn.text))

	update_description_panel()
	apply_classy_theme(self)

func _on_scale_type_pressed(type_name: String) -> void:
	selected_type = type_name
	update_description_panel()

func update_description_panel() -> void:
	var type_data = GameManager.scale_types.get(selected_type, GameManager.scale_types["Major"])
	desc_title_label.text = selected_type + " Scale"
	desc_category_label.text = "Category: " + type_data["category"]
	desc_body_label.text = type_data["desc"]

func _on_confirm_pressed() -> void:
	GameManager.current_scale_type = selected_type
	TransitionManager.fade_to_scene("res://src/scenes/ScaleSelection.tscn")

func _on_back_pressed() -> void:
	TransitionManager.fade_to_scene("res://src/scenes/ClefSelection.tscn")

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
	var dark_graphite = Color(0.12, 0.12, 0.14, 1.0)
	var paper_cream = Color(0.965, 0.945, 0.905, 1.0)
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

		var outline_sz = 6 if ("Title" in n.name or "GameOver" in n.name or "Progress" in n.name or "Header" in n.name or "ScaleTitle" in n.name) else 4
		n.add_theme_constant_override("outline_size", outline_sz)

		if is_on_dark:
			n.add_theme_color_override("outline_color", dark_graphite) # Thick dark border around light text
			if "Title" in n.name or "GameOver" in n.name or "Progress" in n.name or "Header" in n.name or "ScaleTitle" in n.name:
				n.add_theme_color_override("font_color", metallic_gold) # Warm Metallic Gold
			else:
				n.add_theme_color_override("font_color", metallic_silver) # Metallic Silver
		else:
			n.add_theme_color_override("outline_color", paper_cream) # Thick light border around dark text
			n.add_theme_color_override("font_color", dark_graphite) # Dark Graphite

	elif n is Button or n is CheckButton:
		n.add_theme_color_override("font_color", metallic_silver)
		n.add_theme_color_override("font_hover_color", metallic_gold)
		n.add_theme_color_override("font_pressed_color", metallic_gold)
		n.add_theme_color_override("font_focus_color", metallic_silver)

		n.add_theme_constant_override("outline_size", 4)
		n.add_theme_color_override("outline_color", dark_graphite)

	for child in n.get_children():
		_style_hierarchy_colors(child)
