#!/usr/bin/env bash
# Installs the APK on the running emulator, opens the app twice and fails if it
# closes by itself. Usage: launch_check.sh path/to/app.apk
set -uo pipefail
app=com.abdelrahmannazeh.betweenprayers
out=launch-check
mkdir -p "$out"

adb install -r "$1" || exit 1
adb logcat -c
failed=0
for run in first second; do
  adb shell am force-stop "$app"
  adb shell monkey -p "$app" -c android.intent.category.LAUNCHER 1 >/dev/null
  sleep 25
  adb exec-out screencap -p > "$out/$run.png"
  if [ -z "$(adb shell pidof "$app")" ]; then
    echo "::error::The app closed by itself ($run launch)"
    failed=1
  fi
done
adb logcat -d > "$out/logcat.txt"
adb logcat -d -b crash > "$out/crash.txt"
head -150 "$out/crash.txt"
grep -E " flutter |AndroidRuntime" "$out/logcat.txt" | head -60
# Android can restart an app that crashed, so the log counts as well.
if grep -qE "Process: $app|>>> $app <<<" "$out/crash.txt"; then
  echo "::error::The app crashed"
  failed=1
fi
# Without this id Firebase never starts, and sign-in and backup go quiet.
if grep -q "Crashlytics build ID is missing" "$out/logcat.txt"; then
  echo "::error::Firebase did not start"
  failed=1
fi
exit $failed
