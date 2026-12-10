extends RefCounted
## Audio buses for the settings sliders (1.0 review P2): Music, Sound, Voices, Ambience, all into Master.
## ensure() makes them once; bus(name) gives the name if it exists, else "Master"; apply(settings) sets volumes.

const NAMES := ["Music", "Sound", "Voices", "Ambience"]
const KEYS := {"Music": "music_volume", "Sound": "sound_volume", "Voices": "voices_volume", "Ambience": "ambience_volume"}


static func ensure() -> void:
	for n in NAMES:
		if AudioServer.get_bus_index(n) == -1:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, n)
			AudioServer.set_bus_send(i, "Master")


static func bus(n: String) -> String:
	return n if AudioServer.get_bus_index(n) != -1 else "Master"


static func apply(settings) -> void:
	ensure()
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(float(settings.get_value("master_volume")), 0.0001)))
	for n in NAMES:
		var v = settings.get_value(KEYS[n])
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(n), linear_to_db(maxf(float(v if v != null else 0.8), 0.0001)))
