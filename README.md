# Boomtown Tycoon (idle-tycoon)

An Adventure Capitalist-style idle tycoon game for the browser, with an Auto mode that plays optimally so you can sit back and watch your town grow.

**Live:** https://idle-tycoon.coolsolutions.ch · Part of the AI projects on [CoolSolutions.ch](https://coolsolutions.ch) · This repository is the source of truth.

## Setup & Secrets

No secrets, environment variables or databases are needed. The only Worker binding is `ASSETS` (Static Assets). Deploying needs a Cloudflare account (`npx wrangler login`).

## Build & deploy

Needs Godot 4.7.2 with web export templates (on PATH as `godot`) and [uv](https://docs.astral.sh/uv/).

```bash
./export-web.sh                 # Godot web export
bash deploy/prepare.sh          # deploy/public + precompressed wasm
cd deploy && npx wrangler deploy
```

## Project notes

Original AdVenture-Capitalist-style idle game. Godot 4.7.2, GDScript, Compatibility renderer, single-threaded web export.

- project/game/econ.gd: economy, prestige, offline earnings, save format (user://boomtown_save.json, IndexedDB on web)
- project/game/main.gd: UI (built in code), autosave every 5 s and on visibilitychange/pagehide, popups, sounds
- project/game/row.gd, icon.gd (procedural art), sfx.gd (synthesized sound), fmt.gd (number names), ui.gd (styles)
- Font: Lilita One (SIL OFL, project/fonts/OFL.txt)
- No GDAI MCP addon in this project; preset also excludes addons/*, export-web.sh fails if "gdai" appears in the build.

Tests: `godot --headless --path project -s tests/econ_test.gd`, `tests/balance_bot.gd` (pacing sim)
Browser: tools/webtest.py URL PREFIX, tools/webtest2.py URL PREFIX (mid-game save injection + offline popup), tools/web_audio_check.py URL
Deploy: ./export-web.sh && deploy/prepare.sh -> MCP execute $file:deploy/step1.js -> JWT=.. deploy/upload.sh <bucket hashes> (last -> deploy/r3.json) -> python3 deploy/make_script.py -> MCP execute $file:deploy/deploy.js

## Testing & CI

```bash
cd ci && npm ci && npx playwright install chromium
npm test
```

Requires Godot 4.7 on `PATH` (or set `GODOT`). `npm test` runs static project and Worker checks, compiles every GDScript, runs the headless gameplay tests, exports the web build and smoke-tests it in headless Chromium on desktop and mobile. The Godot engine version is pinned in `ci/install_godot.py` and upgraded manually.

GitHub Actions (`.github/workflows/ci.yml`) runs these checks on every push to `main` and every pull request. No secrets are needed. Dependabot (`.github/dependabot.yml`) checks for updates monthly, groups minor and patch updates into one PR and keeps major updates separate.
