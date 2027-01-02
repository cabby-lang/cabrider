#!/bin/sh
# CabRider's tests, on a home folder made for them (tests/fake_home.sh):
#
#  1. its parts: what's listed, a search, the trash (tests/parts.cby);
#  2. its window, run by a script with no screen: picking, the trash,
#     copying and moving, a search, and pictures of each;
#  3. with Cabpatch, if it's here: run as a window there, tiled with no
#     border (the rule cabpatch.rule "cabrider", "borderless" makes).
#
#   tests/run.sh ./cabrider [where-to-put-the-pictures]
set -eu
# (the Cabby style's look, whatever this computer's is: tests/look)
export CABBY_LOOK="$(cd "$(dirname "$0")" && pwd)/look"

RIDER=${1:-./cabrider}
case $RIDER in /*) ;; *) RIDER=$PWD/$RIDER ;; esac
SHOTS=${2:-}
HERE=$(cd "$(dirname "$0")" && pwd)
WORK=$(mktemp -d)
FAILED=0
PID=
BUS=
finish() {
	[ -n "$PID" ] && kill "$PID" 2>/dev/null || true
	[ -n "$BUS" ] && kill "$BUS" 2>/dev/null || true
	[ "$FAILED" = 0 ] || { [ -f "$WORK/log" ] && { echo "--- the log"; cat "$WORK/log"; }; }
	[ "$FAILED" = 0 ] || { [ -f "$WORK/rider.log" ] && { echo "--- what CabRider said (its last 150 lines)"; tail -n 150 "$WORK/rider.log"; }; }
	# (what a desktop's helpers mounted in the runtime folder, if any did)
	for Mount in "$WORK/run/doc" "$WORK/run/gvfs"; do
		[ -d "$Mount" ] && { fusermount -u "$Mount" 2>/dev/null || fusermount3 -u "$Mount" 2>/dev/null || true; }
	done
	rm -rf "$WORK" 2>/dev/null || true
}
trap finish EXIT
fail() { echo "FAIL: $*"; FAILED=1; exit 1; }
ok() { echo "ok   $*"; }

export HOME=$WORK/home LANG=C.UTF-8
# (its saved things in the tests' home on a Mac too, whose own are in
# Application Support; no keyring, a Mac's Keychain asked first: never
# someone's own read; and network drives through gio, as the tests' own
# pretend one is, on a Mac too, whose own are reached directly)
# (CABRIDER_ICONS_SIDE: the places as icons, in a window wide enough for
# their names too, as the presses below are where they are then)
export CABBY_SAVE_FOLDERS=$HOME/.local/share CABBY_KEYRING=none CABRIDER_GIO=1 CABRIDER_ICONS_SIDE=1
# (none of this computer's own network drives: fstab's and mounts', none)
export CABRIDER_FSTAB=$WORK/no-fstab CABRIDER_MOUNTS=$WORK/no-mounts
"$HERE/fake_home.sh" "$HOME"
L=$HOME/Music/Lessons
TRASH=$HOME/.local/share/Trash/files
# (a Mac's: ~/.Trash, where CabRider puts things there)
[ "$(uname -s)" = Darwin ] && TRASH=$HOME/.Trash

# ---- 1. its parts
cabby "$HERE/parts.cby" "$HOME" || fail "its parts"
# (and again with a Mac's Trash: ~/.Trash, CabRider's own notes of where
# things came from kept beside its settings)
CABRIDER_MAC_TRASH=1 cabby "$HERE/parts.cby" "$HOME" >"$WORK/parts-mac" 2>&1 || fail "its parts, with a Mac's Trash: $(grep -v '^ok' "$WORK/parts-mac")"
[ -d "$HOME/.Trash" ] && [ -d "$HOME/.local/share/cabrider/trash-info" ] || fail "a Mac's Trash: ~/.Trash, and CabRider's notes of where things came from"
ok "a Mac's Trash (~/.Trash): to it, and put back, as CabRider noted where each came from"

# ---- 2. its window, by a script

# a new window (Ctrl+N): another CabRider, in the folder it's in
# (CABRIDER_SELF: a pretend one, saying where it was asked to open)
printf '#!/bin/sh\necho "$1" >"%s/new-window"\n' "$WORK" >"$WORK/self"
chmod +x "$WORK/self"
CABRIDER_SELF=$WORK/self CABBY_GUI_SCRIPT="wait 100; key ctrl+n; pause 500; wait 50; close" "$RIDER" "$HOME/Music" >"$WORK/log" 2>&1
for i in 1 2 3 4 5 6 7 8 9 10; do [ -f "$WORK/new-window" ] && break; sleep 0.3; done
[ "$(cat "$WORK/new-window" 2>/dev/null)" = "$HOME/Music" ] || fail "Ctrl+N: a new window, in Music ($(cat "$WORK/new-window" 2>/dev/null))"
ok "Ctrl+N: a new window, in the folder it's in"

# the places with their names, in a window wide enough (1000 across):
# Music, pressed by its name, opened
env -u CABRIDER_ICONS_SIDE CABBY_GUI_SCRIPT="wait 100; press 1 100 174; wait 50; close" "$RIDER" "$HOME" >"$WORK/log" 2>&1
grep -q "^here: $HOME/Music$" "$WORK/log" || fail "the places with their names: Music pressed by its name ($(cat "$WORK/log"))"
ok "the places with their names, in a window wide enough: Music pressed by its name"
# (1000 by 700: four columns of tiles, 163 apart, 112 down, the first's
# middle at 155, 126; things found 58 apart, the first's middle at 96)
shot() { [ -n "$SHOTS" ] && echo "shot $SHOTS/$1.png;" || true; }
run() { CABBY_GUI_SCRIPT="wait 100; $1 close" "$RIDER" "$L" >"$WORK/log" 2>&1 || fail "the window: $1"; }

run "$(shot lessons) press 1 644 238; $(shot picked) key delete; wait 50; $(shot deleted)"
[ -f "$TRASH/warmups.txt" ] && [ ! -f "$L/warmups.txt" ] || fail "Delete: to the trash"
ok "a file picked, and Delete: to the trash"

# choosing, for another program (the desktop portal's file chooser):
# a file double-clicked is printed; saving, the name typed, here; Escape,
# nothing chosen (and it says so)
Chosen=$(CABBY_GUI_SCRIPT="wait 100; $(shot choose) double 1 155 238; wait 50; close" "$RIDER" --choose --in "$L" 2>"$WORK/log") || fail "choosing a file: $Chosen"
echo "$Chosen" | grep -q "^$L/" || fail "choosing a file: its path: $Chosen"
# (the name suggested: what's typed first takes the place of all but its
# extension; End, and what's typed then goes at the end)
Chosen=$(CABBY_GUI_SCRIPT="wait 100; key p; key l; key a; key n; key end; key t; wait 50; $(shot choose-save) key enter; wait 50; close" "$RIDER" --choose --save --name "notes.tx" --in "$L" 2>"$WORK/log") || fail "choosing where to save: $Chosen"
echo "$Chosen" | grep -qx "$L/plan.txt" || fail "choosing where to save: here, with the name typed: $Chosen"
if CABBY_GUI_SCRIPT="wait 100; key escape; wait 50; close" "$RIDER" --choose --in "$L" >"$WORK/log" 2>&1; then
	fail "choosing, and Escape: it said a file was chosen"
fi
ok "choosing for another program: a file, where to save, and Escape"

# zoom: Ctrl+plus twice (bigger tiles, kept), then Ctrl+0, as they were
run "key ctrl+=; key ctrl+=; wait 50; $(shot zoomed)"
grep -q "^zoom 150$" "$HOME/.config/cabrider/settings" || fail "Ctrl+plus twice: zoom 150, kept: $(cat "$HOME/.config/cabrider/settings" 2>/dev/null)"
run "key ctrl+-; key ctrl+0; wait 50"
grep -q "^zoom 100$" "$HOME/.config/cabrider/settings" || fail "Ctrl+0: as they were: $(cat "$HOME/.config/cabrider/settings" 2>/dev/null)"
ok "zoom: Ctrl+plus, kept for next time, and Ctrl+0"

# its settings, as Cabsettings' Programs page sets them too: the folder
# it opens in, and hidden files (Ctrl+H kept)
run "key ctrl+h; wait 50;"
grep -q "^hidden yes$" "$HOME/.config/cabrider/settings" || fail "Ctrl+H: hidden files shown, kept: $(cat "$HOME/.config/cabrider/settings")"
run "key ctrl+h; wait 50;"
printf 'start ~/Music\n' >>"$HOME/.config/cabrider/settings"
CABBY_GUI_SCRIPT="wait 100; close" "$RIDER" >"$WORK/log" 2>&1 || fail "the window, with no folder asked for"
grep -q "^here: $HOME/Music$" "$WORK/log" || fail "it opens in the folder its settings say: $(cat "$WORK/log")"
ok "its settings: hidden files kept (Ctrl+H), and the folder it opens in"

# a network drive that asks for a name and password (a pretend gio): it
# says so, they're asked for, and given to gio as it asks (SMB: the name,
# the domain as it is, the password), the password nowhere else
mkdir -p "$WORK/gio"
cat >"$WORK/gio/gio" <<'GIO'
#!/bin/sh
echo "called: $*" >>"$GIO_LOG"
case "$1 $2" in
"mount -l") exit 0 ;;
"info "*) echo "local path: $HOME/Music"; exit 0 ;;
esac
read -r User; read -r Domain; read -r Password
if [ "$User" = tom ] && [ -z "$Domain" ] && [ "$Password" = sesame ]; then
	echo "mounted $2" >>"$GIO_LOG"
	exit 0
fi
echo "gio: $2: Failed to mount Windows share: Permission denied" >&2
exit 2
GIO
chmod +x "$WORK/gio/gio"
export GIO_LOG=$WORK/gio.log
mkdir -p "$HOME/.local/share/cabrider"
printf 'Shared on nas\tsmb://nas/Shared\n' >"$HOME/.local/share/cabrider/drives"
(PATH=$WORK/gio:$PATH run "press 1 28 645; wait 50; press 1 200 655; pause 2500; wait 50; $(shot drive-asks) key t; key o; key m; key enter; key s; key e; key s; key a; key m; key e; wait 50; $(shot drive-login) key enter; pause 2500; wait 50;") || exit 1
grep -q "^mounted smb://nas/Shared$" "$GIO_LOG" 2>/dev/null || fail "a drive's name and password, given to gio (what gio was asked: $(tr '\n' ';' <"$GIO_LOG" 2>/dev/null)) $(cat "$WORK/log")"
! grep -rq sesame "$HOME/.config" "$HOME/.local" 2>/dev/null || fail "the password kept somewhere"
ok "a network drive: its name and password asked for, given to gio as it asks, and kept nowhere"

# with a keyring (gnome-keyring, unlocked, in a D-Bus session of its own):
# the name and password typed once, kept in it; CabRider started again (as
# after a restart), Connect gives them to gio itself, nothing typed
if command -v gnome-keyring-daemon >/dev/null && command -v dbus-run-session >/dev/null; then
	printf 'Shared on nas\tsmb://nas/Shared\n' >"$HOME/.local/share/cabrider/drives"
	: >"$GIO_LOG"
	cat >"$WORK/keyring.sh" <<'KEYRING'
#!/bin/sh
echo -n test | gnome-keyring-daemon --unlock --components=secrets >/dev/null 2>&1
unset CABBY_KEYRING
CABBY_GUI_SCRIPT="wait 100; press 1 28 645; wait 50; press 1 200 655; pause 2500; wait 50; key t; key o; key m; key enter; key s; key e; key s; key a; key m; key e; wait 50; key enter; pause 2500; wait 50; close" "$1" "$2" >"$3/log-first" 2>&1
CABBY_GUI_SCRIPT="wait 100; press 1 28 645; wait 50; press 1 200 655; pause 2500; wait 50; close" "$1" "$2" >"$3/log-again" 2>&1
KEYRING
	chmod +x "$WORK/keyring.sh"
	if (PATH=$WORK/gio:$PATH HOME=$HOME dbus-run-session -- "$WORK/keyring.sh" "$RIDER" "$L" "$WORK") 2>/dev/null; then
		[ "$(grep -c "^mounted smb://nas/Shared$" "$GIO_LOG")" = 2 ] || fail "a drive's login kept in the keyring: connected again with nothing typed (gio: $(tr '\n' ';' <"$GIO_LOG"))"
		! grep -rq sesame "$HOME/.config" "$HOME/.local/share/cabrider" 2>/dev/null || fail "the password kept in a file, not the keyring"
		ok "a network drive's name and password kept in the keyring: connected again after a restart, nothing typed"
	else
		echo "(no keyring could be started here: a drive's login kept in it not tried)"
	fi
fi

# one kept, connected already (gio has it with the name it was connected
# as: smb://tom@nas/Shared): listed once, as connected; clicked, gone to
# where gio has it mounted, and not kept again with "find " in front
sed -i 's|^"mount -l") exit 0 ;;|"mount -l") echo "Mount(0): Shared on nas -> smb://tom@nas/Shared/"; exit 0 ;;|' "$WORK/gio/gio"
printf 'Shared on nas\tsmb://nas/Shared\n' >"$HOME/.local/share/cabrider/drives"
: >"$GIO_LOG"
(PATH=$WORK/gio:$PATH run "press 1 28 645; wait 50; pause 1500; wait 50; $(shot drive-connected) press 1 200 655; pause 1500; wait 50;") || exit 1
grep -q "^called: info smb://tom@nas/Shared$" "$GIO_LOG" || fail "a connected drive clicked: gio asked where it's mounted, as it has it ($(tr '\n' ';' <"$GIO_LOG"))"
grep -q "^here: $HOME/Music$" "$WORK/log" || fail "a connected drive clicked: gone to where it's mounted ($(cat "$WORK/log"))"
[ "$(wc -l <"$HOME/.local/share/cabrider/drives")" = 1 ] && ! grep -q "find " "$HOME/.local/share/cabrider/drives" || fail "a connected drive clicked: kept once, as it was ($(cat "$HOME/.local/share/cabrider/drives"))"
ok "a drive connected already (gio with your name in its address): once, and clicked, gone to, and kept as it was"

# the system's own network drives (a pretend fstab, and what's mounted):
# listed with the rest; one mounted, a click and it's there
mkdir -p "$WORK/mnt/photos" "$WORK/mnt/music"
printf '//nas/Music %s cifs user,noauto 0 0\n# a comment\n/dev/sda1 / ext4 defaults 0 1\n' "$WORK/mnt/music" >"$WORK/fstab"
printf 'nas:/photos %s nfs4 rw 0 0\nproc /proc proc rw 0 0\n' "$WORK/mnt/photos" >"$WORK/mounts"
rm -f "$HOME/.local/share/cabrider/drives"
(CABRIDER_FSTAB=$WORK/fstab CABRIDER_MOUNTS=$WORK/mounts run "press 1 28 645; wait 50; $(shot system-drives) press 1 200 655; wait 50;") || exit 1
grep -q "^here: $WORK/mnt/photos$" "$WORK/log" || fail "the system's network drives, and one mounted, gone to: $(cat "$WORK/log")"
grep -q "^on a network drive: lit at the side$" "$WORK/log" || fail "on a mounted drive: Network drives lit at the side, not Home: $(cat "$WORK/log")"
ok "the system's network drives (fstab's, and those mounted), listed; one mounted, gone to, and lit at the side"

# the drives card's −: CabRider's own drive removed (forgotten); the
# system's, fstab's, can't be
printf 'Shared on nas\tsmb://nas/Shared\n' >"$HOME/.local/share/cabrider/drives"
run "press 1 28 645; wait 50; press 1 430 594; wait 50; $(shot drives-remove) press 1 420 646; wait 50; $(shot drives-removed)"
! grep -q nas "$HOME/.local/share/cabrider/drives" 2>/dev/null || fail "the drives card's −, and Remove: the drive forgotten"
ok "the drives card's −: a drive removed"

run "press 1 644 126; key ctrl+c; double 1 481 126; key ctrl+v; wait 50; $(shot copied)"
[ -f "$L/Scales/chord-chart.png" ] && [ -f "$L/chord-chart.png" ] || fail "Ctrl+C, a folder opened, Ctrl+V: a copy"
ok "Ctrl+C, a double click into a folder, Ctrl+V: a copy there"

run "press 1 318 238; key ctrl+x; double 1 318 126; key ctrl+v; key backspace; wait 50"
[ -f "$L/Backing tracks/lesson-12-notes.pdf" ] && [ ! -f "$L/lesson-12-notes.pdf" ] || fail "Ctrl+X, Ctrl+V: moved"
ok "Ctrl+X, then Ctrl+V in another folder: moved"

run "key b; key l; key e; key s; key s; wait 300; $(shot found) press 1 300 96; key delete; wait 50"
[ -f "$TRASH/blessed-12-bar.mid" ] || fail "typing searches below here: 'bless' found blessed-12-bar.mid"
ok "typing searched below here, and what it found went to the trash"

run "key alt+up; key alt+left; key left; key enter; wait 50; key backspace; key escape; key ctrl+h; key ctrl+a; wait 50; $(shot keys)"
ok "the keys: up, back, Enter, Backspace, Escape, Ctrl+H, Ctrl+A"

# ---- the right click's menu, F2, dragging and dropping, the theme's icons:
# in a folder of their own (Inbox, then a.txt and b.txt: tiles' middles at
# 155, 318 and 481 across, 126 down; after the rename, b.txt before new.txt)
D=$HOME/Desk
mkdir -p "$D/Inbox"
echo a >"$D/a.txt"
echo b >"$D/b.txt"
run_in() { CABBY_GUI_SCRIPT="wait 100; $2 close" "$RIDER" "$1" >"$WORK/log" 2>&1 || fail "the window: $2"; }

run_in "$D" "press 1 318 126; key f2; key ctrl+a; key n; key e; key w; key .; key t; key x; key t; $(shot renaming) key enter; wait 50"
[ -f "$D/new.txt" ] && [ ! -f "$D/a.txt" ] || fail "F2: a.txt renamed new.txt ($(ls "$D"))"
ok "F2: a name changed, typed in place"
# (all before its ending chosen as it starts: what's typed takes its place;
# Shift+Left chooses back a letter, and typing takes its place too)
run_in "$D" "press 1 481 126; key f2; key b; key c; key shift+left; key d; key enter; wait 50"
[ -f "$D/bd.txt" ] && [ ! -f "$D/new.txt" ] || fail "F2: all before .txt chosen, typed over; Shift+Left chose a letter ($(ls "$D"))"
ok "F2: the name's box, as a text box (chosen, typed over, Shift)"
mv "$D/bd.txt" "$D/new.txt"

run_in "$D" "right 1 318 126; wait 50; $(shot menu) key end; key enter; wait 50"
[ -f "$TRASH/b.txt" ] && [ ! -f "$D/b.txt" ] || fail "the menu, End, Enter: b.txt to the trash ($(ls "$D"))"
ok "a right click's menu, by the keys: its last line, Move to the trash"

run_in "$D" "right 1 500 500; key down; key enter; key ctrl+a; key S; key o; key n; key g; key s; key enter; wait 50"
[ -d "$D/Songs" ] || fail "the folder's menu: New folder, named Songs ($(ls "$D"))"
ok "the folder's menu: a new folder, named as it's made"

# (Inbox, Songs, new.txt: new.txt dragged onto Inbox)
run_in "$D" "press 1 481 126; drag 1 400 140; drag 1 160 130; release 1 160 130; wait 50"
[ -f "$D/Inbox/new.txt" ] && [ ! -f "$D/new.txt" ] || fail "new.txt dragged onto Inbox: moved there ($(ls "$D" "$D/Inbox"))"
ok "a file dragged onto a folder: moved into it"

# two picked (x.txt, then Shift+Right: y.txt too), y.txt pressed and
# dragged onto Inbox: both go, not just the one pressed
printf 'x' >"$D/x.txt"
printf 'y' >"$D/y.txt"
run_in "$D" "press 1 481 126; release 1 481 126; key shift+right; press 1 642 126; drag 1 560 140; drag 1 160 130; release 1 160 130; wait 50"
[ -f "$D/Inbox/x.txt" ] && [ -f "$D/Inbox/y.txt" ] || fail "two picked, one dragged onto Inbox: both moved ($(ls "$D" "$D/Inbox"))"
ok "two files picked, dragged by one of them: both moved"

echo outside >"$WORK/outside.txt"
run_in "$D" "drop 1 318 126 $WORK/outside.txt; wait 50"
[ -f "$D/Songs/outside.txt" ] && [ -f "$WORK/outside.txt" ] || fail "a file from another program dropped on Songs: copied there"
ok "a file from another program, dropped on a folder: copied into it"

# a theme (as Papirus is), chosen in GTK's settings: its icons, as they're
# shown unless you'd rather not (the folder's menu, its last line, Icons from
# the theme: off, and kept so)
THEME=$HOME/.local/share/icons/Fake/48x48
mkdir -p "$THEME/mimetypes" "$THEME/places"
printf '[Icon Theme]\nName=Fake\nDirectories=48x48/mimetypes,48x48/places\n' >"$HOME/.local/share/icons/Fake/index.theme"
printf '<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48"><rect width="48" height="48" fill="#f38ba8"/></svg>' >"$THEME/mimetypes/text-plain.svg"
printf '<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48"><rect width="48" height="48" fill="#a6e3a1"/></svg>' >"$THEME/places/folder.svg"
mkdir -p "$HOME/.config/gtk-3.0"
printf '[Settings]\ngtk-icon-theme-name=Fake\n' >"$HOME/.config/gtk-3.0/settings.ini"
run_in "$D" "wait 50; $(shot themed) right 1 500 500; key end; key enter; wait 50; $(shot own-icons)"
grep -q '^icons own$' "$HOME/.config/cabrider/settings" || fail "Icons from the theme: turned off, and kept in its settings"
ok "Icons from the theme: as they're shown, turned off in the folder's menu, and kept"

# files shown as they look: a PDF's first page, a picture, the start of a
# text file, made on a thread of their own and kept in the cache (pause:
# real time, for them to be made); and turned off in the folder's menu
T=$HOME/Looks
mkdir -p "$T"
cp "$HERE/sample.pdf" "$HERE/chord-chart.png" "$T/"
printf 'Salve!\nA few lines\nof text.\n' >"$T/notes.txt"
export XDG_CACHE_HOME=$WORK/cache
run_in "$T" "wait 100; pause 1500; wait 100; pause 300; wait 50; $(shot thumbnails)"
Made=$(ls "$XDG_CACHE_HOME/cabrider/thumbnails" 2>/dev/null | grep -c '\.png$' || true)
[ "$Made" = 3 ] || fail "thumbnails: three made, for the PDF, the picture and the text ($Made)"
run_in "$T" "right 1 500 500; key end; key up; key enter; wait 50"
grep -q '^thumbnails no$' "$HOME/.config/cabrider/settings" || fail "Files shown as they look: turned off in the folder's menu, and kept"
ok "files shown as they look: a PDF's first page, a picture, a text file's start; and turned off"

# a video's picture (where this Cabby has its videos library: FFmpeg's) and
# a sound's waveform, with a wide one for the preview card's player (Cabby's
# own test video, tests/colors.mkv; a second of a tone, tests/tone.wav)
V=$HOME/Media
mkdir -p "$V"
cp "$HERE/colors.mkv" "$HERE/tone.wav" "$V/"
export XDG_CACHE_HOME=$WORK/cache-media
# (turned off above: on again)
grep -v '^thumbnails ' "$HOME/.config/cabrider/settings" >"$WORK/settings" || true
mv "$WORK/settings" "$HOME/.config/cabrider/settings"
run_in "$V" "wait 100; pause 1500; wait 100; pause 300; wait 50; $(shot media-thumbnails)"
Wide=$(ls "$XDG_CACHE_HOME/cabrider/thumbnails" 2>/dev/null | grep -c -- '-wide\.png$' || true)
All=$(ls "$XDG_CACHE_HOME/cabrider/thumbnails" 2>/dev/null | grep -c '\.png$' || true)
[ "$Wide" = 1 ] || fail "a sound's waveform: its wide one made, for the preview card ($Wide)"
if cmp -s "$HERE/../src/frames.cby" "$HERE/../src/frames_videos.cby"; then
	[ "$All" = 3 ] || fail "thumbnails: a video's picture, and a sound's waveform and its wide one ($All)"
	ok "files shown as they look: a video's picture, and a sound's waveform"
else
	[ "$All" = 2 ] || fail "thumbnails: a sound's waveform and its wide one, the video left as its icon ($All)"
	ok "files shown as they look: a sound's waveform (videos as icons: no videos library in this Cabby)"
fi
export XDG_CACHE_HOME=$WORK/cache

# a box dragged out over the files: what it touches picked (a.txt and b.txt
# of four), and Delete takes them
B=$HOME/Box
mkdir -p "$B"
for F in a b c d; do echo "$F" >"$B/$F.txt"; done
run_in "$B" "press 1 200 400; drag 1 300 200; drag 1 400 100; $(shot box) release 1 400 100; key delete; wait 50"
[ -f "$TRASH/a.txt" ] && [ -f "$TRASH/b.txt" ] && [ -f "$B/c.txt" ] && [ -f "$B/d.txt" ] || fail "a box over a.txt and b.txt: both picked, and to the trash ($(ls "$B"))"
ok "a box dragged out over the files picks what it touches"

# the trash's own folder: Empty the trash, at its foot; asked once more,
# then all of it gone for good
mkdir -p "$TRASH"
echo x >"$TRASH/x.txt"
run_in "$TRASH" "press 1 850 639; wait 50; $(shot empty-sure) press 1 850 639; wait 50; $(shot emptied)"
[ -z "$(ls -A "$TRASH")" ] || fail "Empty the trash, Really: none left ($(ls "$TRASH"))"
run_in "$B" "wait 50"
ok "the trash emptied (asked once more)"

# Open with: the program that opens its kind (the first that says it opens
# text/plain, as none's chosen: Another Editor), Another program… for those
# that say they do, the one chosen kept for that kind, and Enter's
# (only these programs: not the ones installed here, which would be listed too)
export CABRIDER_USERS_APPS_ONLY=1
APPS=$HOME/.local/share/applications
mkdir -p "$APPS"
for Id in fakeviewer:Fake\ Viewer another:Another\ Editor; do
	Name=${Id#*:}
	Id=${Id%%:*}
	printf '#!/bin/sh\necho "%s $1" >>"%s/opened"\n' "$Id" "$WORK" >"$WORK/bin-$Id"
	chmod +x "$WORK/bin-$Id"
	printf '[Desktop Entry]\nType=Application\nName=%s\nExec=%s %%f\nMimeType=text/plain;\n' "$Name" "$WORK/bin-$Id" >"$APPS/$Id.desktop"
done
printf '[Desktop Entry]\nType=Application\nName=Drawing\nExec=true %%f\nMimeType=image/png;\n' >"$APPS/drawing.desktop"
run_in "$B" "right 1 155 126; wait 50; $(shot open-with) key down; key down; key enter; wait 50; $(shot other-programs) key down; key enter; pause 500;"
grep -q "fakeviewer $B/c.txt" "$WORK/opened" 2>/dev/null || fail "Another program…, Fake Viewer: c.txt opened with it ($(cat "$WORK/opened" 2>/dev/null))"
grep -q '^open text/plain fakeviewer.desktop$' "$HOME/.config/cabrider/settings" || fail "Fake Viewer kept for text/plain"
run_in "$B" "press 1 318 126; key enter; pause 500;"
grep -q "fakeviewer $B/d.txt" "$WORK/opened" || fail "Enter: d.txt opened with the program chosen for its kind ($(cat "$WORK/opened"))"
ok "Open with: the program for its kind first, Another program… lists those that say they open it, and the one chosen is kept"
unset CABRIDER_USERS_APPS_ONLY

# ---- on a phone (a pretend one): a tap opens, a long press begins picking
# and each tap then picks another; the bar's Copy, a folder tapped open,
# and Copy here. (Music, Pictures, notes.txt: Music held, notes.txt tapped)
PH=$WORK/phone-taps
mkdir -p "$PH/Music" "$PH/Pictures"
printf 'Scales\n' >"$PH/Music/scales.txt"
printf 'Notes\n' >"$PH/notes.txt"
CABRIDER_PHONE=1 CABRIDER_PHONE_ROOT=$PH CABRIDER_START=$PH CABRIDER_TELL=1 \
	CABBY_GUI_SCRIPT="wait 100; hold 1 137 130; wait 50; press 1 339 130; wait 50; $(shot phone-picked) press 1 110 810; wait 50; press 1 237 130; wait 50; $(shot phone-copying) press 1 140 800; pause 500; wait 100; $(shot phone-copied) close" \
	"$RIDER" >"$WORK/log" 2>&1 || fail "the window, on a phone"
grep -q "^here: $PH/Pictures" "$WORK/log" || fail "on a phone: a folder tapped, opened: $(cat "$WORK/log")"
[ -f "$PH/Pictures/notes.txt" ] && [ -f "$PH/Pictures/Music/scales.txt" ] || fail "on a phone: Music and notes.txt picked (a long press, a tap), copied into Pictures: $(ls -R "$PH")"
ok "on a phone: a long press picks, a tap picks another, Copy; a tap opens a folder; Copy here"

# on a phone, coming back up out of a folder: it's lit softly, not picked,
# so the next tap opens (Music opened, Back, then Pictures tapped: opened)
CABRIDER_PHONE=1 CABRIDER_PHONE_ROOT=$PH CABRIDER_START=$PH CABRIDER_TELL=1 \
	CABBY_GUI_SCRIPT="wait 100; press 1 137 130; wait 50; key escape; wait 50; $(shot phone-back) press 1 237 130; wait 50; close" \
	"$RIDER" >"$WORK/log" 2>&1 || fail "the window, on a phone, back"
grep -q "^here: $PH/Pictures" "$WORK/log" || fail "on a phone: back up out of Music, Pictures tapped: opened, not picked ($(cat "$WORK/log"))"
ok "on a phone: back up out of a folder, it's lit softly, and the next tap opens"

# on a phone, a file tapped: opened, and not left picked (no bar for what's
# picked), so the next tap opens too (notes.txt tapped, then Music: opened)
PT=$WORK/phone-tap-file
mkdir -p "$PT/Music" "$PT/Pictures"
printf 'Notes\n' >"$PT/notes.txt"
CABRIDER_PHONE=1 CABRIDER_PHONE_ROOT=$PT CABRIDER_START=$PT CABRIDER_TELL=1 CABBY_OPENER=true \
	CABBY_GUI_SCRIPT="wait 100; press 1 339 130; wait 50; $(shot phone-file-opened) press 1 137 130; wait 50; close" \
	"$RIDER" >"$WORK/log" 2>&1 || fail "the window, on a phone, a file tapped"
grep -q "^here: $PT/Music" "$WORK/log" || fail "on a phone: notes.txt tapped (opened), then Music tapped: opened, not picked ($(cat "$WORK/log"))"
ok "on a phone: a file tapped opens, and isn't left picked"

# on a phone, a photo shared to it from another app (Android's Share copies
# it into its cache, and gives it as an argument): held, Save here in
# Pictures puts it there
mkdir -p "$WORK/cache/opened"
echo photo >"$WORK/cache/opened/holiday.jpg"
CABRIDER_PHONE=1 CABRIDER_PHONE_ROOT=$PH CABRIDER_START=$PH/Pictures \
	CABBY_GUI_SCRIPT="wait 100; $(shot phone-shared) press 1 155 801; wait 100; $(shot phone-saved) close" \
	"$RIDER" "$WORK/cache/opened/holiday.jpg" >"$WORK/log" 2>&1 || fail "the window, on a phone, shared to"
[ -f "$PH/Pictures/holiday.jpg" ] || fail "on a phone: a photo shared to it, Save here: in Pictures ($(ls "$PH/Pictures"))"
[ ! -f "$WORK/cache/opened/holiday.jpg" ] || fail "on a phone: the shared photo moved, not left in the cache"
ok "on a phone: a photo shared to it, saved where it's told"

# ---- network drives reached directly (as on a phone: the shares library),
# on a share of Samba's own (if smbd is here, as root, and libsmb2):
# everything on it copied down to the phone's folder, then Music's copied
# up to it (Back, twice, to the share)
SMBD=$(command -v smbd || ls /usr/sbin/smbd 2>/dev/null || true)
printf 'use shares\nint main {\n\tprintln shares.can_use\n\treturn 0\n}\n' >"$WORK/can.cby"
if [ -n "$SMBD" ] && [ "$(id -u)" = 0 ] && [ "$(cabby "$WORK/can.cby" 2>/dev/null)" = true ]; then
	S=$WORK/smb
	PORT=$((20000 + $(od -An -N2 -tu2 /dev/urandom | tr -d ' ') % 20000))
	mkdir -p "$S/share/Albums" "$S/private" "$S/lock" "$S/state" "$S/cache" "$S/run" "$S/log"
	echo "hello from the nas" >"$S/share/hello.txt"
	# (a picture: its thumbnail made from a copy fetched over the network)
	printf 'iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAIAAABLbSncAAAAEklEQVR4nGP4z8CAFWEXHbQSACj/P8Fu7N9hAAAAAElFTkSuQmCC' | base64 -d >"$S/share/red.png"
	head -c 2500000 /dev/urandom >"$S/share/Albums/big.bin"
	cat >"$S/smb.conf" <<CONF
[global]
  smb ports = $PORT
  bind interfaces only = yes
  interfaces = lo
  pid directory = $S/run
  lock directory = $S/lock
  state directory = $S/state
  cache directory = $S/cache
  private dir = $S/private
  ncalrpc dir = $S/run/ncalrpc
  passdb backend = tdbsam:$S/private/passdb.tdb
  log file = $S/log/smbd.log
  map to guest = Bad User
  server min protocol = SMB2
  disable spoolss = yes
  load printers = no
[Music]
  path = $S/share
  read only = no
  guest ok = yes
  force user = root
CONF
	"$SMBD" -D -s "$S/smb.conf"
	sleep 1
	SHARE=smb://127.0.0.1:$PORT/Music
	PHONE=$WORK/phone
	mkdir -p "$PHONE/Music" "$PHONE/Pictures"
	printf 'Scales\n' >"$PHONE/Music/scales.txt"
	CABRIDER_PHONE=1 CABRIDER_PHONE_ROOT=$PHONE CABRIDER_TELL=1 CABRIDER_START=$SHARE \
		CABBY_GUI_SCRIPT="wait 100; pause 300; wait 50; $(shot drive) key ctrl+a; key ctrl+c; press 1 28 90; wait 50; key ctrl+v; pause 1500; wait 100; pause 500; wait 100; $(shot copied-down) press 1 28 136; wait 50; key ctrl+a; key ctrl+c; key alt+left; key alt+left; wait 50; key ctrl+v; pause 1500; wait 100; pause 500; wait 100; $(shot copied-up) close" \
		"$RIDER" >"$WORK/log" 2>&1 || fail "the window, on a network drive"
	kill "$(cat "$S"/run/smbd*.pid 2>/dev/null)" 2>/dev/null || true
	cmp -s "$PHONE/Albums/big.bin" "$S/share/Albums/big.bin" && [ "$(cat "$PHONE/hello.txt")" = "hello from the nas" ] \
		|| fail "a network drive's things copied down to the phone: $(ls -R "$PHONE" | head -20) $(cat "$WORK/log")"
	ok "a network drive reached directly (as on a phone): its things copied down, a folder and all"
	grep -q "^thumbnails: [0-9]* asked, [1-9]" "$WORK/log" || fail "a network drive's files: thumbnails made, fetched over the network ($(grep thumbnails "$WORK/log"))"
	ok "a network drive's files: thumbnails made from copies fetched over it"
	[ "$(cat "$S/share/scales.txt" 2>/dev/null)" = "Scales" ] || fail "the phone's Music copied up to the drive: $(ls "$S/share") $(cat "$WORK/log")"
	grep -q "^here: $SHARE$" "$WORK/log" || fail "back on the drive: $(cat "$WORK/log")"
	ok "and the phone's copied up to it"
else
	echo "skip network drives reached directly (no smbd, not root, or no libsmb2)"
fi

# ---- 3. with Cabpatch
# CabInstall (installer/): what it's handed, said, and Install pressed;
# on a computer there's no .apk to read, so CABINSTALL_FAKE says what it is
INSTALLER="$WORK/cabinstall"
cabby -c "$HERE/../installer/cabinstall.cby" -o "$INSTALLER" >/dev/null || fail "CabInstall built"
inst() { Out=$(CABBY_GUI_PHONE=390x844 CABINSTALL_TELL=1 CABINSTALL_FAKE="$1" CABBY_GUI_SCRIPT="wait 100; $2 wait 50; close" "$INSTALLER" /tmp/x.apk 2>&1); }
inst "CabRider	org.cabby.cabrider	1.4.0	10400				" "key enter;"
printf '%s' "$Out" | grep -q "app CabRider org.cabby.cabrider 1.4.0 new" || fail "CabInstall: a new app ($Out)"
printf '%s' "$Out" | grep -q "install org.cabby.cabrider" || fail "CabInstall: Enter installs it ($Out)"
inst "CabRider	org.cabby.cabrider	1.4.0	10400		1.3.0	10300	1" "press 1 195 697;"
printf '%s' "$Out" | grep -q "1.4.0 update" || fail "CabInstall: an update ($Out)"
printf '%s' "$Out" | grep -q "does install" || fail "CabInstall: Update pressed ($Out)"
inst "CabRider	org.cabby.cabrider	1.4.0	10400		1.3.0	10300	0" "key enter;"
printf '%s' "$Out" | grep -q "other signer" || fail "CabInstall: signed by someone else ($Out)"
printf '%s' "$Out" | grep -q "^install" && fail "CabInstall: one signed by someone else isn't installed ($Out)"
inst "CabRider	org.cabby.cabrider	1.2.0	10200		1.3.0	10300	1" "key enter;"
printf '%s' "$Out" | grep -q "1.2.0 older" || fail "CabInstall: an older one ($Out)"
printf '%s' "$Out" | grep -q "^install" && fail "CabInstall: an older one isn't installed ($Out)"
Out=$(CABBY_GUI_PHONE=390x844 CABINSTALL_TELL=1 CABBY_GUI_SCRIPT="wait 100; close" "$INSTALLER" 2>&1)
printf '%s' "$Out" | grep -q "app none" || fail "CabInstall: nothing handed to it ($Out)"
ok "CabInstall: a new app, an update, one signed by someone else, an older one, and none"

if ! command -v cabpatch >/dev/null; then
	echo "(no cabpatch: not run in it)"
	echo "all passed"
	exit 0
fi
XDG_RUNTIME_DIR=$WORK/run
mkdir -p "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR"
export XDG_RUNTIME_DIR XDG_CONFIG_HOME=$WORK/config
export WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_HEADLESS_OUTPUTS=1 WLR_LIBINPUT_NO_DEVICES=1
export LIBGL_ALWAYS_SOFTWARE=1 SDL_VIDEO_DRIVER=wayland CABPATCH_LOG=-
# (none of the desktop's helpers: the files here are local, and gio, with
# a runtime folder of its own, would start gvfs and wait for it)
export GIO_USE_VFS=local GTK_USE_PORTAL=0 GDK_DEBUG=no-portals
# (a D-Bus session of its own, not this desktop's)
if command -v dbus-daemon >/dev/null; then
	Said=$(dbus-daemon --session --fork --print-address=1 --print-pid=1)
	DBUS_SESSION_BUS_ADDRESS=$(echo "$Said" | sed -n 1p)
	BUS=$(echo "$Said" | sed -n 2p)
	export DBUS_SESSION_BUS_ADDRESS
fi
# (what a first config.cby starts, that may be installed here, does
# nothing: the test sees only CabRider, on any computer)
mkdir -p "$WORK/bin"
for Program in cabbar cabemu swayidle swaybg; do
	printf '#!/bin/sh\nexit 0\n' >"$WORK/bin/$Program"
	chmod +x "$WORK/bin/$Program"
done
export PATH=$WORK/bin:$PATH
unset WAYLAND_DISPLAY DISPLAY CABPATCH_SOCKET CABBY_GUI_SCRIPT
msg() { cabpatch msg "$@"; }
# (CabRider stopped, where it is: gdb, if it's under it, says where)
stop_rider() {
	pkill -INT -f "^$RIDER" 2>/dev/null || true
	sleep 3
}
wait_until() {
	what=$1
	shift
	n=0
	until msg "$what" 2>/dev/null | grep -q "$@"; do
		[ "$n" -lt 200 ] || stop_rider
		[ "$n" -lt 200 ] || fail "waited for '$*' in $what: $(msg "$what" 2>/dev/null) (CabRider running: $(pgrep -f "$RIDER" >/dev/null && echo yes || echo no))"
		sleep 0.1
		n=$((n + 1))
	done
}
cabpatch >"$WORK/log" 2>&1 &
PID=$!
export WAYLAND_DISPLAY=wayland-0
wait_until workspaces .
msg rule cabrider borderless >/dev/null
# (what it says kept, to show if its window doesn't come: what it asks of
# Cabpatch, and SDL's own account; and, under gdb if it's here, where it
# was when it's stopped)
cat >"$WORK/bin/rider" <<RIDER
#!/bin/sh
export WAYLAND_DEBUG=client SDL_LOGGING='*=debug'
if command -v gdb >/dev/null; then
	exec gdb -q -batch -iex 'set debuginfod enabled off' -ex run -ex 'thread apply all bt' --args "$RIDER" "\$@" >"$WORK/rider.log" 2>&1
fi
exec "$RIDER" "\$@" >"$WORK/rider.log" 2>&1
RIDER
chmod +x "$WORK/bin/rider"
msg spawn "$WORK/bin/rider" "$L" >/dev/null
wait_until windows '^cabrider 1 .* borderless'
ok "in Cabpatch: tiled, with no border ($(msg windows | grep '^cabrider'))"
sleep 1
pgrep -f "$RIDER" >/dev/null || fail "CabRider carries on"
ok "and carrying on"
echo "all passed"
