#!/usr/bin/env bash
# Web export (single-threaded -> no COOP/COEP headers needed). This project contains no GDAI MCP addon;
# the preset also excludes addons/* as a safety net, and the build fails if "gdai" appears anywhere.
set -euo pipefail
cd /workspace/idle-tycoon/project
rm -rf ../build/web && mkdir -p ../build/web
godot --headless --path . --export-release "Web" ../build/web/index.html 2>&1 | grep -vE '^\[|^$|DONE' || true
ls -la ../build/web
if grep -rqai "gdai" ../build/web; then echo "ERROR: GDAI addon leaked into build"; exit 1; else echo "OK: no GDAI in build"; fi
