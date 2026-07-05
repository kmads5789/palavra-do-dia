#!/bin/bash
# Installs Palavra do Dia as an always-on launchd agent on this Mac.
# Run from anywhere: bash /path/to/PalavraDoDia/deploy/install.sh
set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LABEL="com.kaleb.palavra-do-dia"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
LOG_DIR="$HOME/Library/Logs"
PORT="${PORT:-8471}"
PYTHON3="$(command -v python3)"

if [ -z "$PYTHON3" ]; then
  echo "python3 not found. Install Xcode Command Line Tools first: xcode-select --install" >&2
  exit 1
fi

mkdir -p "$HOME/Library/LaunchAgents" "$LOG_DIR"

cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>$LABEL</string>
  <key>ProgramArguments</key>
  <array>
    <string>$PYTHON3</string>
    <string>$APP_DIR/serve.py</string>
    <string>--port</string>
    <string>$PORT</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>KeepAlive</key>
  <true/>
  <key>StandardOutPath</key>
  <string>$LOG_DIR/palavra-do-dia.log</string>
  <key>StandardErrorPath</key>
  <string>$LOG_DIR/palavra-do-dia.log</string>
</dict>
</plist>
EOF

# Reload cleanly if already installed
launchctl bootout "gui/$(id -u)" "$PLIST" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"

HOSTNAME_LOCAL="$(scutil --get LocalHostName 2>/dev/null || hostname -s).local"
sleep 1
if curl -sf "http://127.0.0.1:$PORT/" > /dev/null; then
  echo "✅ Palavra do Dia is running."
else
  echo "⚠️  Agent installed but the server didn't answer yet. Check $LOG_DIR/palavra-do-dia.log"
fi
echo
echo "On your phone (same wi-fi), open:  http://$HOSTNAME_LOCAL:$PORT"
echo "Then use Share → Add to Home Screen to install it like an app."
echo
echo "Logs:      $LOG_DIR/palavra-do-dia.log"
echo "Uninstall: bash $APP_DIR/deploy/uninstall.sh"
