extends Node
## Small warm sound kit, synthesised once at runtime (16-bit mono 22050 Hz) and cached.
## play("thump" | "chime" | "rustle" | "pop" | "hum" | "seal" | "bump" | "flick", pitch, gain_db)
## bump is the door night's bounce (Nero 23:39: a warm muffled "bend"; the flick was dropped at 23:47).
## loop_stream("sea"): a very quiet sea outside the window for the night (Nero 23:47).
## All made here from sine and noise: no recorded or borrowed sounds (licence note in WARM-UI.md, OD-047).

const RATE := 22050
const POOL := 6
const NAMES := ["thump", "chime", "rustle", "pop", "hum", "seal", "bump", "flick"]
const VOL := {"thump": -9.0, "chime": -12.0, "rustle": -14.0, "pop": -12.0, "hum": -13.0, "seal": -9.0, "bump": -12.0, "flick": -21.0,
	"bump_low": -11.0, "bump_spring": -12.0, "bump_firm": -12.0, "bump_warm": -12.0,
	"slosh": -15.0, "pat": -16.0, "drip": -20.0, "kettle": -19.0, "glass": -15.0, "match": -14.0, "rope": -15.0}
## Their own thud (Nero 9 Dec 00:05, idea 3): the same warm bend as Aria's "bump" (the baseline, unchanged),
## tuned to each person. [body Hz, decay, pitch sag, attack s, length s, wood above, spring-back]
const THUDS := {
	"bump_low": [78.0, 9.0, 0.12, 0.030, 0.44, 0.22, 0.0],     # Delia: lower and slower, a heavy old frame
	"bump_spring": [98.0, 14.0, 0.07, 0.020, 0.36, 0.26, 0.38], # Clem: springier, a small give-back after the bend
	"bump_firm": [104.0, 18.0, 0.06, 0.012, 0.26, 0.34, 0.0],  # Mara: firmer and shorter, for her quick rhythm
	"bump_warm": [88.0, 12.0, 0.10, 0.024, 0.36, 0.36, 0.0],   # Charlotte: a touch more wood, warm and round
}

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
			p.bus = "Sound" if AudioServer.get_bus_index("Sound") != -1 else "Master"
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
		"kettle": buf = _kettle()
		"glass": buf = _glass()
		"match": buf = _match()
		"rope": buf = _rope()
		"slosh": buf = _slosh()
		"pat": buf = _pat()
		"drip": buf = _drip()
		_:
			if not THUDS.has(n):
				return null
			var a: Array = THUDS[n]
			buf = _bend(a[0], a[1], a[2], a[3], a[4], a[5], a[6])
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

# The same bend with its own tuning (THUDS). Aria's "bump" above stays exactly as it is: it is the baseline.
func _bend(f: float, dec: float, sag: float, att_s: float, dur: float, wood: float, spring: float) -> PackedFloat32Array:
	var b := _buf(dur)
	var lp := 0.0
	var lp2 := 0.0
	var ph := 0.0
	var ph2 := 0.0
	for i in b.size():
		var t := float(i) / RATE
		var att := 0.5 - 0.5 * cos(PI * minf(1.0, t / att_s))
		var bend := 1.0 - sag * minf(1.0, t / 0.18)
		ph += TAU * f * bend / RATE
		ph2 += TAU * f * 2.23 * bend / RATE
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.03
		lp2 += (lp - lp2) * 0.05
		var v := sin(ph) * exp(-t * dec) + wood * sin(ph2) * exp(-t * dec * 1.4) + lp2 * 3.0 * exp(-t * dec * 1.2)
		if spring > 0.0 and t > 0.09:   # the give-back: a smaller, slightly higher second swell
			var u := t - 0.09
			v += spring * sin(TAU * f * 1.12 * u) * exp(-u * dec * 1.3) * minf(1.0, u / 0.015)
		b[i] = v * att
	_tail(b, 0.04)
	return b


