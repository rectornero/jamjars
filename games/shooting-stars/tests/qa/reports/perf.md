# Shooting Stars v0.12: perf, web and Windows QA

Tested 2026-12-07 with Godot 4.5.1 (Linux), headless Chromium (Playwright) and llvmpipe software GL under xvfb.

## Results by area
- **Performance (headless): PASS.** At the realistic peak (Starfall, 25 simulated minutes, 7 bosses) a step takes 0.1–0.4 ms on average, which leaves headroom of 5–10x or more. Memory and object counts stay flat.
- **Rendering (xvfb, software GL): PASS with a note.** Rendering is fill-bound on llvmpipe even with nothing on screen (about 35 ms a frame). The draw cost grows linearly, at about 0.1–0.15 ms per enemy bullet in software. These numbers don't stand for GPU performance.
- **Web build: PASS.** The title screen renders, the hangar opens, a sortie launches, and the save survives a reload (IndexedDB). There are no console errors and no audio-unlock warnings. Cross-origin isolation is not needed.
- **Windows build: PASS.** The parts join into a valid zip, and its pck (embedded in the exe) loads cleanly in Linux Godot with all 6 stages, Starfall included. Play.cmd joins and unpacks correctly, including paths with spaces. There are small robustness nits.

## 1. Performance

### Headless: ms per `_process` step (120 steps, bot on, kept invulnerable)
Enemy bullets are slow rings in mid-screen, kept topped up; foes are moths.
| enemy bullets | foes | particles | avg ms | max ms |
|---:|---:|---:|---:|---:|
| 0 | 1 | 9 | 0.06 | 1.95 |
| 500 | 20 | 206 | 1.20 | 2.10 |
| 1,000 | 40 | 516 | 3.16 | 3.86 |
| 2,000 | 61 | 1,017 | 4.72 | 7.95 |
| 5,000 | 100 | 2,016 | 11.61 | 35.15 |
| 10,000 | 100 | 2,017 | 22.13 | 33.24 |

### Rendered under xvfb (GL Compatibility on llvmpipe software GL, vsync could not be disabled)
| enemy bullets | foes | particles | process ms | frame ms (avg/max) | RenderingServer CPU / GPU ms |
|---:|---:|---:|---:|---:|---:|
| 0 | 1 | 6 | 0.18 | 38.6 / 88 | 4.6 / 23.5 |
| **105 (realistic peak)** | 45 | 193 | 1.24 | 58.7 / 95 | 14.2 / 41.0 |
| 250 | 45 | 330 | 1.76 | 80.2 / 107 | n/a |
| 500 | 20 | 228 | 1.86 | 66.2 / 92 | n/a |
| 1,000 | 40 | 528 | 4.28 | 189.7 / 381 | 95.6 / 126.7 |
| 2,000 | 62 | 1,032 | 8.58 | 264 / 535 | n/a |
| 5,000 | 101 | 2,018 | 20.35 | 828 / 1,359 | 610.9 / 623.8 |

On software GL, even the empty scene runs at about 26 fps (two full-screen parallax layers, a veil and 5 full-height sheets). Treat the absolute numbers as an upper bound. The shape of the curve is the useful part: each enemy bullet costs 3 `draw_circle` calls and each particle 1.

### Realistic peak: Starfall (stage 5), bot, hull refilled when it reached 1
| run | sim time | bosses | peak bullets | peak foes | peak particles | step p50 / max |
|---|---|---:|---:|---:|---:|---|
| contrary/nero | 8 min | 2 | 105 | 37 | 159 | 0.13 / 4.36 ms |
| contrary/nero | 25 min | 7 | 105 | 44 | 163 | ~0.15 / 19.6 ms (one spike) |
| triumvirate/nero | 15 min | 4 | 104 | 37 | 159 | 0.15 / 15.6 ms* |

\*This run shared the CPU with another run, so its maximum is noisy. The 25-minute run also had a single unexplained 19.6 ms step; every 30-second window otherwise peaked at 0.3–6.5 ms.
- The bullet count levels off at about 105 during boss patterns and does not climb with laps. The bot needed 6 refills in 8 minutes and 24 in 25 minutes, so it soaks hits; a human might see slightly more bullets on screen.
- **No unbounded growth.** OBJECT_COUNT stayed at 1422 and MEMORY_STATIC at 31.7 MB for the whole 25 minutes. `history` stays at 31 entries, and `rings`, `floaters`, `booms`, `pickups` and `napstars` all drain to 0. An earlier run showed growth from 31.7 to 35.7 MB, but that came from my own harness keeping per-step timings; with that turned off, the figure is flat.
- **Verdict: safe at the realistic peak.** Process time is about 1 ms headless. Bullets would need to reach about 2,000 before the step alone took more than 5 ms.

