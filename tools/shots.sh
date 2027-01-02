#!/bin/bash
set -x
mkdir -p out
demo() { adb shell am broadcast -a com.android.systemui.demo -e command "$@" >/dev/null; }
snap() { sleep 0.5; timeout 20 adb exec-out screencap -p > "out/$1.png"; echo "$1 $(date +%T) $(stat -c %s out/$1.png) $(timeout 5 adb get-state 2>&1)" >> out/progress.txt; }
T() { timeout 20 adb shell "$@"; }
adb shell settings put system screen_off_timeout 600000
adb shell settings put global sysui_demo_allowed 1
demo enter; demo clock -e hhmm 1000; demo battery -e level 100 -e plugged false
demo network -e wifi show -e level 4; demo network -e mobile hide; demo notifications -e visible false
timeout 240 adb install -r /tmp/apks/alkalim.apk 2>&1 | tail -1 | tee -a out/progress.txt
P=com.atharaot.alkalim
for g in POST_NOTIFICATIONS ACCESS_FINE_LOCATION ACCESS_COARSE_LOCATION; do T pm grant $P android.permission.$g; done
T dumpsys deviceidle whitelist +$P
T cmd appops set $P RUN_ANY_IN_BACKGROUND allow
T monkey -p $P -c android.intent.category.LAUNCHER 1 >/dev/null
sleep 20; snap k-00
sleep 5; snap k-00b
T input tap 750 2244; sleep 12; snap k-mushaf
T input tap 540 2244; sleep 12; snap k-tilawa
T input tap 330 2244; sleep 12; snap k-tests
T input tap 120 2244; sleep 10; snap k-more
T input tap 960 2244; sleep 6; T input tap 912 1572; sleep 10; snap k-grid1
timeout 20 adb logcat -d | grep -i -E "chromium|crash|ANR|lowmem|killed" | tail -60 > out/k-log.txt
echo done >> out/progress.txt
