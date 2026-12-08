# Quiet Plot songs for Suno (Perform viewer, v0.11.2)

Each plant, plant band and flower band can take the stage with **Perform** / **Band show**. The game
plays its song from `games/contrary-garden/assets/quiet/songs/<file>` when the file exists, and the
type's short demo riff until then. Use the paid Suno plan (licence row LIC-W02: songs from the free
plan can't go in a game). Export **MP3** (or OGG), and keep the file names exactly as below.

Shared style for every prompt: *pastel heavy-metal parody, plants who are proud metalheads, funny but
played completely straight, teen-friendly lyrics (no slurs, gore stays cartoonish), about gardening as a
forbidden, glorious act*. Length **1:30 to 2:30**. Instrumental intros of 5 s or less (the show starts at once).
A seamless loop is not needed: the game repeats the song from the start.

## Solo songs (11): one per species, its own sub-genre

| File | Plant | Genre | Prompt notes |
|---|---|---|---|
| solo_daisy.mp3 | Daisy | Power metal | galloping double kick, soaring choir chorus about "the last seedling standing" |
| solo_fern.mp3 | Fern | Doom metal | very slow, heavy, 60 bpm, sung like a sermon about patience and the long dark |
| solo_thistle.mp3 | Thistle | Thrash metal | fast, palm-muted riffs, shouted gang vocals, "hands off my soil" |
| solo_rose.mp3 | Rose | Symphonic metal | operatic female lead, strings, a diva who demands water |
| solo_moss.mp3 | Moss | Death metal | growled vocals, blast beats, about creeping over graves and stones |
| solo_nightshade.mp3 | Nightshade | Black metal | tremolo riffs, shrieks, cold lo-fi, a loner who poisons the ground |
| solo_amp_lily.mp3 | Amp Lily | Drone / post-metal | huge sustained chords, almost no drums, a flower that is pure feedback |
| solo_riot_poppy.mp3 | Riot Poppy | Metalcore | breakdowns, clean chorus vs screamed verse, starting a pit in the flowerbed |
| solo_hush_tulip.mp3 | Hush Tulip | Gothic metal | dark romantic, organ, whispered verses, velvet gloom |
| solo_ballad_iris.mp3 | Ballad Iris | Glam metal | 80s hair-metal party, big hooks, sparkle, a lighter-waving ballad bridge |
| solo_requiem_orchid.mp3 | Requiem Orchid | Funeral doom | glacial, mournful, a eulogy for every plant that was ever pulled |

## Plant band songs (4): touching grown plants of one type

| File | Band | Prompt notes |
|---|---|---|
| band_pit.mp3 | Pit band | thrash meets metalcore, a whole bed of plants moshing, crowd chants |
| band_doom.mp3 | Doom band | doom meets drone, slow and enormous, plants swaying together |
| band_grim.mp3 | Grim band | death meets black metal, fog machine, grim but silly |
| band_epic.mp3 | Epic band | power meets symphonic, full choir anthem, stage pyrotechnics |

## Flower band songs (5): a flower band plays the song of the flower it has most of

| File | Lead flower | Prompt notes |
|---|---|---|
| fband_amp_lily.mp3 | Amp Lily | post-metal festival set, walls of sound, gentle then crushing |
| fband_riot_poppy.mp3 | Riot Poppy | metalcore festival set, "everybody in the flowerbed, now" |
| fband_hush_tulip.mp3 | Hush Tulip | gothic metal duet, candlelit greenhouse |
| fband_ballad_iris.mp3 | Ballad Iris | glam power-ballad with a key change, petals as confetti |
| fband_requiem_orchid.mp3 | Requiem Orchid | funeral doom choir, slow and beautiful |

20 songs in all. If that is too many for now, start with the 4 band songs: they cover the most stage time.
Drop the files in the project folder `jamjars/contrary-garden/quiet-songs/` and the build thread copies
them into `assets/quiet/songs/`.
