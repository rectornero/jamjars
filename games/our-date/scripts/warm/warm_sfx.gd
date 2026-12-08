extends Node
## Small warm sound kit, synthesised once at runtime (16-bit mono 22050 Hz) and cached.
## play("thump" | "chime" | "rustle" | "pop" | "hum" | "seal" | "bump" | "flick", pitch, gain_db)
## bump is the door night's bounce (Nero 23:39: a warm muffled "bend"; the flick was dropped at 23:47).
## loop_stream("sea"): a very quiet sea outside the window for the night (Nero 23:47).
## All made here from sine and noise: no recorded or borrowed sounds (licence note in WARM-UI.md, OD-047).

const RATE := 22050
const POOL := 6
const NAMES := ["thump", "chime", "rustle", "pop", "hum", "seal", "bump", "flick"]
const VOL := {"thump": -9.0, "chime": -12.0, "rustle": -14.0, "pop": -12.0, "hum": -13.0, "seal": -9.0, "bump": -12.0, "flick": -21.0}

var _cache: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _bus_db := 0.0
var _rng := RandomNumberGenerator.new()

func setup(bus_volume_db: float = 0.0) -> void:
	_bus_db = bus_volume_db
	if _players.is_empty():
		for i in POOL:
			var p := AudioStreamPlayer.new()
			p.name = "Voice%d" % i
			add_child(p)
			_players.append(p)
	for n in NAMES:
		_get_stream(n)

func play(name: String, pitch: float = 1.0, gain_db: float = 0.0) -> void:
	if _players.is_empty():
		setup(_bus_db)
	var st := _get_stream(name)
	if st == null:
		push_warning("warm_sfx: unknown sound '%s'" % name)
		return
	# Prefer an idle voice; otherwise steal round-robin.
	var p: AudioStreamPlayer = null
	for i in POOL:
		var c: AudioStreamPlayer = _players[(_next + i) % POOL]
		if not c.playing:
			p = c
			_next = (_next + i + 1) % POOL
			break
	if p == null:
		p = _players[_next]
		_next = (_next + 1) % POOL
	if not p.is_inside_tree():
		return
	p.stream = st
	p.pitch_scale = clampf(pitch, 0.25, 4.0)
	p.volume_db = float(VOL.get(name, -12.0)) + _bus_db + gain_db
	p.play()

func _get_stream(n: String) -> AudioStreamWAV:
	if _cache.has(n):
		return _cache[n]
	var buf: PackedFloat32Array
	match n:
		"thump": buf = _thump()
		"chime": buf = _chime()
		"rustle": buf = _rustle()
		"pop": buf = _pop()
		"hum": buf = _hum()
		"seal": buf = _seal()
		"bump": buf = _bump_thud()
		"flick": buf = _flick()
		_: return null
	var st := _to_wav(buf)
	_cache[n] = st
	return st

func _to_wav(buf: PackedFloat32Array) -> AudioStreamWAV:
	var peak := 0.0001
	for v in buf:
		peak = maxf(peak, absf(v))
	var g := 0.85 / peak
	var bytes := PackedByteArray()
	bytes.resize(buf.size() * 2)
	for i in buf.size():
		bytes.encode_s16(i * 2, int(clampf(buf[i] * g, -1.0, 1.0) * 32767.0))
	var st := AudioStreamWAV.new()
	st.format = AudioStreamWAV.FORMAT_16_BITS
	st.mix_rate = RATE
	st.stereo = false
	st.data = bytes
	return st

func _buf(sec: float) -> PackedFloat32Array:
	var b := PackedFloat32Array()
	b.resize(int(sec * RATE))
	return b

# Short fade at the very end so nothing clicks.
func _tail(b: PackedFloat32Array, sec: float = 0.01) -> void:
	var n := mini(int(sec * RATE), b.size())
	for i in n:
		b[b.size() - 1 - i] *= float(i) / float(n)

func _bump(b: PackedFloat32Array, start: float, f0: float, f1: float, dec: float, amp: float) -> void:
	var s0 := int(start * RATE)
	var ph := 0.0
	for i in range(s0, b.size()):
		var t := float(i - s0) / RATE
		var f := lerpf(f1, f0, exp(-t * 30.0))
		ph += TAU * f / RATE
		var att := minf(1.0, t / 0.004)
		b[i] += sin(ph) * exp(-t * dec) * att * amp

func _thump() -> PackedFloat32Array:
	var b := _buf(0.6)
	_bump(b, 0.0, 70.0, 52.0, 16.0, 1.0)   # lub
	_bump(b, 0.19, 66.0, 50.0, 20.0, 0.7)  # dub
	_tail(b)
	return b

func _chime() -> PackedFloat32Array:
	var b := _buf(0.7)
	var f := 880.0
	for i in b.size():
		var t := float(i) / RATE
		var att := minf(1.0, t / 0.015)
		var v := sin(TAU * f * t) * exp(-t * 5.0)
		v += 0.45 * sin(TAU * f * 2.01 * t) * exp(-t * 8.0)
		v += 0.25 * sin(TAU * f * 1.5 * t) * exp(-t * 6.5)
		b[i] = v * att
	_tail(b, 0.05)
	return b

