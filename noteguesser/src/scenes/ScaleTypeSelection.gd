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
	var font_regular = load("res://src/assets/fonts/Cinzel-Regular.ttf")

	var theme = Theme.new()
	theme.default_font = font_regular
	self.theme = theme

	_override_title_fonts(self, font_bold)

func _override_title_fonts(n: Node, font_bold: Font) -> void:
	if n is Label:
		if "Title" in n.name or "GameOver" in n.name or "Progress" in n.name or "Header" in n.name or "ScaleTitle" in n.name:
			n.add_theme_font_override("font", font_bold)
	for child in n.get_children():
		_override_title_fonts(child, font_bold)
