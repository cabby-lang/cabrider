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
"$HERE/fake_home.sh" "$HOME"
L=$HOME/Music/Lessons
TRASH=$HOME/.local/share/Trash/files

# ---- 1. its parts
cabby "$HERE/parts.cby" "$HOME" || fail "its parts"

# ---- 2. its window, by a script
# (1000 by 700: four columns of tiles, 163 apart, 112 down, the first's
# middle at 155, 126; things found 58 apart, the first's middle at 96)
shot() { [ -n "$SHOTS" ] && echo "shot $SHOTS/$1.png;" || true; }
run() { CABBY_GUI_SCRIPT="wait 100; $1 close" "$RIDER" "$L" >"$WORK/log" 2>&1 || fail "the window: $1"; }

run "$(shot lessons) press 1 644 238; $(shot picked) key delete; wait 50; $(shot deleted)"
[ -f "$TRASH/warmups.txt" ] && [ ! -f "$L/warmups.txt" ] || fail "Delete: to the trash"
ok "a file picked, and Delete: to the trash"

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

# ---- 3. with Cabpatch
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