### Hot paths (per-function ms per step, headless; `tests/qa/perf_profile.gd`)
| load | `_update_bullets` | `_update_parts` | `_move_player` (bot) | `_update_foes` |
|---|---:|---:|---:|---:|
| 5,000 enemy / 100 foes / 2,000 particles | **11.46** | 1.79 | 1.67 | 0.34 |
| 105 enemy + 56 player shots / 44 foes (realistic) | **2.89** | 0.19 | 0.09 | 0.17 |
| 400 player shots / 150 foes (stress, pierce 0) | **48.3** | 0.71 | 0.19 | 0.56 |

1. **Collisions between player shots and foes are O(shots × foes)** (`scripts/sortie.gd:749-760`). Each pair checks `f.ally`, `f.hp` and `b.hit.has(f)` and calls `distance_to`, all through Dictionary lookups, at about 0.9 µs a pair. At the realistic peak this is already most of the step (2.9 of about 3.3 ms). Web builds run GDScript in wasm and are slower still. A cheap fix is to reject on x-distance first (`absf(b.p.x - f.p.x) > f.r + b.r`) before the other checks, or to sort or bin foes by x.
2. **`b.hit.has(f)` and `foes.erase(f)` compare Dictionaries by value** (`:751`, `:573`). I confirmed it in 4.5.1: `[a].has(b)` is true, and `erase(b)` removes `a`, whenever the two have the same contents. Every check therefore compares Dictionary contents rather than identities. A pierce shot would also skip, and `erase` would remove the wrong entry of, a foe whose contents are identical to another's. That is unlikely but possible. Storing foe ids (an int counter) in `hit` would fix it.
3. **Enemy bullet loop**: O(n) with a single player check, at about 2 µs per bullet including `filter()`. `bullets.filter(...)` (`:761`), `parts.filter` (`:816`) and four more `filter()` calls allocate a new array and a lambda call per element every frame. That adds about 1.8 ms at 2,000 particles, but only 0.1–0.2 ms at the realistic peak. Swap-remove would avoid the allocations.
4. **The bot's `_bot_dir`** (`:227-247`) is O(bullets) with 2 `distance_to` calls per bullet. It is test-only, so there is no impact on players.
5. **Draw**: 3 `draw_circle` calls per enemy bullet (`:964-968`) plus 1 per particle. Each circle is a separate polygon. Drawing a pre-baked bullet texture with `draw_texture`, or a MultiMesh, would cut the vertex count roughly threefold. This only matters well beyond the realistic peak.

## 2. Web build
- Zip: 24.5 MB (24,528,125 B), 53.8 MB unpacked, of which `index.wasm` is 38.0 MB and `index.pck` is 15.2 MB.
- `thread_support=false`, so the build doesn't need SharedArrayBuffer and plain `python3 -m http.server` works (`crossOriginIsolated` = false, with no warnings). The config sets `ensureCrossOriginIsolationHeaders: true` but has no service worker, which is harmless.
- Load time on localhost, until the loading overlay is removed: 3.3–5.3 s cold and 1.5 s on reload. Over a real network the transfer is about 54 MB unless the host compresses `.wasm`/`.pck`.
- Console: only the Godot banner, "WebGL 2.0 / Compatibility" and "single-threaded" lines, plus Chromium's "GPU stall due to ReadPixels" performance messages (from my screenshots and the driver). There were no errors, no `pageerror` and no failed requests. There were no AudioContext or autoplay warnings, though headless Chromium's autoplay policy can be more lenient than desktop Chrome's.
- Screens:
  - `/tmp/qa/shots/web-title.png`: the title renders correctly.
  - `web-hangar.png`: the hangar, with stage 6 "Starfall" present.
  - `web-sortie.png` and `web-sortie2.png`: the Harbour Lights sortie runs, with the HUD, foes and shots drawn.
  - `web-title-gentle-on.png` and `web-title-after-reload.png`: persistence.
- Persistence: I ticked "Gentle", waited 3 s and reloaded. The box is still ticked, and IndexedDB `/userfs` contains `.../Contrary Quest- Shooting Stars/shooting_stars_save.json` (plus the shader cache). PASS.
- Frame rate during the sortie in headless Chromium with software WebGL: about 12 fps (requestAnimationFrame). This only gives a baseline, because the native software-GL frame rate was also about 26 fps with nothing on screen.

