#!/usr/bin/env bash
# Token Quest: Codex Edition — one-line installer:
#   curl -fsSL https://raw.githubusercontent.com/iamnippon/tokenquest-codex-redteam/master/setup.sh | bash
# Downloads (or updates) the project into ~/tokenquest-codex and runs install.sh.
set -euo pipefail
REPO="https://github.com/iamnippon/tokenquest-codex-redteam.git"
DEST="${TQ_CODEX_DIR:-$HOME/tokenquest-codex}"
if [[ "$(uname)" == Darwin ]]; then
  if ! xcode-select -p >/dev/null 2>&1; then
    echo "Installing Apple's Command Line Tools (needed once): click Install in the window that opens."
    xcode-select --install 2>/dev/null || true
    until xcode-select -p >/dev/null 2>&1; do sleep 10; done
  fi
elif ! command -v git >/dev/null; then
  echo "Installing git (needs your password) ..."
  sudo apt-get update -qq && sudo apt-get install -y git
fi
if [[ -d "$DEST/.git" ]]; then
  echo "Updating $DEST ..."
  git -C "$DEST" remote set-url origin "$REPO" 2>/dev/null || true
  git -C "$DEST" pull --ff-only || { git -C "$DEST" fetch --depth 1 origin master && git -C "$DEST" reset --hard FETCH_HEAD; }
else
  echo "Downloading to $DEST ..."; git clone --depth 1 "$REPO" "$DEST"
fi
exec "$DEST/install.sh" "$@"