func _rustle() -> PackedFloat32Array:
	var b := _buf(0.25)
	_rng.seed = 41
	var lp := 0.0
	var slow := 0.0
	for i in b.size():
		var t := float(i) / RATE
		var n := _rng.randf_range(-1.0, 1.0)
		lp += 0.35 * (n - lp)      # take off the hiss
		slow += 0.04 * (lp - slow)
		var hp := lp - slow        # and the rumble: a soft band of paper noise
		# Crinkly: a few amplitude grains over a soft envelope.
		var env := sin(PI * t / 0.25) * (0.6 + 0.4 * absf(sin(t * 95.0)) )
		b[i] = hp * env
	_tail(b)
	return b

func _pop() -> PackedFloat32Array:
	var b := _buf(0.09)
	var ph := 0.0
	for i in b.size():
		var t := float(i) / RATE
		var f := 380.0 + 900.0 * (1.0 - exp(-t * 60.0))
		ph += TAU * f / RATE
		b[i] = sin(ph) * exp(-t * 55.0) * minf(1.0, t / 0.002)
	_tail(b)
	return b

func _hum() -> PackedFloat32Array:
	var b := _buf(1.2)
	var base := 196.0  # warm G3 pad
	for i in b.size():
		var t := float(i) / RATE
		var env := minf(1.0, t / 0.5) * minf(1.0, (1.2 - t) / 0.35)
		var vib := 1.0 + 0.004 * sin(TAU * 5.0 * t)
		var v := sin(TAU * base * vib * t)
		v += 0.5 * sin(TAU * base * 1.5 * t + 0.3)
		v += 0.3 * sin(TAU * base * 2.0 * vib * t)
		v += 0.25 * sin(TAU * base * 1.003 * t)  # gentle chorus beat
		b[i] = v * env
	_tail(b)
	return b

func _seal() -> PackedFloat32Array:
	var b := _buf(0.35)
	_rng.seed = 7
	# Crack: a few very short noise clicks.
	for c in [0.0, 0.012, 0.03]:
		var s0 := int(float(c) * RATE)
		for i in range(s0, mini(s0 + int(0.008 * RATE), b.size())):
			var t := float(i - s0) / RATE
			b[i] += _rng.randf_range(-1.0, 1.0) * exp(-t * 600.0) * 0.9
	# Low thud under it.
	_bump(b, 0.02, 120.0, 70.0, 22.0, 0.8)
	_tail(b)
	return b


# A warm, muffled "bend": a bed part giving under weight, heard through a door. Slow attack (no chop), a low
# body that sags a little in pitch, a soft wooden resonance above it, and air that is muffled almost away.
func _bump_thud() -> PackedFloat32Array:
	var b := _buf(0.34)
	var lp := 0.0
	var lp2 := 0.0
	var ph := 0.0
	var ph2 := 0.0
	for i in b.size():
		var t := float(i) / RATE
		var att := 0.5 - 0.5 * cos(PI * minf(1.0, t / 0.022))
		var bend := 1.0 - 0.09 * minf(1.0, t / 0.18)
		ph += TAU * 92.0 * bend / RATE
		ph2 += TAU * 205.0 * bend / RATE
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.03
		lp2 += (lp - lp2) * 0.05
		b[i] = (sin(ph) * exp(-t * 13.0) + 0.28 * sin(ph2) * exp(-t * 18.0) + lp2 * 3.0 * exp(-t * 16.0)) * att
	_tail(b, 0.04)
	return b

# A soft "flick": a round little tone with a gentle start, no chirp. The night steps its pitch up phase by phase.
func _flick() -> PackedFloat32Array:
	var b := _buf(0.16)
	var ph := 0.0
	for i in b.size():
		var t := float(i) / RATE
		ph += TAU * 880.0 / RATE
		b[i] = (sin(ph) + 0.1 * sin(2.0 * ph)) * exp(-t * 24.0) * minf(1.0, t / 0.006)
	_tail(b, 0.02)
	return b


# A seamless 16-second loop of a calm sea far off: soft, low noise that swells and settles twice, like small waves.
var _loops: Dictionary = {}
func loop_stream(n: String) -> AudioStreamWAV:
	if _loops.has(n):
		return _loops[n]
	if n != "sea":
		return null
	var dur := 16.0
	var b := _buf(dur)
	var lp := 0.0
	var lp2 := 0.0
	for i in b.size():
		var t := float(i) / RATE
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.06
		lp2 += (lp - lp2) * 0.12
		var u := t / dur
		var swell := 0.35 + 0.65 * pow(0.5 - 0.5 * cos(TAU * 2.0 * u + 0.4 * sin(TAU * u)), 1.6)
		b[i] = lp2 * swell
	# crossfade the ends so the loop never clicks
	var xf := int(0.5 * RATE)
	for i in xf:
		var k := float(i) / xf
		var j := b.size() - xf + i
		b[i] = b[i] * k + b[j] * (1.0 - k)
	b.resize(b.size() - xf)
	var st := _to_wav(b)
	st.loop_mode = AudioStreamWAV.LOOP_FORWARD
	st.loop_begin = 0
	st.loop_end = b.size()
	_loops[n] = st
	return st
