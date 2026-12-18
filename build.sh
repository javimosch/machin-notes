#!/bin/sh
# build machin-notes — single native binary
set -e
cd "$(dirname "$0")"
mkdir -p build
machin encode src/data.src src/notes.src src/cmds.src > notes.mfl
machin build notes.mfl -o build/machin-notes --static 2>/dev/null || machin build notes.mfl -o build/machin-notes
echo "built: $(ls -la build/machin-notes | awk '{print $5, $9}')"
