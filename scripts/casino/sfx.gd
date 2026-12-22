extends Node
## Audio 100% sintetizado: efectos, bucles (motor, sirena) y música lounge.

const RATE := 22050

## Cada receta: lista de segmentos [frecuencia, duración, onda, volumen, deslizamiento Hz/s]
const RECIPES := {
	"click": [[900.0, 0.04, "tri", 0.3]],
	"deny": [[180.0, 0.1, "sq", 0.2], [140.0, 0.14, "sq", 0.2]],
	"chip": [[0.0, 0.025, "noise", 0.35], [3200.0, 0.04, "tri", 0.15]],
	"card": [[0.0, 0.06, "noise", 0.3]],
	"win": [[660.0, 0.09, "tri", 0.35], [880.0, 0.09, "tri", 0.35], [1320.0, 0.25, "tri", 0.35]],
	"bigwin": [[523.0, 0.1, "sq", 0.25], [659.0, 0.1, "sq", 0.25], [784.0, 0.1, "sq", 0.25], [1047.0, 0.12, "sq", 0.25], [784.0, 0.08, "sq", 0.25], [1047.0, 0.4, "sq", 0.25]],
	"lose": [[300.0, 0.14, "tri", 0.3], [220.0, 0.3, "tri", 0.3]],
	"lever": [[220.0, 0.18, "saw", 0.3, -300.0]],
	"stop": [[200.0, 0.06, "sq", 0.25]],
	"tick": [[1300.0, 0.015, "sq", 0.1]],
	"cash": [[1500.0, 0.05, "sq", 0.2], [2000.0, 0.05, "sq", 0.2], [0.0, 0.15, "noise", 0.2]],
	"horn": [[392.0, 0.35, "sq", 0.25]],
	"hit": [[110.0, 0.3, "saw", 0.5, -150.0]],
	"drink": [[0.0, 0.2, "noise", 0.12], [160.0, 0.2, "sine", 0.35, -60.0]],
	"sniff": [[0.0, 0.35, "noise", 0.35]],
	"heart": [[60.0, 0.08, "sine", 0.7], [0.0, 0.07, "sil", 0.0], [50.0, 0.1, "sine", 0.6]],
	"scrub": [[0.0, 0.05, "noise", 0.1]],
	"splash": [[0.0, 0.5, "noise", 0.22]],
	"alarm": [[880.0, 0.15, "sq", 0.25], [660.0, 0.15, "sq", 0.25], [880.0, 0.15, "sq", 0.25], [660.0, 0.15, "sq", 0.25]],
	"steal": [[160.0, 0.2, "saw", 0.3]],
	"coin": [[1800.0, 0.05, "sq", 0.18], [2400.0, 0.12, "sq", 0.18]],
	"whoosh": [[0.0, 0.3, "noise", 0.2]],
<<<<<<< HEAD
	"shot": [[0.0, 0.09, "noise", 0.95], [130.0, 0.12, "sine", 0.55, -500.0]],
	"magnum": [[0.0, 0.15, "noise", 1.0], [90.0, 0.2, "sine", 0.7, -200.0]],
	"shotgun": [[0.0, 0.22, "noise", 1.0], [70.0, 0.25, "sine", 0.8, -100.0], [0.0, 0.12, "sil", 0.0], [0.0, 0.05, "noise", 0.3], [0.0, 0.03, "sil", 0.0], [0.0, 0.05, "noise", 0.35]],
	"smg": [[0.0, 0.05, "noise", 0.8], [170.0, 0.04, "sine", 0.4, -800.0]],
	"empty": [[2500.0, 0.02, "sq", 0.2]],
	"reload": [[0.0, 0.04, "noise", 0.3], [0.0, 0.12, "sil", 0.0], [1800.0, 0.03, "sq", 0.25], [0.0, 0.05, "noise", 0.35]],
	"swing": [[0.0, 0.18, "noise", 0.25]],
	"thud": [[80.0, 0.12, "sine", 0.8, -200.0], [0.0, 0.05, "noise", 0.4]],
	"zap": [[0.0, 0.25, "noise", 0.4], [3000.0, 0.2, "saw", 0.15, -2000.0]],
	"boom": [[0.0, 0.7, "noise", 1.0], [45.0, 0.6, "sine", 0.9, -30.0]],
	"ding": [[1800.0, 0.25, "tri", 0.4]],
	"ghost": [[300.0, 0.45, "sine", 0.3, 220.0], [520.0, 0.5, "sine", 0.25, -260.0]],
	"punch": [[0.0, 0.03, "noise", 0.6], [110.0, 0.1, "sine", 0.8, -300.0]],
	"splat": [[0.0, 0.25, "noise", 0.7], [60.0, 0.2, "sine", 0.6, -40.0]],
	"bonus": [[784.0, 0.08, "tri", 0.3], [988.0, 0.08, "tri", 0.3], [1175.0, 0.08, "tri", 0.3], [1568.0, 0.3, "tri", 0.3]],
	"bill": [[0.0, 0.12, "noise", 0.15]],
=======
>>>>>>> fe893486c54603dac3b9f140610e208417fe21a2
}

