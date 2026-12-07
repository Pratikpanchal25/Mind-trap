extends Node
## Centralized audio manager with procedural warm UI & puzzle sound effects.

var _sfx_players: Array[AudioStreamPlayer] = []
var _music_player: AudioStreamPlayer
var _sfx_streams: Dictionary = {}

const SFX_POOL_SIZE := 6
const SAMPLE_RATE := 22050


func _ready() -> void:
	for i in range(SFX_POOL_SIZE):
		var player := AudioStreamPlayer.new()
		player.bus = "Master"
		add_child(player)
		_sfx_players.append(player)

	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Master"
	add_child(_music_player)

	_build_procedural_sounds()
	SaveManager.settings_changed.connect(_on_settings_changed)
	_apply_volumes()

	if SaveManager.get_setting("music_enabled", true):
		play_music()


func _build_procedural_sounds() -> void:
	_sfx_streams["tap"] = _make_tone_wav(520.0, 680.0, 0.06, 0.25)
	_sfx_streams["pop"] = _make_tone_wav(380.0, 740.0, 0.08, 0.28)
	_sfx_streams["error"] = _make_tone_wav(240.0, 150.0, 0.16, 0.28)
	_sfx_streams["hint"] = _make_chord_wav([587.33, 739.99, 880.0], 0.28, 0.22)
	_sfx_streams["coin"] = _make_chord_wav([987.77, 1318.51], 0.18, 0.22)
	_sfx_streams["win"] = _make_arpeggio_wav([523.25, 659.25, 783.99, 1046.5], 0.08, 0.26)
	_music_player.stream = _make_cozy_loop_wav()


func play_sfx(sound_name: String) -> void:
	if not SaveManager.get_setting("sfx_enabled", true):
		return
	if not _sfx_streams.has(sound_name):
		return

	for player in _sfx_players:
		if not player.playing:
			player.stream = _sfx_streams[sound_name]
			player.volume_db = linear_to_db(float(SaveManager.get_setting("sfx_volume", 0.85)))
			player.play()
			return

	# Fallback to first player if pool is saturated
	_sfx_players[0].stream = _sfx_streams[sound_name]
	_sfx_players[0].play()


func play_tap() -> void:
	play_sfx("tap")
	trigger_haptic(12)


func play_win() -> void:
	play_sfx("win")
	trigger_haptic(35)


func play_error() -> void:
	play_sfx("error")
	trigger_haptic(25)


func play_hint() -> void:
	play_sfx("hint")


func play_coin() -> void:
	play_sfx("coin")


func play_music() -> void:
	if not SaveManager.get_setting("music_enabled", true):
		return
	if _music_player.stream != null and not _music_player.playing:
		_music_player.play()


func stop_music() -> void:
	if _music_player.playing:
		_music_player.stop()


func trigger_haptic(duration_ms: int = 15) -> void:
	if SaveManager.get_setting("haptics_enabled", true):
		if OS.has_feature("mobile"):
			Input.vibrate_handheld(duration_ms)


func _on_settings_changed() -> void:
	_apply_volumes()
	if SaveManager.get_setting("music_enabled", true):
		play_music()
	else:
		stop_music()


func _apply_volumes() -> void:
	var music_vol := float(SaveManager.get_setting("music_volume", 0.65))
	_music_player.volume_db = linear_to_db(maxf(0.001, music_vol * 0.35))


func _make_tone_wav(freq_start: float, freq_end: float, duration: float, amp: float) -> AudioStreamWAV:
	var num_samples := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(num_samples * 2)
	var phase := 0.0

	for i in range(num_samples):
		var t := float(i) / float(maxi(1, num_samples - 1))
		var freq := lerpf(freq_start, freq_end, t)
		var env := sin(t * PI)
		phase += TAU * freq / float(SAMPLE_RATE)
		var sample := sin(phase) * env * amp
		var s16 := clampi(int(sample * 32767.0), -32768, 32767)
		data.encode_s16(i * 2, s16)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.data = data
	return wav


func _make_chord_wav(freqs: Array, duration: float, amp: float) -> AudioStreamWAV:
	var num_samples := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(num_samples * 2)

	for i in range(num_samples):
		var t := float(i) / float(maxi(1, num_samples - 1))
		var env := pow(1.0 - t, 1.5) * minf(1.0, t * 25.0)
		var val := 0.0
		for f in freqs:
			val += sin(TAU * float(f) * (float(i) / float(SAMPLE_RATE)))
		val = (val / float(maxi(1, freqs.size()))) * env * amp
		data.encode_s16(i * 2, clampi(int(val * 32767.0), -32768, 32767))

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.data = data
	return wav


func _make_arpeggio_wav(notes: Array, step_sec: float, amp: float) -> AudioStreamWAV:
	var total_dur := float(notes.size()) * step_sec + 0.2
	var num_samples := int(SAMPLE_RATE * total_dur)
	var data := PackedByteArray()
	data.resize(num_samples * 2)

	for i in range(num_samples):
		var time_sec := float(i) / float(SAMPLE_RATE)
		var val := 0.0
		for idx in range(notes.size()):
			var start_t := float(idx) * step_sec
			if time_sec >= start_t:
				var local_t := time_sec - start_t
				var env := exp(-local_t * 7.5) * minf(1.0, local_t * 60.0)
				val += sin(TAU * float(notes[idx]) * local_t) * env
		val = (val * 0.45) * amp
		data.encode_s16(i * 2, clampi(int(val * 32767.0), -32768, 32767))

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.data = data
	return wav


func _make_cozy_loop_wav() -> AudioStreamWAV:
	# Soft warm marimba-like 4-second ambient loop
	var duration := 4.0
	var num_samples := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(num_samples * 2)
	var pattern := [261.63, 329.63, 392.00, 329.63, 293.66, 349.23, 440.00, 349.23]
	var step := duration / float(pattern.size())

	for i in range(num_samples):
		var t_sec := float(i) / float(SAMPLE_RATE)
		var idx := int(floor(t_sec / step)) % pattern.size()
		var local_t := fmod(t_sec, step)
		var env := exp(-local_t * 4.5) * minf(1.0, local_t * 40.0)
		var freq: float = pattern[idx]
		var val := (sin(TAU * freq * local_t) * 0.7 + sin(TAU * freq * 0.5 * local_t) * 0.3) * env * 0.14
		data.encode_s16(i * 2, clampi(int(val * 32767.0), -32768, 32767))

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = num_samples
	wav.data = data
	return wav
