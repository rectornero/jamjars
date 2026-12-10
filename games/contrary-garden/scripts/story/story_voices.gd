extends Node
## Dark keyboard voices for the Skulled Ones (Nero 10 Dec 12:37). Ported from Starchasers' sfx.gd keyboard voices:
## a typing label is watched every frame and the speaker blips once every few letters; the letter picks the vowel
## colour (kv_<who>_0..2.wav, made by tools/story_voices.py) and a pitch step, so a word always "sounds" the same.
## Dark: minor-key steps, low notes, moods that bend down. There is NO whisper voice (Nero: "sounds bad").
## Speakers without their own voice get a low hum from the nearest cast voice at a pitch from their name.

const KEYBOARD := {
	"grimgor": {"every": 3, "steps": [0, 3, 5, -2, 0, 7, 3], "db": -6.0},       # loud uncle: wanders, shouts up
	"vex": {"every": 2, "steps": [0, 1, 0, 3, -1, 0], "db": -9.0},               # clipped: half-steps, a chant
	"kettlebrand": {"every": 5, "steps": [0, 0, -2, 0, -5], "db": -5.0},         # slow iron: barely moves
	"mildew": {"every": 3, "steps": [0, 3, 7, 5, 3, 10], "db": -8.0},           # sweet and wobbly: wide, minor
	"vorga": {"every": 4, "steps": [0, -2, 3, 0, 5, -4], "db": -6.0},            # grandmother of war: slow, deep
	"hush": {"every": 6, "steps": [0, -1, 0], "db": -4.0},                       # the Unbroken Hush: one low note
	"you": {"every": 2, "steps": [0, 3, 5, 3, 7, 0], "db": -11.0},              # you: small, quick, still dark
	"gran": {"every": 3, "steps": [0, -2, 0, 3], "db": -7.0},
}
## Who speaks with which voice file (cast keys in the scripts -> kv_<file>).
const FILE := {"grimgor": "grimgor", "vex": "vex", "sister": "vex", "kettlebrand": "kettlebrand", "mildew": "mildew",
	"mother": "mildew", "vorga": "vorga", "hush": "hush", "you": "thirteen", "gran": "vorga"}
## Moods bend any voice: [semitones, extra letters per blip, dB]
const MOOD := {"shout": [2.0, -1, 3.0], "smug": [1.0, 0, 0.0], "hurt": [-3.0, 1, -3.0], "dark": [-4.0, 1, -1.0]}

var players: Array = []
var streams := {}
var on := true
var _lab: Control = null
var _who := ""
var _mood := ""
var _seen := 0
var _count := 0

func _ready() -> void:
	for i in 4:
		var p := AudioStreamPlayer.new()
		p.bus = &"Voice" if AudioServer.get_bus_index(&"Voice") >= 0 else &"Master"   # Settings > Voices
		add_child(p)
		players.append(p)

func key(who: String) -> String:
	return who.to_lower().strip_edges().split(" ")[0]

func _stream(name: String):
	if not streams.has(name):
		var path := "res://assets/story/voices/%s.wav" % name
		streams[name] = load(path) if ResourceLoader.exists(path) else null
	return streams[name]

## Watch a typing label; "" or null stops.
func watch(label: Control, who: String, mood := "") -> void:
	_lab = label if who != "" else null
	_who = who
	_mood = mood
	_seen = 0
	_count = 0

func _every() -> int:
	var k := key(_who)
	var m: Array = MOOD.get(_mood, [0.0, 0, 0.0])
	return maxi(1, int(KEYBOARD.get(k, {}).get("every", 3)) + int(m[1]))

func _process(_dt: float) -> void:
	if _lab == null:
		return
	if not is_instance_valid(_lab):
		_lab = null
		return
	var vc := int(_lab.get("visible_characters"))
	var txt: String = _lab.call("get_parsed_text") if _lab is RichTextLabel else String(_lab.get("text"))
	var total := txt.length()
	if vc < 0 or float(_lab.get("visible_ratio")) >= 1.0:
		vc = total
	if vc - _seen > 8:   # tapped complete: no burst
		_seen = vc
	while _seen < vc and _seen < total:
		var ch: String = txt[_seen]
		_seen += 1
		if ch in " .,!?;:-\n\"'()…—":
			continue
		_count += 1
		if _count % _every() == 1 or _every() == 1:
			var last := _seen >= total - 2
			blip(_who, ch, _mood, last and txt.strip_edges().ends_with("?"))
	if _seen >= total:
		_lab = null

func blip(who: String, ch := "", mood := "", rising := false) -> void:
	if not on or who == "":
		return
	var k := key(who)
	var code := ch.unicode_at(0) if ch != "" else randi()
	var m: Array = MOOD.get(mood, [0.0, 0, 0.0])
	var semis: float = float(m[0]) + (4.0 if rising else 0.0)
	var kb: Dictionary = KEYBOARD.get(k, {})
	var file: String = FILE.get(k, "")
	var db := -8.0
	if kb.is_empty():
		# strangers: the nearest cast hum, pitched from their name so they always sound the same
		file = "grimgor" if absi(k.hash()) % 2 == 0 else "mildew"
		semis += float(absi(k.hash()) % 7) - 3.0
	else:
		var st: Array = kb.steps
		semis += float(st[code % st.size()])
		db = float(kb.db)
	var s = _stream("kv_%s_%d" % [file, code % 3])
	if s == null:
		return
	for p in players:
		if not p.playing:
			p.stream = s
			p.volume_db = db + float(m[2])
			p.pitch_scale = pow(2.0, semis / 12.0) * randf_range(0.985, 1.015)
			p.play()
			return
	players[0].stop()
	players[0].stream = s
	players[0].play()
