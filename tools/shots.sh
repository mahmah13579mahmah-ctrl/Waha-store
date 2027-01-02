#!/bin/bash
set -x
mkdir -p out
demo() { adb shell am broadcast -a com.android.systemui.demo -e command "$@" >/dev/null; }
snap() { sleep 0.5; timeout 20 adb exec-out screencap -p > "out/$1.png"; echo "$1 $(date +%T) $(stat -c %s out/$1.png)" >> out/progress.txt; }
dump() { timeout 15 adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 && timeout 10 adb pull /sdcard/ui.xml "out/$1.xml" >/dev/null 2>&1; }
T() { timeout 20 adb shell "$@"; }
adb shell settings put system screen_off_timeout 600000
adb shell settings put global sysui_demo_allowed 1
demo enter; demo clock -e hhmm 1000; demo battery -e level 100 -e plugged false
demo network -e wifi show -e level 4; demo network -e mobile hide; demo notifications -e visible false
adb emu geo fix 46.6753 24.7136
timeout 240 adb install -r /tmp/apks/alkalim.apk 2>&1 | tail -1 | tee -a out/progress.txt
P=com.atharaot.alkalim
for g in POST_NOTIFICATIONS ACCESS_FINE_LOCATION ACCESS_COARSE_LOCATION; do T pm grant $P android.permission.$g; done
T monkey -p $P -c android.intent.category.LAUNCHER 1 >/dev/null
sleep 25; snap k-00; dump k-00
T input swipe 540 1700 540 700 600; sleep 3; snap k-01
T input swipe 540 1700 540 700 600; sleep 3; snap k-02
# bottom bar guesses (5 items across the width)
i=0
for x in 108 324 540 756 972; do
  T input tap $x 2280; sleep 10; snap k-nav$i; dump k-nav$i; i=$((i+1))
done
echo done >> out/progress.txt
