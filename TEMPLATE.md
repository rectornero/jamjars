# The Jam Jar template

Every Jam Jar in the first batch starts from the same shelf of shared pieces, so each two-week jam spends its time on the game, not on plumbing. Contrary Garden is the first jar to use it. Keep it lean: a piece joins the kit only when two jars need it.

## What every jar gets

| # | Piece | Where | State |
|---|---|---|---|
| 1 | **Free gacha** (banners, pulls, odds, collection, Take, greenhouse) | `kit/addons/jj_kit/jj_gacha.gd`, `jj_gacha_panel.gd` | built, tested |
| 2 | **Lumens wallet stub** (spend only, no backend) | `kit/addons/jj_kit/jj_lumens_stub.gd` | built, tested |
| 3 | **Settings and accessibility** | `kit/addons/jj_kit/jj_settings.gd` | built (data and save); each jar draws its own screen |
| 4 | **Title and result screens** | pattern below | spec |
| 5 | **Decision log** | `kit/templates/DECISIONS.md` → `games/<jar>/DECISIONS.md` | template |
| 6 | **Licences and provenance** | `kit/templates/LICENSES.md` → `games/<jar>/LICENSES.md` | template |
| 7 | **Sim harness** (bot plays months in minutes) | pattern below; `games/contrary-garden/tests/sim.gd` is the reference | spec |
| 8 | **Devlog and Mailbox hook** | `kit/templates/DEVLOG.md` → `games/<jar>/DEVLOG.md` | template |
| 9 | **Conduct gate** (ship checklist) | section below | spec |

## Folder layout

```
jamjars/
  TEMPLATE.md            this file
  LORE.md                shared lore (Skulled Ones and friends)
  kit/                   source of truth for shared code; also a tiny Godot test project
    addons/jj_kit/       the addon every jar copies
    demo/                banner screen demo with placeholder banners
    tests/gacha_test.gd  rules test (headless)
    templates/           DECISIONS, LICENSES, DEVLOG starters
  tools/sync_kit.py      copies kit/addons/jj_kit into a jar; --check finds drift
  games/<jar>/
    addons/jj_kit/       synced copy, never edited by hand
    DECISIONS.md LICENSES.md DEVLOG.md README.md
    tests/sim.gd         the jar's own bot
```

Godot can't load files outside a project folder, and symlinks break on Windows, so each jar keeps a copy. Edit in `kit/`, then run `python tools/sync_kit.py <jar>`.

## 1. Free gacha (the parody)

A loving joke about gacha that is honest underneath. Pulls cost a resource the jar gives for playing (Contrary Garden: **Mulch**), or Lumens converted in from the player's wallet.