# The watery layer under the bounce (Nero 9 Dec 09:41, "more watery"): a slosh of filtered noise whose pitch
# rocks back and forth as the water settles, a second smaller swell as it comes back, and three low, soft
# bubbles rising through it. Played under the thud on every low point; the thud itself is unchanged.
func _slosh() -> PackedFloat32Array:
	var b := _buf(0.62)
	var low := 0.0
	var band := 0.0
	for i in b.size():
		var t := float(i) / RATE
		var fc := 230.0 + 110.0 * sin(TAU * 6.5 * t) * exp(-3.5 * t) - 60.0 * minf(1.0, t / 0.5)
		var f := 2.0 * sin(PI * fc / RATE)
		var hi := _rng.randf_range(-1.0, 1.0) - low - 0.35 * band
		band += f * hi
		low += f * band
		var env := (0.5 - 0.5 * cos(PI * minf(1.0, t / 0.03))) * exp(-t * 7.0)
		if t > 0.16:   # the water coming back: a smaller second swell
			var u := t - 0.16
			env += 0.45 * minf(1.0, u / 0.05) * exp(-u * 8.0)
		b[i] = band * env * 0.9
	for k in 3:
		var at: float = [0.04, 0.12, 0.25][k]
		var f0: float = [210.0, 270.0, 180.0][k]
		var s0 := int(at * RATE)
		var ph := 0.0
		for i in int(0.11 * RATE):
			var t := float(i) / RATE
			if s0 + i >= b.size():
				break
			ph += TAU * f0 * (1.0 + 0.9 * t / 0.11) / RATE
			b[s0 + i] += sin(ph) * exp(-t * 28.0) * minf(1.0, t / 0.006) * float([0.5, 0.35, 0.28][k])
	_tail(b, 0.06)
	return b


# A soft slap on the wrist (Nero 9 Dec 10:47, in place of the slosh): a short, padded skin-on-skin pat, a quick
# burst of softened noise over a small low body. Played under the thud on the bounce's low points.
func _pat() -> PackedFloat32Array:
	var b := _buf(0.16)
	var lp := 0.0
	var lp2 := 0.0
	var ph := 0.0
	for i in b.size():
		var t := float(i) / RATE
		var n := _rng.randf_range(-1.0, 1.0)
		lp += (n - lp) * 0.32
		lp2 += (lp - lp2) * 0.45
		var att := minf(1.0, t / 0.0015)
		ph += TAU * lerpf(150.0, 190.0, exp(-t * 60.0)) / RATE
		b[i] = (lp2 * 1.6 * exp(-t * 70.0) + 0.55 * sin(ph) * exp(-t * 38.0)) * att
	_tail(b, 0.03)
	return b


# A very soft, muffled water drop (Nero 9 Dec 10:47) for the slow bounces at the end: a low drop whose pitch
# rises as it rings, heard through a wall (gently low-passed), with a faint ring after it.
func _drip() -> PackedFloat32Array:
	var b := _buf(0.5)
	var ph := 0.0
	var lp := 0.0
	var lp2 := 0.0
	for i in b.size():
		var t := float(i) / RATE
		var f := 420.0 * (1.0 + 0.9 * minf(1.0, t / 0.07))
		ph += TAU * f / RATE
		var att := 0.5 - 0.5 * cos(PI * minf(1.0, t / 0.006))
		var v := sin(ph) * exp(-t * 26.0) * att + 0.18 * sin(ph * 0.5) * exp(-t * 9.0) * att
		lp += (v - lp) * 0.22
		lp2 += (lp - lp2) * 0.3
		b[i] = lp2
	_tail(b, 0.05)
	return b


# --- Their own morning sound (Nero 9 Dec 00:05, idea 2), in place of the bell. Soft, short, far off. ---

# Delia: the kettle on the stove, singing in B flat (932 Hz) as it comes up, then taken off the heat.
func _kettle() -> PackedFloat32Array:
	var b := _buf(2.6)
	var ph := 0.0
	var lp := 0.0
	for i in b.size():
		var t := float(i) / RATE
		var up := clampf(t / 1.3, 0.0, 1.0)
		var f := lerpf(780.0, 932.33, 1.0 - pow(1.0 - up, 2.0)) * (1.0 + 0.004 * sin(TAU * 5.0 * t))
		ph += TAU * f / RATE
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.35
		var env := up * up * (1.0 - clampf((t - 2.0) / 0.6, 0.0, 1.0))
		b[i] = (sin(ph) * (0.25 + 0.75 * up) + lp * 0.5 * (1.0 - 0.6 * up)) * env
	_tail(b, 0.05)
	return b