var lowpass := AudioEffectLowPassFilter.new()
var reverb := AudioEffectReverb.new()
var music: AudioStreamPlayer
var _cache := {}
var _pool: Array[AudioStreamPlayer] = []
var _next := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 10:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	lowpass.cutoff_hz = 20000.0
	reverb.wet = 0.0
	reverb.dry = 1.0
	AudioServer.add_bus_effect(0, lowpass)
	AudioServer.add_bus_effect(0, reverb)
	music = AudioStreamPlayer.new()
	music.volume_db = -13.0
	add_child(music)


func start_music() -> void:
	if music.stream == null:
		music.stream = _make_music()
	if not music.playing:
		music.play()


func set_volume(v: float) -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(v, 0.001)))


func set_muted(m: bool) -> void:
	AudioServer.set_bus_mute(0, m)


func play(name: String, pitch := 1.0, vol_db := 0.0) -> void:
	if not RECIPES.has(name):
		return
	if not _cache.has(name):
		_cache[name] = _synth(RECIPES[name])
	var p := _pool[_next]
	_next = (_next + 1) % _pool.size()
	p.stream = _cache[name]
	p.pitch_scale = pitch
	p.volume_db = vol_db
	p.play()


## Bucles para AudioStreamPlayer3D (motor de coche, sirena).
func loop(name: String) -> AudioStreamWAV:
	if _cache.has("loop_" + name):
		return _cache["loop_" + name]
	var data := PackedByteArray()
	var n := 0
	if name == "engine":
		n = int(RATE * 0.5)
		data.resize(n * 2)
		var ph := 0.0
		var lp := 0.0
		for i in n:
			ph += 55.0 / RATE
			lp = lp * 0.9 + (randf() * 2.0 - 1.0) * 0.1
			var s := (fmod(ph, 1.0) * 2.0 - 1.0) * 0.35 + lp * 0.5
			data.encode_s16(i * 2, int(clampf(s, -1.0, 1.0) * 20000.0))
	else:
		n = RATE
		data.resize(n * 2)
		var ph := 0.0
		for i in n:
			var f := 700.0 if i < n / 2 else 950.0
			ph += f / RATE
			var s := 1.0 if fmod(ph, 1.0) < 0.5 else -1.0
			data.encode_s16(i * 2, int(s * 7000.0))
	var w := _wav(data)
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = n
	_cache["loop_" + name] = w
	return w


func _wav(data: PackedByteArray, rate := RATE) -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = data
	return w


func _synth(segs: Array) -> AudioStreamWAV:
	var total := 0
	for s in segs:
		total += int(s[1] * RATE)
	var data := PackedByteArray()
	data.resize(total * 2)
	var idx := 0
	var ph := 0.0
	var lp := 0.0
	for s in segs:
		var f0: float = s[0]
		var n := int(s[1] * RATE)
		var wave: String = s[2]
		var vol: float = s[3]
		var slide: float = s[4] if s.size() > 4 else 0.0
		for i in n:
			var t := float(i) / RATE
			ph += maxf(20.0, f0 + slide * t) / RATE
			var x := fmod(ph, 1.0)
			var v := 0.0
			match wave:
				"sine": v = sin(x * TAU)
				"sq": v = 1.0 if x < 0.5 else -1.0
				"saw": v = x * 2.0 - 1.0
				"tri": v = 1.0 - absf(x * 4.0 - 2.0)
				"noise":
					lp = lp * 0.55 + (randf() * 2.0 - 1.0) * 0.45
					v = lp
				_: v = 0.0
			var env := minf(1.0, float(i) / (0.004 * RATE)) * (1.0 - float(i) / n)
			data.encode_s16(idx * 2, int(clampf(v * vol * env, -1.0, 1.0) * 32000.0))
			idx += 1
	return _wav(data)


## Música lounge: 4 acordes con bajo y charles, en bucle (~10 s).
func _make_music() -> AudioStreamWAV:
	var rate := 16000
	var bar := 2.4
	var chords := [[220.0, 261.6, 329.6, 392.0], [146.8, 220.0, 261.6, 329.6], [196.0, 246.9, 293.7, 370.0], [130.8, 196.0, 246.9, 329.6]]
	var bass := [110.0, 73.4, 98.0, 65.4]
	var n_bar := int(bar * rate)
	var data := PackedByteArray()
	data.resize(n_bar * 4 * 2)
	var idx := 0
	var lp := 0.0
	for c in 4:
		for i in n_bar:
			var t := float(i) / rate
			var beat := fmod(t, bar / 4.0)
			var v := 0.0
			var pad_env := 0.6 + 0.4 * exp(-t * 1.5)
			for f in chords[c]:
				v += sin(TAU * f * t) * 0.055 * pad_env
			var bt := fmod(t, bar / 2.0)
			v += sin(TAU * bass[c] * t) * 0.22 * exp(-bt * 3.0)
			var off := fmod(t + bar / 8.0, bar / 4.0)
			lp = lp * 0.3 + (randf() * 2.0 - 1.0) * 0.7
			v += lp * 0.05 * exp(-off * 40.0)
			v += sin(TAU * 55.0 * t) * 0.15 * exp(-beat * 18.0)
			data.encode_s16(idx * 2, int(clampf(v, -1.0, 1.0) * 30000.0))
			idx += 1
	var w := _wav(data, rate)
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = n_bar * 4
	return w
