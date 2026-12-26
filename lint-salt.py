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
import sys
import jinja2

env = jinja2.Environment(extensions=["jinja2.ext.do"])
has_errors = False

files = sorted(
    glob.glob("**/*.sls", recursive=True) +
    glob.glob("**/*.j2", recursive=True)
)
print(f"Checking {len(files)} Salt SLS and Jinja2 template files...")

for filepath in files:
    try:
        with open(filepath, "r", encoding="utf-8") as f:
            content = f.read()
        env.parse(content)
    except jinja2.TemplateSyntaxError as e:
        print(f"Syntax error in {filepath}:{e.lineno}")
        print(f"  {e.message}\n")
        has_errors = True
    except Exception as e:
        print(f"Error reading {filepath}: {e}\n")
        has_errors = True

if has_errors:
    sys.exit(1)
print("All SLS and J2 files passed Jinja2 syntax check.")
