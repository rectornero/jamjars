extends RefCounted
## Her little tune (Nero 9 Dec 10:48, idea 5 of 6): each of the four has a short tune of her own that plays quietly
## in her room in place of the music, and it grows fuller as you get closer:
##   level 0  the melody alone, in her own voice (Aria a music box, Delia a tuning-fork bell, Clem a plucked string,
##            Mara a marimba)
##   level 1  closeness 65+: a soft bass under it (everyone starts at 55)
##   level 2  closeness 80+: warm chords
##   level 3  after your first night together: a high bell answering the melody
## Code-made here from sine waves (no recorded or borrowed sound), looped seamlessly, cached per person and level.
## API: Tune.level(save, id) -> int;  Tune.stream(id, level) -> AudioStreamWAV (null for anyone without a tune)
##      Tune.request(id, level, cb) calls cb(stream) now if it is ready, else builds it on a worker thread (about a
##      second) and calls cb on the main thread, so opening her room never stalls.

const N := preload("res://scripts/needs.gd")

const RATE := 22050
## Each: bpm, voice, melody (32 quarter notes, MIDI, 0 = rest), chords (4, two bars each, MIDI triads)
const TUNES := {
	"aria": {"bpm": 76, "voice": "box",
		"mel": [76, 79, 81, 79, 76, 74, 72, 0, 72, 76, 74, 72, 69, 72, 74, 0, 77, 76, 74, 72, 74, 76, 74, 0, 72, 74, 76, 79, 79, 0, 0, 0],
		"ch": [[48, 52, 55], [45, 48, 52], [41, 45, 48], [43, 47, 50]]},
	"delia": {"bpm": 66, "voice": "bell",
		"mel": [77, 0, 81, 79, 77, 76, 74, 0, 74, 77, 76, 74, 72, 0, 0, 0, 70, 72, 74, 77, 76, 74, 72, 0, 74, 76, 77, 81, 77, 0, 0, 0],
		"ch": [[41, 45, 48], [38, 41, 45], [46, 50, 53], [48, 52, 55]]},
	"clem": {"bpm": 104, "voice": "pluck",
		"mel": [79, 81, 83, 79, 81, 0, 77, 0, 79, 79, 76, 74, 72, 74, 0, 0, 76, 77, 79, 81, 83, 81, 79, 0, 77, 76, 74, 76, 79, 0, 79, 0],
		"ch": [[43, 47, 50], [41, 45, 48], [48, 52, 55], [50, 54, 57]]},
	"mara": {"bpm": 120, "voice": "marimba",
		"mel": [74, 78, 81, 78, 74, 78, 81, 86, 83, 81, 79, 78, 76, 0, 76, 0, 78, 79, 81, 83, 85, 83, 81, 0, 78, 76, 74, 76, 74, 0, 0, 0],
		"ch": [[50, 54, 57], [43, 47, 50], [47, 50, 54], [45, 49, 52]]},
}

static var _cache := {}
static var _tasks: Array = []


static func has(id: String) -> bool:
	return TUNES.has(id)


static func level(save: Dictionary, id: String) -> int:
	if N.nights(save, id) >= 1:
		return 3
	var c := int(N.get_needs(save, id).get("closeness", N.START))
	return 2 if c >= 80 else (1 if c >= 65 else 0)


static func _hz(m: int) -> float:
	return 440.0 * pow(2.0, (m - 69) / 12.0)


## One note into the loop buffer, wrapping its tail round to the start so the loop is seamless.
static func _note(b: PackedFloat32Array, at: int, f: float, dur: float, amp: float, voice: String) -> void:
	var n := int(dur * RATE)
	var size := b.size()
	var ph := 0.0
	for i in n:
		var t := float(i) / RATE
		ph += TAU * f / RATE
		var v := 0.0
		match voice:
			"box":      # a music box: bright tine, quick fall, a little shimmer
				v = (sin(ph) + 0.35 * sin(ph * 2.0) + 0.12 * sin(ph * 5.4)) * exp(-t * 4.5) * minf(1.0, t / 0.003)
			"bell":     # a tuning-fork bell: pure, slow to fade
				v = (sin(ph) + 0.2 * sin(ph * 2.76) * exp(-t * 6.0)) * exp(-t * 1.8) * minf(1.0, t / 0.004)
			"pluck":    # a plucked string: warm, a soft twang that settles
				v = (sin(ph) + 0.5 * sin(ph * 2.0) * exp(-t * 7.0) + 0.25 * sin(ph * 3.0) * exp(-t * 11.0)) * exp(-t * 3.6) * minf(1.0, t / 0.002)
			"marimba":  # a marimba: round and woody, short
				v = (sin(ph) + 0.3 * sin(ph * 4.0) * exp(-t * 25.0)) * exp(-t * 6.5) * minf(1.0, t / 0.002)
			"bass":
				v = sin(ph) * exp(-t * 1.4) * minf(1.0, t / 0.02)
			"pad":      # soft chords: swell in, fade out over the two bars
				v = (sin(ph) + 0.25 * sin(ph * 2.0)) * sin(PI * minf(1.0, t / dur))
			"chime":
				v = sin(ph) * exp(-t * 3.0) * minf(1.0, t / 0.003)
		b[(at + i) % size] += v * amp


