#!/usr/bin/env bash
# Validate plugin/extension manifests (Claude Code, Codex, Gemini CLI) and skills layout.
# Usage: ./scripts/check-manifests.sh   (bash + python3 stdlib only)
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

python3 - <<'PY'
import json, os, re, sys

NAME = "performance-compose-skills"
SCHEMA = "https://agent-plugins.org/schemas/1.0.0/plugin.schema.json"
errors = []

def err(msg):
    errors.append(msg)

def load(path):
    if not os.path.isfile(path):
        err(f"{path}: file is missing")
        return None
    try:
        with open(path, encoding="utf-8") as f:
            return json.load(f)
    except ValueError as e:
        err(f"{path}: invalid JSON ({e})")
        return None

claude = load(".claude-plugin/plugin.json")
market = load(".claude-plugin/marketplace.json")
codex = load("plugin.json")
gemini = load("gemini-extension.json")
agents = load(".agents/plugins/marketplace.json")

versions = {}
def ver(label, v):
    if not v:
        err(f"{label}: version is missing")
    else:
        versions[label] = v

if claude: ver(".claude-plugin/plugin.json version", claude.get("version"))
if market:
    ver(".claude-plugin/marketplace.json version", market.get("version"))
    plugins = market.get("plugins") or []
    ver(".claude-plugin/marketplace.json plugins[0].version", plugins[0].get("version") if plugins else None)
if codex: ver("plugin.json version", codex.get("version"))
if gemini: ver("gemini-extension.json version", gemini.get("version"))
if len(set(versions.values())) > 1:
    err("version mismatch: " + ", ".join(f"{k}={v}" for k, v in versions.items()))

names = {}
if claude: names[".claude-plugin/plugin.json"] = claude.get("name")
if market:
    names[".claude-plugin/marketplace.json"] = market.get("name")
    p = market.get("plugins") or []
    names[".claude-plugin/marketplace.json plugins[0]"] = p[0].get("name") if p else None
if codex: names["plugin.json"] = codex.get("name")
if gemini: names["gemini-extension.json"] = gemini.get("name")
if agents:
    names[".agents/plugins/marketplace.json"] = agents.get("name")
for k, v in names.items():
    if v != NAME:
        err(f"{k}: name is {v!r}, expected {NAME!r}")

if codex:
    if codex.get("$schema") != SCHEMA:
        err(f"plugin.json: $schema must be {SCHEMA}")
    if "skills" in codex:
        err("plugin.json: must not define 'skills' (portable packages discover root skills/)")

if agents:
    entries = agents.get("plugins") or []
    entry = next((e for e in entries if e.get("name") == NAME), None)
    if entry is None:
        err(f".agents/plugins/marketplace.json: no plugin entry named {NAME!r}")
    else:
        src = entry.get("source") or {}
        if src.get("path") != "./":
            err(f".agents/plugins/marketplace.json: source.path is {src.get('path')!r}, expected './'")
        pol = entry.get("policy") or {}
        for key in ("installation", "authentication"):
            if not pol.get(key):
                err(f".agents/plugins/marketplace.json: policy.{key} is missing")
        if not entry.get("category"):
            err(".agents/plugins/marketplace.json: category is missing")

if gemini:
    ctx = gemini.get("contextFileName")
    if ctx and not os.path.isfile(ctx):
        err(f"gemini-extension.json: contextFileName {ctx!r} does not exist")

if not os.path.isdir("skills"):
    err("skills/: directory is missing")
else:
    for d in sorted(os.listdir("skills")):
        p = os.path.join("skills", d)
        if d == "_shared" or not os.path.isdir(p):
            continue
        sk = os.path.join(p, "SKILL.md")
        if not os.path.isfile(sk):
            err(f"{sk}: file is missing")
            continue
        with open(sk, encoding="utf-8") as f:
            text = f.read()
        m = re.match(r"---\s*\n(.*?)\n---", text, re.S)
        n = re.search(r"^name:\s*(\S+)\s*$", m.group(1), re.M) if m else None
        if not n:
            err(f"{sk}: frontmatter 'name' is missing")
        elif n.group(1).strip("\"'") != d:
            err(f"{sk}: frontmatter name {n.group(1)!r} does not match directory {d!r}")

if errors:
    print("check-manifests: FAILED", file=sys.stderr)
    for e in errors:
        print(f"  - {e}", file=sys.stderr)
    sys.exit(1)
print("check-manifests: OK (version " + next(iter(set(versions.values()))) + ")")
PY
