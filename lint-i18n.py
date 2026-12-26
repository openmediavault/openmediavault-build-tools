#!/usr/bin/env python3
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

import glob
import os
import re
import sys
import polib

placeholder_re = re.compile(r'\{\{(.*?)\}\}')
has_errors = False


def extract_placeholders(text):
    # Trim only surrounding whitespace; preserve expression contents,
    # including whitespace inside string literals.
    tags = []
    for match in placeholder_re.findall(text):
        normalized = match.strip()
        tags.append(normalized)
    return sorted(tags)


po_files = sorted(glob.glob("**/locale/**/*.po", recursive=True))
print(f"Checking {len(po_files)} PO files...")

for po_file in po_files:
    po = polib.pofile(po_file)
    for entry in po:
        if entry.obsolete or not entry.msgstr:
            continue

        msgid_placeholders = extract_placeholders(entry.msgid)
        msgstr_placeholders = extract_placeholders(entry.msgstr)

        if msgid_placeholders != msgstr_placeholders:
            print(f"Error in {po_file}:{entry.linenum}")
            print(f"  msgid : {entry.msgid}")
            print(f"  msgstr: {entry.msgstr}")
            print(f"  Expected: {msgid_placeholders}")
            print(f"  Found   : {msgstr_placeholders}\n")
            has_errors = True

if has_errors:
    sys.exit(1)
print("All PO files passed placeholder integrity check.")
