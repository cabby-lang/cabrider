#!/bin/bash
# CabRider on Android, in the emulator (CI's android job): installed and
# started (every file allowed first, as a person would in Android's
# settings), in the phone's own files (a file put in Download first); what
# it says (its test hook, CABRIDER_TELL) and its
# screen
# (as text, by Cabby's tests/android/look.py) shown in the log, and
# checked.
set -u
cd "$(dirname "$0")/.."
LOOK=${LOOK:-/opt/cabby/tests/android/look.py}
PKG=org.cabby.cabrider
APK=cabrider.apk
mkdir -p shots
adb wait-for-device
adb shell 'while [ "$(getprop sys.boot_completed)" != 1 ]; do sleep 1; done'
# (a busy emulator's "... isn't responding" dialogs, which take the taps: not shown)
adb shell settings put global hide_error_dialogs 1 2>/dev/null || true
adb install -r "$APK" || exit 1
# (every file allowed, as a person would in Android's settings; and a file
# in Download, to be seen)
adb shell appops set --uid org.cabby.cabrider MANAGE_EXTERNAL_STORAGE allow || true
adb shell 'mkdir -p /sdcard/Download && echo hello > /sdcard/Download/cabrider-test.txt'
# (a picture and a text file at the top, to be shown as they look)
python3 -c "from PIL import Image; Image.new('RGB', (640, 480), (200, 40, 40)).save('shots/red.png')"
adb push shots/red.png /sdcard/cabrider-red.png
# (and a camera's photo: a big JPEG, 4000 by 3000)
python3 -c "from PIL import Image; Image.new('RGB', (4000, 3000), (40, 160, 60)).save('shots/photo.jpg', quality=90)"
adb push shots/photo.jpg /sdcard/cabrider-photo.jpg
adb shell 'printf "Scales\\nArpeggios\\n" > /sdcard/cabrider-notes.txt'
sleep 15
START=(-n "$PKG/org.cabby.app.CabbyActivity" -e CABRIDER_TELL 1)
for try in 1 2; do
	adb logcat -c
	adb shell am start -W "${START[@]}"
	sleep 2
	pid=$(adb shell pidof "$PKG" | tr -d '\r')
	sleep 13
	adb shell pidof "$PKG" >/dev/null && break
	echo "(not running: started again; it was process ${pid:-none})"
	[ -n "$pid" ] && adb logcat -d --pid="$pid" | grep -v glBind | tail -60
	# (what Cabby said, and any crash: by tag, as the process may be gone)
	adb logcat -d -s cabby:V AndroidRuntime:E DEBUG:V libc:V SDL:V | tail -40
	adb logcat -d -b crash | tail -40
	adb shell am force-stop "$PKG"
done
# (down to the files, past the folders: the picture's thumbnail, red, drawn?)
adb shell input swipe 540 1900 540 500 300
sleep 4
adb exec-out screencap -p > shots/android-files.png
python3 - <<'PY'
from PIL import Image
im = Image.open("shots/android-files.png").convert("RGB")
red = sum(1 for p in im.getdata() if p[0] > 170 and p[1] < 80 and p[2] < 80)
print("red pixels (the picture's thumbnail):", red)
open("shots/red-pixels.txt", "w").write(str(red))
PY
adb exec-out screencap -p > shots/android-phone.png
adb exec-out screencap -p > shots/android.png
echo "--- CabRider on the screen"
python3 "$LOOK" shots/android.png || true
adb logcat -d > shots/android-logcat.txt
grep -E " cabby |$PKG| F DEBUG" shots/android-logcat.txt | grep -v "glBind\|uiautomator" | tail -40
fail=0
adb shell pidof "$PKG" >/dev/null && echo "ok: CabRider runs" || { echo "MISSING: CabRider isn't running"; fail=1; }
for want in "here: /storage/emulated/0 [1-9]" "thumbnails: 3 asked, 3 made"; do
	if grep -qE " cabby +: $want" shots/android-logcat.txt; then
		echo "ok: $want"
	else
		echo "MISSING: $want"; fail=1
	fi
done
RED=$(cat shots/red-pixels.txt 2>/dev/null || echo 0)
if [ "${RED:-0}" -gt 2000 ]; then echo "ok: the picture's thumbnail drawn ($RED red pixels)"; else echo "MISSING: the picture's thumbnail drawn ($RED red pixels)"; fail=1; fi
exit $fail