static func request(id: String, lvl: int, cb: Callable) -> void:
	if not TUNES.has(id):
		return
	var key := "%s:%d" % [id, lvl]
	if _cache.has(key):
		cb.call(_cache[key])
		return
	var box := {"st": null}
	var tid := WorkerThreadPool.add_task(func(): box.st = _build(id, lvl))
	_tasks.append(tid)
	_poll(tid, key, box, cb)


## Hands the built tune over on the main thread once its task is done (checked once a frame, never blocking).
static func _poll(tid: int, key: String, box: Dictionary, cb: Callable) -> void:
	if not WorkerThreadPool.is_task_completed(tid):
		var tree := Engine.get_main_loop() as SceneTree
		if tree:
			tree.process_frame.connect(func(): _poll(tid, key, box, cb), CONNECT_ONE_SHOT)
		return
	WorkerThreadPool.wait_for_task_completion(tid)
	_tasks.erase(tid)
	if box.st != null:
		_cache[key] = box.st
	if cb.is_valid():
		cb.call(box.st)


## Wait for any tune still being built (call before the game closes, so no thread outlives it).
static func wait_all() -> void:
	for tid in _tasks.duplicate():
		WorkerThreadPool.wait_for_task_completion(tid)
	_tasks.clear()


static func stream(id: String, lvl: int) -> AudioStreamWAV:
	if not TUNES.has(id):
		return null
	var key := "%s:%d" % [id, lvl]
	if not _cache.has(key):
		_cache[key] = _build(id, lvl)
	return _cache[key]


static func _build(id: String, lvl: int) -> AudioStreamWAV:
	var tu: Dictionary = TUNES[id]
	var beat := 60.0 / float(tu.bpm)
	var total := int(round(32 * beat * RATE))
	var b := PackedFloat32Array()
	b.resize(total)
	var mel: Array = tu.mel
	for k in mel.size():
		if int(mel[k]) > 0:
			_note(b, int(k * beat * RATE), _hz(int(mel[k])), minf(2.2, beat * 3.0), 0.55, String(tu.voice))
	for c in 4:
		var at := int(c * 8 * beat * RATE)
		var ch: Array = tu.ch[c]
		if lvl >= 1:   # the bass: the root, on the first beat of each bar
			for bar in 2:
				_note(b, at + int(bar * 4 * beat * RATE), _hz(int(ch[0]) - 12), beat * 3.5, 0.32, "bass")
		if lvl >= 2:   # warm chords across the two bars
			for m in ch:
				_note(b, at, _hz(int(m) + 12), 8 * beat, 0.09, "pad")
		if lvl >= 3:   # a high bell answering the melody, at the end of each phrase
			_note(b, at + int(6 * beat * RATE), _hz(int(mel[c * 8]) + 12 if int(mel[c * 8]) > 0 else int(ch[2]) + 24), 1.6, 0.18, "chime")
	var peak := 0.0001
	for v in b:
		peak = maxf(peak, absf(v))
	var g := 0.8 / peak
	var bytes := PackedByteArray()
	bytes.resize(total * 2)
	for i in total:
		bytes.encode_s16(i * 2, int(clampf(b[i] * g, -1.0, 1.0) * 32767.0))
	var st := AudioStreamWAV.new()
	st.format = AudioStreamWAV.FORMAT_16_BITS
	st.mix_rate = RATE
	st.stereo = false
	st.data = bytes
	st.loop_mode = AudioStreamWAV.LOOP_FORWARD
	st.loop_begin = 0
	st.loop_end = total
	return st
