# CabRider: a file browser for Cabpatch, in Cabby.
#
#   make            cabrider, compiled
#   make check      type- and ownership-check it, and its style
#   make test       its tests (tests/run.sh): its parts, its window run by a
#                   script with no screen, and, if cabpatch is here, in Cabpatch
#   make install    into $(PREFIX)/bin, with a .desktop file
#   make uninstall  takes them out again
#
# Needs Cabby 1.93.0 or newer (the look; see-through windows, double clicks, the wheel).

CABBY   ?= cabby
PREFIX  ?= /usr/local
SOURCES := $(wildcard src/*.cby)

all: cabrider

cabrider: $(SOURCES)
	$(CABBY) -c src/cabrider.cby -o $@

check:
	$(CABBY) --check src/cabrider.cby
	$(CABBY) --style src/cabrider.cby
	$(CABBY) --check tests/parts.cby

test: cabrider
	tests/run.sh ./cabrider

install: cabrider
	install -Dm755 cabrider $(DESTDIR)$(PREFIX)/bin/cabrider
	install -Dm644 cabrider.desktop $(DESTDIR)$(PREFIX)/share/applications/cabrider.desktop

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/cabrider $(DESTDIR)$(PREFIX)/share/applications/cabrider.desktop

clean:
	rm -f cabrider

.PHONY: all check test install uninstall clean
