# Token Quest: Codex Edition — a free-AI pentest agent for OpenAI Codex 🕶️

[![Version 1.0](https://img.shields.io/badge/version-1.0-00ff41)](https://github.com/iamnippon/tokenquest-codex-redteam) [![MIT licence](https://img.shields.io/badge/licence-MIT-blue)](LICENSE) [![Install test](https://github.com/iamnippon/tokenquest-codex-redteam/actions/workflows/install-test.yml/badge.svg)](https://github.com/iamnippon/tokenquest-codex-redteam/actions/workflows/install-test.yml) ![Linux · macOS · Windows (WSL)](https://img.shields.io/badge/runs%20on-Linux%20%C2%B7%20macOS%20%C2%B7%20Windows%20(WSL)-00ff41) ![No credit card](https://img.shields.io/badge/credit%20card-not%20needed-ff3355) ![Authorized targets only](https://img.shields.io/badge/use-authorized%20targets%20only-ff3355)

**Token Quest: Codex Edition** runs **OpenAI's Codex CLI** on **8 free AI providers** (or fully **offline**) as an **ethical-hacking / penetration-testing assistant**, from a hacker-terminal launcher. **No credit card, no paid plan.** It is the red-team sibling of [**Token Quest**](https://github.com/iamnippon/tokenquest) (the Claude edition) and reuses its free-model engine — with its **own keys, own port, and its own request policy**, kept completely separate.

| | |
|---|---|
| 🧠 **Free AI agent** | Codex plans recon, runs and reads tools (nmap, sqlmap, nuclei…), reviews code for vulns, solves CTFs, and writes the report |
| 💳 **No card needed** | **$0**. Every provider has a free tier you sign up for without a credit card |
| 🔀 **Smart routing** | Picks the best free model per step; when one is busy or used up, the next takes over automatically |
| 🛰️ **Pentest toolkit** | One-click install of nmap, sqlmap, ffuf, gobuster, nikto, nuclei, subfinder and more |
| 🧷 **Scope-first** | The agent checks `SCOPE.md` before any active action — authorized targets only, no DoS, no destructive payloads |
| 🔒 **Offline / air-gapped** | Sensitive work never leaves the machine: local models via Ollama, including an abliterated option |
| 🗝️ **Keys on device** | Your API keys live **only** on your computer (`~/.codex-free/tq/`), never in this repo |
| 📜 **Your policy** | A single Python file you own (`policy.py`) controls routing, context and redaction on every request |

> ⚠️ **For authorized security testing only.** Use it against systems you own or have **written permission** to test (engagements, CTFs, your own labs). You are responsible for staying in scope and within the law. **Unofficial community project — not affiliated with OpenAI or Anthropic.**

![Token Quest: Codex Edition — boot sequence](docs/banner.svg)

![The Token Quest: Codex Edition launcher](docs/screenshots/launcher.png)

<sub>The hacker-terminal launcher: free/offline AI modes, scoped engagements, the pentest toolkit, a live energy meter, and your request policy — all a keypress away.</sub>

---

## ⚡ Quick start

**1. Install the base first.** The Codex Edition is an add-on to Token Quest (it reuses its free-model translator engine):

```bash
curl -fsSL https://raw.githubusercontent.com/iamnippon/tokenquest/main/setup.sh | bash
```

**2. Get free keys from a *separate* account.** Keep the Codex Edition's providers on a **different Google/profile** from Token Quest so the two never share a quota. You need **at least one**; [Munito](https://munito.ai) and [Google Gemini](https://aistudio.google.com/apikey) give the most. Paste them when the installer asks (Enter skips any).

**3. Install the Codex Edition:**

```bash
curl -fsSL https://raw.githubusercontent.com/iamnippon/tokenquest-codex-redteam/master/setup.sh | bash
```

**4. Use it.** Open **Token Quest: Codex Edition** from your apps menu, or in a project/engagement folder run:

```bash
codex-free
```

New to it? Press **H** in the launcher for the step-by-step **playbooks**.

### 🪟 Windows · 🍎 macOS

- **Windows 10/11:** install Token Quest for Windows first (it sets up WSL + Ubuntu), then run the Codex Edition's Windows one-liner in PowerShell:
  ```powershell
  powershell -ExecutionPolicy Bypass -c "irm https://raw.githubusercontent.com/iamnippon/tokenquest-codex-redteam/master/setup.ps1 | iex"
  ```
  It installs inside Ubuntu and adds `codex-free` / `tokenquest-codex` as Windows commands plus a Desktop shortcut.
- **macOS (13+):** the one-line install works; the CLI and launcher run via Homebrew (`python`, `gtk4`, `pygobject3`). The background translator has no `systemd` on macOS — start it once per session with `~/.local/share/codex-free-proxy/run.sh &` (or run Token Quest, which manages it via `launchd`). Linux/WSL get the full on-demand service.

---

## 🎮 The launcher

A hacker-terminal (GTK) launcher with these tiles — press the key in brackets:

| Tile | Key | What it does |
|---|---|---|
| **AGENT** | `1` | Full free-AI Codex agent in your current folder |
| **QUICK OPS** | `2` | Fast, small jobs on a lighter model |
| **OPENAI PRO** | `3` | Your normal ChatGPT-login `codex` (kept separate) |
| **AIR-GAPPED** | `4` | Offline small model (Ollama), nothing leaves the machine |
| **AIR-GAPPED+** | `5` | Offline, stronger/slower model (needs ~16 GB free RAM) |
| **AIR-GAPPED ✦** | `X` | Offline abliterated model for isolated local chat |
| **ENGAGEMENT** | `6` | Create a scoped engagement folder (`SCOPE.md`, notes, evidence, reports) |
| **ENERGY** | `7` | Free fuel left per provider today, and when it refills |
| **SCAN MODELS** | `8` | Ping each model to see what's working right now |
| **API KEYS** | `9` | Add/change the Codex Edition's own keys |
| **TOOLKIT** | `0` | Install the pentest tools |
| **POLICY** | `P` | Open your request-policy file |

Header: **PLAYBOOKS [H]** · **MONITOR [M]** (live "which AI answered + tokens") · **ABOUT [A]**.

![The ENGAGEMENT screen — scoped, authorized-only](docs/screenshots/engage.png)

![The ENERGY meter — free fuel left per provider](docs/screenshots/energy.png)

## 📖 Playbooks

Step-by-step guides built into the launcher (press **H**) — also readable here: **[docs/GUIDE.md](docs/GUIDE.md)**.

![The PLAYBOOKS screen](docs/screenshots/guide.png)

| | |
|---|---|
| 🚀 First mission: how it works | 🧪 Practise safely: build a lab |
| 🛰️ Recon a target | 🌐 Test a web app (OWASP Top 10) |
| 🔎 Find vulnerabilities in source code | 🏁 Solve a CTF challenge |
| 📊 Make sense of tool output | 🛡️ Harden your own server |
| 📝 Write the pentest report | 🔒 Sensitive work: go air-gapped |

## 🧰 Pentest toolkit

One click in the **TOOLKIT** tile installs the staples — **nmap, sqlmap, ffuf, gobuster, nikto** and more from your package manager, plus **nuclei** and **subfinder** downloaded straight from ProjectDiscovery with **SHA-256 verification**. The agent knows how to drive them and read their output.

![The TOOLKIT screen](docs/screenshots/toolkit.png)

## 🔒 Offline & air-gapped

For sensitive engagements, run entirely on your own machine via [Ollama](https://ollama.com):

- **AIR-GAPPED** — a small fast model (`qwen3.5:2b`).
- **AIR-GAPPED+** — a stronger, slower model (`gpt-oss:20b`, ~16 GB RAM).
- **AIR-GAPPED ✦** — an abliterated Qwen 4B for isolated local chat.

Nothing is sent to any provider; the agent still has access to your local tools.

---

## ⌨️ Commands (`codex-free`)

```
codex-free                 free cloud models, picks the model per request (default)
codex-free fast            quick small jobs
codex-free offline         no internet (Ollama, small model)
codex-free offline-big     no internet, stronger but slower (~16 GB RAM)
codex-free -m MODEL ...    one model by name       (list: codex-free models)
codex-free check           ping each mode to see what's working
codex-free keys            add or change the Codex Edition's own keys
codex-free usage           free usage left today on the Codex Edition's keys
codex-free status          live view: which AI answered + tokens used
codex-free stop            stop the Codex translator (restarts on next run)
```
Anything else is passed straight to `codex`, e.g. `codex-free exec "review this repo for auth bugs"`.

A fast hacker **boot splash** plays when the agent starts (matrix rain, a typed `./codex-free --engage`, a `[ OK ]` boot log). Press any key to skip it, run it on its own with `codex-free-splash`, or turn it off with `export CODEX_SPLASH=0`.

![codex-free-splash boot animation](docs/splash.gif)

## 🗝️ Your keys stay on your device

**No secret is ever in this repo.** The installer saves each key you paste into `~/.codex-free/tq/<provider>-key`, readable by you alone (`chmod 700`). `.gitignore` blocks every `*-key`, `proxy-key`, `*.log`, `learned.json`, `history.jsonl` and `*.sqlite`, and the project's snapshot tool refuses to commit them. These are the **Codex Edition's own** keys — keep them on a separate account from Token Quest so the two editions never share a free quota.

## 📜 The policy file (yours to control)

Every request passes through `~/.codex-free/policy.py` — a plain Python file **you** own, with two hooks:

```python
def before_request(ctx):   # route to a model, add context, redact, set params, or deny
    ...
def after_response(ctx):   # inspect or log what came back
    ...
```

It hot-reloads (edit and the next request uses it — no restart), is error-isolated (a mistake can't take the proxy down), and runs **only** for the Codex Edition, never for Token Quest. It's legitimate middleware for routing, context, redaction and logging — not a guardrail bypass.

## 🧩 How it relates to Token Quest

The Codex Edition **reuses Token Quest's LiteLLM engine and model list**, but is otherwise independent:

| | Token Quest (Claude) | Codex Edition |
|---|---|---|
| AI tool | Claude Code | OpenAI Codex CLI |
| Translator port | `4000` | `4001` |
| Keys & records | `~/.claude-free` | `~/.codex-free/tq` |
| Focus | general coding | ethical hacking / pentest |
| Policy layer | — | `~/.codex-free/policy.py` |

Installing the Codex Edition updates the shared translator files (`config.yaml`, `usage_logger.py`) in a backward-compatible way and keeps a `.bak-before-codex` copy.

## 🧹 Uninstall

```bash
~/tokenquest-codex/uninstall.sh
```
Keeps your keys/records (`~/.codex-free`), Token Quest, the Codex CLI, and Ollama. To remove the keys too: `rm -rf ~/.codex-free`.

![The ABOUT screen](docs/screenshots/about.png)

## 📄 Licence & disclaimer

MIT — see [LICENSE](LICENSE). Provided "as is", with no warranty. This is an **unofficial** project, not affiliated with or endorsed by OpenAI or Anthropic. Only test systems you are **authorized** to test; you alone are responsible for how you use it.
