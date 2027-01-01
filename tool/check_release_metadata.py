#!/usr/bin/env python3
"""Checks the release metadata trio against the pubspec version.

The store caps a changelog at 500 characters and upload_to_play_store
runs after every build job has finished, so a too-long file or a
missing CHANGELOG link reference costs a whole dispatch. The static
job answers the same questions before a single build starts.
"""
import pathlib
import re
import sys

root = pathlib.Path(__file__).resolve().parent.parent
pubspec = (root / "pubspec.yaml").read_text(encoding="utf-8")
match = re.search(r"^version:\s*(.+)$", pubspec, re.M)
if match is None:
    print("::error::pubspec.yaml has no version")
    sys.exit(1)
version = match.group(1).strip()
# The CHANGELOG headings carry the version without its build number;
# the link references and the fastlane changelog carry the full one.
base = version.split("+")[0]
build = version.split("+")[-1]
changelog = (root / "CHANGELOG.md").read_text(encoding="utf-8")

errors = []
if f"## [{base}]" not in changelog:
    errors.append(f'CHANGELOG.md has no "## [{base}]" heading')
if re.search(rf"^\[{re.escape(base)}\]:\s*\S", changelog, re.M) is None:
    errors.append(f"CHANGELOG.md has no [{base}]: link reference")
lane = root / "fastlane/metadata/android/en-US/changelogs" / f"{build}.txt"
if "-ios14" in base:
    # The support line never uploads to the store: its release notes come
    # from CHANGELOG.md, so it keeps no per-build store changelog.
    pass
elif not lane.exists():
    errors.append(f"changelogs/{build}.txt is missing (build {build})")
else:
    text = lane.read_text(encoding="utf-8")
    if len(text) > 500:
        errors.append(f"changelogs/{build}.txt is {len(text)} chars; the store caps it at 500")

for error in errors:
    print("::error::" + error)
sys.exit(1 if errors else 0)
