# Documentation

- **[GUIDE.md](GUIDE.md)** — the 10 playbooks (recon, web app, source review, CTF, hardening, reporting, air-gapped…), the same ones built into the launcher (press **H**).
- **screenshots/launcher.png** — the hacker-terminal launcher (real 2× capture).
- **splash.gif** — the `codex-free-splash` boot animation.
- **banner.svg** — the animated title banner at the top of the README.

Regenerate the generated assets:

```bash
python3 scripts/make-guide-md.py     # docs/GUIDE.md from launcher/guide.json
python3 scripts/make-splash-gif.py   # docs/splash.gif (needs Pillow)
# docs/screenshots/launcher.png: run  tokenquest-codex-game --snapshot <path>  (needs a display; SNAPSCALE=2 for 2x)
```

For installation and an overview, see the [main README](../README.md).
