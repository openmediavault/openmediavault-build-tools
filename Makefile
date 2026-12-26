# -*- mode: makefile; coding: utf-8 -*-
#
# This file is part of OpenMediaVault.
#
# @license   https://www.gnu.org/licenses/gpl.html GPL Version 3
# @author    Volker Theile <volker.theile@openmediavault.org>
# @copyright Copyright (c) 2009-2026 Volker Theile
#
# OpenMediaVault is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# any later version.
#
# OpenMediaVault is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with OpenMediaVault. If not, see <https://www.gnu.org/licenses/>.


# The path is hard-coded in the debian/rules files of the packages.
INSTALL_DIR := $(DESTDIR)/usr/local/share/openmediavault-build-tools

all:

install:
	install -d -m 0755 $(INSTALL_DIR)
	install -m 0644 openmediavault.mk php-cs-fixer.dist.php pylintrc \
		lint-i18n.py lint-salt.py $(INSTALL_DIR)

uninstall:
	rm -rf $(INSTALL_DIR)

install_deps:
	sudo apt-get update
	sudo apt-get install -y debhelper dpkg-dev fakeroot gettext golang-go npm \
		php-cli php-mbstring php-xml python3-jinja2 python3-pip python3-polib wget
	pip3 install --upgrade --break-system-packages autopep8 isort pylint

test:
	./test.sh

.PHONY: all install uninstall install_deps test
