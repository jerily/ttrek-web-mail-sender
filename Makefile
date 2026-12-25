PREFIX ?= /usr/local
TCLSH ?= tclsh9.1
PACKAGE_DIR = $(DESTDIR)$(PREFIX)/lib/ttrek-web-mail-sender0.2.0

.PHONY: install
install:
	install -d "$(PACKAGE_DIR)"
	cp -R i18n pkgIndex.tcl LICENSE README.md app.json library docs "$(PACKAGE_DIR)/"

.PHONY: test
test:
	$(TCLSH) tests/mail.test
