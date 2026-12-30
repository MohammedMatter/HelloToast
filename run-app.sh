#!/bin/bash
# Installs the app on the emulator, presses both buttons and takes screenshots.
set -e
mkdir -p screenshots
adb install app/build/outputs/apk/debug/app-debug.apk
adb shell am start -W -n com.example.android.hellotoast/.MainActivity
sleep 15

dump() { adb shell uiautomator dump /sdcard/ui.xml > /dev/null; adb shell cat /sdcard/ui.xml; }
tap() {
  read -r x y < <(dump | python3 -c "
import re, sys
b = re.search(r'id/$1\"[^>]*bounds=\"\[(\d+),(\d+)\]\[(\d+),(\d+)\]', sys.stdin.read()).groups()
x1, y1, x2, y2 = map(int, b)
print((x1 + x2) // 2, (y1 + y2) // 2)")
  adb shell input tap "$x" "$y"
}

adb exec-out screencap -p > screenshots/1_start.png
tap button_toast
sleep 1
adb exec-out screencap -p > screenshots/2_toast.png
sleep 5
for i in 1 2 3; do tap button_count; sleep 1; done
adb exec-out screencap -p > screenshots/3_count.png
dump | grep -q 'text="3"[^>]*id/show_count'
echo "Count is 3 after three taps"
