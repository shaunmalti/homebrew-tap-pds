#!/usr/bin/env python3
"""Point Formula/pds.rb at the latest pds release, if it is newer.

    python3 scripts/update.py

Prints the new version, or nothing if the formula is already up to date.
"""

import json
import os
import re
import sys
import urllib.request
from pathlib import Path

REPO = "shaunmalti/pds"
FORMULA = Path(__file__).resolve().parent.parent / "Formula" / "pds.rb"


def get(url):
    request = urllib.request.Request(url, headers={"User-Agent": "homebrew-tap-pds"})
    # Only raises GitHub's rate limit; the release is public.
    if url.startswith("https://api.github.com/") and os.environ.get("GH_TOKEN"):
        request.add_header("Authorization", "Bearer " + os.environ["GH_TOKEN"])
    with urllib.request.urlopen(request, timeout=30) as response:
        return response.read().decode()


def parts(version):
    return tuple(int(n) for n in version.split("."))


tag = json.loads(get(f"https://api.github.com/repos/{REPO}/releases/latest"))["tag_name"]
if not re.fullmatch(r"v\d+\.\d+\.\d+", tag):
    sys.exit(f"unexpected release tag: {tag!r}")
new = tag[1:]

text = FORMULA.read_text()
old = re.search(r"/releases/download/v(\d+\.\d+\.\d+)/", text).group(1)
if parts(new) <= parts(old):
    print(f"up to date at {old}", file=sys.stderr)
    sys.exit()

sums = {}
for line in get(f"https://github.com/{REPO}/releases/download/{tag}/SHA256SUMS").splitlines():
    digest, name = line.split()
    if not re.fullmatch(r"[0-9a-f]{64}", digest):
        sys.exit(f"bad checksum for {name}")
    sums[name] = digest


def entry(match):
    name = f"pds-{tag}-{match['target']}.tar.gz"
    if name not in sums:
        sys.exit(f"{tag} has no {name}")
    url = f"https://github.com/{REPO}/releases/download/{tag}/{name}"
    return f'url "{url}"{match["gap"]}sha256 "{sums[name]}"'


pattern = r'url "[^"]*/pds-v[\d.]+-(?P<target>[a-z0-9_-]+)\.tar\.gz"(?P<gap>\s+)sha256 "[0-9a-f]{64}"'
text, count = re.subn(pattern, entry, text)
if count != 3:
    sys.exit(f"expected 3 downloads in the formula, found {count}")
FORMULA.write_text(text)
print(new)
