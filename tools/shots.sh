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
adb install -r /tmp/apks/qafila.apk 2>&1 | tail -1

hold() { adb shell input swipe "$1" "$2" "$1" "$2" "${3:-1500}"; sleep 2; }

bghold() { adb shell input swipe "$1" "$2" "$1" "$2" "$3" & sleep "${4:-2}"; }
findtap() { # tap the first UI node whose text or label matches $1
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1; adb pull /sdcard/ui.xml /tmp/ui.xml >/dev/null 2>&1
  xy=$(python3 - "$1" <<'PY'
import re,sys
s=open('/tmp/ui.xml',encoding='utf-8').read()
for m in re.finditer(r'<node [^>]*>',s):
    n=m.group()
    t=' '.join(re.findall(r'(?:text|content-desc)="([^"]*)"',n))
    if t and re.search(sys.argv[1],t):
        a,b,c,d=map(int,re.findall(r'\d+',re.search(r'bounds="([^"]+)"',n).group(1)))
        print((a+c)//2,(b+d)//2); break
PY
)
  [ -n "$xy" ] && { adb shell input tap $xy; sleep "${2:-3}"; }
}

launch com.wahastudio.qafila 15
shot q-01
findtap 'ابدأ|انطلق|العب|رحلة|ابدأ الرحلة' 4
shot q-02
findtap 'ابدأ|انطلق|العب|تحرّك|هيا' 4
shot q-03
sleep 3; shot q-04
adb shell input tap 900 1500; sleep 0.5; shot q-05
sleep 4; adb shell input tap 900 1500; sleep 0.3; shot q-06
sleep 6; shot q-07
sleep 8; shot q-08
adb logcat -d | grep -i flutter | tail -30 > out/q-log.txt
