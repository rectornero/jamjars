# Contrary Walk: licences

| id | asset | kind | source | license | status | into AI | notes |
|---|---|---|---|---|---|---|---|
| CW-001 | Godot Engine 4.5.1 | Engine | godotengine.org | MIT | clear | n/a | Credited on the credits screen. |
| CW-002 | Jam Jars kit (`addons/jj_kit`) | Code | Written by Claude for Nero, 2026-12-07 | Studio-owned | clear | allowlist | Synced from `kit/` with `tools/sync_kit.py`. |
| CW-003 | All visuals (street, people, UI, Lost & Found banner) | Code-drawn art | `scripts/sketch.gd`, `figures.gd`, `street.gd`, `stall.gd`, written by Claude, 2026-12-07 | Studio-owned | clear | allowlist | No image files and no AI images. Drawn at runtime. |
| CW-004 | Patrick Hand (`assets/fonts/PatrickHand-Regular.ttf`) | Font | Patrick Wagesreiter, via google/fonts | SIL OFL 1.1 | clear | n/a | Licence text beside the font. Body text. |
| CW-005 | Gloria Hallelujah (`assets/fonts/GloriaHallelujah.ttf`) | Font | Kimberly Geswein, via google/fonts | SIL OFL 1.1 | clear | n/a | Licence text beside the font. Titles. |
| CW-006 | Walk music (`walk_light.ogg`, `walk_dark.ogg`) | Music, made in code | `tools/make_audio.py`, Claude, 2026-12-07 | Studio-owned | clear | allowlist | Opens with the studio's "Dawn horizon" motif (F5 C6 Bb5 A5, studio register LIC-027, studio-owned and code-made). The rest of the tune is new. Dark loop = same tune in F minor. |
| CW-007 | Sounds (`step`, `note`, `page`, `tie`, `wrong`, `truth`, `door`, `voice_*`) | SFX, made in code | `tools/make_audio.py` | Studio-owned | clear | allowlist | Synthesised, no samples. |
| CW-008 | Story, names and lines (`scripts/story.gd`) | Writing | Claude for Nero, 2026-12-07 | Studio-owned | clear | allowlist | Linden Row and everyone on it are made up. See the originality check below. |

No AI images were used, so no provenance lines were needed. Nothing was sent to any AI tool. No third-party art.

## Originality check (2026-12-07)

Searched for the title and compared against narrative games with the same shape (small place, dark secrets, walking, clue-linking, cute-to-dark shift).

- **"Contrary Walk"**: no game with this name found (web search 2026-12-07). Nearest: "Contrary" (jam game), "Quite Contrary" (card game). Clear.
- **Night in the Woods** (small town hiding something dark; cult under the town): no cult, no mines, no animal people, no town festival. Our dark truths are ordinary crimes on one street (fraud, threatening letters, a hidden death). Clear.
- **OMORI** (pastel world that turns to horror): the pastel-to-dark shift is a common technique; ours is a continuous palette slide driven by what you know, with no dream world, no black-and-white space and no horror imagery. Clear.
- **Hello Neighbor** (a suspicious neighbour with something in the basement; stealth): no stealth, no breaking in, no basement, and nobody chases Ned. Clear.
- **Conway: Disappearance at Dahlia View** (retired man investigates his neighbours): Ned is not a detective, has no binoculars or wheelchair, and there is no missing child; he only walks and talks. Closest in premise, still clear. Keep Ned from gaining a detective kit or spying tools later.
- **The Case of the Golden Idol / Return of the Obra Dinn** (deduction screens): we tie two notebook pieces with red string (the generic corkboard trope), no fill-the-blanks sentences, no word bank. Clear.
- **Twin Peaks / Blue Velvet** (sweet suburb, rotten underneath): a genre, not an asset; no characters, places or lines borrowed. Clear.
- Names checked loosely: "Linden Row" and "Saltby" are ordinary place names (real streets and a real village exist), used as generic places. "Off the Record: Linden Shades" is an unrelated hidden-object game.

Rating: teen. A death is implied (something buried behind a hedge), never shown or described. No gore.
