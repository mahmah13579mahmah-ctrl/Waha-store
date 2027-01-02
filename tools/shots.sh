#!/bin/bash
# Steps for the screenshot run. Each "shot NAME" saves out/NAME.png and out/NAME.xml (UI tree).
set -x
mkdir -p out
shot() { sleep 1; adb exec-out screencap -p > "out/$1.png"; timeout 8 adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 && adb pull /sdcard/ui.xml "out/$1.xml" >/dev/null 2>&1; }
tap() { adb shell input tap "$1" "$2"; sleep "${3:-2}"; }
txt() { adb shell input text "$1"; sleep 1; }
launch() { adb shell monkey -p "$1" -c android.intent.category.LAUNCHER 1 >/dev/null; sleep "${2:-10}"; }
demo() { adb shell am broadcast -a com.android.systemui.demo -e command "$@" >/dev/null; }
adb shell settings put system screen_off_timeout 600000
adb shell settings put secure immersive_mode_confirmations confirmed
adb shell settings put global sysui_demo_allowed 1
demo enter; demo clock -e hhmm 1000; demo battery -e level 100 -e plugged false
demo network -e wifi show -e level 4; demo network -e mobile hide; demo notifications -e visible false
echo install-start >> out/progress.txt
timeout 240 adb install -r /tmp/apks/qafila.apk 2>&1 | tail -1 | tee -a out/progress.txt

hold() { adb shell input swipe "$1" "$2" "$1" "$2" "${3:-1500}"; sleep 2; }

bghold() { adb shell input swipe "$1" "$2" "$1" "$2" "$3" & sleep "${4:-2}"; }
snap() { sleep 0.5; timeout 20 adb exec-out screencap -p > "out/$1.png"; echo "$1 $(date +%T) $(stat -c %s out/$1.png) $(adb get-state 2>&1)" >> out/progress.txt; }
T() { timeout 20 adb shell "$@"; }

snap before
T monkey -p com.wahastudio.qafila -c android.intent.category.LAUNCHER 1 >/dev/null; sleep 4
snap q-00
sleep 11
snap q-01
T input tap 540 1700; sleep 3; snap q-02
T input tap 540 1950; sleep 3; snap q-03
T input tap 540 2150; sleep 3; snap q-04
sleep 3; snap q-05
T input tap 900 1400; sleep 0.4; snap q-06
sleep 5; T input tap 900 1400; sleep 0.3; snap q-07
sleep 8; snap q-08
timeout 20 adb logcat -d | grep -i -E "flutter|qafila|crash|ANR" | tail -40 > out/q-log.txt
echo done >> out/progress.txt
# run 1798903882
