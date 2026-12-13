#!/usr/bin/env bash
# Removes the Codex Edition's commands, launcher and translator service.
# KEEPS: your keys and records (~/.codex-free), Token Quest (the Claude edition),
# the Codex CLI, Ollama and its models.
set -uo pipefail
command -v systemctl >/dev/null && { systemctl --user disable --now codex-free-proxy 2>/dev/null; }
rm -f  ~/.config/systemd/user/codex-free-proxy.service
command -v systemctl >/dev/null && systemctl --user daemon-reload 2>/dev/null
rm -f  ~/.local/bin/codex-free ~/.local/bin/codex-free-keys ~/.local/bin/codex-free-status ~/.local/bin/codex-free-splash \
       ~/.local/bin/tokenquest-codex ~/.local/bin/tokenquest-codex-classic \
       ~/.local/bin/tokenquest-codex-game ~/.local/bin/tokenquest-codex-git
rm -rf ~/.local/share/codex-free-proxy
rm -f  ~/.local/share/applications/tokenquest-codex.desktop ~/.local/share/icons/tokenquest-codex.svg
rm -rf ~/.config/tokenquest-codex
echo "Removed the Codex Edition. Your keys/records in ~/.codex-free were kept."
echo "To delete those too:  rm -rf ~/.codex-free"
echo "The shared translator files (config.yaml, usage_logger.py) in ~/.local/share/claude-free-proxy"
echo "were left in place because Token Quest uses them (a .bak-before-codex copy is there if you want the pre-Codex version)."
