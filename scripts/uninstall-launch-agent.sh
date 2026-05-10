#!/usr/bin/env bash
set -euo pipefail

plist_path="$HOME/Library/LaunchAgents/com.local.doubao-hotkey-bridge.plist"

launchctl bootout "gui/$(id -u)" "$plist_path" 2>/dev/null || true
rm -f "$plist_path"
rm -rf "/Applications/DoubaoHotkeyBridge.app"
rm -rf "$HOME/Applications/DoubaoHotkeyBridge.app"

echo "Uninstalled: com.local.doubao-hotkey-bridge"
