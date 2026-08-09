extends Control
class_name LiquidGlassBackground

# Colors for our liquidglass glowing blobs
var color_purple = Color(0.65, 0.15, 0.9, 0.12)
var color_green = Color(0.15, 0.85, 0.4, 0.10)
var color_teal = Color(0.1, 0.7, 0.8, 0.08)

# Blob positions and velocities
var blob_positions = []
var blob_velocities = []
var blob_colors = []
var blob_radii = []

# Time accumulator for smooth pulsing animations
var time: float = 0.0

func _ready() -> void:
	# Set anchors to full rect
	anchor_right = 1.0
	anchor_bottom = 1.0

	# Initialize 4 glowing blobs
	blob_colors = [color_purple, color_green, color_teal, color_purple]
	blob_radii = [250.0, 220.0, 180.0, 200.0]

	# Initial random positions
	randomize()
	for i in range(4):
		var rx = randf() * size.x if size.x > 0 else randf() * 1024.0
		var ry = randf() * size.y if size.y > 0 else randf() * 600.0
		blob_positions.append(Vector2(rx, ry))

		# Small velocities
		var angle = randf() * 2.0 * PI
		var speed = 15.0 + randf() * 15.0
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

	# 1. Base dark background (deep dark royal purple/blue)
	draw_rect(Rect2(0, 0, w, h), Color(0.06, 0.03, 0.12, 1.0))

	# 2. Draw procedural soft glow blobs
	for i in range(blob_positions.size()):
		var center = blob_positions[i]

		# Smooth pulsing math: breathe the radius by +/- 12% over time
		var pulse = 1.0 + 0.12 * sin(time * 1.5 + i * 2.0)
		var radius = blob_radii[i] * pulse
		var base_color = blob_colors[i]

		# Draw concentric nested circles with fading opacity
		# Outer edge alpha decays exactly to 0, ensuring ABSOLUTELY ZERO visible borders
		var steps = 24 # Increased steps for an ultra-smooth blend
		for step in range(steps):
			var step_ratio = step / float(steps)
			var r = radius * step_ratio
			# Quadratic/exponential falloff towards the edge (step_ratio = 1.0)
			var alpha_factor = pow(1.0 - step_ratio, 2.5) * base_color.a
			var circle_color = Color(base_color.r, base_color.g, base_color.b, alpha_factor)
			draw_circle(center, r, circle_color)

	# 3. Glass Overlay: Frosted-glass panel shimmer
	var glass_panel_color = Color(1.0, 1.0, 1.0, 0.015)
	draw_rect(Rect2(0, 0, w, h), glass_panel_color)
