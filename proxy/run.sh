#!/bin/bash
# Token Quest: Codex Edition translator (127.0.0.1:4001). Same program and model list as
# Token Quest's translator (port 4000), but its OWN keys and records in ~/.codex-free/tq.
# A provider with no key here is simply skipped (Kilo works without one).
K=$HOME/.codex-free/tq
export CLAUDE_FREE_DIR="$K"
# CODEX_POLICY: the user-owned request policy. Only this proxy (Codex Edition) sets it,
# so the policy never runs for Claude Free. Edit ~/.codex-free/policy.py to control requests.
export CODEX_POLICY="$HOME/.codex-free/policy.py"
export LITELLM_MASTER_KEY="$(cat $K/proxy-key)"
export OPENROUTER_API_KEY="$(cat $K/openrouter-key 2>/dev/null)"
export GEMINI_API_KEY="$(cat $K/gemini-key 2>/dev/null)"
export GROQ_API_KEY="$(cat $K/groq-key 2>/dev/null)"
export ZAI_API_KEY="$(cat $K/zai-key 2>/dev/null)"
export CLOUDFLARE_API_KEY="$(cat $K/cloudflare-key 2>/dev/null)"
export CF_AI_BASE="https://api.cloudflare.com/client/v4/accounts/$(cat $K/cloudflare-account 2>/dev/null)/ai/v1"
export MUNITO_API_KEY="$(cat $K/munito-key 2>/dev/null)"
export NOVA_API_KEY="$(cat $K/nova-key 2>/dev/null)"
KILO_API_KEY="$(cat $K/kilo-key 2>/dev/null)"
export KILO_API_KEY="${KILO_API_KEY:-anonymous}"
export LITELLM_LOCAL_MODEL_COST_MAP=True LITELLM_TELEMETRY=False LITELLM_LOG=ERROR NO_DOCS=True
P=$HOME/.local/share/claude-free-proxy
exec "$P/venv/bin/litellm" --config "$P/config.yaml" --host 127.0.0.1 --port 4001
