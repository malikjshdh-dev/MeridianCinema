#!/usr/bin/env bash
# Builds dist/MeridianBekasi.apk (debug-signed, installable). Works locally and in GitHub Actions.
set -euo pipefail
cd "$(dirname "$0")"
ASSETS=app/src/main/assets
THREE_URL="https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js"

[ -f "$ASSETS/three.min.js" ] || { echo ">> Downloading three.js"; curl -fsSL "$THREE_URL" -o "$ASSETS/three.min.js"; }
command -v java >/dev/null || { echo "Java 17 required"; exit 1; }
: "${ANDROID_HOME:=${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
[ -d "$ANDROID_HOME" ] || { echo "Set ANDROID_HOME to your Android SDK (needs platform 34 + build-tools)"; exit 1; }
export ANDROID_HOME ANDROID_SDK_ROOT="$ANDROID_HOME"
echo "sdk.dir=$ANDROID_HOME" > local.properties

if [ -x ./gradlew ]; then GRADLE=./gradlew
elif command -v gradle >/dev/null; then GRADLE=gradle
else echo "Install Gradle 8.7+ (or add a gradle wrapper)"; exit 1; fi

$GRADLE --no-daemon assembleDebug
mkdir -p dist
cp app/build/outputs/apk/debug/app-debug.apk dist/MeridianBekasi.apk
echo ">> Done: dist/MeridianBekasi.apk"
