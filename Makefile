
.POSIX:

SHELL = /bin/sh

INSTALL = install
INSTALL_PROGRAM = $(INSTALL) -m 755
INSTALL_DATA = $(INSTALL) -m 644

DESTDIR =
PREFIX = /usr/local
SBINDIR = $(PREFIX)/sbin
BINDIR = $(PREFIX)/bin
DATAROOTDIR = $(PREFIX)/share
LICENSESDIR = $(DATAROOTDIR)/licenses/hxs-xpt-scripts
DOCDIR = $(DATAROOTDIR)/doc/hxs-xpt-scripts
MANDIR = $(DATAROOTDIR)/man
MAN1DIR = $(MANDIR)/man1
MAN8DIR = $(MANDIR)/man8

all:
	@echo "run 'make install' to install hxs-xpt-scripts"

install:
	$(INSTALL) -d $(DESTDIR)$(SBINDIR) $(DESTDIR)$(MAN1DIR) \
	    $(DESTDIR)$(LICENSESDIR) $(DESTDIR)$(DOCDIR) $(DESTDIR)$(BINDIR) \
		$(DESTDIR)$(MAN8DIR)

	$(INSTALL_PROGRAM) src/xpt-mkchroot.sh $(DESTDIR)$(SBINDIR)/xpt-mkchroot
	$(INSTALL_PROGRAM) src/xpt-buildpackage.sh $(DESTDIR)$(SBINDIR)/xpt-buildpackage

	$(INSTALL_PROGRAM) src/xpt-mkset.sh $(DESTDIR)$(BINDIR)/xpt-mkset
	$(INSTALL_PROGRAM) src/xpt-mkindex.py $(DESTDIR)$(BINDIR)/xpt-mkindex

	$(INSTALL_DATA) doc/man/xpt-buildpackage.8 doc/man/xpt-mkchroot.8 \
		$(DESTDIR)$(MAN8DIR)

	$(INSTALL_DATA) doc/man/xpt-mkindex.1 doc/man/xpt-mkset.1 $(DESTDIR)$(MAN1DIR)

	$(INSTALL_DATA) README.md CHANGELOG.md $(DESTDIR)$(DOCDIR)
	$(INSTALL_DATA) LICENSE $(DESTDIR)$(LICENSESDIR)

uninstall:
	rm -f $(DESTDIR)$(SBINDIR)/xpt-mkchroot
	rm -f $(DESTDIR)$(SBINDIR)/xpt-buildpackage

	rm -f $(DESTDIR)$(BINDIR)/xpt-mkindex
	rm -f $(DESTDIR)$(BINDIR)/xpt-mkset

	rm -f $(DESTDIR)$(MAN8DIR)/xpt-mkchroot.8
	rm -f $(DESTDIR)$(MAN8DIR)/xpt-buildpackage.8

	rm -f $(DESTDIR)$(MAN1DIR)/xpt-mkindex.1
	rm -f $(DESTDIR)$(MAN1DIR)/xpt-mkset.1

	rm -f $(DESTDIR)$(LICENSESDIR)/LICENSE
	rm -f $(DESTDIR)$(DOCDIR)/README.md
	rm -f $(DESTDIR)$(DOCDIR)/CHANGELOG.md

dist:
	$(SHELL) scripts/mkdist.sh

.PHONY: all install uninstall dist
