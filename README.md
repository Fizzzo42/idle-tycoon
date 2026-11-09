# Boomtown Tycoon (idle-tycoon)
Original AdVenture-Capitalist-style idle game. Godot 4.7.2, GDScript, Compatibility renderer, single-threaded web export.
Live: https://idle-tycoon.fizzzo42.workers.dev  (Cloudflare Worker `idle-tycoon`, static assets; /index.wasm served from br/gz copies by deploy/worker.js)

- project/game/econ.gd: economy, prestige, offline earnings, save format (user://boomtown_save.json, IndexedDB on web)
- project/game/main.gd: UI (built in code), autosave every 5 s and on visibilitychange/pagehide, popups, sounds
- project/game/row.gd, icon.gd (procedural art), sfx.gd (synthesized sound), fmt.gd (number names), ui.gd (styles)
- Font: Lilita One (SIL OFL, project/fonts/OFL.txt)
- No GDAI MCP addon in this project; preset also excludes addons/*, export-web.sh fails if "gdai" appears in the build.

Tests: `godot --headless --path project -s tests/econ_test.gd`, `tests/balance_bot.gd` (pacing sim)
Browser: tools/webtest.py URL PREFIX, tools/webtest2.py URL PREFIX (mid-game save injection + offline popup), tools/web_audio_check.py URL
Deploy: ./export-web.sh && deploy/prepare.sh -> MCP execute $file:deploy/step1.js -> JWT=.. deploy/upload.sh <bucket hashes> (last -> deploy/r3.json) -> python3 deploy/make_script.py -> MCP execute $file:deploy/deploy.js
