extends Control
class_name LiquidGlassBackground

# Colors for our high-class paper-cream, graphite, and silver theme
var color_graphite = Color(0.20, 0.20, 0.24, 0.055) # Soft charcoal graphite shadow
var color_silver = Color(0.68, 0.70, 0.74, 0.05)    # Elegant cool metallic silver
var color_paper_light = Color(1.0, 0.99, 0.97, 0.08) # Warm glowing paper highlights

# Blob positions and velocities
var blob_positions = []
var blob_velocities = []
var blob_colors = []
var blob_radii = []

# Time accumulator for smooth pulsing animations
var time: float = 0.0

func _ready() -> void:
	anchor_right = 1.0
	anchor_bottom = 1.0

	# Initialize 4 glowing blobs
	blob_colors = [color_graphite, color_silver, color_paper_light, color_graphite]
	blob_radii = [260.0, 210.0, 190.0, 240.0]

	# Initial random positions
	randomize()
	for i in range(4):
		var rx = randf() * size.x if size.x > 0 else randf() * 1024.0
		var ry = randf() * size.y if size.y > 0 else randf() * 600.0
		blob_positions.append(Vector2(rx, ry))

		# Small velocities
		var angle = randf() * 2.0 * PI
		var speed = 12.0 + randf() * 12.0
		blob_velocities.append(Vector2(cos(angle) * speed, sin(angle) * speed))

func _process(delta: float) -> void:
	time += delta

	# Update positions and bounce off boundaries
	var w = size.x if size.x > 0 else 1024.0
	var h = size.y if size.y > 0 else 600.0

	for i in range(blob_positions.size()):
		blob_positions[i] += blob_velocities[i] * delta

		# Bounce boundaries
		if blob_positions[i].x < 0 or blob_positions[i].x > w:
			blob_velocities[i].x *= -1.0
			blob_positions[i].x = clamp(blob_positions[i].x, 0.0, w)
		if blob_positions[i].y < 0 or blob_positions[i].y > h:
			blob_velocities[i].y *= -1.0
			blob_positions[i].y = clamp(blob_positions[i].y, 0.0, h)

	queue_redraw()

func _draw() -> void:
	var w = size.x
	var h = size.y

	# 1. Base dark background (Warm luxury paper cream backdrop)
	draw_rect(Rect2(0, 0, w, h), Color(0.965, 0.945, 0.905, 1.0))

	# 2. Draw procedural soft glow blobs (charcoal, silver, paper highlights)
	for i in range(blob_positions.size()):
		var center = blob_positions[i]

		# Smooth pulsing math: breathe the radius by +/- 10% over time
		var pulse = 1.0 + 0.10 * sin(time * 1.3 + i * 2.0)
		var radius = blob_radii[i] * pulse
		var base_color = blob_colors[i]

		# Draw concentric nested circles with quadratic decay
		var steps = 24
		for step in range(steps):
			var step_ratio = step / float(steps)
			var r = radius * step_ratio
			var alpha_factor = pow(1.0 - step_ratio, 2.5) * base_color.a
			var circle_color = Color(base_color.r, base_color.g, base_color.b, alpha_factor)
			draw_circle(center, r, circle_color)

	# 3. Glass Overlay: Shimmer overlay
	var glass_panel_color = Color(1.0, 1.0, 1.0, 0.01)
	draw_rect(Rect2(0, 0, w, h), glass_panel_color)
