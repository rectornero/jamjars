# The Greenhorn Trials: story scripts

Contrary Garden's story mode. `campaign.json` lists the stages (map order, kind, rival, star goals, rewards); the
`.txt` files hold the scenes, in the Starchasers story format so anyone can edit a line and see it in the game.
The story editor page (link in project memory `contrary-garden-story`) edits both and exports them back here.

## Scenes
```
@ e1_intro                         a new scene (its id is what campaign.json names)
== East Fence · Night 1 | Under the Tarp     title card: kicker | title
Grimgor (shout): WHO GOES THERE.   a line, with a mood: shout, smug, hurt, dark (or none = keep the last)
-- The tarp says WEAPONS.          narration
# a comment                        ignored
```
Speakers: You, Grimgor, Vex, Kettlebrand, Mildew, Vorga, Hush, Gran. Each has a dark keyboard voice
(`scripts/story/story_voices.gd`). Moods smug and hurt swap the bust's face (`_won` / `_lost`).

## Commands
`[bg key]` background (`assets/story/bg/<key>.jpg`; dawn/storm/fog/glow versions are tinted in code until painted) ·
`[cg key]` / `[cg off]` full-screen picture (`assets/story/cg/<key>.jpg`; skipped while missing) ·
`[show Who mood]` / `[hide Who]` · `[slam TEXT]` the big over-the-top title hit · `[shake]` · `[flash]` ·
`[sfx name]` (`assets/audio/<name>.wav`) · `[music key]` · `[wait 0.5]`.
`{name}` / `{NAME}` print the player's won name.

## Choices and branches
```
[choice]
> Lie badly {flag:liar}
You: A rock.
> Say nothing {flag:quiet}
-- You chew.
[/choice]
[if flag:liar] ... [else] ... [endif]
```
Tags: `flag:x` remembers something, `name:X` sets the player's won name (epilogue).

## Star goals (campaign.json "check")
`win`, `overgod`, or `<fact><op><n>` with `>= <= ==`. Duel facts: `rounds_lost`, `merges`, `giants` (highest stage:
2 Final, 3 Titan, 4 Colossus, 5 God), `lost` (your plants that died), `ults`. Lesson facts: `garden_opened`,
`garden_plants`, `garden_grown`, `garden_final`, `garden_giant`, `merch_opened`, `pulls`. Gauntlet:
`gauntlet_rounds_lost`, `gauntlet_overgod`. "Lose few" goals only count on a win.
Rewards per key `clear`, `1`, `2`, `3`: `mulch`, `seeds` {species: n}, `plant` (unlocks it, +3 seeds), `skin` (an id
from `scripts/story/story_skins.gd`). Each is paid once.