# Clem: a glass set down on the counter: a soft knock and a short, clear ring.
func _glass() -> PackedFloat32Array:
	var b := _buf(1.1)
	_bump(b, 0.0, 190.0, 150.0, 40.0, 0.5)
	for p in [[2350.0, 1.0, 5.5], [3810.0, 0.45, 7.0], [5420.0, 0.22, 9.0]]:
		for i in b.size():
			var t := float(i) / RATE
			b[i] += sin(TAU * p[0] * t) * p[1] * 0.35 * exp(-t * p[2]) * minf(1.0, t / 0.002)
	_tail(b, 0.05)
	return b

# Charlotte: a match struck: a scratch, a small flare, then the flame's soft breath dying down.
func _match() -> PackedFloat32Array:
	var b := _buf(1.5)
	var lp := 0.0
	var hp := 0.0
	for i in b.size():
		var t := float(i) / RATE
		var n := _rng.randf_range(-1.0, 1.0)
		hp += (n - hp) * 0.5
		var scratch := (n - hp) * (0.8 * (1.0 - absf(t - 0.06) / 0.06) if t < 0.12 else 0.0) * (0.6 + 0.4 * absf(sin(t * 420.0)))
		lp += (n - lp) * 0.08
		var flare := lp * 1.6 * clampf((t - 0.1) / 0.06, 0.0, 1.0) * exp(-maxf(0.0, t - 0.16) * 3.2) if t > 0.1 else 0.0
		b[i] = scratch + flare
	_tail(b, 0.06)
	return b

# Mara: a skipping rope warming up: four soft whooshes, each with a light tap on the floor, slowing to a stop.
func _rope() -> PackedFloat32Array:
	var b := _buf(2.2)
	var at := 0.05
	for k in 4:
		var lp := 0.0
		var s0 := int(at * RATE)
		for i in range(s0, mini(b.size(), s0 + int(0.32 * RATE))):
			var u := float(i - s0) / RATE
			var c := 0.08 + 0.25 * (u / 0.32)   # the swish brightens as the rope comes round
			lp += (_rng.randf_range(-1.0, 1.0) - lp) * c
			b[i] += lp * sin(PI * u / 0.32) * 0.7 * (1.0 - 0.15 * k)
		_bump(b, at + 0.3, 240.0, 160.0, 45.0, 0.35 * (1.0 - 0.15 * k))
		at += 0.42 + 0.06 * k
	_tail(b, 0.05)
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


# Their own quiet background for the night (Nero 23:47 for Aria's sea; 9 Dec 00:05, idea 1, for everyone):
#   sea = Aria's sea through her window (the baseline, unchanged), chimes = Delia's wind chimes on the dock far
#   off, rain = Clem's soft rain on the bar's awning, stove = Charlotte's crackling stove, surf = Mara's surf by
#   the beach gym, spring = trickling water at the hot springs (anyone's night there).
# Each is a seamless 16-second loop. loop_gain(n) evens out how loud they feel against the sea.
const LOOPS := ["sea", "chimes", "rain", "stove", "surf", "spring"]
var _loops: Dictionary = {}
var _loop_gain: Dictionary = {}

func loop_gain(n: String) -> float:
	if not _loops.has(n):
		loop_stream(n)
	return float(_loop_gain.get(n, 0.0))

