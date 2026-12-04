extends Node

## Autoload "Sound". Every effect and the music loop are synthesized at startup,
## so the project ships without audio files.

const RATE := 22050
const SETTINGS_PATH := "user://settings.cfg"

var muted := false
var sounds := {}
var music: AudioStreamPlayer
var pool: Array[AudioStreamPlayer] = []
var next_voice := 0


func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		muted = bool(config.get_value("audio", "muted", false))
	AudioServer.set_bus_mute(0, muted)

	sounds = {
		"jump": _sweep(230.0, 520.0, 0.14, "square", 0.2),
		"double": _sweep(360.0, 760.0, 0.16, "triangle", 0.24),
		"dash": _sweep(1400.0, 300.0, 0.16, "noise", 0.22),
		"land": _sweep(140.0, 70.0, 0.08, "sine", 0.3),
		"orb": _sweep(880.0, 1320.0, 0.09, "sine", 0.2),
		"hurt": _sweep(190.0, 60.0, 0.22, "square", 0.22),
		"wraith": _sweep(420.0, 58.0, 0.7, "saw", 0.2),
		"select": _sweep(600.0, 900.0, 0.07, "triangle", 0.2),
		"slash_hit": _sweep(780.0, 140.0, 0.18, "saw", 0.26),
		"win": _arpeggio([523.25, 659.25, 783.99, 1046.5], 0.12, 0.22),
	}

	for i in 6:
		var player := AudioStreamPlayer.new()
		add_child(player)
		pool.append(player)

	music = AudioStreamPlayer.new()
	music.stream = _music()
	music.volume_db = -12.0
	add_child(music)


func play(sound_name: String) -> void:
	if not sounds.has(sound_name):
		return
	var player := pool[next_voice]
	next_voice = (next_voice + 1) % pool.size()
	player.stream = sounds[sound_name]
	player.play()


func start_music() -> void:
	if not music.playing:
		music.play()


func stop_music() -> void:
	music.stop()


func toggle_mute() -> bool:
	set_muted(not muted)
	return muted


func set_muted(on: bool) -> void:
	muted = on
	AudioServer.set_bus_mute(0, on)
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("audio", "muted", on)
	config.save(SETTINGS_PATH)


func _wave(kind: String, phase: float) -> float:
	var p := fposmod(phase, 1.0)
	match kind:
		"square":
			return 1.0 if p < 0.5 else -1.0
		"triangle":
			return 4.0 * absf(p - 0.5) - 1.0
		"saw":
			return 2.0 * p - 1.0
		"noise":
			return randf() * 2.0 - 1.0
		_:
			return sin(TAU * p)


func _sweep(f0: float, f1: float, duration: float, kind: String, volume: float) -> AudioStreamWAV:
	var count := int(RATE * duration)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var phase := 0.0
	for i in count:
		var t := float(i) / count
		phase += lerpf(f0, f1, t) / RATE
		var envelope := (1.0 - t) * minf(1.0, float(i) / (RATE * 0.004))
		samples[i] = _wave(kind, phase) * envelope * volume
	return _to_wav(samples, false)


func _arpeggio(freqs: Array, step: float, volume: float) -> AudioStreamWAV:
	var samples := PackedFloat32Array()
	samples.resize(int(RATE * (step * freqs.size() + 0.5)))
	for k in freqs.size():
		_add_note(samples, k * step, step * 1.6, float(freqs[k]), "triangle", volume)
	return _to_wav(samples, false)


func _add_note(samples: PackedFloat32Array, start: float, duration: float, freq: float, kind: String, volume: float) -> void:
	var offset := int(start * RATE)
	var count := int(duration * RATE)
	var phase := 0.0
	for i in count:
		var index := offset + i
		if index >= samples.size():
			break
		phase += freq / RATE
		var t := float(i) / count
		var envelope := (1.0 - t) * minf(1.0, float(i) / (RATE * 0.01))
		samples[index] += _wave(kind, phase) * envelope * volume


func _music() -> AudioStreamWAV:
	var bar := 2.0
	var chords := [
		[220.0, [220.0, 261.63, 329.63]],
		[174.61, [174.61, 220.0, 261.63]],
		[261.63, [261.63, 329.63, 392.0]],
		[196.0, [196.0, 246.94, 293.66]],
	]
	var pattern := [0, 1, 2, 1, 0, 1, 2, 1]
	var samples := PackedFloat32Array()
	samples.resize(int(RATE * bar * chords.size()))

	for c in chords.size():
		var root := float(chords[c][0])
		var tones: Array = chords[c][1]
		var start := c * bar
		_add_note(samples, start, bar * 0.5, root * 0.5, "saw", 0.1)
		_add_note(samples, start + bar * 0.5, bar * 0.5, root * 0.5, "saw", 0.1)
		for step in pattern.size():
			var tone := float(tones[pattern[step]]) * 2.0
			_add_note(samples, start + step * 0.25, 0.22, tone, "triangle", 0.05)

	return _to_wav(samples, true)


func _to_wav(samples: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		var value := clampi(int(clampf(samples[i], -1.0, 1.0) * 32767.0), -32768, 32767)
		data.encode_s16(i * 2, value)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = data
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = samples.size()
	return wav
