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
#
# Needs Cabby 1.111.0 or newer (use pdfs and gui.forget_picture, for thumbnails; its settings, as Cabsettings shows them; the look; see-through windows, double clicks, the wheel; on_hold, a long press, from the pull request that adds it). PDF thumbnails need Poppler (libpoppler-glib8t64 on Debian, poppler-glib on Arch).

CABBY   ?= cabby
PREFIX  ?= /usr/local
SOURCES := $(wildcard src/*.cby)

all: cabrider

cabrider: $(SOURCES)
	$(CABBY) -c src/cabrider.cby -o $@

apk: $(SOURCES)
	$(CABBY) -c src/cabrider.cby --android --app-name CabRider --app-id org.cabby.cabrider --app-all-files -o cabrider.apk

check:
	$(CABBY) --check src/cabrider.cby
	$(CABBY) --style src/cabrider.cby
	$(CABBY) --check tests/parts.cby

test: cabrider
	tests/run.sh ./cabrider

install: cabrider
	install -Dm755 cabrider $(DESTDIR)$(PREFIX)/bin/cabrider
	install -Dm644 cabrider.desktop $(DESTDIR)$(PREFIX)/share/applications/cabrider.desktop
	install -Dm644 data/cabrider.settings $(DESTDIR)$(PREFIX)/share/cabby/settings/cabrider.settings

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/cabrider $(DESTDIR)$(PREFIX)/share/applications/cabrider.desktop $(DESTDIR)$(PREFIX)/share/cabby/settings/cabrider.settings

clean:
	rm -f cabrider

.PHONY: all apk check test install uninstall clean