func loop_stream(n: String) -> AudioStreamWAV:
	if _loops.has(n):
		return _loops[n]
	if not n in LOOPS:
		return null
	var dur := 16.0
	var xf := int(0.5 * RATE)
	var size := int(dur * RATE)
	var b := _buf(dur + 0.5)      # the bed runs half a second over, then folds back onto its start
	var ev := _buf(dur)           # events (drops, pops, chimes) wrap round, so they never click either
	match n:
		"sea": _loop_sea(b, dur)
		"chimes": _loop_chimes(b, ev, dur)
		"rain": _loop_rain(b, ev, dur)
		"stove": _loop_stove(b, ev, dur)
		"surf": _loop_surf(b, dur)
		"spring": _loop_spring(b, ev, dur)
	for i in xf:
		var k := float(i) / xf
		b[i] = b[i] * k + b[size + i] * (1.0 - k)
	b.resize(size)
	for i in size:
		b[i] += ev[i]
	var peak := 0.0001
	var sq := 0.0
	for v in b:
		peak = maxf(peak, absf(v))
		sq += v * v
	var rms := sqrt(sq / size) * 0.85 / peak
	if n == "sea":
		_loop_gain[n] = 0.0
		_loops["_sea_rms"] = rms
	else:
		var ref := float(_loops.get("_sea_rms", 0.0))
		if ref <= 0.0:
			loop_stream("sea")
			ref = float(_loops.get("_sea_rms", rms))
		_loop_gain[n] = clampf(linear_to_db(ref / maxf(rms, 0.0001)), -8.0, 6.0)
	var st := _to_wav(b)
	st.loop_mode = AudioStreamWAV.LOOP_FORWARD
	st.loop_begin = 0
	st.loop_end = size
	_loops[n] = st
	return st

# Aria's: a calm sea far off, soft low noise that swells and settles twice, like small waves (as in v7).
func _loop_sea(b: PackedFloat32Array, dur: float) -> void:
	var lp := 0.0
	var lp2 := 0.0
	for i in b.size():
		var t := float(i) / RATE
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.06
		lp2 += (lp - lp2) * 0.12
		var u := t / dur
		var swell := 0.35 + 0.65 * pow(0.5 - 0.5 * cos(TAU * 2.0 * u + 0.4 * sin(TAU * u)), 1.6)
		b[i] = lp2 * swell

# Mara's: the same sea, closer and bigger: three waves, each breaking with a brighter wash that draws back.
func _loop_surf(b: PackedFloat32Array, dur: float) -> void:
	var lp := 0.0
	var lp2 := 0.0
	var hp := 0.0
	for i in b.size():
		var t := float(i) / RATE
		var n := _rng.randf_range(-1.0, 1.0)
		lp += (n - lp) * 0.07
		lp2 += (lp - lp2) * 0.14
		hp += (n - hp) * 0.3
		var u := fposmod(t / dur * 3.0, 1.0)
		var swell := 0.3 + 0.7 * pow(sin(PI * minf(1.0, u / 0.55)), 2.0)
		var wash := exp(-maxf(0.0, u - 0.4) * 9.0) * clampf((u - 0.3) / 0.1, 0.0, 1.0)
		b[i] = lp2 * swell + hp * 0.12 * wash

# Delia's: a faint breeze, and wind chimes on the dock far off: a few soft notes now and then, never a tune.
func _loop_chimes(b: PackedFloat32Array, ev: PackedFloat32Array, dur: float) -> void:
	var lp := 0.0
	var lp2 := 0.0
	for i in b.size():
		var t := float(i) / RATE
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.04
		lp2 += (lp - lp2) * 0.08
		b[i] = lp2 * (0.5 + 0.5 * sin(TAU * t / dur * 2.0 + 1.0)) * 0.6
	var notes := [1046.5, 1174.7, 1396.9, 1568.0, 1760.0]   # a pentatonic set, as chimes are tuned
	var at := 0.4
	while at < dur:
		var cluster := _rng.randi_range(1, 3)
		for c in cluster:
			_strike(ev, at + c * _rng.randf_range(0.12, 0.3), notes[_rng.randi() % notes.size()], _rng.randf_range(0.10, 0.18), 1.6)
		at += _rng.randf_range(1.6, 3.4)

