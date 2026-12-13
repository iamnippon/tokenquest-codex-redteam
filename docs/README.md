# Documentation

- **[GUIDE.md](GUIDE.md)** — the 10 playbooks (recon, web app, source review, CTF, hardening, reporting, air-gapped…), the same ones built into the launcher (press **H**).
- **screenshots/** — real captures of the launcher: `launcher.png` (main menu), `guide.png` (PLAYBOOKS), `toolkit.png` (TOOLKIT), `engage.png` (ENGAGEMENT), `energy.png` (ENERGY), `about.png` (ABOUT).
- **splash.gif** — the `codex-free-splash` boot animation.
- **banner.svg** — the animated title banner at the top of the README.

Regenerate the generated assets:

```bash
python3 scripts/make-guide-md.py       # docs/GUIDE.md from launcher/guide.json
python3 scripts/make-splash-gif.py     # docs/splash.gif (needs Pillow)

# Screenshots (needs a desktop display). SNAPSCALE=2 for 2x; --screen opens a screen first:
tokenquest-codex-game --snapshot docs/screenshots/launcher.png
tokenquest-codex-game --snapshot docs/screenshots/guide.png   --screen guide
tokenquest-codex-game --snapshot docs/screenshots/toolkit.png --screen toolkit
tokenquest-codex-game --snapshot docs/screenshots/engage.png  --screen engage
tokenquest-codex-game --snapshot docs/screenshots/energy.png  --screen energy
tokenquest-codex-game --snapshot docs/screenshots/about.png   --screen about
# other screens: policy · keys · energy · setup · engage
```

For installation and an overview, see the [main README](../README.md).
