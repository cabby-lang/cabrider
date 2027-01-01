# CabRider: a file browser for Cabpatch, in Cabby.
#
#   make            cabrider, compiled
#   make check      type- and ownership-check it, and its style
#   make test       its tests (tests/run.sh): its parts, its window run by a
#                   script with no screen, and, if cabpatch is here, in Cabpatch
#   make install    into $(PREFIX)/bin, with a .desktop file
#   make uninstall  takes them out again
#   make apk        cabrider.apk, an Android app: the phone's files, and
#                   network drives reached directly (Cabby's android/README.md
#                   says what that needs)
#   make installer-apk  cabinstall.apk, CabInstall: installs an .apk tapped
#                   in CabRider (which may not itself: Play Protect blocks it)
#
# Needs Cabby 1.139.0 or newer (files on the clipboard, for Copy into another window; sound.levels and videos' picture_fitted, and videos on a phone, for sounds' and videos' thumbnails; a network photo's thumbnail from its EXIF; a network drive's photos to a viewer on demand; an .apk handed to CabInstall, and --app-installer for it; look.text_box, for its boxes; use pdfs and gui.forget_picture, for thumbnails; its settings, as Cabsettings shows them; the look; see-through windows, double clicks, the wheel; on_hold, a long press, from the pull request that adds it). PDF thumbnails need Poppler (libpoppler-glib8t64 on Debian, poppler-glib on Arch).

CABBY   ?= cabby
PREFIX  ?= /usr/local
SOURCES := $(filter-out src/frames.cby,$(wildcard src/*.cby))

# Videos' thumbnails need Cabby's videos library, built only where FFmpeg's
# libraries were found: src/frames.cby is made frames_videos.cby where this
# Cabby has it, else frames_none.cby (videos keep their icons). A phone's
# always has it (Android's own reader).
HAS_VIDEOS := $(shell printf 'use videos\n\nint main {\n\treturn 0\n}\n' > .videos-probe.cby; $(CABBY) --check .videos-probe.cby >/dev/null 2>&1 && echo yes; rm -f .videos-probe.cby)
FRAMES := src/frames_$(if $(HAS_VIDEOS),videos,none).cby
# (made the one wanted, only if it isn't already: so it isn't built again for
# nothing. Where cabby can't be run, as under sudo with a cabby root's PATH
# doesn't have, it can't be asked: the one there's left as it is)
HAS_CABBY := $(shell command -v $(CABBY) 2>/dev/null)
frames = @if [ -n "$(HAS_CABBY)" ] || [ ! -f src/frames.cby ]; then cmp -s $(1) src/frames.cby || cp $(1) src/frames.cby; fi

all: cabrider

# (looked at each time: what this Cabby can do may have changed)
src/frames.cby: FORCE
	$(call frames,$(FRAMES))
FORCE:
.PHONY: FORCE

cabrider: $(SOURCES) src/frames.cby
	$(CABBY) -c src/cabrider.cby -o $@

apk: $(SOURCES)
	$(call frames,src/frames_videos.cby)
	$(CABBY) -c src/cabrider.cby --android --app-name CabRider --app-id org.cabby.cabrider --app-all-files --app-shared "*/*" -o cabrider.apk

# CabInstall: may install an .apk, and nothing else (no network, no files
# but the one it's handed); its icon, installer/cabinstall.png, beside it
installer-apk: installer/cabinstall.cby installer/cabinstall.png
	$(CABBY) -c installer/cabinstall.cby --android --app-name CabInstall --app-id org.cabby.cabinstall --app-installer -o cabinstall.apk

check:
	$(call frames,$(FRAMES))
	$(CABBY) --check src/cabrider.cby
	$(CABBY) --style src/cabrider.cby
	$(CABBY) --check tests/parts.cby
	$(CABBY) --check installer/cabinstall.cby
	$(CABBY) --style installer/cabinstall.cby

test: cabrider
	tests/run.sh ./cabrider

# CabRider as a Mac app (CabRider.app: its icon in Launchpad, the Dock and
# Spotlight), made by Cabby's cabby-mac-app; make install on a Mac puts it
# in /Applications (APPLICATIONS=~/Applications: your own alone)
APPLICATIONS ?= /Applications
# (beside the cabby it's built with, if that's Cabby's own folder; else installed)
CABBY_MAC_APP ?= $(if $(wildcard $(dir $(CABBY))tools/cabby-mac-app),$(dir $(CABBY))tools/cabby-mac-app,cabby-mac-app)
CabRider.app: cabrider data/cabrider.svg
	$(CABBY_MAC_APP) CabRider ./cabrider data/cabrider.svg --files "To open and save your files there."

# (cabrider built first if it isn't there; one that is, as make left it, is
# installed as it is, never built again by sudo make install)
install: | cabrider
	mkdir -p $(dir $(DESTDIR)$(PREFIX)/bin/cabrider)
	install -m755 cabrider $(DESTDIR)$(PREFIX)/bin/cabrider
	mkdir -p $(dir $(DESTDIR)$(PREFIX)/share/applications/cabrider.desktop)
	install -m644 cabrider.desktop $(DESTDIR)$(PREFIX)/share/applications/cabrider.desktop
	mkdir -p $(dir $(DESTDIR)$(PREFIX)/share/cabby/settings/cabrider.settings)
	install -m644 data/cabrider.settings $(DESTDIR)$(PREFIX)/share/cabby/settings/cabrider.settings
ifeq ($(shell uname -s),Darwin)
	@# (on a Mac: CabRider.app in Applications, opened from Launchpad and the Dock)
	@# (with a Cabby that has cabby-mac-app, 1.114 or newer: else said, and left)
	@if command -v $(CABBY_MAC_APP) > /dev/null 2>&1; then \
		$(MAKE) CabRider.app && mkdir -p $(DESTDIR)$(APPLICATIONS) && rm -rf $(DESTDIR)$(APPLICATIONS)/CabRider.app && \
		cp -R CabRider.app $(DESTDIR)$(APPLICATIONS)/CabRider.app && \
		echo "CabRider is in $(APPLICATIONS): open it from Launchpad or Spotlight (and keep it in the Dock)"; \
	else echo "No CabRider.app: this Cabby hasn't cabby-mac-app (it's in 1.114 and newer)"; fi
endif

uninstall:
	rm -rf $(DESTDIR)$(APPLICATIONS)/CabRider.app
	rm -f $(DESTDIR)$(PREFIX)/bin/cabrider $(DESTDIR)$(PREFIX)/share/applications/cabrider.desktop $(DESTDIR)$(PREFIX)/share/cabby/settings/cabrider.settings

clean:
	rm -f cabrider
	rm -rf CabRider.app

.PHONY: all apk check test install uninstall clean

# A newer Cabby: the programs built again with it. Each carries Cabby's
# runtime inside it, so a fix in Cabby (a library's, the gui's) reaches a
# program only when it's built again, not when only Cabby is.
CABBY_BUILT := $(firstword $(shell command -v $(CABBY) 2>/dev/null))
cabrider apk installer-apk: $(CABBY_BUILT)
