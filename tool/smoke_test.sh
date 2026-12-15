#!/usr/bin/env bash
# Installs the release APK on the CI emulator, opens it and checks that it
# keeps running. Prints the crash log if it does not.
set -u
PKG=com.uae.expatmoneytoolkit
APK=$(find apk -name '*.apk' | head -1)
echo "Installing $APK"
adb install -r "$APK" || { echo "::error title=Smoke test::APK failed to install"; exit 1; }
adb logcat -c
adb shell am start -W -n "$PKG/.MainActivity"
sleep 30
adb logcat -d > logcat.txt
adb logcat -d -b crash > crash.txt || true
adb exec-out screencap -p > screen.png || true
echo "----- crash buffer -----"
cat crash.txt
echo "----- app log lines -----"
grep -E "AndroidRuntime|FATAL|flutter|$PKG|DEBUG  :|libc  " logcat.txt | head -300
PID=$(adb shell pidof "$PKG" | tr -d '\r')
if [ -z "$PID" ] || grep -q "FATAL EXCEPTION" crash.txt logcat.txt; then
  echo "::error title=Smoke test::The app is not running 30 s after launch (crash). See the log above."
  exit 1
fi
if grep -qE "E/flutter|Unhandled Exception" logcat.txt; then
  echo "::warning title=Smoke test::App is running but logged Flutter errors. See the log above."
fi
echo "App is running (pid $PID)."
