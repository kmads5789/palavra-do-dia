#!/bin/bash
# Stops and removes the Palavra do Dia launchd agent (leaves the app folder alone).
set -euo pipefail

LABEL="com.kaleb.palavra-do-dia"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"

launchctl bootout "gui/$(id -u)" "$PLIST" 2>/dev/null || true
rm -f "$PLIST"
echo "✅ Removed. The app folder and your progress (stored in your phone's browser) are untouched."
