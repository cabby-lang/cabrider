#!/bin/sh
# What CabRider's tests need, on Arch: Cabby's build (with SDL 3 for gui),
# Cabpatch's (wlroots), a font, Mesa's software OpenGL, and Poppler (PDF
# thumbnails).
set -eu
pacman -Syu --noconfirm --needed base-devel clang llvm git libffi pkgconf sdl3 \
	wlroots0.20 wayland wayland-protocols libxkbcommon ttf-dejavu mesa procps-ng poppler-glib
