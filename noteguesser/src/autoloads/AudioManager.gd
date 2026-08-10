extends Node

# G Clef (Treble) position-to-MIDI mapping (pos 0 is B4 / MIDI 71)
var g_midi: Dictionary = {
	-8: 57, # A3
	-7: 59, # B3
	-6: 60, # C4 (Middle C)
	-5: 62, # D4
	-4: 64, # E4
	-3: 65, # F4
	-2: 67, # G4
	-1: 69, # A4
	 0: 71, # B4
	 1: 72, # C5
	 2: 74, # D5
	 3: 76, # E5
	 4: 77, # F5
	 5: 79, # G5
	 6: 81  # A5
}

# F Clef (Bass) position-to-MIDI mapping (pos 0 is D3 / MIDI 50)
var f_midi: Dictionary = {
	-6: 40, # E2
	-5: 41, # F2
	-4: 43, # G2
	-3: 45, # A2
	-2: 47, # B2
	-1: 48, # C3
	 0: 50, # D3
	 1: 52, # E3
	 2: 53, # F3
	 3: 55, # G3
	 4: 57, # A3
	 5: 59, # B3
	 6: 60  # C4
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

# Dynamic procedural synth: generates sine wave PCM data for list of frequencies
func play_sound(frequencies: Array) -> void:
	if frequencies.is_empty():
		return

	var mix_rate = 44100
	var duration = 1.0
	var num_samples = int(mix_rate * duration)
	var byte_array = PackedByteArray()
	byte_array.resize(num_samples * 2) # 16-bit PCM, 2 bytes per sample

	# Generate samples
	for t in range(num_samples):
		var time = t / float(mix_rate)

		# Combine sine waves of all frequencies
		var val = 0.0
		for freq in frequencies:
			val += sin(2.0 * PI * freq * time)

		val /= float(frequencies.size())

		# Smooth decay/fade-out at the end to avoid clicks!
		var fade_start = 0.8
		if time > fade_start:
			var ratio = (time - fade_start) / (duration - fade_start)
			val *= (1.0 - ratio)

		# Convert to 16-bit signed integer (-32767 to 32767)
		# Keep comfortable volume
		var sample_int = int(val * 16000.0)
		sample_int = clamp(sample_int, -32767, 32767)

		# Little-endian 16-bit
		var idx = t * 2
		byte_array[idx] = sample_int & 0xFF
		byte_array[idx + 1] = (sample_int >> 8) & 0xFF

	# Instantiate AudioStreamWAV (All caps WAV matching Godot 4)
	var stream = AudioStreamWAV.new()
	stream.mix_rate = mix_rate
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_DISABLED
	stream.data = byte_array

	# Create stream player
	var player = AudioStreamPlayer.new()
	add_child(player)
	player.stream = stream
	player.play()

	# Auto-destroy player on finish
	player.finished.connect(func(): player.queue_free())

# Resolve scale accidental value: -1 for flat, 1 for sharp, 0 for none
func get_scale_acc_val(scale_name: String, letter: String) -> int:
	var scale_notes = GameManager.scales_data.get(scale_name, GameManager.scales_data["C"])
	for sn in scale_notes:
		if sn.begins_with("#") and sn.substr(1) == letter:
			return 1
		elif sn.begins_with("b") and sn.substr(1) == letter:
			return -1
		elif sn == letter:
			return 0
	return 0

# Play sound of a single note
func play_note_sound(clef: String, pos: int, modifier: String) -> void:
	var midi_base = g_midi.get(pos, 60) if clef == "G" else f_midi.get(pos, 60)
	var natural_letter = GameManager.get_note_letter(clef, pos)
	var scale_acc = get_scale_acc_val(GameManager.current_scale, natural_letter)

	var mod_val = 0
	if modifier == "sharp":
		mod_val = 1
	elif modifier == "flat":
		mod_val = -1

	var target_midi = midi_base + scale_acc + mod_val
	var freq = 440.0 * pow(2.0, (target_midi - 69.0) / 12.0)

	play_sound([freq])

# Play sound of a chord (triad)
func play_chord_sound(clef: String, chord_notes: Array) -> void:
	var frequencies = []
	for n in chord_notes:
		var n_pos = n.position if n.has("position") else 0
		var n_acc = n.accidental if n.has("accidental") else "none"

		var midi_base = g_midi.get(n_pos, 60) if clef == "G" else f_midi.get(n_pos, 60)
		var natural_letter = GameManager.get_note_letter(clef, n_pos)
		var scale_acc = get_scale_acc_val(GameManager.current_scale, natural_letter)

		var mod_val = 0
		if n_acc == "sharp":
			mod_val = 1
		elif n_acc == "flat":
			mod_val = -1

		var target_midi = midi_base + scale_acc + mod_val
		var freq = 440.0 * pow(2.0, (target_midi - 69.0) / 12.0)
		frequencies.append(freq)

	play_sound(frequencies)
