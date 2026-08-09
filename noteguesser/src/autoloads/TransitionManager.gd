extends Node

var canvas_layer: CanvasLayer
var rect: ColorRect

func _ready() -> void:
	# Keep this node running when scene tree is paused/changed
	process_mode = Node.PROCESS_MODE_ALWAYS

	# Instantiate CanvasLayer and ColorRect dynamically
	canvas_layer = CanvasLayer.new()
	canvas_layer.layer = 128 # High layer to render on top of EVERYTHING
	add_child(canvas_layer)

	rect = ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.color = Color(0.06, 0.03, 0.12, 0.0) # Transparent deep dark purple
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE # Don't block input initially
	canvas_layer.add_child(rect)

func fade_to_scene(target_path: String) -> void:
	# Block inputs during transition to avoid double-press bugs
	rect.mouse_filter = Control.MOUSE_FILTER_STOP

	var tween = create_tween()
	# Fade to solid dark purple (0.1s)
	tween.tween_property(rect, "color:a", 1.0, 0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	# Change scene
	tween.tween_callback(func(): get_tree().change_scene_to_file(target_path))
	# Fade back to transparent (0.1s)
	tween.tween_property(rect, "color:a", 0.0, 0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	# Unlock inputs
	tween.tween_callback(func(): rect.mouse_filter = Control.MOUSE_FILTER_IGNORE)
