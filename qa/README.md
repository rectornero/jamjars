# Jam Jars QA kit (7 Dec 2026)

- `qa_test.gd`: copy into `games/<jar>/tests/`, then
  `xvfb-run godot --path . --resolution 1280x720 -s tests/qa_test.gd -- mash=3000 seed=1`.
  Checks the kit gacha on the live scene (odds sum, printed rates, Take cheaper than pulling,
  200k-pull rates within 4 sigma, refusals when broke, pulls switch, Lumens with empty wallet,
  save JSON round trip incl. RNG state), the game's own save/load on a fresh scene,
  then mashes random keys and clicks. Set HOME/XDG_DATA_HOME to a temp dir so it never touches a real save.
- `web.js`: `node web.js <dir>...` with the unzipped web builds served on :8765; loads each in
  Chromium, screenshots, presses keys, clicks, reloads (save persistence), prints console errors.