# Clem's: soft rain on the bar's awning: a hush, small drops on the canvas, now and then a drip from its edge.
func _loop_rain(b: PackedFloat32Array, ev: PackedFloat32Array, dur: float) -> void:
	var lp := 0.0
	var lp2 := 0.0
	for i in b.size():
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.25
		lp2 += (lp - lp2) * 0.3
		b[i] = lp2 * 0.5
	var at := 0.0
	while at < dur:
		_tap(ev, at, _rng.randf_range(900.0, 1700.0), _rng.randf_range(0.05, 0.12), 90.0)    # drops on the canvas
		at += _rng.randf_range(0.03, 0.16)
	at = 0.5
	while at < dur:
		_drop(ev, at, _rng.randf_range(520.0, 700.0), 0.22)   # a fat drip off the edge
		at += _rng.randf_range(0.9, 1.8)

# Charlotte's: a stove: a low warm roar, and little crackles and pops in uneven clusters.
func _loop_stove(b: PackedFloat32Array, ev: PackedFloat32Array, dur: float) -> void:
	var lp := 0.0
	var lp2 := 0.0
	for i in b.size():
		var t := float(i) / RATE
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.02
		lp2 += (lp - lp2) * 0.05
		b[i] = lp2 * 2.2 * (0.8 + 0.2 * sin(TAU * t * 0.37))
	var at := 0.0
	while at < dur:
		var n := _rng.randi_range(1, 5)
		for c in n:
			_crack(ev, at + c * _rng.randf_range(0.02, 0.09), _rng.randf_range(0.12, 0.4))
		if _rng.randf() < 0.12:
			_crack(ev, at + 0.2, 0.8)   # now and then a bigger pop
		at += _rng.randf_range(0.25, 1.1)

# The hot springs: trickling water, many tiny rising bubbles over a soft running hush.
func _loop_spring(b: PackedFloat32Array, ev: PackedFloat32Array, dur: float) -> void:
	var lp := 0.0
	var lp2 := 0.0
	for i in b.size():
		var t := float(i) / RATE
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.15
		lp2 += (lp - lp2) * 0.2
		b[i] = lp2 * 0.35 * (0.85 + 0.15 * sin(TAU * t * 0.5))
	var at := 0.0
	while at < dur:
		_drop(ev, at, _rng.randf_range(450.0, 1300.0), _rng.randf_range(0.05, 0.14))
		at += _rng.randf_range(0.02, 0.11)

# --- small makers for the loops' events; each wraps round the loop's end ---
func _put(ev: PackedFloat32Array, i: int, v: float) -> void:
	ev[posmod(i, ev.size())] += v

func _strike(ev: PackedFloat32Array, at: float, f: float, amp: float, dec: float) -> void:
	var s0 := int(at * RATE)
	for i in int(2.5 * RATE):
		var t := float(i) / RATE
		var v := (sin(TAU * f * t) + 0.35 * sin(TAU * f * 2.76 * t) * exp(-t * 3.0)) * exp(-t * dec) * minf(1.0, t / 0.003)
		_put(ev, s0 + i, v * amp)

func _tap(ev: PackedFloat32Array, at: float, f: float, amp: float, dec: float) -> void:
	var s0 := int(at * RATE)
	for i in int(0.05 * RATE):
		var t := float(i) / RATE
		_put(ev, s0 + i, sin(TAU * f * t) * exp(-t * dec) * amp * minf(1.0, t / 0.002))

func _drop(ev: PackedFloat32Array, at: float, f: float, amp: float) -> void:
	# a water drop / bubble: a short tone whose pitch rises as it rings
	var s0 := int(at * RATE)
	var ph := 0.0
	var len := 0.06
	for i in int(len * RATE):
		var t := float(i) / RATE
		ph += TAU * f * (1.0 + 2.2 * t / len) / RATE
		_put(ev, s0 + i, sin(ph) * exp(-t * 55.0) * amp * minf(1.0, t / 0.002))

func _crack(ev: PackedFloat32Array, at: float, amp: float) -> void:
	var s0 := int(at * RATE)
	var lp := 0.0
	for i in int(0.012 * RATE):
		var t := float(i) / RATE
		var n := _rng.randf_range(-1.0, 1.0)
		lp += (n - lp) * 0.6
		_put(ev, s0 + i, (n - lp) * exp(-t * 400.0) * amp)
