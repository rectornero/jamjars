# Night Scene Maker

A web page that plays the door night exactly like scripts/door_night.gd, with every cue editable: intro, door and
outro pictures, two heart colours, the short words, the fade-to-white words, the phases (seconds, speed, strength),
waves, good night and morning. "Copy prompt" gives Claude the scene as JSON for data/night_scenes.json, which
door_night.gd reads (it wins over the built-in rhythm). Published as an artifact; assets/ holds Aria's test night,
the game's own thud, sea and bell (exported from warm_sfx.gd), the signs and the fonts (OFL).
Keep the drawing code in index.html in step with door_night.gd when the night changes.

Heart spawn points: the "spawn" list in the scene JSON (name, x, y, w, h, direction, spread, speed_min, speed_max,
bounce_share, wave_share) is read by door_night.gd (_spawn_at); without it the night uses the built-in openings.

Offline PC app: `python3 build_offline.py OUT_DIR` inlines every asset into one night-scene-maker.html and zips it with
"Night Scene Maker.cmd" (opens it in Edge or Chrome app mode), README.txt and the font licences. Opened from a file,
the page also shows "Save scene file" and "Open scene file" (uploaded pictures travel inside the scene file).
Latest zip: project files jamjars/cq-our-place/tools/night-scene-maker-offline.zip.
