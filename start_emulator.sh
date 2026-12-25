#!/bin/bash
# WordBlitz — start emulator, build & install
# Run from anywhere: bash ~/myTools/WordBlitz/start_emulator.sh

set -e

export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
export ANDROID_HOME=~/Android/Sdk
export PATH=$PATH:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$ANDROID_HOME/cmdline-tools/latest/bin

PROJECT=~/myTools/WordBlitz/wordblitz

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  WordBlitz Emulator Launcher"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Fix KVM permissions (needed after every reboot)
echo "→ Fixing KVM permissions..."
sudo chmod 666 /dev/kvm

# Kill any stale emulator
pkill -f "emulator.*WordBlitz" 2>/dev/null || true
sleep 1

# Start emulator in background (with GUI window via WSLg)
echo "→ Starting emulator (WordBlitz_API34)..."
emulator -avd WordBlitz_API34 \
  -no-snapshot \
  -gpu swiftshader_indirect \
  > /tmp/emulator.log 2>&1 &

# Wait for full boot
echo "→ Waiting for boot..."
until adb shell getprop sys.boot_completed 2>/dev/null | grep -q "1"; do
  sleep 3
  printf "."
done
echo " booted!"

# Build APK
echo "→ Building debug APK..."
cd "$PROJECT"
flutter --suppress-analytics build apk --debug 2>&1 | tail -3

# Install
echo "→ Installing..."
adb install -r build/app/outputs/flutter-apk/app-debug.apk

# Grant permissions
adb shell pm grant com.wordblitz.app android.permission.POST_NOTIFICATIONS 2>/dev/null || true

# Launch
echo "→ Launching WordBlitz..."
adb shell am start -n com.wordblitz.app/.MainActivity

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  App is running!"
echo ""
echo "  Useful commands:"
echo "    Screenshot:  adb exec-out screencap -p > /tmp/screen.png"
echo "    Logs:        adb logcat | grep I/flutter"
echo "    Tap:         adb shell input tap X Y"
echo "    UI dump:     adb shell uiautomator dump /sdcard/ui.xml && adb pull /sdcard/ui.xml /tmp/ui.xml"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
