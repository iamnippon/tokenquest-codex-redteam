# 📖 Token Quest: Codex Edition — Playbooks

The same step-by-step guides built into the launcher (press **H**). Each one says who it's for, which mode to use, the steps, example prompts you can paste, and tips.

> ⚠️ **Authorized targets only.** The agent checks `SCOPE.md` before any active action. Test only systems you own or have written permission to test.

<!-- Generated from launcher/guide.json by scripts/make-guide-md.py — do not edit by hand. -->

## Contents

- [🚀 First mission: how it works](#first-mission-how-it-works) — What the modes are, and how one engagement goes from start to report.
- [🧪 Practise safely: build a lab](#practise-safely-build-a-lab) — Run deliberately vulnerable apps on your own computer and hack them legally.
- [🛰 Recon a target](#recon-a-target) — Map domains, hosts, open ports and services, passive first.
- [🕸 Test a web app (OWASP Top 10)](#test-a-web-app-owasp-top-10) — Check a site for injection, broken access control, XSS and the rest.
- [🔍 Find vulnerabilities in source code](#find-vulnerabilities-in-source-code) — Review a codebase for security bugs, with fixes.
- [🚩 Solve a CTF challenge](#solve-a-ctf-challenge) — Crypto, web, forensics, reversing, pwn: work through it with the agent.
- [📄 Make sense of tool output](#make-sense-of-tool-output) — Paste nmap, nikto, burp or log output and get a clear summary.
- [🛡 Harden your own server](#harden-your-own-server) — Audit and lock down a Linux machine you own.
- [📝 Write the pentest report](#write-the-pentest-report) — Turn notes and evidence into a professional report.
- [🔒 Sensitive work: go air-gapped](#sensitive-work-go-air-gapped) — When nothing may leave this computer.


---

## 🚀 First mission: how it works

**Who:** Everyone · read this first  ·  **Mode:** ENGAGEMENT (scoped agent)

The Codex Edition opens an AI security assistant inside an engagement folder. You tell it in plain words what you want; it plans, runs tools like nmap, reads the output, and writes notes and the report there. It asks before running anything against a target, and stays inside SCOPE.md. You choose where the AI comes from: AGENT (free AI, your Codex keys), OPENAI PRO (your ChatGPT account) or AIR-GAPPED (on this computer, nothing leaves it).

**Steps**

1. Press 6 ENGAGEMENT and make a new folder for the job (e.g. ~/engagements/acme-2026).
2. The launcher creates SCOPE.md, notes/, evidence/ and reports/, then starts the agent.
3. The agent helps you fill in SCOPE.md: who authorized the test, the in-scope targets, the rules.
4. It proposes a recon plan and waits. Say 'go', or change the plan.
5. Work phase by phase: recon, enumeration, analysis, verification. Findings land in notes/.
6. Finish with 'write the report' (see the REPORT playbook).

**Example prompts** (paste into the agent)

> Read SCOPE.md and tell me what is missing before we can start.
> Propose a passive recon plan for <target>. Don't run anything yet.
> Summarize what we have found so far, by severity.

**Tips**

- Only test what you own or have written permission to test.
- For client data, prefer AIR-GAPPED or OPENAI PRO: free cloud AIs see what you send them.
- If a free model gets stuck, type /new to start fresh: the notes/ folder keeps the progress.


---

## 🧪 Practise safely: build a lab

**Who:** Beginners · no permission needed  ·  **Mode:** AGENT (free AI)

The best way to learn is on targets made to be broken. The agent can set them up for you with Docker and then coach you through them, all on localhost.

**Steps**

1. Make a folder like ~/labs and start AGENT there.
2. Ask it to set up a lab (prompts below).
3. Open the lab in your browser (it gives you the address).
4. Ask for hints instead of answers if you want to learn.

**Example prompts** (paste into the agent)

> Set up OWASP Juice Shop in Docker on localhost:3000 and tell me how to open it.
> Set up DVWA in Docker on localhost and explain each difficulty level.
> Give me a hint, not the answer, for the Juice Shop 'Login Admin' challenge.

**Tips**

- Docker must be installed: sudo apt install docker.io, then log out and in again.
- Online practice: TryHackMe, Hack The Box and PortSwigger Web Security Academy are legal training grounds.


---

## 🛰 Recon a target

**Who:** Engagements · in-scope targets only  ·  **Mode:** ENGAGEMENT (scoped agent)

Recon finds what exists before you test anything. The agent starts passive (DNS, certificates, public pages), then, with your go-ahead, active scanning at polite speed. Output is saved in evidence/ and summarized in notes/recon.md.

**Steps**

1. Make sure the target is listed in SCOPE.md.
2. Ask for passive recon first.
3. Review the list of discovered hosts: the agent marks anything outside scope.
4. Approve the active scan plan (nmap) for in-scope hosts only.
5. Ask for a summary of the attack surface.

**Example prompts** (paste into the agent)

> Do passive recon on <domain>: DNS records, subdomains from certificate transparency, technologies. Save to notes/recon.md.
> Plan an nmap scan of the in-scope hosts: top 1000 ports, service versions, polite timing. Show me the command first.
> Summarize the attack surface from evidence/ as a table: host, port, service, version, interesting?

**Tips**

- Subdomains you discover are NOT automatically in scope: confirm with the client first.
- Scans save to files; the agent reads summaries, which saves free tokens.


---

## 🕸 Test a web app (OWASP Top 10)

**Who:** Engagements · web targets  ·  **Mode:** ENGAGEMENT (scoped agent)

The agent walks through the OWASP Top 10 for one in-scope application: it maps pages and parameters, checks headers and configuration, and tests likely weak spots with your approval, one by one.

**Steps**

1. Put the app URL and any test accounts (names only) in SCOPE.md.
2. Ask for a test plan based on the OWASP Top 10.
3. Approve each test; the agent records evidence.
4. Ask it to rate each finding (CVSS) and suggest fixes.

**Example prompts** (paste into the agent)

> Make an OWASP Top 10 test plan for <url>. List what you'd check and which tool you'd use. Don't run anything yet.
> Check <url> for missing security headers and cookie flags. Passive requests only.
> Test the login form at <url> for SQL injection with sqlmap at level 1, risk 1. Show the command first.

**Tips**

- Prefer low-risk settings (sqlmap --level 1 --risk 1) unless SCOPE.md allows more.
- Never run tests that change or delete data on a live site.


---

## 🔍 Find vulnerabilities in source code

**Who:** Developers · code review  ·  **Mode:** AGENT (free AI)

Point the agent at source code (yours, or a client's under contract) and it looks for injection, unsafe deserialization, hard-coded secrets, broken auth, path traversal and more, then explains each issue and proposes a fix.

**Steps**

1. Start AGENT (or AIR-GAPPED for confidential code) in the project folder.
2. Ask for a security review, or focus on one area.
3. Ask it to fix the real issues and explain each change.

**Example prompts** (paste into the agent)

> Review this project for security vulnerabilities. List them by severity with file and line, and how to fix each.
> Search the repo for hard-coded secrets, API keys and passwords.
> Check every database query in this project for SQL injection and fix the unsafe ones.

**Tips**

- Confidential code: use AIR-GAPPED or OPENAI PRO, not the free cloud models.
- Ask 'is this exploitable, and how?' to separate real bugs from noise.


---

## 🚩 Solve a CTF challenge

**Who:** CTF players · learners  ·  **Mode:** AGENT (free AI)

Put the challenge files in a folder and start the agent there. It can analyse binaries and pcaps, decode and decrypt, write exploit scripts for the CTF's own servers, and explain each step.

**Steps**

1. Make a folder per challenge and put the files in it.
2. Paste the challenge text into the chat.
3. Ask for an approach first, or for hints only.
4. Let it write and run solver scripts locally.

**Example prompts** (paste into the agent)

> Here is the challenge: <text>. Look at the files in this folder and suggest an approach. Hints only.
> Analyse capture.pcap: what protocols are in it, and is there anything that looks like a flag?
> Write a Python script to solve this crypto challenge, and explain the weakness it uses.

**Tips**

- Only attack the CTF's own servers, as the rules allow.
- QUICK OPS (2) is enough for decoding and small scripts, and saves energy.


---

## 📄 Make sense of tool output

**Who:** Everyone · quick jobs  ·  **Mode:** QUICK OPS

Already ran a tool? The agent turns long output into a short list of what matters and what to try next.

**Steps**

1. Save the output to a file in the folder, or paste it.
2. Ask for a summary and next steps.

**Example prompts** (paste into the agent)

> Read evidence/nmap.txt and list the interesting services, likely vulnerabilities and what to check next.
> Explain this nikto output in plain words and rate each item.
> These are auth.log lines from my server: is anyone brute-forcing it?

**Tips**

- Big outputs: ask it to grep for the important parts instead of reading everything.


---

## 🛡 Harden your own server

**Who:** Blue team · your own systems  ·  **Mode:** AIR-GAPPED

Turn the tools on yourself: the agent checks a machine you own for weak SSH settings, open ports, outdated packages, risky permissions and missing firewall rules, then fixes them with your approval.

**Steps**

1. Start AIR-GAPPED or AGENT in a folder on that machine.
2. Ask for an audit, read-only first.
3. Review the findings; approve fixes one by one.

**Example prompts** (paste into the agent)

> Audit this Linux machine's security, read-only: SSH config, open ports, users, sudoers, updates, firewall. Report by severity.
> Harden sshd_config: no root login, key-only auth. Show the diff and how to test before applying.

**Tips**

- Keep a second session open when changing SSH or the firewall, so you can't lock yourself out.


---

## 📝 Write the pentest report

**Who:** Engagements · the final step  ·  **Mode:** ENGAGEMENT (scoped agent)

The agent reads notes/ and evidence/ and writes reports/report.md: executive summary, scope and method, findings by severity with CVSS, reproduction steps, impact and fixes. It can also export to PDF or Word.

**Steps**

1. Make sure each finding has evidence in evidence/.
2. Ask for the report.
3. Review it: correct severities and wording.
4. Ask for a PDF or Word copy for the client.

**Example prompts** (paste into the agent)

> Write the pentest report in reports/report.md from notes/ and evidence/, using the finding format in AGENTS.md.
> Write a one-page executive summary for non-technical managers.
> Convert reports/report.md to PDF with pandoc.

**Tips**

- Redact secrets and personal data in screenshots and output before sending.
- Free models can be wrong: check every finding yourself before it goes to a client.


---

## 🔒 Sensitive work: go air-gapped

**Who:** Client data · confidential code  ·  **Mode:** AIR-GAPPED

Free cloud AI providers receive everything you send them, and some may keep it. For confidential client data, use AIR-GAPPED (4/5): the AI runs on this computer. It is smaller and slower, so give it focused jobs.

**Steps**

1. Press 4, or 5 for the stronger model (close Chrome first).
2. Give it one clear job at a time.
3. Use the cloud AGENT only for public information and general questions.

**Example prompts** (paste into the agent)

> Read evidence/scan.xml and list the open ports per host.
> Redact all IP addresses, hostnames and emails in reports/report.md.

**Tips**

- OPENAI PRO is another option if your contract allows OpenAI to process the data.
- Check what each provider does with your data before sending anything sensitive.
