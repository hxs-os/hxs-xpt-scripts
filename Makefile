
.POSIX:

SHELL = /bin/sh

INSTALL = install
INSTALL_PROGRAM = $(INSTALL) -m 755
INSTALL_DATA = $(INSTALL) -m 644

DESTDIR =
PREFIX = /usr/local
BINDIR = $(PREFIX)/bin
DATAROOTDIR = $(PREFIX)/share
LICENSESDIR = $(DATAROOTDIR)/licenses/hxs-xpt-scripts
DOCDIR = $(DATAROOTDIR)/doc/hxs-xpt-scripts
MANDIR = $(DATAROOTDIR)/man/man1

all:
	@echo "run 'make install' to install hxs-xpt-scripts"

install:
	$(INSTALL) -d $(DESTDIR)$(BINDIR) $(DESTDIR)$(MANDIR) \
	    $(DESTDIR)$(LICENSESDIR) $(DESTDIR)$(DOCDIR)
	$(INSTALL_PROGRAM) src/mkchroot.sh $(DESTDIR)$(BINDIR)/mkchroot
	$(INSTALL_DATA) README.md CHANGELOG.md $(DESTDIR)$(DOCDIR)
	$(INSTALL_DATA) LICENSE $(DESTDIR)$(LICENSESDIR)

uninstall:
	rm -f $(DESTDIR)$(BINDIR)/mkchroot
	rm -f $(DESTDIR)$(LICENSESDIR)/LICENSE
	rm -f $(DESTDIR)$(DOCDIR)/README.md
	rm -f $(DESTDIR)$(DOCDIR)/CHANGELOG.md

dist:
	$(SHELL) scripts/mkdist.sh

.PHONY: all install uninstall dist
