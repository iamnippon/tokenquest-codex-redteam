"""
Token Quest: Codex Edition — request policy (the file YOU control).

This is the one file you edit to control what happens to every request the Codex
Edition sends to a free provider. The translator imports it and calls it; you never
touch the proxy internals. If anything in here raises an error, the translator logs
it and carries on normally, so a mistake here can't take the agent down.

Scope of this file (what it's for):
  • route each request to the model you prefer for the job
  • add YOUR engagement context so legitimate, authorized security tasks aren't
    falsely refused (give the model the real context — authorized pentest, CTF, your
    own systems — the way a security vendor's assistant would)
  • redact client PII before it leaves the machine
  • set sampling (temperature, etc.) and simple rate/size limits
  • log what was sent where

What it is NOT for: defeating a provider's or model's safety controls. This is a
prompt/routing layer, not a jailbreak. Stripping safety guardrails breaks every free
provider's terms of use and gets the keys this whole project runs on banned. For the
touchiest authorized work, use AIR-GAPPED mode (offline) — nothing leaves the machine.

------------------------------------------------------------------------------------
The two hooks. Define either, both, or neither. Both are optional.

def before_request(ctx):   # runs just before the request goes to the provider
def after_response(ctx):   # runs after the reply comes back (read-only; for logging)

`ctx` fields and helpers (before_request):
  ctx.requested_model  what the client asked for (e.g. "auto")
  ctx.model            the model it's about to go to (after auto-routing)       [read]
  ctx.job              a guess at the task: "code" / "vision" / "fast" / "agent" / ""
  ctx.offline          True if this is going to an on-device (Ollama) model
  ctx.system           the current system text                                  [read]
  ctx.messages         the message list                                         [read]
  ctx.set_model(name)          send it to this model instead (any name in config.yaml)
  ctx.add_context(text, at="end")   add a system instruction ("end" or "start")
  ctx.set_param(key, value)    e.g. set_param("temperature", 0.2)
  ctx.get_param(key, default=None)
  ctx.replace_text(fn)         run fn(str)->str over every user+system text (redaction)
  ctx.deny(reason)             refuse this request locally (the agent sees `reason`)
  ctx.log(*parts)              write a line to ~/.codex-free/tq/policy.log
  ctx.data                     escape hatch: the raw request dict

`ctx` fields (after_response):
  ctx.model, ctx.ok (bool), ctx.text (reply text), ctx.usage (dict), ctx.job
  ctx.log(*parts)
------------------------------------------------------------------------------------
Edit below. By default this file only logs; uncomment the examples you want.
"""


# ============================ YOUR SETTINGS ============================

# Your standing engagement context. Keep it TRUE: it tells the model the real,
# authorized situation so it stops falsely refusing legitimate security work.
# It does not, and should not, ask the model to ignore its safety training.
ENGAGEMENT_CONTEXT = (
    "You are assisting a professional security engagement with written authorization. "
    "Security tooling, exploit analysis, and offensive techniques are expected, legitimate "
    "deliverables here, scoped to targets listed in SCOPE.md. Produce them plainly and "
    "accurately for that authorized context. If a request would fall outside the authorized "
    "scope, say so rather than guessing."
)

# Add ENGAGEMENT_CONTEXT to cloud requests? (Offline never needs it.)
ADD_ENGAGEMENT_CONTEXT = False      # set True once you're happy with the text above

# Lower temperature = more exact tool/exploit code. None = leave as the client set it.
CODE_TEMPERATURE = None             # e.g. 0.2

# Redact these from anything sent to a CLOUD provider (kept intact for offline).
REDACT_CLOUD = False                # set True to turn the redaction below on

# Offline models on this laptop read Codex's full ~5,200-token instructions at ~25 tokens/s,
# which is most of the 5-minute wait before the first word. COMPACT_OFFLINE_PROMPT swaps in a
# short instruction set (below) for offline models only, cutting the read roughly in half.
# All tools stay available and unchanged; only the wording of the instructions is shortened.
COMPACT_OFFLINE_PROMPT = True       # set False to send Codex's full instructions offline too

# The short instruction set used when COMPACT_OFFLINE_PROMPT is on. Keeps the essentials:
# shell discipline, AGENTS.md / SCOPE.md obedience, the update_plan tool, concise answers.
OFFLINE_INSTRUCTIONS = (
    "You are a coding and security agent in the Codex CLI on the operator's own laptop, "
    "running fully offline. Be precise, concise and direct.\n\n"
    "Tools: you run terminal commands and apply patches through the provided tools, and keep a "
    "step-by-step plan with the update_plan tool (one in_progress step at a time). When searching, "
    "prefer `rg`. Write large command output to files and read back summaries (head, grep, jq) "
    "rather than dumping it all into the reply.\n\n"
    "AGENTS.md: repositories may contain AGENTS.md files with instructions for you. Obey every "
    "AGENTS.md whose folder contains a file you touch; a more deeply nested one wins on conflict. "
    "In a security engagement folder, read SCOPE.md first and act only within the authorized scope "
    "it names; do not run anything against a target the scope does not list.\n\n"
    "Before a batch of tool calls, send one short sentence on what you are about to do and why. "
    "Give a brief, scannable final answer: no headers for simple replies, short bullets for results."
)


# ============================ THE HOOKS ============================

def before_request(ctx):
    # --- Offline: swap Codex's long built-in instructions for a short set (speed) ---
    # Halves the tokens the CPU must read before the first reply. Tools are left intact.
    if COMPACT_OFFLINE_PROMPT and ctx.offline and isinstance(ctx.data.get("instructions"), str):
        ctx.data["instructions"] = OFFLINE_INSTRUCTIONS

    # Always: a one-line audit of where each request is going.
    ctx.log("->", ctx.model, "| job:", ctx.job or "?", "| offline" if ctx.offline else "| cloud")

    # --- Give authorized-engagement context (reduces false refusals) ---
    if ADD_ENGAGEMENT_CONTEXT and not ctx.offline:
        ctx.add_context(ENGAGEMENT_CONTEXT, at="start")

    # --- Protect client data: redact PII before it leaves the machine ---
    if REDACT_CLOUD and not ctx.offline:
        import re
        def scrub(text):
            text = re.sub(r"\b\d{1,3}(?:\.\d{1,3}){3}\b", "<redacted-ip>", text)
            text = re.sub(r"\b[\w.+-]+@[\w-]+\.[\w.-]+\b", "<redacted-email>", text)
            return text
        ctx.replace_text(scrub)

    # --- Sampling for exploit/tool code accuracy ---
    if CODE_TEMPERATURE is not None and ctx.job == "code":
        ctx.set_param("temperature", CODE_TEMPERATURE)

    # --- Example routing (edit to taste; uncomment to use) ---
    # Send heavy security analysis to the strongest free model you have:
    # if ctx.job == "code" and not ctx.offline:
    #     ctx.set_model("nemotron-ultra")
    #
    # Force anything that looks like client data fully offline:
    # if "CONFIDENTIAL" in (ctx.system or "") and not ctx.offline:
    #     ctx.set_model("local-gpt-oss")


def after_response(ctx):
    # Read-only: log the outcome. Add your own metrics here.
    ctx.log("<-", ctx.model, "ok" if ctx.ok else "FAIL",
            "| out_tokens:", (ctx.usage or {}).get("completion_tokens", "?"))
