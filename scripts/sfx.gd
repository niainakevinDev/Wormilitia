extends Node
## Sons synthétisés par code (aucun fichier audio nécessaire).

var sounds := {}
var pool: Array = []
var idx := 0
var enabled := true
var music_player: AudioStreamPlayer
var tracks := {}
var want_track := ""
var music_on := true


func _ready() -> void:
	for i in 14:
		var p := AudioStreamPlayer.new()
		add_child(p)
		pool.append(p)
	sounds["shot"] = _synth(0.10, 900.0, 200.0, 0.6, 0.55, 3.0, 0.5)
	sounds["heavy"] = _synth(0.22, 320.0, 70.0, 0.7, 0.7, 2.2, 0.35)
	sounds["laser"] = _synth(0.14, 1800.0, 400.0, 0.05, 0.4, 2.0, 1.0)
	sounds["boom"] = _synth(0.75, 130.0, 35.0, 0.92, 0.9, 1.8, 0.12)
	sounds["hit"] = _synth(0.08, 500.0, 200.0, 0.3, 0.5, 2.0, 0.6)
	sounds["pickup"] = _synth(0.22, 600.0, 1300.0, 0.0, 0.4, 1.2, 1.0)
	sounds["reload"] = _synth(0.07, 2000.0, 1400.0, 0.5, 0.35, 2.0, 0.8)
	sounds["die"] = _synth(0.4, 400.0, 60.0, 0.4, 0.6, 1.5, 0.5)
	sounds["spawn"] = _synth(0.3, 300.0, 900.0, 0.0, 0.35, 1.5, 1.0)
	sounds["throw"] = _synth(0.12, 400.0, 250.0, 0.7, 0.3, 2.5, 0.4)
	sounds["bounce"] = _synth(0.06, 300.0, 180.0, 0.3, 0.3, 2.0, 0.7)
	sounds["bat"] = _synth(0.12, 220.0, 90.0, 0.5, 0.6, 2.5, 0.5)
	sounds["announce"] = _synth(0.35, 500.0, 900.0, 0.0, 0.5, 1.2, 1.0)
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	_gen_tracks()


func _synth(dur: float, f0: float, f1: float, noise: float, vol: float, decay: float, lpk: float) -> AudioStreamWAV:
	var rate := 22050
	var n := int(dur * rate)
	var data := PackedByteArray()
	data.resize(n * 2)
	var ph := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / float(n)
		var f := lerpf(f0, f1, t)
		ph += TAU * f / float(rate)
		var env := pow(1.0 - t, decay)
		var nz := randf() * 2.0 - 1.0
		lp = lerpf(lp, nz, lpk)
		var s := (sin(ph) * (1.0 - noise) + lp * noise) * env * vol
		data.encode_s16(i * 2, int(clampf(s, -1.0, 1.0) * 30000.0))
	var st := AudioStreamWAV.new()
	st.format = AudioStreamWAV.FORMAT_16_BITS
	st.mix_rate = rate
	st.stereo = false
	st.data = data
	return st


func play(name: String, vol_db: float = 0.0, pitch: float = 1.0) -> void:
	if not enabled or not sounds.has(name) or vol_db < -30.0:
		return
	var p: AudioStreamPlayer = pool[idx]
	idx = (idx + 1) % pool.size()
	p.stream = sounds[name]
	p.volume_db = vol_db
	p.pitch_scale = pitch * randf_range(0.92, 1.08)
	p.play()


# ---------------------------------------------------------------- musique générée par code
func play_music(n: String) -> void:
	want_track = n
	_apply_music()


func set_music(on: bool) -> void:
	music_on = on
	_apply_music()


func _apply_music() -> void:
	if music_player == null:
		return
	if not music_on or not tracks.has(want_track):
		music_player.stop()
		return
	if music_player.stream != tracks[want_track] or not music_player.playing:
		music_player.stream = tracks[want_track]
		music_player.volume_db = -13.0
		music_player.play()


func _gen_tracks() -> void:
	tracks["menu"] = await _music(78.0, false)
	_apply_music()
	tracks["combat"] = await _music(124.0, true)
	_apply_music()


func _music(bpm: float, combat: bool) -> AudioStreamWAV:
	var rate := 22050
	var spb := float(rate) * 60.0 / bpm
	var s16 := spb / 4.0
	var n := int(spb * 16.0)
	var data := PackedByteArray()
	data.resize(n * 2)
	var roots := [55.0, 43.65, 65.41, 49.0]
	var chords := [[220.0, 261.63, 329.63], [174.61, 220.0, 261.63], [261.63, 329.63, 392.0], [196.0, 246.94, 293.66]]
	var pat := [0, 1, 2, 1, 0, 2, 1, 2]
	var bph := 0.0
	var aph := 0.0
	var pph := [0.0, 0.0, 0.0]
	var lp := 0.0
	var last_nz := 0.0
	for i in n:
		var fi := float(i)
		var step := int(fi / s16)
		var bar := (step / 16) % 4
		var fs := (fi - float(step) * s16) / s16
		var beat := int(fi / spb)
		var bt := (fi - float(beat) * spb) / float(rate)
		var ch: Array = chords[bar]
		var out := 0.0
		for k in 3:
			pph[k] += TAU * float(ch[k]) * 0.5 / float(rate)
			out += sin(pph[k]) * 0.035
		var nz := randf() * 2.0 - 1.0
		if combat:
			var oct := 2.0 if (step / 2) % 4 == 3 else 1.0
			bph += float(roots[bar]) * oct / float(rate)
			var benv := 1.0 - (fposmod(float(step), 2.0) + fs) * 0.35
			out += (2.0 * fposmod(bph, 1.0) - 1.0) * benv * 0.2
			if bt < 0.16:
				out += sin(TAU * (45.0 * bt + 90.0 * (1.0 - exp(-25.0 * bt)) / 25.0)) * exp(-bt * 16.0) * 0.5
			if (beat % 4 == 1 or beat % 4 == 3) and bt < 0.14:
				out += (nz * 0.25 + sin(TAU * 190.0 * bt) * 0.2) * exp(-bt * 30.0)
			var ht := fs * s16 / float(rate)
			if step % 2 == 1 and ht < 0.04:
				out += (nz - last_nz) * exp(-ht * 120.0) * 0.1
			aph += float(ch[pat[step % 8]]) * 2.0 / float(rate)
			out += (1.0 if fposmod(aph, 1.0) < 0.4 else -1.0) * (1.0 - fs) * 0.05
		else:
			aph += float(ch[pat[(step / 2) % 8]]) * 2.0 / float(rate)
			out += sin(TAU * aph) * (1.0 - fs) * 0.07
		last_nz = nz
		lp = lerpf(lp, out, 0.6)
		data.encode_s16(i * 2, int(clampf(lp, -1.0, 1.0) * 28000.0))
		if i % 2000 == 0:
			await get_tree().process_frame
	var st := AudioStreamWAV.new()
	st.format = AudioStreamWAV.FORMAT_16_BITS
	st.mix_rate = rate
	st.stereo = false
	st.data = data
	st.loop_mode = AudioStreamWAV.LOOP_FORWARD
	st.loop_begin = 0
	st.loop_end = n
	return st
