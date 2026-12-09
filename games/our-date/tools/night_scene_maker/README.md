# Night Scene Maker

A web page that plays the door night exactly like scripts/door_night.gd, with every cue editable: intro, door and
outro pictures, two heart colours, the short words, the fade-to-white words, the phases (seconds, speed, strength),
waves, good night and morning. "Copy prompt" gives Claude the scene as JSON for data/night_scenes.json, which
door_night.gd reads (it wins over the built-in rhythm). Published as an artifact; assets/ holds Aria's test night,
the game's own thud, sea and bell (exported from warm_sfx.gd), the signs and the fonts (OFL).
Keep the drawing code in index.html in step with door_night.gd when the night changes.
