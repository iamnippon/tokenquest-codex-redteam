#!/usr/bin/env bash
# Token Quest: Codex Edition — installer.
#
# Installs the files to their on-device locations and sets up the Codex Edition's OWN
# translator (localhost:4001), OWN keys (~/.codex-free/tq), and OWN request policy.
# Safe to run again: it updates files and keeps your keys.
#
#   ./install.sh
#
# Works on Linux (Ubuntu/Debian) and Windows through WSL. macOS is best-effort
# (the launcher and CLI work; the background translator may need a manual start —
# see the README).
#
# NOTHING SECRET is in this repo. Your API keys are pasted by you at the end and saved
# ONLY in ~/.codex-free/tq/*-key (readable by you alone). They are never committed.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
BIN="$HOME/.local/bin"
CODEX_HOME="$HOME/.codex-free"
TQ="$CODEX_HOME/tq"
CODEX_PROXY="$HOME/.local/share/codex-free-proxy"
SHARED_PROXY="$HOME/.local/share/claude-free-proxy"
LAUNCH_CFG="$HOME/.config/tokenquest-codex"
TEST="${TQ_CODEX_TEST:-0}"   # 1 = copy files only (no apt/brew, no services, no key prompt)

IS_MAC=0; [[ "$(uname)" == Darwin ]] && IS_MAC=1
IS_WSL=0; grep -qi microsoft /proc/version 2>/dev/null && IS_WSL=1
PY=python3

say()  { printf '\n\033[1;32m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m!! %s\033[0m\n' "$*"; }
ok()   { printf '\033[1;36m   %s\033[0m\n' "$*"; }
have_tty() { ( : < /dev/tty ) 2>/dev/null; }

mkdir -p "$BIN" "$CODEX_HOME/rules" "$TQ" "$CODEX_PROXY" "$LAUNCH_CFG" \
         "$HOME/.config/systemd/user" "$HOME/.local/share/applications" "$HOME/.local/share/icons"
chmod 700 "$TQ"

# ---------------------------------------------------------------- 0. Token Quest base
# The Codex Edition is an ADD-ON to Token Quest (the Claude edition): it reuses Token Quest's
# LiteLLM virtual-env and shares the model list, but runs on its OWN port with its OWN keys.
say "Checking for the Token Quest base install"
if [[ ! -x "$SHARED_PROXY/venv/bin/litellm" ]]; then
  warn "Token Quest (the base) is not installed yet."
  echo  "The Codex Edition reuses its translator engine. Install Token Quest first:"
  echo  "    curl -fsSL https://raw.githubusercontent.com/iamnippon/tokenquest/main/setup.sh | bash"
  echo  "Then run this installer again."
  [[ "$TEST" == 1 ]] || exit 1
else
  ok "Found Token Quest's translator engine."
fi

# ---------------------------------------------------------------- 1. system packages
if [[ "$TEST" != 1 && "$IS_MAC" == 1 ]]; then
  say "macOS packages (Homebrew)"
  if command -v brew >/dev/null; then
    brew install -q python pygobject3 gtk4 librsvg tmux 2>/dev/null || warn "Some brew packages skipped; the CLI still works."
  else
    warn "Homebrew not found; install it from https://brew.sh to get the GTK launcher. The CLI works without it."
  fi
