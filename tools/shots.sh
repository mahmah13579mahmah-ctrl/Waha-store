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

launch com.wahastudio.menalkathab 12
shot mk-01
tap 692 2148 3
shot mk-how
adb shell input keyevent 4; sleep 2
tap 540 1959 3
shot mk-02
adb shell am force-stop com.wahastudio.menalkathab

launch app.baghbagh.game 20
shot bb-01
tap 780 1290 12
shot bb-02
sleep 4
shot bb-03
tap 540 1800 3
shot bb-04
