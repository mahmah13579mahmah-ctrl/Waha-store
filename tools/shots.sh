#!/bin/bash
# Steps for the screenshot run. Each "shot NAME" saves out/NAME.png and out/NAME.xml (UI tree).
set -x
mkdir -p out
shot() { sleep 1; adb exec-out screencap -p > "out/$1.png"; adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 && adb pull /sdcard/ui.xml "out/$1.xml" >/dev/null 2>&1; }
tap() { adb shell input tap "$1" "$2"; sleep "${3:-2}"; }
txt() { adb shell input text "$1"; sleep 1; }
launch() { adb shell monkey -p "$1" -c android.intent.category.LAUNCHER 1 >/dev/null; sleep "${2:-10}"; }
demo() { adb shell am broadcast -a com.android.systemui.demo -e command "$@" >/dev/null; }
adb shell settings put system screen_off_timeout 600000
adb shell settings put secure immersive_mode_confirmations confirmed
adb shell settings put global sysui_demo_allowed 1
demo enter; demo clock -e hhmm 1000; demo battery -e level 100 -e plugged false
demo network -e wifi show -e level 4; demo network -e mobile hide; demo notifications -e visible false
adb install -r /tmp/apks/menalkathab.apk 2>&1 | tail -1
adb install -r /tmp/apks/baghbagh.apk 2>&1 | tail -1
adb install -r /tmp/apks/waha.apk 2>&1 | tail -1

hold() { adb shell input swipe "$1" "$2" "$1" "$2" "${3:-1500}"; sleep 2; }

launch com.wahastudio.menalkathab 12
tap 540 1959 3
for n in Sara Omar Lina Yousef; do tap 616 303 1; txt $n; tap 110 303 2; done
adb shell input keyevent 111; sleep 1
shot mk-10
tap 540 2148 3
shot mk-11
hold 540 1200 1800
shot mk-12
tap 540 2148 3
shot mk-13
hold 540 1200 1800
shot mk-14
adb shell am force-stop com.wahastudio.menalkathab

launch com.natawarlajlak.family_app 18
shot w-01
tap 540 1500 4
shot w-02
tap 540 2000 4
shot w-03

launch app.baghbagh.game 20
tap 780 1290 12
hold 900 1900 2500
shot bb-10
adb shell input tap 300 1900; sleep 0.4
shot bb-11
hold 900 1900 3000
shot bb-12