elif [[ "$TEST" != 1 ]]; then
  say "Checking system packages"
  PKGS=(python3-venv zenity python3-gi gir1.2-gtk-4.0 tmux)
  command -v gnome-shell >/dev/null && PKGS+=(gnome-terminal)
  MISSING=(); for p in "${PKGS[@]}"; do dpkg -s "$p" >/dev/null 2>&1 || MISSING+=("$p"); done
  if ((${#MISSING[@]})) && command -v apt-get >/dev/null; then
    echo "Installing: ${MISSING[*]} (needs your password)"
    sudo apt-get update -qq && sudo apt-get install -y "${MISSING[@]}" || warn "Some packages skipped; anything missing is noted below."
  elif ((${#MISSING[@]})); then
    warn "Please install yourself: ${MISSING[*]}"
  else ok "All present."; fi
fi

# ---------------------------------------------------------------- 2. Codex CLI
say "OpenAI Codex CLI"
export PATH="$BIN:$HOME/.npm-global/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
if command -v codex >/dev/null; then
  ok "Already installed: $(codex --version 2>/dev/null | head -1)"
elif [[ "${TQC_SKIP_CODEX:-0}" == 1 ]]; then
  warn "Skipping Codex CLI install (TQC_SKIP_CODEX=1)."
elif [[ "$TEST" != 1 ]] && command -v npm >/dev/null; then
  echo "Installing @openai/codex ..."
  npm install -g @openai/codex || warn "Codex CLI did not install. Install it later:  npm install -g @openai/codex"
else
  warn "Codex CLI not found. Install Node.js, then:  npm install -g @openai/codex"
fi

# ---------------------------------------------------------------- 3. commands (bin)
say "Installing the commands"
for f in codex-free codex-free-keys codex-free-status codex-free-splash tokenquest-codex tokenquest-codex-classic tokenquest-codex-game tokenquest-codex-git; do
  install -m 755 "$REPO_DIR/bin/$f" "$BIN/$f"
done
ok "codex-free, tokenquest-codex, codex-free-keys, codex-free-status, codex-free-splash + tools"

# ---------------------------------------------------------------- 4. translator (own port 4001)
say "Codex Edition translator (localhost:4001)"
# Shared, Codex-aware engine files go into Token Quest's proxy dir (back up any existing first).
if [[ -d "$SHARED_PROXY" ]]; then
  for f in config.yaml usage_logger.py; do
    if [[ -f "$SHARED_PROXY/$f" ]] && ! cmp -s "$REPO_DIR/proxy/$f" "$SHARED_PROXY/$f"; then
      cp "$SHARED_PROXY/$f" "$SHARED_PROXY/$f.bak-before-codex"
    fi
    cp "$REPO_DIR/proxy/$f" "$SHARED_PROXY/$f"
  done
  chmod 600 "$SHARED_PROXY/config.yaml"
fi
install -m 700 "$REPO_DIR/proxy/run.sh" "$CODEX_PROXY/run.sh"
ok "Its own keys and records stay in $TQ (never shared with Token Quest)."

# ---------------------------------------------------------------- 5. Codex home (~/.codex-free)
say "Agent rules and config"
cp "$REPO_DIR/codex-home/AGENTS.md" "$CODEX_HOME/AGENTS.md"
cp "$REPO_DIR/codex-home/policy.py" "$CODEX_HOME/policy.py"
cp "$REPO_DIR/codex-home/rules/default.rules" "$CODEX_HOME/rules/default.rules"
if [[ -f "$CODEX_HOME/config.toml" ]]; then
  cp "$REPO_DIR/codex-home/config.toml" "$CODEX_HOME/config.toml.new"   # keep your edits
  ok "Kept your existing config.toml (new default saved as config.toml.new)."
else
  install -m 600 "$REPO_DIR/codex-home/config.toml" "$CODEX_HOME/config.toml"
fi
# keys dir: a one-time password between Codex and the local translator, plus the limits table
[[ -s "$TQ/proxy-key" ]] || (umask 077; printf 'sk-local-%s' "$(head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n')" > "$TQ/proxy-key")
[[ -f "$TQ/limits.json" ]] || cp "$REPO_DIR/codex-home/limits.json" "$TQ/limits.json"

# ---------------------------------------------------------------- 6. launcher + menu entry
say "Hacker-terminal launcher"
cp "$REPO_DIR/launcher/guide.json" "$LAUNCH_CFG/guide.json"
cp "$REPO_DIR/launcher/tokenquest-codex.svg" "$HOME/.local/share/icons/tokenquest-codex.svg"
sed "s#__HOME__#$HOME#g" "$REPO_DIR/launcher/tokenquest-codex.desktop" > "$HOME/.local/share/applications/tokenquest-codex.desktop"
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true

# ---------------------------------------------------------------- 7. background service
if [[ "$TEST" != 1 && "$IS_MAC" != 1 ]] && command -v systemctl >/dev/null; then
  say "Background translator service (starts on demand)"
  cp "$REPO_DIR/systemd/codex-free-proxy.service" "$HOME/.config/systemd/user/codex-free-proxy.service"
  systemctl --user daemon-reload 2>/dev/null || true
  ok "Installed codex-free-proxy.service (not auto-started; 'codex-free' starts it when needed)."
elif [[ "$IS_MAC" == 1 ]]; then
  warn "macOS: the systemd service is not installed. Start the translator in a terminal with:"
  echo  "    $CODEX_PROXY/run.sh &"
fi

# ---------------------------------------------------------------- 8. your free keys
if [[ "$TEST" != 1 ]] && have_tty; then
  say "Your free API keys (Codex Edition — use a SEPARATE account from Token Quest)"
  echo "Paste each key when asked; press Enter to skip any. Add or change them later with: codex-free keys"
  "$BIN/codex-free-keys" || warn "You can add keys any time:  codex-free keys"
fi

say "Done."
echo "Open 'Token Quest: Codex Edition' from your apps menu, or run:  tokenquest-codex"
echo "Or straight to the agent in a project folder:  codex-free"
[[ ":$PATH:" == *":$BIN:"* ]] || warn "Add $BIN to your PATH (open a new terminal, or: export PATH=\"$BIN:\$PATH\")"
