# QA: Shooting Stars, gacha / save / settings / input / screens (meta)

All Godot runs used `XDG_DATA_HOME=/tmp/qa/meta_xdg`, so the real user:// and the shared Lumens wallet were never touched. Test scripts: `tests/qa/meta_gacha.gd`, `meta_main.gd` (arg `state=fresh|empty|corrupt|old|oldsel|wrongtypes|all|cleared`), `meta_scum.gd`, `meta_motion.gd`, `meta_bigtext.gd`, `meta_bigtext125.gd`. Screenshots are in `/tmp/qa/shots/meta_*.png`.

## Pass/fail by area

1. **Rescue Call gacha: PASS.** I ran 100k and 1M pulls through `jj_gacha.gd`. Every rarity and every ship landed within 2 sigma of the odds. The printed odds come from `odds_table()`, the same code that weights the pulls, so the text can't drift from the weights. A pull costs exactly 15 Terasparks or 1 Lumen. You can't pull with 14 sparks, and a x10 needs 150. Balances never go negative. Duplicates only raise the count, with no dupe currency. The game never grants Lumens (no Lumens write anywhere in `scripts/`). The seed and RNG state are saved after every pull (`gacha.changed` triggers `_write_save`), and reloading the save before the next pull gives the same result. Save-scumming can't re-roll anything.
2. **Direct Take: PASS.** Take costs 15/45/150/450 Terasparks or 1/3/10/30 Lumens. Every Take is cheaper than the expected number of pulls (7.1/22.7/42.9/200). You can't Take what you can't afford (449 sparks for a Legend is refused). All 15 pool ships can be Taken, so the banner can be completed. "Open the hangar" unlocks every ship, gear and stage without seals, and closing it again resets you to the Contrary with no gear. There's no pity and no rate-up. The Contrary is the starter and isn't in the pool, which is intended. One API gap: see bug 8.
3. **Save and load: PASS with minor bugs.** These round-trip: sparks, owned ships, gear, cleared stages, logbook bests, Starfall best, `sel`, the seed and RNG state, and settings. First-clear gear, sparks from a retreat and the Starfall best are all written by `_on_finished`. A missing save, an empty file, corrupt JSON and an old save without best/seed/rng keys all start without a SCRIPT ERROR. Bugs 6 and 7 are the exceptions.
4. **Settings: PARTIAL.** Text size, reduce motion and both volumes persist. Volume applies live to the bus and the music. With reduce motion on, a full bot sortie on stages 1 and 3 kept flash, hurt_flash and the special's cut-in at 0. `shake` still counts up, but `_draw` ignores it (`sortie.gd:895`). Text size breaks the layout: bugs 3 and 4. Reduce motion on the title screen logs an error: bug 2.
5. **Keys and input: FAIL.** Arrows, WASD, the left stick and the d-pad all move the ship. Space, K, X, Shift, pad A and pad RB fire the special. Esc and P pause, Esc resumes, and R while paused heads home with the carried sparks saved. Right-click doesn't work, and a gamepad can't pause, head home or press any menu button: bugs 1 and 5.
6. **Screen flow: PASS with bugs.** `_title`, `_hangar`, `_rescue`, `_settings_screen`, `_yards`, `_credits` and `_result` (for all 6 stages, cleared, lost, retreated and Starfall) ran with no SCRIPT ERROR on fresh, old, all-owned and all-cleared saves. The real errors I saw are bugs 1 and 2. Rendering under xvfb works.

## Odds table (printed vs observed, 1,000,000 pulls)

| Rarity | Printed | Items, each | Observed | z |
|---|---|---|---|---|
| ★ Legend | 1.00% | 2 × 0.50% (triumvirate, jackpot) | 1.010% | +0.97 |
| ▲ Epic | 7.00% | 3 × 2.33% (form7b, duet, express) | 7.029% | +1.12 |
| ◆ Rare | 22.00% | 5 × 4.40% (sloop, collector, serenade, parcel, rateup) | 21.966% | −0.81 |
| ● Common | 70.00% | 5 × 14.00% (cutter, raider, sprinter, letter, contraryish) | 69.995% | −0.10 |

Per ship at 100k pulls, every |z| was under 2. The Jackpot Cannon's 0/1/2/5x roll (`sortie.gd:320`) matches the printed 40/30/20/10% table.

## Bugs

1. **Right-click special never fires in the real game. Major.**
   - Repro: `XDG_DATA_HOME=/tmp/qa/meta_xdg timeout 150 xvfb-run -a godot --path . -s tests/qa/meta_main.gd -- state=fresh` prints `FAIL special via rclick through the viewport (charge 100)`. Calling `sortie._unhandled_input` directly with the same event does fire the special.
   - Expected: right-click fires the special, as `main.gd:657` and DECISIONS say. Actual: nothing happens.
   - Cause: the sortie is a Node2D under main's full-screen `root` Control (`main.gd:50`), and both that Control and `Main` keep the default MOUSE_FILTER_STOP. The GUI swallows every mouse button before `_unhandled_input` (`sortie.gd:144/167`) sees it. Fix: set `root.mouse_filter = MOUSE_FILTER_IGNORE` (and the same on Main) while flying, or read the mouse in `_input`.

2. **Reduce motion: the title tween logs `ERROR: Tween ... started with no Tweeners`. Minor.**
   - Repro: any `meta_main.gd` run, after reduce motion is set and `_title()` is called.
   - Cause: at `main.gd:259` the tween is created with `set_loops()` before the reduce-motion check (`main.gd:260`), so it gets no steps when reduce motion is on. Fix: create the tween inside the `if`.

