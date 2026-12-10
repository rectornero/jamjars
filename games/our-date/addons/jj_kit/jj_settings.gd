extends RefCounted
## Shared settings and accessibility for every Jam Jar. Saved to user://jj_settings.cfg.
## Every jar reads these and honours them; the settings screen in each jar lists them all.

signal changed

const DEFAULTS := {
	"text_scale": 1.0,        # 1.0, 1.25 or 1.5
	"reduce_motion": false,   # no shakes, flashes or card flips; reveals show at once
	"high_contrast": false,   # darker ink, solid panels
	"hold_to_repeat": true,   # holding a button repeats it (clicker bits never need mashing)
	"master_volume": 0.8,
	"music_volume": 0.7,
	"sound_volume": 0.8,      # sound effects (Our Place: Sound bus)
	"voices_volume": 0.8,     # keyboard voices / typing blips (Voices bus)
	"ambience_volume": 0.8,   # sea, rain, loops (Ambience bus)
	"text_speed": 1.0,        # how fast lines type: 0.5 .. 2.0
	"auto_speed": 1.0,        # auto-read pace: 0.5 (slow) .. 2.0 (quick)
	"show_odds_always": true, # locked on: odds are never hidden (kept here so the screen can say so)
}

var values := DEFAULTS.duplicate()
var path := "user://jj_settings.cfg"


func get_value(key: String):
	return values.get(key, DEFAULTS.get(key))


func set_value(key: String, v) -> void:
	if key == "show_odds_always":
		return  # not a choice: Artache always prints odds
	values[key] = v
	save()
	changed.emit()


func font_size(base: int) -> int:
	return int(round(base * float(get_value("text_scale"))))


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return
	for k in DEFAULTS:
		values[k] = cfg.get_value("jj", k, DEFAULTS[k])
	values["show_odds_always"] = true


func save() -> void:
	var cfg := ConfigFile.new()
	for k in values:
		cfg.set_value("jj", k, values[k])
	cfg.save(path)
