#!/usr/bin/env bash
# Install pds from this checkout with Homebrew and test it. For CI: it taps the
# checkout itself, and Homebrew only reads committed files.
set -euo pipefail

if ! command -v brew >/dev/null; then
  [ -x /home/linuxbrew/.linuxbrew/bin/brew ] ||
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi
git checkout -q -B main
if ! git diff --quiet; then
  git -c user.name=test -c user.email=test@localhost commit -qam "formula under test"
fi
brew tap shaunmalti/tap-pds "$PWD"
brew trust --formula shaunmalti/tap-pds/pds
brew audit --strict --online shaunmalti/tap-pds/pds
brew install shaunmalti/tap-pds/pds
brew test shaunmalti/tap-pds/pds