3. **At 125% and 150% text, the hangar overflows and LAUNCH is clipped or off-screen. Major (accessibility).**
   - Repro: `XDG_DATA_HOME=/tmp/qa/meta_xdg timeout 90 xvfb-run -a godot --path . -s tests/qa/meta_bigtext.gd` (150%) and `meta_bigtext125.gd`. See `/tmp/qa/shots/meta_text150_hangar.png` and `meta_text125_hangar.png`.
   - Expected: the screen still fits 1280×720. Actual: at 125%, LAUNCH is half off the right edge and the gear grid runs into the route bar. At 150%, LAUNCH is fully off-screen, the right panel is cut off and the centre text runs under it. Keyboard focus still sits on LAUNCH, so Enter works, but a mouse player can't launch.
   - Cause: the panels use fixed pixel positions and sizes (`main.gd:319-470`) while the fonts scale.

4. **The text-size setting only half applies until restart. Minor.**
   - Cause: `theme.default_font_size` is set once in `_ready` (`main.gd:44`). Controls without an override keep the old size until the next launch: the Gentle and Open-the-hangar checkboxes, OptionButton, CheckBox, sliders. Visible in `meta_all_title_big_text.png`. My test check `theme default font size follows text size live` fails, with 18 instead of 27.

5. **Gamepad: no pause, no head-home, and menu buttons can't be pressed. Major for pad players.**
   - Repro: `meta_main.gd` prints `INFO InputMap ui_cancel: ["Escape"]` and `ui_accept: ["Enter","Kp Enter","Space"]`, and pad Start and pad B don't pause.
   - Cause: `project.godot` has no `[input]` section, and Godot 4.5's defaults bind no pad button to ui_accept or ui_cancel. Pause is `ui_cancel` or P (`sortie.gd:147`), and retreat is KEY_R only (`sortie.gd:153`). The d-pad moves menu focus, but nothing presses the button, so a pad can't even reach LAUNCH. The settings text (`main.gd:657`) suggests pad support. Fix: add pad A to ui_accept, B/Start to ui_cancel, and a pad button (for example Select or Y) for retreat.

6. **A corrupt or empty save is silently thrown away. Minor.**
   - Repro: `meta_main.gd -- state=corrupt` or `state=empty` logs `ERROR: Parse JSON failed` at `main.gd:65`. The game then starts fresh, and the next `_write_save` overwrites the broken file, with no backup and no message. Consider renaming the bad file to `.bak` first.

7. **A save whose `sel` is missing keys, or that has the wrong types, causes SCRIPT ERRORs. Minor (needs a hand-edited or damaged file).**
   - Repro: `meta_main.gd -- state=oldsel` (`"sel": {"ship":"contrary"}`) gives `Invalid access to ... 'pilot'` at `main.gd:397`, and the hangar breaks.
   - Repro: `state=wrongtypes` gives errors at `main.gd:68`, `main.gd:96` (`from_dict(Array)`) and `main.gd:455` (`cleared.has` on a String).
   - Cause: `save.merge(d, true)` at `main.gd:67` is shallow, so a partial `sel` replaces the defaults entirely, and nothing checks types.

8. **The kit's `take()` doesn't refuse a ship you already own. Minor (the UI hides the button).**
   - Cause: `jj_gacha.gd:185` charges the price and adds +1 to the count. Repro: `meta_gacha.gd`, the NOTE line. Right now only the Fence UI (`jj_gacha_panel.gd:511`) stops a double Take.

9. **Terasparks Take buttons on the Fence are clipped. Minor, cosmetic.**
   - "450 Teraspar…" and "45 Terasparks" are cut off by `clip_text` at the card width (`jj_gacha_panel.gd:527`). See `/tmp/qa/shots/meta_fresh_rescue.png`.

10. **The Rescue screen's `gacha.changed` connection doubles up on the second visit. Minor (error spam only).**
    - Repro: any `meta_main.gd` run logs `ERROR: Signal 'changed' is already connected ... _write_save` from `main.gd:621` the second time `_rescue()` runs.
    - Cause: the code connects every visit without checking `is_connected`. There's no functional harm, because Godot refuses the duplicate.

11. **Pressing Space (the special key) on the result screen starts the next sortie straight away. Minor/major (UX).**
    - Repro: `XDG_DATA_HOME=/tmp/qa/meta_xdg timeout 60 godot --headless --path . -s tests/qa/meta_space.gd` prints `SPACE on result relaunched sortie: true`.
    - Cause: `_result` puts focus on "Fly again / Next" (`main.gd:596`), and Space is bound to ui_accept. The result appears 0.6 s after the sortie ends (`main.gd:531`), so a player still pressing Space for the special skips the result and the new-gear lines and launches the next stage. Fix: ignore input for about 1 s, or don't grab focus on the result screen.

## Notes (not bugs)

- Deleting or corrupting the stub wallet file (`~/.local/share/Artache/lumens-stub.json`) resets it to 40 Lumens (`jj_lumens_stub.gd:53`). That's expected for a stub, but the real bank must not do this.
- On a fresh install, nothing is written to disk until the first action. That's harmless, because no pull can happen before the first write.
- Shift and pad RB also fire the special, and P also pauses. All three work but aren't mentioned in the settings text.
- With reduce motion on, the kill shockwave rings are still drawn. The flash, shake and cut-in are off.
