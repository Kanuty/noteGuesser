extends Control

# This component draws a pulsing neon-gold border around its parent button,
# with a downward pointer arrow and an italicized "start here" label above.

var target_node: Control
var font_medium: Font
var pulse_val: float = 1.0

func _ready() -> void:
	target_node = get_parent() as Control
	font_medium = load("res://src/assets/fonts/Montserrat-Medium.ttf") # Use clean Montserrat font for clean small text

	# Set size to match parent so it overlays perfectly
	anchor_right = 1.0
	anchor_bottom = 1.0
	offset_left = 0
	offset_right = 0
	offset_top = 0
	offset_bottom = 0
	mouse_filter = Control.MOUSE_FILTER_IGNORE # Make sure it is completely click-through!

	# Continuous soft pulsing Tween animation!
	var tween = create_tween().set_loops()
	tween.tween_method(set_pulse_val, 0.4, 1.0, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_method(set_pulse_val, 1.0, 0.4, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func set_pulse_val(v: float) -> void:
	pulse_val = v
	queue_redraw()

func _draw() -> void:
	if not target_node:
		return

	var size_rect = target_node.size
	var gold_color = Color(0.95, 0.8, 0.4, pulse_val)

	# 1. Pulsing Neon Glow outer border
	var pad = 4.0
	var draw_r = Rect2(-pad, -pad, size_rect.x + pad * 2, size_rect.y + pad * 2)
	draw_rect(draw_r, gold_color, false, 2.5) # Thickness 2.5px

	# 2. Draw italicized subtle label text "start here" centered above the button
	var text = "start here"
	var font_size = 13

	# Montserrat is not italic by default, but we can draw it slanted or just styled beautifully!
	# We will draw the string manually:
	var text_size = font_medium.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	var label_pos = Vector2((size_rect.x - text_size.x) / 2.0, -18)

	draw_string(font_medium, label_pos, text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size, gold_color)

	# 3. Draw downward pointing indicator arrow: ▾
	var arrow = "▾"
	var arrow_size = font_medium.get_string_size(arrow, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	var arrow_pos = Vector2((size_rect.x - arrow_size.x) / 2.0, -6)

	draw_string(font_medium, arrow_pos, arrow, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size, gold_color)

static func add_to(control_node: Control) -> void:
	if not control_node:
		return
	var highlight = load("res://src/components/RecommendHighlight.gd").new()
	control_node.add_child(highlight)
