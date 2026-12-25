#!/bin/bash
# WordBlitz — one-time setup script
# Run from: /home/abenham/myTools/WordBlitz/wordblitz/

set -e

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  WordBlitz Setup"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# 1. Install dependencies
echo ""
echo "→ Installing Flutter dependencies..."
flutter pub get

# 2. Accept Android SDK licenses (needed once)
echo ""
echo "→ Accepting Android SDK licenses (may prompt y/n)..."
yes | flutter doctor --android-licenses 2>/dev/null || true

# 3. Run flutter doctor
echo ""
echo "→ Flutter doctor:"
flutter doctor

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Setup complete!"
echo ""
echo "  To run on emulator / USB phone:"
echo "    flutter run"
echo ""
echo "  To run in Chrome (UI only):"
echo "    flutter run -d chrome"
echo ""
echo "  To build release APK:"
echo "    flutter build apk --release"
echo "    # APK: build/app/outputs/flutter-apk/app-release.apk"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
