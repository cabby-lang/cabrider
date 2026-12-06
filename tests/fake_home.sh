#!/bin/sh
# A home folder to show, as the mockup's: Music/Lessons and the rest.
#   tests/fake_home.sh DIR
set -eu
H=$1
L=$H/Music/Lessons
mkdir -p "$H/Documents/Teaching/2026 term 1/lesson-12" "$H/Documents/Reading" "$H/Pictures" "$H/Downloads" \
	"$L/2026 term 1" "$L/Backing tracks" "$L/Scales" "$H/.hidden-folder"
here=$(dirname "$0")
cp "$here/chord-chart.png" "$L/chord-chart.png"
# a second of silence, as a WAV file
printf 'RIFF\044\254\000\000WAVEfmt \020\000\000\000\001\000\001\000\104\254\000\000\210\130\001\000\002\000\020\000data\000\254\000\000' >"$L/lesson-11-take-1.wav"
head -c 44032 /dev/zero >>"$L/lesson-11-take-1.wav"
cp "$L/lesson-11-take-1.wav" "$L/lesson-12-take-3.wav"
printf '%%PDF-1.4\n' >"$L/lesson-12-notes.pdf"
printf 'Warm-ups\n\n1. Chromatic, 1-2-3-4, up to the 12th fret\n2. Spider walk\n3. C major, open position\n' >"$L/warmups.txt"
printf 'x' >"$H/Documents/Reading/less-is-more-2012.pdf"
cp "$L/lesson-11-take-1.wav" "$L/Scales/lesson-1-scales-2.wav"
printf 'MThd' >"$L/Backing tracks/blessed-12-bar.mid"
