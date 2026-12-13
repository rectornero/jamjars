extends Node
## Keyboard voices and a typewriter for the date box (Nero, 9 Dec 2026: "Bring keyboard voices from Starchasers' repo
## to here. Don't use the whisper voice: it sounds bad." Aria soft, Delia polite, Clem lively, Mara bouncy).
## Ported from Starchasers scripts/sfx.gd (KEYBOARD, VOICE_MOOD): every few letters a soft blip in the speaker's own
## voice; the letter picks the vowel colour and the pitch step, so the same word always sounds the same; the last blip
## of a question rises. Sounds: assets/sfx/voices/kv_<who>_<0..2>.wav (tools/voices.py). No whisper: a dozing line
## plays the normal voice, a little lower, slower and quieter.
##
##   type_line(label, who, mood)  start typing a RichTextLabel (who "" = narration or you: types, no voice)
##   busy() -> bool                still typing
##   finish()                      show the whole line now (a click while typing does this instead of going on)
##   enabled, reduced              voices on/off; reduced motion shows lines at once
## Owner: the "Expand Our Place into relationship stages" thread.

const DIR := "res://assets/sfx/voices/"
const CPS := 52.0                 # letters per second
## every: one blip per that many letters. steps: semitones the letters move through. db: level.
const KEYBOARD := {
	"aria": {"every": 3, "steps": [0, 4, 2, 7, 4], "db": -10.0},          # Starchasers: gentle, rounded (soft)
	"mara": {"every": 2, "steps": [0, 4, 7, 2, 5, 9], "db": -11.0},       # Starchasers: all over the place (bouncy)
	"delia": {"every": 3, "steps": [0, 2, 0, -1, 2, 4], "db": -10.0},     # new: level, measured steps (polite)
	"clem": {"every": 2, "steps": [0, 5, 3, 7, 2, 9, 5], "db": -11.0},    # new: quick, wide jumps (lively)
	"charlotte": {"every": 2, "steps": [0, 3, -2, 5, 0, 7], "db": -10.5},  # new: clipped, a dip then a flare (prickly, warm)
}
## Moods bend the voice: [semitones, letters per blip added, dB]. No whisper anywhere.
const MOOD := {"bright": [2.0, 0, 1.5], "flustered": [3.0, -1, 1.0], "dozing": [-2.0, 1, -4.0], "neutral": [0.0, 0, 0.0]}
const PUNCT := " .,!?;:-\n\"'()…"
const PAUSE := {".": 0.22, "!": 0.22, "?": 0.24, ",": 0.1, "…": 0.3, ";": 0.12, ":": 0.12}

var enabled := true
var speed := 1.0   # settings "text_speed" (0.5 .. 2.0)
var reduced := false
var _label: RichTextLabel
var _who := ""
var _mood := "neutral"
var _text := ""
var _shown := 0.0
var _count := 0
var _wait := 0.0
var _streams := {}
var _players: Array = []
var _next := 0


func _ready() -> void:
	for i in 4:
		var p := AudioStreamPlayer.new()
		p.bus = "Voices" if AudioServer.get_bus_index("Voices") != -1 else "Master"
		add_child(p)
		_players.append(p)


func type_line(label: RichTextLabel, who: String, mood := "neutral") -> void:
	_label = label
	_who = who.to_lower() if KEYBOARD.has(who.to_lower()) else ""
	_mood = mood if MOOD.has(mood) else "neutral"
	_text = label.get_parsed_text()
	_shown = 0.0
	_count = 0
	_wait = 0.0
	if reduced:
		finish()
		return
	label.visible_characters = 0
	set_process(true)


func busy() -> bool:
	return _label != null and is_instance_valid(_label) and _label.visible_characters >= 0 and _label.visible_characters < _text.length()


func finish() -> void:
	if _label != null and is_instance_valid(_label):
		_label.visible_characters = -1
	_label = null
	set_process(false)


func _process(delta: float) -> void:
	if _label == null or not is_instance_valid(_label):
		set_process(false)
		return
	if _wait > 0.0:
		_wait -= delta
		return
	var cps := CPS * speed * (0.8 if _mood == "dozing" else 1.0)
	var before := int(_shown)
	_shown += delta * cps
	var now := mini(int(_shown), _text.length())
	for i in range(before, now):
		var ch := _text[i]
		if PAUSE.has(ch) and i < _text.length() - 1:
			_wait = PAUSE[ch]
			now = i + 1
			_shown = float(now)
			break
		if ch in PUNCT:
			continue
		_count += 1
		var every := maxi(1, int(KEYBOARD.get(_who, {}).get("every", 3)) + int(MOOD[_mood][1]))
		if _count % every == 1 or every == 1:
			var rest := _text.substr(i + 1).strip_edges()
			blip(_who, ch, _mood, rest.length() <= 2 and _text.strip_edges().ends_with("?"))
	_label.visible_characters = now
	if now >= _text.length():
		finish()


## One blip for who on letter ch. rising: the last blip of a question goes up.
func blip(who: String, ch: String, mood := "neutral", rising := false) -> void:
	if not enabled or not KEYBOARD.has(who):
		return
	var kb: Dictionary = KEYBOARD[who]
	var m: Array = MOOD.get(mood, MOOD.neutral)
	var code := ch.unicode_at(0) if ch != "" else 0
	var st: Array = kb.steps
	var semis: float = float(m[0]) + float(st[code % st.size()]) + (5.0 if rising else 0.0)
	var key := "kv_%s_%d" % [who, code % 3]
	if not _streams.has(key):
		_streams[key] = load(DIR + key + ".wav") if ResourceLoader.exists(DIR + key + ".wav") else null
	if _streams[key] == null:
		return
	var p: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _streams[key]
	p.volume_db = float(kb.db) + float(m[2])
	p.pitch_scale = pow(2.0, semis / 12.0)
	p.play()
