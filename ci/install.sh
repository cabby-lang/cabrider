#!/bin/sh
# What CabRider's tests need, on Arch: Cabby's build (with SDL 3 for gui),
# Cabpatch's (wlroots), a font, Mesa's software OpenGL, and Poppler (PDF
# thumbnails).
set -eu
pacman -Syu --noconfirm --needed base-devel clang llvm git libffi pkgconf sdl3 \
	wlroots0.20 wayland wayland-protocols libxkbcommon ttf-dejavu mesa procps-ng poppler-glib
# (network drives reached directly: Samba to share one, for the tests, and
# libsmb2, Arch's if it has it, else built, as a phone's is)
pacman -S --noconfirm --needed samba cmake
if ! pacman -S --noconfirm --needed libsmb2; then
	git -c advice.detachedHead=false clone -q --depth 1 --branch v6.0.0 https://github.com/sahlberg/libsmb2.git /tmp/libsmb2
	cmake -S /tmp/libsmb2 -B /tmp/libsmb2/build -DBUILD_SHARED_LIBS=ON -DENABLE_LIBKRB5=OFF -DENABLE_EXAMPLES=OFF >/dev/null
	cmake --build /tmp/libsmb2/build -j"$(nproc)" >/dev/null
	[ -n "${GITHUB_ENV:-}" ] && echo "CABBY_LIBSMB2=$(ls /tmp/libsmb2/build/lib/libsmb2.so | head -1)" >> "$GITHUB_ENV"
fi
