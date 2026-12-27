"""Build one Spotlight launcher per app name. See default.nix.

usage: make-trampolines.py <installed Applications dir> <dir the launchers open from> <out dir> <json list of names>
"""

import json
import plistlib
import shutil
import sys
from pathlib import Path

installed = Path(sys.argv[1])
open_from = sys.argv[2]
out = Path(sys.argv[3])
names = json.loads(sys.argv[4])

for name in names:
    real = installed / f"{name}.app"
    if not real.exists():
        have = ", ".join(sorted(p.stem for p in installed.glob("*.app")))
        sys.exit(f'trampolines: no app named "{name}" in home.packages (found: {have})')
    info = plistlib.loads((real / "Contents/Info.plist").read_bytes())

    contents = out / f"{name}.app" / "Contents"
    (contents / "MacOS").mkdir(parents=True)
    (contents / "Resources").mkdir()

    launcher = contents / "MacOS/trampoline"
    launcher.write_text(f'#!/bin/sh\nexec /usr/bin/open "{open_from}/{name}.app"\n')
    launcher.chmod(0o755)

    plist = {
        "CFBundleName": name,
        "CFBundleDisplayName": name,
        "CFBundleExecutable": "trampoline",
        # Its own id, so macOS never mistakes the launcher for the real app
        # when choosing what opens a file or a link.
        "CFBundleIdentifier": "nix.trampoline." + "".join(c if c.isalnum() else "-" for c in name).lower(),
        "CFBundlePackageType": "APPL",
        "CFBundleShortVersionString": info.get("CFBundleShortVersionString", "0"),
        # The launcher exits at once; without this its icon flashes in the Dock.
        "LSUIElement": True,
    }
    icon = info.get("CFBundleIconFile")
    if icon:
        if not icon.endswith(".icns"):
            icon += ".icns"
        shutil.copyfile(real / "Contents/Resources" / icon, contents / "Resources/icon.icns")
        plist["CFBundleIconFile"] = "icon.icns"
    (contents / "Info.plist").write_bytes(plistlib.dumps(plist))
