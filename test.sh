#!/bin/sh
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


# Check that every linter accepts valid files and rejects broken ones.

set -e

tools_dir=$(cd "$(dirname "$0")" && pwd)
work_dir=$(mktemp -d)
trap 'rm -rf "${work_dir}"' EXIT

make --silent -C "${tools_dir}" install DESTDIR="${work_dir}/root"
mk_file="${work_dir}/root/usr/local/share/openmediavault-build-tools/openmediavault.mk"

# check <target> <file> <valid content> <broken content>
check() {
	pkg_dir="${work_dir}/pkg"
	log_file="${work_dir}/log"
	rm -rf "${pkg_dir}"
	mkdir -p "${pkg_dir}/$(dirname "$2")"
	printf 'module test\n\ngo 1.23\n' > "${pkg_dir}/go.mod"
	printf "$3" > "${pkg_dir}/$2"
	if ! make -C "${pkg_dir}" -f "${mk_file}" "$1" > "${log_file}" 2>&1; then
		cat "${log_file}"
		echo "FAILED: $1 rejects a valid file"
		exit 1
	fi
	printf "$4" > "${pkg_dir}/$2"
	if make -C "${pkg_dir}" -f "${mk_file}" "$1" > "${log_file}" 2>&1; then
		cat "${log_file}"
		echo "FAILED: $1 accepts a broken file"
		exit 1
	fi
	# The linter must complain about the file, not fail for another reason.
	if ! grep -q "$(basename "$2")" "${log_file}"; then
		cat "${log_file}"
		echo "FAILED: $1 does not report the broken file"
		exit 1
	fi
	echo "OK: $1"
}

po_file=usr/share/openmediavault/locale/de_DE/test.po
po_header='msgid ""\nmsgstr "Content-Type: text/plain; charset=UTF-8\\n"\n\n'

check omv_lint_i18n "${po_file}" \
	"${po_header}"'msgid "a {{ x }}"\nmsgstr "b {{ x }}"\n' \
	"${po_header}"'msgid "a {{ x }}"\nmsgstr "b {{ y }}"\n'
check omv_lint_i18n "${po_file}" \
	"${po_header}"'msgid "a"\nmsgstr "b"\n' \
	"${po_header}"'msgid "a"\nmsgstr "b\n'
check omv_lint_salt srv/salt/test.sls \
	'{%% if a %%}\n{%% endif %%}\n' \
	'{%% if a %%}\n'
check omv_lint_pep8 usr/bin/test.py 'a = 1\n' 'a=1\n'
check omv_lint_php usr/share/openmediavault/test.inc \
	'<?php\n\n$a = 1;\n' \
	'<?php\n\n$a=1;\n'
check omv_lint_go main.go \
	'package main\n\nfunc main() {\n}\n' \
	'package main\n\nfunc main() {\n  return\n}\n'
check omv_lint_go main.go \
	'package main\n\nfunc main() {\n}\n' \
	'package main\n\nfunc main() {\n\tx := 1\n\tx = x\n}\n'