- **Odds on the label.** Exact percentages are printed on every banner face, per rarity and per item. They are the same on every pull.
- **No pity, no spark, no rate-ups, no x10 bonus.** Ten pulls cost exactly ten times one. (Nero rejected luck that only makes things cheaper.)
- **Take it directly.** Every item has a fixed price (1, 3, 10 or 30 pulls' worth by rarity), always cheaper than pulling for that item on average. The test checks this for every item. Pulling is for the ceremony.
- **Open the greenhouse** unlocks everything at once. Earned items keep their seal (Pulled, Taken, Earned); greenhouse items show none.
- **Banners never close.** A banner may be "Highlighted now" as a shared spotlight. When that ends, the player sees "Banner has ended." then "...if we were evil!" once, and the banner stays open forever. The face always shows ~~LIMITED TIME ONLY~~ ...if we were evil.
- **The reveal never teases.** Each card shows its true rarity from its first frame; "Done" is always there; reduced motion shows every card at once.
- **Cosmetic only.** A pulled item never changes a number in a run (looks, pots, decor, plant variants). Starting choices are never gated by chance.
- **Pulled items can't be traded.** Only items earned by play can (`is_tradeable`).
- **Duplicates only count** (×2, ×3). No refunds and no dupe currency, so there is no loop.
- **The jar never grants Lumens.** `add_resource("lumens")` fails an assert; the wallet has no add.
- **Legal switch.** `pulls_enabled = false` hides pulling and keeps Take and the collection, for regions or ages where loot-box rules apply.
- Rarity is colour + shape + word (● Common, ◆ Rare, ▲ Epic, ★ Legend) in the Pastel Metal palette.

Wiring, in a jar:

```gdscript
const G := preload("res://addons/jj_kit/jj_gacha.gd")
const W := preload("res://addons/jj_kit/jj_lumens_stub.gd")
var gacha = G.new(save_seed)
gacha.wallet = W.open("contrary-garden")
for b in MyBanners.banners(): gacha.add_banner(b)
gacha.from_dict(save.get("gacha", {}))           # and save["gacha"] = gacha.to_dict()
gacha.add_resource("mulch", mulch_for_year)      # only from play
var panel = preload("res://addons/jj_kit/jj_gacha_panel.gd").new()
panel.setup(gacha, settings, {"font": body, "title_font": metal}, {"mulch": "Mulch", "lumens": "Lumens"})
add_child(panel)
```

**Look per jar.** The panel draws a plain look in code. A jar reskins it with `jj_gacha_theme.gd`: one folder holding the banner scene (a blank sign plank where the title goes), owned, unknown and back cards per rarity, sigils, 9-slice thorn panels and button plates. You also pass fonts, colours, the grumble lines and the sounds. Missing files fall back to the plain look.

```gdscript
var theme = preload("res://addons/jj_kit/jj_gacha_theme.gd").from_folder("res://assets/ui", {
	"banner": "merch_banner_grimgor",
	"fonts": {"title": metal, "accent": rocker},
	"colors": {"rarity": {"common": Color("#bfe3c8"), "rare": Color("#c9a6dc"), "epic": Color("#7b3fe4"), "legend": Color("#ff9a3c")}},
	"lines": {"rummage": ["Mine. Mine. ...Fine."], "legend": "I didn't hoard it. It hoarded me."},
	"sounds": {"common": tick, "rare": chord, "epic": riff, "legend": roar}})
panel.setup(gacha, settings, {}, names, theme)
```

**The ceremony** (Contrary Garden calls it the Merch Toss) runs Rummage, Toss, Stake, Unfurl (120 ms apart, or tap a card), the Legend showcase (only for a Legend new to you) and Results with NEW tags, Done and Again. Each face-down card carries its true rarity ribbon from its first frame. Skip always works. Reduced motion turns it into fades. The Fence and wallet stay still until the reveal ends, so they can't spoil it.

A banner is a dictionary: `id`, `title`, `tagline`, `cost {currency: per pull}`, `pool [{id, name, rarity, blurb?}]`, optional `rates` (default 70/22/7/1), `highlight {label, ends_unix}` and `art` (a texture that replaces the theme's banner scene for this banner only).

## 2. Lumens wallet stub

Placeholder until the Artache bank exists. One JSON file in the user's data folder (`Artache/lumens-stub.json`) is shared by every jar on that computer, which shows the "one wallet, many games" idea. It starts at 40 of a cap of 50. Lumens only leave it (`convert_into_game`). There's no store, no refill in game and no network. `dev_refill()` is for testing only. Conversion rate, refunds when a game shuts down, the allowance and anti-alt rules stay with the bank (open questions in the Lumens brief).

## 3. Settings and accessibility

`jj_settings.gd` holds: text size (100/125/150%), reduce motion, high contrast, hold to repeat (no mashing), master and music volume, and a locked "odds always shown" line so the screen can say so. Every jar honours all of them and puts the settings screen one click from the title.

## 4. Title and result screens (pattern)

- **Title:** game name, Play, the jar's toggles (difficulty, Oath-style hard mode), Open the greenhouse, Banners, Settings, Watch a Ghost Year (the sim bot playing in view), Credits/licences.
- **Result:** a stamp verdict, the jar's brag stat, judges or flavour lines, the gacha resource earned and why ("+14 Mulch: 28 touches"), and a copyable text card. Rewards come per finished play, never per day, streak or login.

## 5–8. Logs and hooks

- **DECISIONS.md:** every call, with who made it (Nero or Claude, provisional), the time, and why. Claude's mistakes are recorded as Claude's.
- **LICENSES.md:** one row per asset: id, kind, source, licence, status, into-AI, notes. AI images need a provenance line before they are used anywhere, and third-party art never goes into AI.
- **Sim harness:** a headless `tests/sim.gd` with a bot that plays a full run per loop and prints win rate, resource income per run and anything the jar tunes. Target: 300 runs in under a minute. Use it to price banners (how many runs a Legend Take costs).
- **DEVLOG.md:** a dated line per build. At each milestone Claude posts the summary to the Artache Mailbox by hand. The game itself never phones home.

## 9. Conduct gate (before any jar ships)

- [ ] No timers, countdowns, energy, daily rewards, streaks or growth while away
- [ ] No money on chance; nothing random is sold; Lumens never sold or granted by the game
- [ ] Odds printed; Take and Open the greenhouse work; pulled items untradeable
- [ ] Every setting honoured; rarity readable without colour
- [ ] DECISIONS, LICENSES and DEVLOG up to date; `python tools/sync_kit.py --check` passes
- [ ] Scope still focused (JJ rule): extras parked until the jar succeeds
- [ ] Hosted on itch.io or Cloudflare Pages; pay once or free

## Decisions made for the template (7 Dec 2026)

Nero asked for the template and made the free gacha an exception to the JJ "park extras" rule (14:09). Everything else below is Claude's call, provisional and open to veto.

1. Shared code is a Godot addon in `kit/`, copied into each jar by `tools/sync_kit.py`. Why: Godot can't load outside a project, and symlinks break on Windows.
2. Pity and spark are out (Nero's Lumens rejection). **Take directly** replaces them, priced 1/3/10/30 pulls by rarity so it always beats the average cost of pulling for that item.
3. Duplicates only count; no refund currency. x10 costs exactly 10×.
4. Gacha items are cosmetic only. Nero said "pull plants": in Contrary Garden that means plant looks and variants, never a species you need to play.
5. Lumens price in the demo: 1 Lumen a pull. Each jar's real rate waits on the open "who sets each game's rate" question.
6. Lumens stub: shared local file, starts 40 of 50, spend only.
7. Contrary Garden's pull resource is **Mulch** (build thread), earned per finished year by touch count (fewer touches, more Mulch).
8. The pull RNG is seeded per save and its state is saved, so reloading gives the same next pulls.
9. `pulls_enabled` switch added after checking Brazil's loot-box ban for minors (in force March 2026). Its definition says "upon payment", and whether earned, never-bought currency counts is unclear, so a legal check comes before any release that reaches minors in Brazil. The switch is the fallback.
11. **Look (Nero, 14:44, via the look thread: "so plain", take Starchasers as the example).** The panel is themeable per jar, and Contrary Garden's look comes from `look/screens-art-spec.md`. Claude's calls: the stage sits between the rails instead of full-bleed, so the stall stays visible next to the Fence. There's no Grimgor bust in the showcase yet, because there's no asset for it. The Fence and wallet hold still during the reveal.
10. Code lives in the kit only for the gacha, the wallet stub and settings. The rest stays as templates and patterns until a second jar needs the code.