## 3. Windows build
- The 3 parts join (`cat part0 part1 part2`) to a zip of 48,780,374 B, and `unzip -t` reports "No errors". The zip holds exactly one file, `ShootingStars.exe` (111,943,392 B, PE32+ x86-64 GUI), at its root. The pck is embedded in the exe.
- `godot --headless --main-pack ShootingStars.exe --quit-after 300` exits with 0 and no script errors. With `tests/qa/perf_pck_check.gd`, the name is "Contrary Quest: Shooting Stars" and the stages are Harbour Lights, Survey Lane, Gold on the Water, The Shine, The Long Way Home and **Starfall**, so this is v0.12. `main.tscn` instantiates fine. The web `index.pck` gives the same result.
- **Play.cmd** (CRLF, 424 B):
  - `cd /d "%~dp0"` is quoted, so paths with spaces such as `C:\Users\danie\Desktop\Claude\JamJars\Shooting Stars\v0.12` work.
  - The `copy /b` order is part0+part1+part2, which is correct.
  - It extracts with `Expand-Archive -Force ... .`. The exe is at the zip's root, so the `if not exist ShootingStars.exe` guard works on later launches.
  - It then runs `del` on the temporary zip and `start "" ShootingStars.exe`.
  - Logic: correct.

## Bugs and issues
1. **Collisions between player shots and foes are O(shots×foes) and dominate the step.** Minor; perf.
   - Repro: `godot --headless --path . -s tests/qa/perf_profile.gd -- bullets=105 foes=44 parts=163 pshots=60 pierce=0`.
   - Result: `_update_bullets` takes 2.9 ms of about 3.3 ms; with `pshots=400 foes=150` it takes 48 ms.
   - Expected: well under 1 ms at the realistic peak. Actual: about 3 ms native, and likely 2–4x more on web/wasm.
   - Location: `scripts/sortie.gd:749-760`. Fix: an early x-distance reject, or binning.
2. **`b.hit.has(f)` and `foes.erase(f)` compare Dictionaries by value, not by identity.** Minor.
   - Repro: `tests/qa/perf_dicteq.gd` prints `has(b) true` and `erase(b) removed a? true`.
   - Expected: compare by identity. Actual: contents are compared deeply, which costs CPU. Two foes with identical contents would also count as the same foe: a pierce shot skips the second one, and `erase` removes the wrong one.
   - Location: `scripts/sortie.gd:751` and `:568-573`. Fix: store a unique id per foe.
3. **`filter()` allocates every frame for 7 arrays.** Minor; perf only under heavy load.
   - Cost: 1.8 ms at 2,000 particles.
   - Location: `scripts/sortie.gd:761, 793, 808, 816, 819, 828, 832, 865`.
4. **Enemy bullets have no cap.** Minor; there is no practical risk today.
   - The realistic peak is about 105. A step would only pass 16 ms at about 7,000 bullets headless, and much less on software or weak GL.
   - A safety cap of about 1,500 in `_enemy_bullet` (`:642`) would bound the worst case.
5. **Play.cmd has no error handling and gives no progress text.** Minor.
   - If a part is missing or `copy` or `Expand-Archive` fails, the script still deletes the zip and runs `start ShootingStars.exe`. Windows then shows a "cannot find" popup with no explanation.
   - The console window stays blank while about 112 MB unpacks, which takes PowerShell 5.1 roughly 10–30 s.
   - Suggestions: add `echo Unpacking, please wait...` and `if errorlevel 1` checks, and use `-LiteralPath` so folder names containing `[` or `]` don't break the wildcard expansion of `-Path`.
6. **No version string in the build.** Minor.
   - `application/config/version` is empty, and neither the exe metadata nor the UI shows "v0.12". I identified the build only by the presence of Starfall.
   - Suggestion: set it so the build can be identified and support is easier.
7. **Leak messages at exit.** Cosmetic. Both the exported pck and the project print "ObjectDB instances leaked at exit" and "2 resources still in use at exit" on quit.

## Files
- Test scripts:
  - `tests/qa/perf_bench.gd`: N-bullet bench, headless or rendered with `render=1`, with a `cases=` argument.
  - `tests/qa/perf_starfall.gd`: long bot run, logging peaks and memory; `minutes=`, `ship=`, `hist=0`.
  - `tests/qa/perf_profile.gd`: per-function step cost; `bullets/foes/parts/pshots/pierce`.
  - `tests/qa/perf_pck_check.gd`: checks an exported pck or exe.
  - `tests/qa/perf_dicteq.gd`: Dictionary equality check.
- Playwright scripts: `/tmp/qa/pw/web1.js`, `/tmp/qa/pw/web2.js`, `/tmp/qa/pw/web3.js`.
- Logs: `/tmp/qa/starfall.log`, `/tmp/qa/starfall25.log`, `/tmp/qa/starfall_tri.log`, `/tmp/qa/render_bench.log`.
