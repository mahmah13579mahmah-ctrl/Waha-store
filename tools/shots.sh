#!/bin/bash
# Steps for the screenshot run. Each "shot NAME" saves out/NAME.png and out/NAME.xml (UI tree).
set -x
mkdir -p out
shot() { sleep 1; adb exec-out screencap -p > "out/$1.png"; adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 && adb pull /sdcard/ui.xml "out/$1.xml" >/dev/null 2>&1; }
tap() { adb shell input tap "$1" "$2"; sleep "${3:-2}"; }
txt() { adb shell input text "$1"; sleep 1; }
launch() { adb shell monkey -p "$1" -c android.intent.category.LAUNCHER 1 >/dev/null; sleep "${2:-10}"; }
adb shell settings put system screen_off_timeout 600000
adb shell wm size
adb install -r /tmp/apks/menalkathab.apk 2>&1 | tail -1 | tee out/install-mk.txt
adb install -r /tmp/apks/baghbagh.apk 2>&1 | tail -1 | tee out/install-bb.txt

launch com.wahastudio.menalkathab 12
shot mk-01
adb shell am force-stop com.wahastudio.menalkathab

launch app.baghbagh.game 20
shot bb-01
sleep 6
shot bb-02
adb logcat -d | tail -200 > out/logcat.txt
