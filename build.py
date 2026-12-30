#!/usr/bin/env python3
"""Builds the mod zip and the download package in dist/."""
import os
import re
import zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
MOD = os.path.join(HERE, "mod", "FS25_LinuxFFB")
DIST = os.path.join(HERE, "dist")
os.makedirs(DIST, exist_ok=True)

mod_zip = os.path.join(DIST, "FS25_LinuxFFB.zip")
with zipfile.ZipFile(mod_zip, "w", zipfile.ZIP_DEFLATED) as z:
    for folder, _, names in sorted(os.walk(MOD)):
        for name in sorted(names):
            path = os.path.join(folder, name)
            z.write(path, os.path.relpath(path, MOD))
    z.write(os.path.join(HERE, "LICENSE"), "LICENSE.txt")
    z.write(os.path.join(HERE, "LICENSE_FS22_WheelFFB.txt"), "LICENSE_FS22_WheelFFB.txt")

with open(os.path.join(MOD, "modDesc.xml"), encoding="utf-8") as f:
    version = re.search(r"<version>(\d+\.\d+\.\d+)", f.read())[1]
name = f"fs25-linux-ffb-{version}"
package = os.path.join(DIST, name + ".zip")
with zipfile.ZipFile(package, "w", zipfile.ZIP_DEFLATED) as z:
    z.write(mod_zip, f"{name}/FS25_LinuxFFB.zip")
    for path in ("ls25-ffb", "README.md", "README.de.md", "docs/menu-de.png", "LICENSE", "LICENSE_FS22_WheelFFB.txt"):
        z.write(os.path.join(HERE, path), f"{name}/{path}")
print(package)
