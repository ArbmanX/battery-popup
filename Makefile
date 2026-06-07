# battery-popup — install/uninstall (supports DESTDIR for packaging)
PREFIX      ?= /usr
BINDIR      ?= $(PREFIX)/bin
USERUNITDIR ?= $(PREFIX)/lib/systemd/user
DOCDIR      ?= $(PREFIX)/share/doc/battery-popup

.PHONY: install uninstall

install:
	install -Dm755 bin/battery-popup $(DESTDIR)$(BINDIR)/battery-popup
	install -d $(DESTDIR)$(USERUNITDIR)
	sed 's|@BINDIR@|$(BINDIR)|g' systemd/battery-popup.service.in \
		> $(DESTDIR)$(USERUNITDIR)/battery-popup.service
	chmod 644 $(DESTDIR)$(USERUNITDIR)/battery-popup.service
	install -Dm644 systemd/battery-popup.timer $(DESTDIR)$(USERUNITDIR)/battery-popup.timer
	install -Dm644 README.md $(DESTDIR)$(DOCDIR)/README.md
	install -Dm644 LICENSE   $(DESTDIR)$(DOCDIR)/copyright

uninstall:
	rm -f $(DESTDIR)$(BINDIR)/battery-popup
	rm -f $(DESTDIR)$(USERUNITDIR)/battery-popup.service
	rm -f $(DESTDIR)$(USERUNITDIR)/battery-popup.timer
