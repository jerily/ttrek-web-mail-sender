PREFIX ?= /usr/local
TCLSH ?= tclsh9.1
PACKAGE_DIR = $(DESTDIR)$(PREFIX)/lib/ttrek-web-mail-sender0.1.0

.PHONY: install
install:
	install -d "$(PACKAGE_DIR)"
	cp -R pkgIndex.tcl README.md mail.tcl app.json library docs "$(PACKAGE_DIR)/"

.PHONY: test
test:
	$(TCLSH) tests/mail.test
