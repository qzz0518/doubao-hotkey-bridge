#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

swift build -c release >/dev/null

mkdir -p logs
rm -rf "DoubaoHotkeyBridge.app"
mkdir -p "DoubaoHotkeyBridge.app/Contents/MacOS"
mkdir -p "DoubaoHotkeyBridge.app/Contents/Resources"

binary_path="$PWD/.build/release/doubao-hotkey-bridge"
local_app_path="$PWD/DoubaoHotkeyBridge.app"
app_binary_path="$local_app_path/Contents/MacOS/DoubaoHotkeyBridge"
plist_path="$HOME/Library/LaunchAgents/com.local.doubao-hotkey-bridge.plist"

cp "$binary_path" "$app_binary_path"
chmod +x "$app_binary_path"

cat > "$local_app_path/Contents/Info.plist" <<APPPLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key>
  <string>DoubaoHotkeyBridge</string>
  <key>CFBundleIdentifier</key>
  <string>com.local.doubao-hotkey-bridge</string>
  <key>CFBundleName</key>
  <string>DoubaoHotkeyBridge</string>
  <key>CFBundleDisplayName</key>
  <string>Doubao Hotkey Bridge</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>1.0</string>
  <key>CFBundleVersion</key>
  <string>1</string>
  <key>LSUIElement</key>
  <true/>
</dict>
</plist>
APPPLIST

if command -v codesign >/dev/null 2>&1; then
  codesign --force --deep --sign - "$local_app_path" >/dev/null 2>&1 || true
fi

install_root="/Applications"
installed_app_path="$install_root/DoubaoHotkeyBridge.app"

if rm -rf "$installed_app_path" 2>/dev/null && cp -R "$local_app_path" "$installed_app_path" 2>/dev/null; then
  :
else
  install_root="$HOME/Applications"
  mkdir -p "$install_root"
  installed_app_path="$install_root/DoubaoHotkeyBridge.app"
  rm -rf "$installed_app_path"
  cp -R "$local_app_path" "$installed_app_path"
fi

installed_binary_path="$installed_app_path/Contents/MacOS/DoubaoHotkeyBridge"

cat > "$plist_path" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.local.doubao-hotkey-bridge</string>
  <key>ProgramArguments</key>
  <array>
    <string>${installed_binary_path}</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>WorkingDirectory</key>
  <string>$HOME</string>
  <key>StandardOutPath</key>
  <string>$PWD/logs/stdout.log</string>
  <key>StandardErrorPath</key>
  <string>$PWD/logs/stderr.log</string>
</dict>
</plist>
PLIST

launchctl bootout "gui/$(id -u)" "$plist_path" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$plist_path"
launchctl enable "gui/$(id -u)/com.local.doubao-hotkey-bridge"

echo "Installed and started: com.local.doubao-hotkey-bridge"
echo "$installed_app_path"
echo "$plist_path"
