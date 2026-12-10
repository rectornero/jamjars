# Background loops (QA 1.0, item P1-1)

The game now has five music slots. When a file is dropped into a slot, it plays on loop on the Music bus (Settings > Music) and crossfades when you change screens. An empty slot plays nothing. There's no code-made drone: on 10 Dec at 11:07 Nero turned down the looping bell.

| Slot | File | Plays on | Mood |
|---|---|---|---|
| title | `assets/music/title.ogg` | title screen | the hook of the game, sweet then heavy |
| plot | `assets/music/plot.ogg` | Quiet Plot (it hushes while a plant sings) | calm, long, never tiring |
| battle | `assets/music/battle.ogg` | Card Battles (the ultimates cut in over it) | driving and bouncy |
| story_map | `assets/music/story_map.ogg` | story map (scenes keep their own music) | moonlit, sly |
| merch | `assets/music/merch.ogg` | Merch Stand | shop jingle, cheeky |

Plant songs (`assets/quiet/songs/`, see suno-songs.md) and ultimates (`assets/battle/ult/`, see suno-ultimates.md) are separate slots and already wired.

## Sound (Nero, 9 to 10 Dec)

Sugary J-pop that the plants "sing". The metal is in how the game looks and in the blunt lyrics, not in the genre. Loops are mostly instrumental, so long sessions don't tire the ear.

## Suno prompts (Custom mode, instrumental unless noted)

- **title**: `sugary J-pop idol anthem, bright synths, music box intro, sudden heavy guitar drop at 0:20, then sweet again, loopable ending, instrumental with short "la la" vocal hook`
- **plot**: `gentle J-pop lo-fi, music box and soft synth pads, slow 80 bpm, warm, garden at night, crickets, no drums for first 30 s, seamless loop, instrumental`
- **battle**: `upbeat J-pop idol battle theme, 150 bpm, chiptune lead, chugging palm-muted guitars under bright synths, energetic, seamless loop, instrumental`
- **story_map**: `mysterious J-pop ballad instrumental, celesta, soft strings, distant church bell once, moonlit, sly, 90 bpm, seamless loop`
- **merch**: `cheeky J-pop shop jingle, ukulele and synth bells, 120 bpm, playful, short seamless loop, instrumental`

## Steps

1. Pick the take whose loop point is cleanest.
2. Export it as OGG and trim it so the end runs into the start (Claude can trim it).
3. Add a row to LICENSES.md for each track: Suno, the account's plan, the date and the prompt.

Free-plan Suno tracks can't be used commercially. A store release needs tracks made on a paid plan.
