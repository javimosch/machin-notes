#!/bin/sh
# build machin-notes — single native binary (CLI + embedded web UI)
set -e
cd "$(dirname "$0")"
python3 gen_page.py
mkdir -p build
machin encode framework/machweb.src src/data.src src/notes.src src/cmds.src src/ui.src src/gen_page.src > notes.mfl
machin build notes.mfl -o build/machin-notes --static 2>/dev/null || machin build notes.mfl -o build/machin-notes
echo "built: $(ls -la build/machin-notes | awk '{print $5, $9}')"
